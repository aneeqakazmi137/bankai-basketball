import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/data/repositories/achievement_repository.dart';
import 'package:bankai_basketball/data/repositories/challenge_repository.dart';
import 'package:bankai_basketball/data/repositories/content_repository.dart';
import 'package:bankai_basketball/data/repositories/session_repository.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/domain/rules/achievement_evaluator.dart';
import 'package:bankai_basketball/domain/rules/analytics_calculator.dart';
import 'package:bankai_basketball/domain/rules/challenge_evaluator.dart';
import 'package:bankai_basketball/domain/rules/challenge_scheduler.dart';
import 'package:bankai_basketball/domain/rules/level_calculator.dart';
import 'package:bankai_basketball/domain/rules/streak_calculator.dart';
import 'package:bankai_basketball/domain/rules/xp_calculator.dart';
import 'package:bankai_basketball/features/workout/domain/workout_summary_extras.dart';

/// Coordinates transactional session persistence and gamification updates
/// (XP, levels, streaks, challenges, and achievements).
class WorkoutCompletionService {
  factory WorkoutCompletionService({
    required SessionRepository sessionRepository,
    required ChallengeRepository challengeRepository,
    required AchievementRepository achievementRepository,
    required ContentRepository contentRepository,
  }) {
    return WorkoutCompletionService._(
      sessionRepository,
      challengeRepository,
      achievementRepository,
      contentRepository,
    );
  }

  WorkoutCompletionService._(
    this._sessionRepository,
    this._challengeRepository,
    this._achievementRepository,
    this._contentRepository,
  );

  final SessionRepository _sessionRepository;
  final ChallengeRepository _challengeRepository;
  final AchievementRepository _achievementRepository;
  final ContentRepository _contentRepository;

  static const _uuid = Uuid();
  static const _xpCalculator = XpCalculator();
  static const _levelCalculator = LevelCalculator();
  static const _streakCalculator = StreakCalculator();
  static const _challengeScheduler = ChallengeScheduler();
  static const _challengeEvaluator = ChallengeEvaluator();
  static const _achievementEvaluator = AchievementEvaluator();
  static const _analyticsCalculator = AnalyticsCalculator();

  static String formatLocalDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Ensures today's daily challenge and this week's 2 weekly challenges exist.
  Future<void> ensureChallengesForDate(DateTime now) async {
    final templates = await _loadChallengeTemplateSpecs();
    if (templates.isEmpty) return;

    final existingRows = await _challengeRepository.getAllChallenges();
    final existingSpecs = existingRows.map(_rowToChallengeSpec).toList();
    final sessionRecords = await loadSessionAnalyticsRecords();

    final needed = _challengeScheduler.ensureCurrent(
      now: now,
      templates: templates,
      existingInstances: existingSpecs,
      recentSessions: sessionRecords,
    );

    if (needed.isEmpty) return;

    await _challengeRepository.insertChallengeInstances(
      needed
          .map(
            (c) => ChallengeInstancesCompanion.insert(
              id: c.id,
              templateId: c.templateId,
              period: c.period,
              periodKey: c.periodKey,
              startDate: c.startDate,
              endDate: c.endDate,
              metric: c.metric,
              target: c.target,
              category: Value(c.category),
              rewardXp: c.rewardXp,
            ),
          )
          .toList(),
    );
  }

