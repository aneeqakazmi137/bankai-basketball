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

    late Workout workout;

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
  });
}
