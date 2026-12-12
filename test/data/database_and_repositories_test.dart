import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/data/repositories/achievement_repository.dart';
import 'package:bankai_basketball/data/repositories/challenge_repository.dart';
import 'package:bankai_basketball/data/repositories/content_repository.dart';
import 'package:bankai_basketball/data/repositories/custom_workout_repository.dart';
import 'package:bankai_basketball/data/repositories/session_repository.dart';
import 'package:bankai_basketball/domain/models/drill_result.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    throw UnimplementedError();
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final value = assets[key];
    if (value == null) {
      throw FlutterError('Asset not found: $key');
    }
    return value;
  }
}

void main() {
  late AppDatabase db;
  late SessionRepository sessionRepo;
  late ChallengeRepository challengeRepo;
  late AchievementRepository achievementRepo;
  late CustomWorkoutRepository customWorkoutRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    sessionRepo = SessionRepository(db);
    challengeRepo = ChallengeRepository(db);
    achievementRepo = AchievementRepository(db);
    customWorkoutRepo = CustomWorkoutRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  WorkoutSessionResult buildSampleResult({
    String workoutId = 'wk_handles_01',
    String workoutName = 'Handle Foundations',
    bool isPartial = false,
  }) {
    final start = DateTime.utc(2026, 12, 12, 10, 0);
    final end = DateTime.utc(2026, 12, 12, 10, 15);
    return WorkoutSessionResult(
      workoutId: workoutId,
      workoutName: workoutName,
      category: 'ball_handling',
      startTime: start,
      endTime: end,
      totalActiveSeconds: 600,
      isPartial: isPartial,
      drillResults: const [
        DrillResult(
          drillId: 'bh_two_ball_pound',
          drillName: 'Two-Ball Pound Dribble',
          category: 'ball_handling',
          isCompleted: true,
          plannedSets: 3,
          actualSets: 3,
          plannedTarget: 30,
          actualTarget: 30,
          activeSeconds: 90,
        ),
        DrillResult(
          drillId: 'sh_form_shooting',
          drillName: 'Close Form Shooting',
          category: 'shooting',
          isCompleted: true,
          plannedSets: 3,
          actualSets: 3,
          plannedTarget: 10,
          actualTarget: 10,
          activeSeconds: 180,
          makes: 8,
          attempts: 10,
        ),
      ],
    );
  }

  group('SessionRepository & Transactions', () {
    test(
      'saveSession persists session, drill results, xp event, and clears active snapshot atomically',
      () async {
        await sessionRepo.saveActiveSnapshot('{"phase":"paused"}');
        expect(await sessionRepo.loadActiveSnapshot(), isNotNull);

        await sessionRepo.saveSession(
          sessionId: 'sess_1',
          result: buildSampleResult(),
          source: 'preset',
          localDate: '2026-12-12',
          totalXpEarned: 96,
          drillXpEarned: const [10, 10],
        );

        final session = await sessionRepo.getSessionById('sess_1');
        expect(session, isNotNull);
        expect(session!.workoutNameSnapshot, 'Handle Foundations');
        expect(session.status, 'completed');
        expect(session.xpEarned, 96);
        expect(session.drillsCompleted, 2);

        final drills = await sessionRepo.getDrillResultsForSession('sess_1');
        expect(drills, hasLength(2));
        expect(drills[0].orderIndex, 0);
        expect(drills[1].attemptsTotal, 10);
        expect(drills[1].actualRepsTotal, 8);
        expect(drills[1].xpEarned, 10);

        expect(await sessionRepo.getTotalXp(), 96);
        expect(await sessionRepo.getDailyWorkoutXp('2026-12-12'), 96);
        expect(await sessionRepo.loadActiveSnapshot(), isNull);
      },
    );

    test(
      'transaction rollback leaves database untouched when an error occurs',
      () async {
        await sessionRepo.saveActiveSnapshot('{"phase":"drillActive"}');

        await expectLater(
          () => db.transaction(() async {
            await db
                .into(db.workoutSessions)
                .insert(
                  WorkoutSessionsCompanion.insert(
                    id: 'sess_rollback',
                    workoutId: 'wk_1',
                    workoutNameSnapshot: 'Rollback Test',
                    source: 'preset',
                    primaryCategory: 'shooting',
                    startedAt: DateTime.utc(2026, 12, 12, 11, 0),
                    localDate: '2026-12-12',
                    status: 'completed',
                  ),
                );
            await db
                .into(db.xpEvents)
                .insert(
                  XpEventsCompanion.insert(
                    source: 'workout',
                    sourceRef: 'sess_rollback',
                    amount: 50,
                    localDate: '2026-12-12',
                    createdAt: DateTime.utc(2026, 12, 12, 11, 10),
                  ),
                );
            throw StateError('Simulated mid-transaction failure');
          }),
          throwsStateError,
        );

        expect(await sessionRepo.getSessionById('sess_rollback'), isNull);
        expect(await sessionRepo.getTotalXp(), 0);
        expect(await sessionRepo.loadActiveSnapshot(), isNotNull);
      },
    );

    test('saveSession throws and rolls back on duplicate sessionId', () async {
      await sessionRepo.saveSession(
        sessionId: 'sess_dup',
        result: buildSampleResult(),
        source: 'preset',
        localDate: '2026-12-12',
        totalXpEarned: 50,
      );

      await expectLater(
        () => sessionRepo.saveSession(
          sessionId: 'sess_dup',
          result: buildSampleResult(),
          source: 'preset',
          localDate: '2026-12-12',
          totalXpEarned: 75,
        ),
        throwsException,
      );

      final history = await sessionRepo.getSessionHistory();
      expect(history, hasLength(1));
      expect(await sessionRepo.getTotalXp(), 50);
    });

    test('active_session snapshot round-trip, overwrite, and clear', () async {
      expect(await sessionRepo.loadActiveSnapshot(), isNull);

      final firstTime = DateTime.utc(2026, 12, 12, 9, 0);
      await sessionRepo.saveActiveSnapshot(
        '{"workoutId":"wk_1","drillIndex":0}',
        updatedAt: firstTime,
      );

      final loaded1 = await sessionRepo.loadActiveSnapshot();
      expect(loaded1, isNotNull);
      expect(loaded1!.id, 1);
      expect(loaded1.snapshotJson, '{"workoutId":"wk_1","drillIndex":0}');

      final secondTime = DateTime.utc(2026, 12, 12, 9, 5);
      await sessionRepo.saveActiveSnapshot(
        '{"workoutId":"wk_1","drillIndex":1}',
        updatedAt: secondTime,
      );

      final loaded2 = await sessionRepo.loadActiveSnapshot();
      expect(loaded2, isNotNull);
      expect(loaded2!.snapshotJson, '{"workoutId":"wk_1","drillIndex":1}');

      await sessionRepo.clearActiveSnapshot();
      expect(await sessionRepo.loadActiveSnapshot(), isNull);
    });
  });

  group('ChallengeRepository & Unique Constraints', () {
    test('enforces unique(templateId, periodKey) constraint', () async {
      await challengeRepo.upsertChallengeInstance(
        ChallengeInstancesCompanion.insert(
          id: 'ch_1',
          templateId: 'tpl_daily_show_up',
          period: 'daily',
          periodKey: '2026-12-12',
          startDate: '2026-12-12',
          endDate: '2026-12-12',
          metric: 'sessions_completed',
          target: 1,
          rewardXp: 30,
        ),
      );

      await expectLater(
        () => challengeRepo.insertChallengeInstances([
          ChallengeInstancesCompanion.insert(
            id: 'ch_2',
            templateId: 'tpl_daily_show_up',
            period: 'daily',
            periodKey: '2026-12-12',
            startDate: '2026-12-12',
            endDate: '2026-12-12',
            metric: 'sessions_completed',
            target: 1,
            rewardXp: 30,
          ),
        ]),
        throwsException,
      );
    });

    test('markChallengeCompleted awards XP once and is idempotent', () async {
      await challengeRepo.upsertChallengeInstance(
        ChallengeInstancesCompanion.insert(
          id: 'ch_daily_1',
          templateId: 'tpl_daily_show_up',
          period: 'daily',
          periodKey: '2026-12-12',
          startDate: '2026-12-12',
          endDate: '2026-12-12',
          metric: 'sessions_completed',
          target: 1,
          rewardXp: 30,
        ),
      );

      final completed = await challengeRepo.markChallengeCompleted(
        challengeId: 'ch_daily_1',
        completedAt: DateTime.utc(2026, 12, 12, 12, 0),
        localDate: '2026-12-12',
      );
      expect(completed, isTrue);

      final secondAttempt = await challengeRepo.markChallengeCompleted(
        challengeId: 'ch_daily_1',
        completedAt: DateTime.utc(2026, 12, 12, 12, 5),
        localDate: '2026-12-12',
      );
      expect(secondAttempt, isFalse);

      expect(await sessionRepo.getTotalXp(), 30);
      expect(await challengeRepo.getCompletedChallenges(), hasLength(1));
      expect(await challengeRepo.getActiveChallenges('2026-12-12'), isEmpty);
    });
  });

  group('AchievementRepository & CustomWorkoutRepository', () {
    test('unlockAchievement is idempotent and awards XP once', () async {
      final first = await achievementRepo.unlockAchievement(
        achievementId: 'first_workout',
        unlockedAt: DateTime.utc(2026, 12, 12, 10, 15),
        sessionId: 'sess_1',
        rewardXp: 25,
        localDate: '2026-12-12',
      );
      expect(first, isTrue);
      expect(await achievementRepo.isUnlocked('first_workout'), isTrue);

      final second = await achievementRepo.unlockAchievement(
        achievementId: 'first_workout',
        unlockedAt: DateTime.utc(2026, 12, 12, 10, 20),
        sessionId: 'sess_2',
        rewardXp: 25,
        localDate: '2026-12-12',
      );
      expect(second, isFalse);
      expect(await sessionRepo.getTotalXp(), 25);
    });

    test(
      'custom workout save and cascade delete removes child items',
      () async {
        await customWorkoutRepo.saveCustomWorkout(
          id: 'cw_1',
          name: 'Morning Handles',
          primaryCategory: 'ball_handling',
          items: [
            CustomWorkoutItemsCompanion.insert(
              customWorkoutId: 'cw_1',
              orderIndex: 0,
              drillId: 'bh_two_ball_pound',
              sets: 3,
              durationSeconds: const Value(30),
            ),
            CustomWorkoutItemsCompanion.insert(
              customWorkoutId: 'cw_1',
              orderIndex: 1,
              drillId: 'bh_crossover_series',
              sets: 4,
              durationSeconds: const Value(45),
            ),
          ],
        );

        expect(await customWorkoutRepo.getAllCustomWorkouts(), hasLength(1));
        expect(
          await customWorkoutRepo.getCustomWorkoutItems('cw_1'),
          hasLength(2),
        );

        await customWorkoutRepo.deleteCustomWorkout('cw_1');
        expect(await customWorkoutRepo.getAllCustomWorkouts(), isEmpty);
        expect(await customWorkoutRepo.getCustomWorkoutItems('cw_1'), isEmpty);
      },
    );
  });

  group('AppDatabase.clearAllTables', () {
    test('resets all tables cleanly', () async {
      await db
          .into(db.profiles)
          .insert(
            ProfilesCompanion.insert(
              userId: 'user_1',
              username: 'Ichigo',
              avatarId: 'emblem_flame',
              skillLevel: 'intermediate',
              createdAt: DateTime.utc(2026, 12, 12),
            ),
          );
      await sessionRepo.saveActiveSnapshot('{"phase":"paused"}');
      await sessionRepo.saveSession(
        sessionId: 'sess_reset',
        result: buildSampleResult(),
        source: 'preset',
        localDate: '2026-12-12',
        totalXpEarned: 80,
      );
      await achievementRepo.unlockAchievement(
        achievementId: 'first_workout',
        unlockedAt: DateTime.utc(2026, 12, 12),
      );
      await customWorkoutRepo.saveCustomWorkout(
        id: 'cw_reset',
        name: 'Reset Test',
        primaryCategory: 'shooting',
        items: [
          CustomWorkoutItemsCompanion.insert(
            customWorkoutId: 'cw_reset',
            orderIndex: 0,
            drillId: 'sh_form_shooting',
            sets: 3,
          ),
        ],
      );

      await db.clearAllTables();

      expect(await db.select(db.profiles).get(), isEmpty);
      expect(await sessionRepo.getSessionHistory(), isEmpty);
      expect(await db.select(db.sessionDrillResults).get(), isEmpty);
      expect(await db.select(db.xpEvents).get(), isEmpty);
      expect(await challengeRepo.getAllChallenges(), isEmpty);
      expect(await achievementRepo.getUnlockedAchievements(), isEmpty);
      expect(await customWorkoutRepo.getAllCustomWorkouts(), isEmpty);
      expect(await db.select(db.customWorkoutItems).get(), isEmpty);
      expect(await sessionRepo.loadActiveSnapshot(), isNull);
    });
  });

  group('ContentRepository', () {
    test(
      'loads workouts, challenge templates, and achievements JSON',
      () async {
        final bundle = _FakeAssetBundle({
          'assets/content/workouts.json': jsonEncode([
            {
              'id': 'wk_1',
              'name': 'Handle Foundations',
              'description': 'Core ball handling',
              'primaryCategory': 'ball_handling',
              'difficulty': 'beginner',
              'items': [
                {
                  'drillId': 'bh_two_ball_pound',
                  'sets': 3,
                  'durationSeconds': 30,
                },
              ],
              'goals': ['handle'],
            },
          ]),
          'assets/content/challenge_templates.json': jsonEncode([
            {
              'id': 'daily_show_up',
              'title': 'Show Up',
              'description': 'Complete 1 session today.',
              'period': 'daily',
              'metric': 'sessions_completed',
              'target': 1,
              'rewardXp': 30,
            },
          ]),
          'assets/content/achievements.json': jsonEncode([
            {
              'id': 'first_workout',
              'title': 'First Step',
              'description': 'Complete your first workout.',
              'category': 'milestone',
              'rewardXp': 25,
            },
          ]),
        });

        final repo = ContentRepository(assetBundle: bundle);
        final workouts = await repo.loadWorkouts();
        final challenges = await repo.loadChallengeTemplates();
        final achievements = await repo.loadAchievements();
        final drills = await repo.loadDrills();

        expect(workouts, hasLength(1));
        expect(workouts.first.id, 'wk_1');
        expect(workouts.first.items.first.drillId, 'bh_two_ball_pound');

        expect(challenges, hasLength(1));
        expect(challenges.first.rewardXp, 30);

        expect(achievements, hasLength(1));
        expect(achievements.first.id, 'first_workout');

        expect(drills, isNotEmpty);
      },
    );
  });
}
