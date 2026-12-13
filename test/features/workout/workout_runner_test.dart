import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/domain/workout_runner.dart';

void main() {
  group('WorkoutRunner State Machine Tests', () {
    const drill1 = Drill(
      id: 'd1_timed',
      name: 'Timed Drill',
      category: 'shooting',
      description: 'Test timed drill',
      difficulty: 'beginner',
      type: 'timed',
      durationSeconds: 30,
      sets: 2,
      restSeconds: 20,
    );

    const drill2 = Drill(
      id: 'd2_reps',
      name: 'Reps Drill',
      category: 'ball_handling',
      description: 'Test reps drill',
      difficulty: 'intermediate',
      type: 'reps',
      reps: 15,
      sets: 2,
      restSeconds: 25,
    );

    const shootingDrill = Drill(
      id: 'd3_shooting',
      name: 'Spot-Up Shooting',
      category: 'shooting',
      description: 'Make shots from 5 spots',
      difficulty: 'beginner',
      type: 'reps',
      tracking: 'makes',
      reps: 10,
      sets: 2,
      restSeconds: 20,
    );

    late Workout workout;
    late Workout shootingWorkout;

    setUp(() {
      workout = const Workout(
        id: 'test_workout',
        name: 'Test Workout',
        description: 'Test description',
        primaryCategory: 'shooting',
        difficulty: 'beginner',
        items: [
          WorkoutItem(
            drill: drill1,
            sets: 2,
            durationSeconds: 30,
            restBetweenSetsSeconds: 20,
            restAfterSeconds: 40,
          ),
          WorkoutItem(
            drill: drill2,
            sets: 2,
            reps: 15,
            restBetweenSetsSeconds: 25,
            restAfterSeconds: 45,
          ),
        ],
      );

      shootingWorkout = const Workout(
        id: 'shooting_workout',
        name: 'Shooting Session',
        description: 'Shooting accuracy workout',
        primaryCategory: 'shooting',
        difficulty: 'beginner',
        items: [
          WorkoutItem(
            drill: shootingDrill,
            sets: 2,
            reps: 10,
            restBetweenSetsSeconds: 20,
            restAfterSeconds: 30,
          ),
          WorkoutItem(
            drill: drill2,
            sets: 1,
            reps: 15,
            restBetweenSetsSeconds: 25,
            restAfterSeconds: 45,
          ),
        ],
      );
    });

    test('Initial state starts in preview phase', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));

      expect(runner.state.phase, WorkoutPhase.preview);
      expect(runner.state.currentDrillIndex, 0);
      expect(runner.state.currentSet, 1);
      expect(runner.state.results, isEmpty);
      expect(runner.state.sessionResult, isNull);
    });

    test('startWorkout moves to drillActive phase', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final startTime = DateTime(2026, 1, 1, 10, 0, 0);

      runner.startWorkout(now: startTime);

      expect(runner.state.phase, WorkoutPhase.drillActive);
      expect(runner.state.sessionStartTime, startTime);
      expect(runner.state.currentSet, 1);
      expect(runner.state.isTimedSetRunning, isFalse);
    });

    test('startTimedSet begins countdown and sets target end time', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);

      runner.startTimedSet(now: now);

      expect(runner.state.isTimedSetRunning, isTrue);
      expect(
        runner.state.setTargetEndTime,
        now.add(const Duration(seconds: 30)),
      );
    });

    test('completeSet on set 1 transitions to resting phase', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);
      runner.startTimedSet(now: now);

      final finishSetTime = now.add(const Duration(seconds: 30));
      runner.completeSet(now: finishSetTime);

      expect(runner.state.phase, WorkoutPhase.resting);
      expect(runner.state.currentSet, 2);
      expect(
        runner.state.restTargetEndTime,
        finishSetTime.add(const Duration(seconds: 20)),
      );
    });

    test('addRestSeconds extends rest timer', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);
      runner.completeSet(now: now.add(const Duration(seconds: 30)));

      final initialRestEnd = runner.state.restTargetEndTime!;
      runner.addRestSeconds(15, now: now);

      expect(
        runner.state.restTargetEndTime,
        initialRestEnd.add(const Duration(seconds: 15)),
      );
    });

    test('skipRest moves back to drillActive for set 2', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);
      runner.completeSet(now: now.add(const Duration(seconds: 30)));

      runner.skipRest(now: now.add(const Duration(seconds: 35)));

      expect(runner.state.phase, WorkoutPhase.drillActive);
      expect(runner.state.currentSet, 2);
      expect(runner.state.restTargetEndTime, isNull);
    });

    test('completing final set of drill 1 advances to drill 2 via rest', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);

      // Set 1
      runner.completeSet(now: now.add(const Duration(seconds: 30)));
      runner.skipRest(now: now.add(const Duration(seconds: 40)));

      // Set 2 (final set of drill 1)
      runner.completeSet(now: now.add(const Duration(seconds: 70)));

      // Should record drill 1 result
      expect(runner.state.results.length, 1);
      expect(runner.state.results.first.drillId, 'd1_timed');
      expect(runner.state.results.first.isCompleted, isTrue);

      // Should transition to rest before drill 2
      expect(runner.state.phase, WorkoutPhase.resting);
      expect(runner.state.currentDrillIndex, 1);
      expect(runner.state.currentSet, 1);
    });

    test('skipDrill marks drill as skipped without XP and advances', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);

      runner.skipDrill(now: now);

      expect(runner.state.results.length, 1);
      expect(runner.state.results.first.isCompleted, isFalse);
      expect(runner.state.currentDrillIndex, 1);
      expect(runner.state.currentSet, 1);
      expect(runner.state.phase, WorkoutPhase.drillActive);
    });

    test('modifyCurrentDrill changes sets and targets', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      runner.startWorkout();

      runner.modifyCurrentDrill(4, 45);

      expect(runner.state.currentItem!.sets, 4);
      expect(runner.state.currentItem!.effectiveDurationSeconds, 45);
      expect(runner.state.isCurrentDrillModified, isTrue);
    });

    test('pause and resume adjust end timestamps accurately', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);
      runner.startTimedSet(now: now);

      final initialEnd = runner.state.setTargetEndTime!;

      // Pause at 10 seconds in
      final pauseTime = now.add(const Duration(seconds: 10));
      runner.pause(now: pauseTime);
      expect(runner.state.phase, WorkoutPhase.paused);

      // Resume 5 seconds later
      final resumeTime = pauseTime.add(const Duration(seconds: 5));
      runner.resume(now: resumeTime);

      expect(runner.state.phase, WorkoutPhase.drillActive);
      expect(
        runner.state.setTargetEndTime,
        initialEnd.add(const Duration(seconds: 5)),
      );
    });

    test('endEarly with saveProgress produces partial session result', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);

      // Complete drill 1
      runner.completeSet(now: now.add(const Duration(seconds: 30)));
      runner.skipRest(now: now.add(const Duration(seconds: 40)));
      runner.completeSet(now: now.add(const Duration(seconds: 70)));

      // End early during rest or drill 2
      runner.endEarly(
        saveProgress: true,
        now: now.add(const Duration(seconds: 80)),
      );

      expect(runner.state.phase, WorkoutPhase.finished);
      expect(runner.state.sessionResult, isNotNull);
      expect(runner.state.sessionResult!.isPartial, isTrue);
      expect(runner.state.sessionResult!.completedDrillsCount, 1);
    });

    test(
      'shooting makes/attempts accumulate across multi-set drill and reset on advance',
      () {
        final runner = WorkoutRunner(
          WorkoutExecutionState.initial(shootingWorkout),
        );
        final now = DateTime(2026, 1, 1, 10, 0, 0);
        runner.startWorkout(now: now);

        // Set 1: 7/10
        runner.completeSet(
          makes: 7,
          attempts: 10,
          now: now.add(const Duration(seconds: 35)),
        );
        expect(runner.state.phase, WorkoutPhase.resting);
        expect(runner.state.currentDrillMakes, 7);
        expect(runner.state.currentDrillAttempts, 10);

        runner.skipRest(now: now.add(const Duration(seconds: 55)));

        // Set 2: 8/10 -> total 15/20
        runner.completeSet(
          makes: 8,
          attempts: 10,
          now: now.add(const Duration(seconds: 90)),
        );

        expect(runner.state.results.length, 1);
        final shootingResult = runner.state.results.first;
        expect(shootingResult.makes, 15);
        expect(shootingResult.attempts, 20);
        expect(shootingResult.actualTarget, 20);
        expect(runner.state.currentDrillMakes, 0);
        expect(runner.state.currentDrillAttempts, 0);

        // Next drill (non-shooting) should not inherit makes/attempts
        runner.skipRest(now: now.add(const Duration(seconds: 120)));
        runner.completeSet(now: now.add(const Duration(seconds: 150)));
        expect(runner.state.phase, WorkoutPhase.finished);
        expect(runner.state.results[1].makes, isNull);
        expect(runner.state.results[1].attempts, isNull);
      },
    );

    test('shooting makes clamp cleanly to attempts', () {
      final runner = WorkoutRunner(
        WorkoutExecutionState.initial(shootingWorkout),
      );
      final now = DateTime(2026, 1, 1, 10, 0, 0);
      runner.startWorkout(now: now);

      runner.completeSet(
        makes: 15,
        attempts: 10,
        now: now.add(const Duration(seconds: 30)),
      );

      expect(runner.state.currentDrillMakes, 10);
      expect(runner.state.currentDrillAttempts, 10);
    });

    test(
      'snapshot round-trip restores active session in paused state with modified items & shooting counts',
      () {
        final runner = WorkoutRunner(
          WorkoutExecutionState.initial(shootingWorkout),
        );
        final t0 = DateTime(2026, 1, 1, 10, 0, 0);
        runner.startWorkout(now: t0);
        runner.modifyCurrentDrill(3, 12);
        runner.completeSet(
          makes: 9,
          attempts: 12,
          now: t0.add(const Duration(seconds: 40)),
        );

        final savedAt = t0.add(const Duration(seconds: 45));
        final snapshot = runner.state.toSnapshotJson(savedAt: savedAt);

        final restoreTime = savedAt.add(const Duration(minutes: 5));
        final restored = WorkoutRunner.fromSnapshotJson(
          snapshot,
          now: restoreTime,
        );

        expect(restored, isNotNull);
        expect(restored!.state.phase, WorkoutPhase.paused);
        expect(restored.state.previousPhase, WorkoutPhase.resting);
        expect(restored.state.pausedAt, savedAt);
        expect(restored.state.currentSet, 2);
        expect(restored.state.currentItem!.sets, 3);
        expect(restored.state.currentItem!.effectiveReps, 12);
        expect(restored.state.isCurrentDrillModified, isTrue);
        expect(restored.state.currentDrillMakes, 9);
        expect(restored.state.currentDrillAttempts, 12);
        expect(restored.state.accumulatedActiveSeconds, 40);

        // Resuming shifts restTargetEndTime forward by pause duration (5 minutes)
        final originalRestEnd = runner.state.restTargetEndTime!;
        restored.resume(now: restoreTime);
        expect(restored.state.phase, WorkoutPhase.resting);
        expect(
          restored.state.restTargetEndTime,
          originalRestEnd.add(const Duration(minutes: 5)),
        );
      },
    );

    test(
      'snapshot round-trip preserves timed countdown state and completed results',
      () {
        final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
        final t0 = DateTime(2026, 1, 1, 10, 0, 0);
        runner.startWorkout(now: t0);
        runner.completeSet(now: t0.add(const Duration(seconds: 30)));
        runner.skipRest(now: t0.add(const Duration(seconds: 50)));
        runner.completeSet(now: t0.add(const Duration(seconds: 80)));
        runner.skipRest(now: t0.add(const Duration(seconds: 100)));
        runner.startTimedSet(now: t0.add(const Duration(seconds: 100)));

        final savedAt = t0.add(const Duration(seconds: 110));
        final snapshot = runner.state.toSnapshotJson(savedAt: savedAt);
        final restored = WorkoutExecutionState.fromSnapshotJson(
          snapshot,
          now: savedAt.add(const Duration(seconds: 30)),
        );

        expect(restored, isNotNull);
        expect(restored!.phase, WorkoutPhase.paused);
        expect(restored.previousPhase, WorkoutPhase.drillActive);
        expect(restored.currentDrillIndex, 1);
        expect(restored.results.length, 1);
        expect(restored.results.first.drillId, 'd1_timed');
        expect(restored.isTimedSetRunning, isTrue);
        expect(restored.setTargetEndTime, isNotNull);
      },
    );

    test('isSnapshotStale detects >24h snapshots and invalid timestamps', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      final savedAt = DateTime(2026, 1, 1, 10, 0, 0);
      final snapshot = runner.state.toSnapshotJson(savedAt: savedAt);

      expect(
        WorkoutExecutionState.isSnapshotStale(
          snapshot,
          now: savedAt.add(const Duration(hours: 24)),
        ),
        isFalse,
      );
      expect(
        WorkoutExecutionState.isSnapshotStale(
          snapshot,
          now: savedAt.add(const Duration(hours: 24, seconds: 1)),
        ),
        isTrue,
      );
      expect(
        WorkoutExecutionState.isSnapshotStale({'schemaVersion': 1}),
        isTrue,
      );
    });

    test('fromSnapshotJson returns null for finished or corrupt snapshots', () {
      final runner = WorkoutRunner(WorkoutExecutionState.initial(workout));
      runner.startWorkout();
      runner.endEarly(saveProgress: false);
      final finishedSnap = runner.state.toSnapshotJson();

      expect(WorkoutExecutionState.fromSnapshotJson(finishedSnap), isNull);
      expect(
        WorkoutExecutionState.fromSnapshotJson({'schemaVersion': 99}),
        isNull,
      );
    });
  });
}