  /// Saves [result], updates challenges & achievements, and returns
  /// [WorkoutSummaryExtras] for display on `WorkoutSummaryScreen`.
  Future<WorkoutSummaryExtras> completeWorkout(
    WorkoutSessionResult result, {
    String source = 'preset',
  }) async {
    final now = result.endTime;
    final todayLocalDate = formatLocalDate(now);
    final sessionId = _uuid.v4();

    final totalXpBefore = await _sessionRepository.getTotalXp();
    final levelBefore = _levelCalculator.calculate(totalXpBefore);
    final existingRecords = await loadSessionAnalyticsRecords();
    final qualifyingDates = existingRecords
        .where((s) => s.isQualifying)
        .map((s) => s.localDate)
        .toList();

    final isFirstQualifyingToday =
        result.completedDrillsCount > 0 &&
        !qualifyingDates.contains(todayLocalDate);

    final updatedQualifyingDates = result.completedDrillsCount > 0
        ? [...qualifyingDates, todayLocalDate]
        : qualifyingDates;
    final streakInfo = _streakCalculator.calculate(
      activeLocalDates: updatedQualifyingDates,
      todayLocalDate: todayLocalDate,
    );

    final workoutXpToday = await _sessionRepository.getDailyWorkoutXp(
      todayLocalDate,
    );

    final xpBreakdown = _xpCalculator.calculate(
      completedDrillsCount: result.completedDrillsCount,
      isPartial: result.isPartial,
      activeSeconds: result.totalActiveSeconds,
      currentStreak: streakInfo.currentStreak,
      isFirstQualifyingSessionToday: isFirstQualifyingToday,
      workoutXpEarnedToday: workoutXpToday,
    );

    final perDrillXp = result.drillResults
        .map(
          (d) => d.isCompleted ? GamificationConstants.xpPerCompletedDrill : 0,
        )
        .toList();

    await _sessionRepository.saveSession(
      sessionId: sessionId,
      result: result,
      source: source,
      localDate: todayLocalDate,
      totalXpEarned: xpBreakdown.awardedTotal,
      drillXpEarned: perDrillXp,
      clearActiveSnapshot: true,
    );

    await ensureChallengesForDate(now);

    final allSessions = await loadSessionAnalyticsRecords();
    final templatesById = {
      for (final t in await _contentRepository.loadChallengeTemplates())
        t.id: t,
    };

    final activeChallengeRows = await _challengeRepository.getActiveChallenges(
      todayLocalDate,
    );
    final challengeUpdates = <ChallengeProgressUpdate>[];

    for (final row in activeChallengeRows) {
      final spec = _rowToChallengeSpec(row);
      final beforeEval = _challengeEvaluator.evaluate(
        challenge: spec,
        sessions: existingRecords,
      );
      final afterEval = _challengeEvaluator.evaluate(
        challenge: spec,
        sessions: allSessions,
      );

      var newlyCompleted = false;
      if (afterEval.newlyCompleted) {
        newlyCompleted = await _challengeRepository.markChallengeCompleted(
          challengeId: row.id,
          completedAt: now,
          localDate: todayLocalDate,
        );
      }

      if (afterEval.currentProgress > beforeEval.currentProgress ||
          newlyCompleted) {
        final template = templatesById[row.templateId];
        challengeUpdates.add(
          ChallengeProgressUpdate(
            challengeId: row.id,
            title: template?.title ?? row.templateId,
            previousProgress: beforeEval.currentProgress,
            newProgress: afterEval.currentProgress,
            target: row.target,
            isCompleted: afterEval.isCompleted || newlyCompleted,
            rewardXp: row.rewardXp,
          ),
        );
      }
    }

    final totalXpAfterChallenges = await _sessionRepository.getTotalXp();
    final levelAfterChallenges = _levelCalculator.calculate(
      totalXpAfterChallenges,
    );
    final completedChallenges = await _challengeRepository
        .getCompletedChallenges();
    final analyticsAll = _analyticsCalculator.calculate(
      sessions: allSessions,
      range: AnalyticsRange.all,
      todayLocalDate: todayLocalDate,
      totalXpOverride: totalXpAfterChallenges,
    );

    final categoryDrillCounts = <String, int>{};
    for (final session in allSessions) {
      for (final drill in session.drillResults) {
        if (drill.isCompleted) {
          categoryDrillCounts[drill.category] =
              (categoryDrillCounts[drill.category] ?? 0) + 1;
        }
      }
    }

    final unlockedRows = await _achievementRepository.getUnlockedAchievements();
    final unlockedIds = unlockedRows.map((r) => r.achievementId).toSet();

    final newAchievementIds = _achievementEvaluator.evaluateNewUnlocks(
      stats: AchievementStats(
        qualifyingWorkoutsCount: allSessions
            .where((s) => s.isQualifying)
            .length,
        currentStreak: streakInfo.currentStreak,
        bestStreak: streakInfo.bestStreak,
        totalActiveMinutes: analyticsAll.totalActiveMinutes,
        categoryDrillCounts: categoryDrillCounts,
        currentLevel: levelAfterChallenges.level,
        completedChallengesCount: completedChallenges.length,
        personalRecordsBrokenCount: analyticsAll.personalRecords.length,
      ),
      unlockedIds: unlockedIds,
    );

    final achievementCatalog = {
      for (final a in await _contentRepository.loadAchievements()) a.id: a,
    };
    final unlockedInfos = <UnlockedAchievementInfo>[];
    for (final id in newAchievementIds) {
      final meta = achievementCatalog[id];
      final rewardXp = meta?.rewardXp ?? 50;
      final inserted = await _achievementRepository.unlockAchievement(
        achievementId: id,
        unlockedAt: now,
        sessionId: sessionId,
        rewardXp: rewardXp,
        localDate: todayLocalDate,
      );
      if (inserted) {
        unlockedInfos.add(
          UnlockedAchievementInfo(
            id: id,
            title: meta?.title ?? id,
            description: meta?.description ?? '',
            rewardXp: rewardXp,
          ),
        );
      }
    }

    final finalXp = await _sessionRepository.getTotalXp();
    final finalLevel = _levelCalculator.calculate(finalXp);
    final levelUp = finalLevel.level > levelBefore.level
        ? LevelUpInfo(
            previousLevel: levelBefore.level,
            newLevel: finalLevel.level,
            newRankTitle: finalLevel.rankTitle,
          )
        : null;

    return WorkoutSummaryExtras(
      xpBreakdown: XpBreakdownData(
        drillXp: xpBreakdown.drillXp,
        completionBonus: xpBreakdown.completionBonus,
        timeBonus: xpBreakdown.timeBonus,
        streakBonus: xpBreakdown.streakBonus,
        rawTotalXp: xpBreakdown.rawTotal,
        awardedXp: xpBreakdown.awardedTotal,
        wasDailyCapReached: xpBreakdown.wasCapped,
        dailyCapRemaining: xpBreakdown.remainingDailyCapAfter,
      ),
      levelUp: levelUp,
      challengeUpdates: challengeUpdates,
      unlockedAchievements: unlockedInfos,
    );
  }

