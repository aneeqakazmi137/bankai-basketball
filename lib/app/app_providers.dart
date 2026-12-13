import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/data/repositories/achievement_repository.dart';
import 'package:bankai_basketball/data/repositories/challenge_repository.dart';
import 'package:bankai_basketball/data/repositories/content_repository.dart';
import 'package:bankai_basketball/data/repositories/drift_profile_storage_backend.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/data/repositories/session_repository.dart';
import 'package:bankai_basketball/data/repositories/workout_completion_service.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/domain/rules/analytics_calculator.dart';
import 'package:bankai_basketball/domain/rules/challenge_evaluator.dart';
import 'package:bankai_basketball/domain/rules/level_calculator.dart';
import 'package:bankai_basketball/domain/rules/streak_calculator.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';
import 'package:bankai_basketball/features/challenges/models/challenge_models.dart';
import 'package:bankai_basketball/features/challenges/providers/challenges_providers.dart';
import 'package:bankai_basketball/features/home/models/home_dashboard_data.dart';
import 'package:bankai_basketball/features/home/providers/home_providers.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';
import 'package:bankai_basketball/features/progress/providers/progress_providers.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/domain/workout_runner.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Controls whether router redirects to `/onboarding` when no profile exists.
/// Defaults to `false` so isolated widget tests work without onboarding setup,
/// and is overridden to `true` in `main.dart`.
final onboardingGateEnabledProvider = Provider<bool>((ref) => false);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'appDatabaseProvider must be overridden in ProviderScope.',
  );
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(ref.watch(appDatabaseProvider));
});

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  return ChallengeRepository(ref.watch(appDatabaseProvider));
});

final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  return AchievementRepository(ref.watch(appDatabaseProvider));
});

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository();
});

final workoutCompletionServiceProvider = Provider<WorkoutCompletionService>((
  ref,
) {
  return WorkoutCompletionService(
    sessionRepository: ref.watch(sessionRepositoryProvider),
    challengeRepository: ref.watch(challengeRepositoryProvider),
    achievementRepository: ref.watch(achievementRepositoryProvider),
    contentRepository: ref.watch(contentRepositoryProvider),
  );
});

final _dbUnlockedAchievementsAsyncProvider =
    FutureProvider<Map<String, DateTime>>((ref) async {
      final repo = ref.watch(achievementRepositoryProvider);
      final rows = await repo.getUnlockedAchievements();
      return {for (final r in rows) r.achievementId: r.unlockedAt};
    });

final _dbPlayerSummaryAsyncProvider = FutureProvider<PlayerProgressSummary>((
  ref,
) async {
  final sessionRepo = ref.watch(sessionRepositoryProvider);
  final completionService = ref.watch(workoutCompletionServiceProvider);
  final now = DateTime.now();
  final today = WorkoutCompletionService.formatLocalDate(now);

  final totalXp = await sessionRepo.getTotalXp();
  final levelInfo = const LevelCalculator().calculate(totalXp);
  final records = await completionService.loadSessionAnalyticsRecords();
  final qualifying = records.where((s) => s.isQualifying).toList();
  final streak = const StreakCalculator().calculate(
    activeLocalDates: qualifying.map((s) => s.localDate).toList(),
    todayLocalDate: today,
  );
  final totalSeconds = records
      .where((s) => s.status != 'abandoned')
      .fold<int>(0, (sum, s) => sum + s.activeSeconds);

  return PlayerProgressSummary(
    totalXp: totalXp,
    level: levelInfo.level,
    rankTitle: levelInfo.rankTitle,
    xpIntoLevel: levelInfo.xpIntoCurrentLevel,
    xpForNextLevel: levelInfo.xpRequiredForNextLevel,
    totalWorkouts: qualifying.length,
    currentStreak: streak.currentStreak,
    bestStreak: streak.bestStreak,
    totalMinutes: totalSeconds ~/ 60,
  );
});