  /// Loads all saved sessions and their drill results as pure analytics records.
  Future<List<SessionAnalyticsRecord>> loadSessionAnalyticsRecords() async {
    final sessions = await _sessionRepository.getSessionHistory();
    final records = <SessionAnalyticsRecord>[];
    for (final s in sessions) {
      final drillRows = await _sessionRepository.getDrillResultsForSession(
        s.id,
      );
      records.add(
        SessionAnalyticsRecord(
          id: s.id,
          localDate: s.localDate,
          status: s.status,
          activeSeconds: s.activeSeconds,
          drillsCompleted: s.drillsCompleted,
          xpEarned: s.xpEarned,
          drillResults: drillRows
              .map(
                (d) => DrillAnalyticsRecord(
                  drillId: d.drillId,
                  drillName: d.drillNameSnapshot,
                  category: d.category,
                  status: d.status,
                  activeSeconds: d.activeSeconds,
                  tracking: d.attemptsTotal != null ? 'makes' : 'reps',
                  actualRepsTotal: d.actualRepsTotal,
                  makes: d.attemptsTotal != null ? d.actualRepsTotal : 0,
                  attempts: d.attemptsTotal ?? 0,
                ),
              )
              .toList(),
        ),
      );
    }
    return records;
  }

  Future<List<ChallengeTemplateSpec>> _loadChallengeTemplateSpecs() async {
    final loaded = await _contentRepository.loadChallengeTemplates();
    return loaded
        .map(
          (t) => ChallengeTemplateSpec(
            id: t.id,
            period: t.period,
            name: t.title,
            metric: t.metric,
            target: t.target,
            rewardXp: t.rewardXp,
          ),
        )
        .toList();
  }

  ChallengeInstanceSpec _rowToChallengeSpec(ChallengeInstanceRow row) {
    return ChallengeInstanceSpec(
      id: row.id,
      templateId: row.templateId,
      period: row.period,
      periodKey: row.periodKey,
      startDate: row.startDate,
      endDate: row.endDate,
      metric: row.metric,
      target: row.target,
      category: row.category,
      rewardXp: row.rewardXp,
      completedAt: row.completedAt,
    );
  }
}