class DbActiveSessionSnapshotNotifier extends ActiveSessionSnapshotNotifier {
  @override
  Future<ActiveSessionSnapshot?> build() async {
    final row = await ref.watch(sessionRepositoryProvider).loadActiveSnapshot();
    if (row == null) return null;

    try {
      final decoded = jsonDecode(row.snapshotJson) as Map<String, dynamic>;
      final restored = WorkoutRunner.fromSnapshotJson(decoded);
      if (restored == null) return null;
      final s = restored.state;
      return ActiveSessionSnapshot(
        sessionId: row.updatedAt.millisecondsSinceEpoch.toString(),
        workoutId: s.workout.id,
        workoutName: s.workout.name,
        category: s.workout.primaryCategory,
        currentDrillIndex: s.currentDrillIndex,
        totalDrills: s.workout.items.length,
        currentSet: s.currentSet,
        accumulatedActiveSeconds: s.accumulatedActiveSeconds,
        savedAt: row.updatedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> discardSnapshot() async {
    await ref.read(sessionRepositoryProvider).clearActiveSnapshot();
    state = const AsyncData(null);
  }

  @override
  Future<void> savePartialSnapshot() async {
    final row = await ref.read(sessionRepositoryProvider).loadActiveSnapshot();
    if (row != null) {
      try {
        final decoded = jsonDecode(row.snapshotJson) as Map<String, dynamic>;
        final restored = WorkoutRunner.fromSnapshotJson(decoded);
        if (restored != null) {
          restored.endEarly(saveProgress: true);
          final result = restored.state.sessionResult;
          if (result != null && result.completedDrillsCount > 0) {
            await ref
                .read(workoutCompletionServiceProvider)
                .completeWorkout(result);
            _invalidateProgressConsumers(ref);
            state = const AsyncData(null);
            return;
          }
        }
      } catch (_) {}
    }
    await ref.read(sessionRepositoryProvider).clearActiveSnapshot();
    state = const AsyncData(null);
  }
}

class DbHomeDashboardNotifier extends HomeDashboardNotifier {
  @override
  Future<HomeDashboardData> build() async {
    final profile = await ref.watch(profileProvider.future);
    final summary = await ref.watch(_dbPlayerSummaryAsyncProvider.future);
    final completionService = ref.watch(workoutCompletionServiceProvider);
    final sessionRepo = ref.watch(sessionRepositoryProvider);
    final contentRepo = ref.watch(contentRepositoryProvider);
    final challengeRepo = ref.watch(challengeRepositoryProvider);

    final now = DateTime.now();
    final todayKey = WorkoutCompletionService.formatLocalDate(now);
    await completionService.ensureChallengesForDate(now);

    final sessionRows = await sessionRepo.getSessionHistory();
    final records = await completionService.loadSessionAnalyticsRecords();
    final drills = await contentRepo.loadDrills();
    final workoutContents = await contentRepo.loadWorkouts();

    final drillsById = {for (final d in drills) d.id: d};
    final templates = workoutContents.map((w) {
      final items = w.items
          .map(
            (i) => WorkoutTemplateItem(
              drillId: i.drillId,
              sets: i.sets,
              reps: i.reps,
              durationSeconds: i.durationSeconds,
              restAfterSeconds: i.restAfterSeconds,
              restBetweenSetsSeconds: i.restBetweenSetsSeconds,
            ),
          )
          .toList();
      final totalSecs = items.fold<int>(0, (sum, item) {
        final drill = drillsById[item.drillId];
        if (drill == null) return sum;
        return sum + item.toWorkoutItem(drill).estimatedTotalSeconds;
      });
      return WorkoutTemplate(
        id: w.id,
        name: w.name,
        description: w.description,
        primaryCategory: w.primaryCategory,
        difficulty: w.difficulty,
        estimatedMinutes: (totalSecs / 60).ceil().clamp(1, 240),
        items: items,
        goals: w.goals,
      );
    }).toList();

    final lastTrained = <String, DateTime>{};
    for (final row in sessionRows) {
      final existing = lastTrained[row.primaryCategory];
      if (existing == null || row.startedAt.isAfter(existing)) {
        lastTrained[row.primaryCategory] = row.startedAt;
      }
    }

    final plan = const TrainingPlanBuilder().build(
      playerName: profile?.username ?? 'Hooper',
      drills: drills,
      workouts: templates,
      categoryLastTrainedAt: lastTrained,
      recentWorkoutIds: sessionRows
          .take(3)
          .map((row) => row.workoutId)
          .toList(),
      position: profile?.position,
      skillLevel: profile?.skillLevel ?? 'beginner',
      goals: profile?.trainingGoals ?? const [],
      weaknesses: profile?.weaknesses ?? const [],
      focus: profile?.focusCategories ?? const [],
    );

    RecommendedWorkoutSummary? todayWorkout;
    if (plan.workouts.isNotEmpty) {
      final top = plan.workouts.first;
      todayWorkout = RecommendedWorkoutSummary(
        id: top.id,
        title: top.name,
        category: top.primaryCategory,
        difficulty: top.difficulty,
        durationMinutes: top.estimatedMinutes,
        drillsCount: top.items.length,
        description: top.description,
      );
    }

    // Weekly Mon..Sun strip minutes
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final monday = todayMidnight.subtract(Duration(days: now.weekday - 1));
    final weeklyMinutes = List<int>.filled(7, 0);
    var weeklySessions = 0;

    for (final r in sessionRows) {
      final d = DateTime(r.startedAt.year, r.startedAt.month, r.startedAt.day);
      final diff = d.difference(monday).inDays;
      if (diff >= 0 && diff < 7) {
        weeklyMinutes[diff] += r.activeSeconds ~/ 60;
        if (r.status == 'completed' ||
            (r.status == 'partial' && r.drillsCompleted > 0)) {
          weeklySessions += 1;
        }
      }
    }

    // Closest active challenge preview
    final activeRows = await challengeRepo.getActiveChallenges(todayKey);
    final templatesById = {
      for (final t in await contentRepo.loadChallengeTemplates()) t.id: t,
    };
    HomeChallengePreview? activeChallenge;
    double bestFraction = -1;
    for (final row in activeRows) {
      final spec = ChallengeInstanceSpec(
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
      final eval = const ChallengeEvaluator().evaluate(
        challenge: spec,
        sessions: records,
      );
      if (eval.progressFraction > bestFraction) {
        bestFraction = eval.progressFraction;
        final meta = templatesById[row.templateId];
        activeChallenge = HomeChallengePreview(
          id: row.id,
          typeLabel: row.period == 'daily'
              ? 'DAILY CHALLENGE'
              : 'WEEKLY CHALLENGE',
          title: meta?.title ?? row.templateId,
          description: meta?.description ?? '',
          currentValue: eval.currentProgress,
          targetValue: row.target,
          rewardXp: row.rewardXp,
        );
      }
    }

    final recentSessions = sessionRows
        .take(3)
        .map(
          (r) => HomeSessionPreview(
            id: r.id,
            title: r.workoutNameSnapshot,
            category: r.primaryCategory,
            completedAt: r.startedAt,
            durationMinutes: (r.activeSeconds / 60).ceil().clamp(0, 999),
            drillsCompleted: r.drillsCompleted,
            xpEarned: r.xpEarned,
          ),
        )
        .toList();

    return HomeDashboardData(
      playerName: profile?.username ?? 'Hooper',
      trainingPriorities: plan.priorities.map((p) => p.label).toList(),
      position: profile?.position,
      avatarId: int.tryParse(profile?.avatarId.split('_').last ?? '0') ?? 0,
      level: summary.level,
      rankTitle: summary.rankTitle,
      currentLevelXp: summary.xpIntoLevel,
      xpToNextLevel: summary.xpForNextLevel,
      totalXp: summary.totalXp,
      currentStreakDays: summary.currentStreak,
      weeklySessionsCompleted: weeklySessions,
      weeklyGoalSessions: profile?.weeklyGoalSessions ?? 3,
      weeklyMinutesByDay: weeklyMinutes,
      todayIndex: (now.weekday - 1).clamp(0, 6),
      todayWorkout: todayWorkout,
      activeChallenge: activeChallenge,
      recentSessions: recentSessions,
    );
  }
}

class DbChallengesNotifier extends ChallengesNotifier {
  @override
  Future<ChallengesState> build() async {
    final completionService = ref.watch(workoutCompletionServiceProvider);
    final challengeRepo = ref.watch(challengeRepositoryProvider);
    final contentRepo = ref.watch(contentRepositoryProvider);

    final now = DateTime.now();
    final todayKey = WorkoutCompletionService.formatLocalDate(now);
    await completionService.ensureChallengesForDate(now);

    final allRows = await challengeRepo.getAllChallenges();
    final records = await completionService.loadSessionAnalyticsRecords();
    final templatesById = {
      for (final t in await contentRepo.loadChallengeTemplates()) t.id: t,
    };

    final active = <ChallengeItem>[];
    final completed = <ChallengeItem>[];
    final expired = <ChallengeItem>[];

    for (final row in allRows) {
      final spec = ChallengeInstanceSpec(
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
      final eval = const ChallengeEvaluator().evaluate(
        challenge: spec,
        sessions: records,
      );
      final meta = templatesById[row.templateId];
      final period = row.period == 'daily'
          ? ChallengePeriod.daily
          : ChallengePeriod.weekly;

      final isDone = row.completedAt != null || eval.isCompleted;
      final isPast = !isDone && row.endDate.compareTo(todayKey) < 0;
      final status = isDone
          ? ChallengeStatus.completed
          : (isPast ? ChallengeStatus.expired : ChallengeStatus.active);

      final item = ChallengeItem(
        id: row.id,
        title: meta?.title ?? row.templateId,
        description: meta?.description ?? '',
        period: period,
        status: status,
        currentProgress: eval.currentProgress,
        targetValue: row.target,
        unitLabel: _unitLabelForMetric(row.metric),
        rewardXp: row.rewardXp,
        periodLabel: period == ChallengePeriod.daily
            ? 'Daily • ${row.periodKey}'
            : 'Weekly • ${row.periodKey}',
        category: row.category,
      );

      switch (status) {
        case ChallengeStatus.active:
          active.add(item);
        case ChallengeStatus.completed:
          completed.add(item);
        case ChallengeStatus.expired:
          expired.add(item);
      }
    }

    return ChallengesState(
      active: active,
      completed: completed,
      expired: expired,
    );
  }
}

class DbProgressAnalyticsNotifier extends ProgressAnalyticsNotifier {
  @override
  Future<ProgressAnalyticsData> build() async {
    final range = ref.watch(progressRangeProvider);
    final completionService = ref.watch(workoutCompletionServiceProvider);
    final sessionRepo = ref.watch(sessionRepositoryProvider);

    final now = DateTime.now();
    final todayKey = WorkoutCompletionService.formatLocalDate(now);
    final sessionRows = await sessionRepo.getSessionHistory();
    final records = await completionService.loadSessionAnalyticsRecords();
    final totalXp = await sessionRepo.getTotalXp();

    final analyticsRange = switch (range) {
      ProgressRange.week => AnalyticsRange.week,
      ProgressRange.month => AnalyticsRange.month,
      ProgressRange.all => AnalyticsRange.all,
    };

    final summary = const AnalyticsCalculator().calculate(
      sessions: records,
      range: analyticsRange,
      todayLocalDate: todayKey,
      totalXpOverride: totalXp,
    );

    final todayMidnight = DateTime(now.year, now.month, now.day);
    final calendar = List<DailyActivityCell>.generate(35, (index) {
      final day = todayMidnight.subtract(Duration(days: 34 - index));
      final key = WorkoutCompletionService.formatLocalDate(day);
      final dayRecords = records.where((r) => r.localDate == key);
      final mins = dayRecords.fold<int>(
        0,
        (sum, r) => sum + (r.activeSeconds ~/ 60),
      );
      return DailyActivityCell(
        date: day,
        minutes: mins,
        sessions: dayRecords.where((r) => r.isQualifying).length,
      );
    });

    final sortedDates = summary.dailyActiveSeconds.keys.toList()..sort();
    final labels = sortedDates.isEmpty
        ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : sortedDates.map((d) => d.length >= 10 ? d.substring(5) : d).toList();
    final minutes = sortedDates.isEmpty
        ? List<int>.filled(7, 0)
        : sortedDates
              .map((d) => (summary.dailyActiveSeconds[d] ?? 0) ~/ 60)
              .toList();

    final totalCatMins = summary.categoryDistribution.values.fold<int>(
      0,
      (sum, m) => sum + m,
    );
    final categories = summary.categoryDistribution.entries
        .map(
          (entry) => CategoryDistributionItem(
            category: entry.key,
            displayName: _formatCategoryName(entry.key),
            minutes: entry.value,
            sessions: sessionRows
                .where((s) => s.primaryCategory == entry.key)
                .length,
            percentage: totalCatMins > 0 ? entry.value / totalCatMins : 0.0,
          ),
        )
        .toList();

    int? bestReps;
    String? bestRepsDrill;
    double? bestShootPct;
    String? bestShootLabel;
    int? longestMins;
    String? longestName;
    int? bestStreak;

    for (final item in summary.personalRecords) {
      switch (item.type) {
        case 'best_reps':
          bestReps = item.value.round();
          bestRepsDrill = item.drillName;
        case 'best_shooting_pct':
          bestShootPct = item.value;
          bestShootLabel = item.label;
        case 'longest_session':
          longestMins = (item.value / 60).round();
          longestName = item.drillName;
        case 'best_streak':
          bestStreak = item.value.round();
      }
    }

    final personalRecords = PersonalRecordsData(
      bestRepsInDrill: bestReps,
      bestRepsDrillName: bestRepsDrill,
      bestShootingPercentage: bestShootPct,
      bestShootingMakesAttempts: bestShootLabel,
      longestSessionMinutes: longestMins,
      longestSessionName: longestName,
      bestStreakDays: bestStreak,
    );

    final recordsById = {for (final r in records) r.id: r};
    final history = sessionRows.map((row) {
      final rec = recordsById[row.id];
      return WorkoutHistoryEntry(
        sessionId: row.id,
        workoutName: row.workoutNameSnapshot,
        category: row.primaryCategory,
        startedAt: row.startedAt,
        durationMinutes: (row.activeSeconds / 60).ceil().clamp(0, 999),
        totalActiveSeconds: row.activeSeconds,
        xpEarned: row.xpEarned,
        completedDrillsCount: row.drillsCompleted,
        totalDrillsCount: row.drillsPlanned,
        isPartial: row.status == 'partial',
        drills: (rec?.drillResults ?? const [])
            .map(
              (d) => DrillLogSummary(
                drillId: d.drillId,
                drillName: d.drillName,
                category: d.category,
                isCompleted: d.isCompleted,
                plannedSets: 1,
                actualSets: d.isCompleted ? 1 : 0,
                actualTarget: d.actualRepsTotal > 0
                    ? d.actualRepsTotal
                    : d.activeSeconds,
                activeSeconds: d.activeSeconds,
                makes: d.attempts > 0 ? d.makes : null,
                attempts: d.attempts > 0 ? d.attempts : null,
              ),
            )
            .toList(),
      );
    }).toList();

    return ProgressAnalyticsData(
      range: range,
      totalWorkouts: summary.totalWorkouts,
      totalMinutes: summary.totalActiveMinutes,
      totalXp: summary.totalXp,
      currentStreakDays: summary.currentStreak,
      bestStreakDays: summary.bestStreak,
      barChartLabels: labels,
      barChartMinutes: minutes,
      activityCalendar: calendar,
      categoryDistribution: categories,
      personalRecords: personalRecords,
      workoutHistory: history,
    );
  }
}

void _invalidateProgressConsumers(Ref ref) {
  ref.invalidate(_dbPlayerSummaryAsyncProvider);
  ref.invalidate(_dbUnlockedAchievementsAsyncProvider);
  ref.invalidate(homeDashboardProvider);
  ref.invalidate(challengesProvider);
  ref.invalidate(progressAnalyticsProvider);
  ref.invalidate(activeSessionSnapshotProvider);
}

String _unitLabelForMetric(String metric) {
  switch (metric) {
    case GamificationConstants.metricActiveMinutes:
      return 'min';
    case GamificationConstants.metricDrills:
    case GamificationConstants.metricCategoryDrills:
      return 'drills';
    case GamificationConstants.metricDistinctDays:
      return 'days';
    case GamificationConstants.metricWorkoutXp:
      return 'XP';
    default:
      return 'workouts';
  }
}

String _formatCategoryName(String category) {
  return category
      .split('_')
      .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Builds the full production [ProviderScope] overrides backed by [db].
List<dynamic> buildAppProviderOverrides(AppDatabase db) {
  final storageBackend = DriftProfileStorageBackend(db);
  final profileRepo = DriftProfileRepository(storageBackend);

  return [
    onboardingGateEnabledProvider.overrideWithValue(true),
    appDatabaseProvider.overrideWithValue(db),
    profileRepositoryProvider.overrideWithValue(profileRepo),
    extraExportDataProvider.overrideWithValue(
      storageBackend.exportDatabaseTables,
    ),
    onResetExtraDataProvider.overrideWith(
      (ref) => () async {
        _invalidateProgressConsumers(ref);
      },
    ),
    playerProgressSummaryProvider.overrideWith(
      (ref) =>
          ref.watch(_dbPlayerSummaryAsyncProvider).value ??
          const PlayerProgressSummary(),
    ),
    unlockedAchievementsProvider.overrideWith(
      (ref) =>
          ref.watch(_dbUnlockedAchievementsAsyncProvider).value ?? const {},
    ),
    activeSessionSnapshotProvider.overrideWith(
      DbActiveSessionSnapshotNotifier.new,
    ),
    homeDashboardProvider.overrideWith(DbHomeDashboardNotifier.new),
    challengesProvider.overrideWith(DbChallengesNotifier.new),
    progressAnalyticsProvider.overrideWith(DbProgressAnalyticsNotifier.new),
    wakelockToggleProvider.overrideWithValue((enabled) async {
      try {
        await WakelockPlus.toggle(enable: enabled);
      } catch (_) {}
    }),
    activeSessionSaveHookProvider.overrideWith(
      (ref) => (WorkoutExecutionState state) async {
        await ref
            .read(sessionRepositoryProvider)
            .saveActiveSnapshot(jsonEncode(state.toSnapshotJson()));
      },
    ),
    activeSessionClearHookProvider.overrideWith(
      (ref) => () async {
        await ref.read(sessionRepositoryProvider).clearActiveSnapshot();
        ref.invalidate(activeSessionSnapshotProvider);
      },
    ),
    workoutCompleteHookProvider.overrideWith(
      (ref) => (result) async {
        final extras = await ref
            .read(workoutCompletionServiceProvider)
            .completeWorkout(result);
        _invalidateProgressConsumers(ref);
        return extras;
      },
    ),
    workoutRecommendationContextProvider.overrideWith((ref) {
      final profile = ref.watch(profileProvider).value;
      return WorkoutRecommendationContext(
        skillLevel: profile?.skillLevel ?? 'beginner',
        trainingGoals: profile?.trainingGoals ?? const [],
      );
    }),
  ];
}
