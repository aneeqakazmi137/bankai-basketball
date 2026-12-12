import 'package:bankai_basketball/domain/models/drill_result.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';

/// Pure Dart state machine for guided workout execution.
///
/// Follows PRD section 14.2, 14.3, and AGENTS.md rule 10 & 13.
/// Does not depend on Flutter UI, Riverpod, or Drift.
class WorkoutRunner {
  WorkoutRunner(WorkoutExecutionState initialState) : _state = initialState;

  WorkoutExecutionState _state;
  WorkoutExecutionState get state => _state;

  /// Starts the workout from preview phase.
  void startWorkout({DateTime? now}) {
    final currentTime = now ?? DateTime.now();
    _state = _state.copyWith(
      phase: WorkoutPhase.drillActive,
      sessionStartTime: currentTime,
      setStartTime: currentTime,
      currentSet: 1,
      isTimedSetRunning: false,
    );
  }

  /// Begins the timed countdown for a timed drill set.
  void startTimedSet({DateTime? now}) {
    final item = _state.currentItem;
    if (item == null) return;

    final currentTime = now ?? DateTime.now();
    final duration = item.effectiveDurationSeconds;
    final targetEnd = currentTime.add(Duration(seconds: duration));

    _state = _state.copyWith(
      isTimedSetRunning: true,
      setStartTime: currentTime,
      setTargetEndTime: targetEnd,
    );
  }

  /// Completes the active set (for both timed and rep drills).
  void completeSet({
    int? actualReps,
    int? makes,
    int? attempts,
    DateTime? now,
  }) {
    final item = _state.currentItem;
    if (item == null) return;

    final currentTime = now ?? DateTime.now();
    final isLastSet = _state.isLastSetOfDrill;

    // Calculate active duration for this set
    final setDurationSeconds = _state.setStartTime != null
        ? currentTime.difference(_state.setStartTime!).inSeconds.clamp(1, 7200)
        : item.effectiveDurationSeconds;

    final updatedAccumulated =
        _state.accumulatedActiveSeconds + setDurationSeconds;

    if (!isLastSet) {
      // More sets remaining in this drill -> transition to Rest between sets
      final restSeconds = item.restBetweenSetsSeconds;
      final restEnd = currentTime.add(Duration(seconds: restSeconds));

      _state = _state.copyWith(
        phase: WorkoutPhase.resting,
        currentSet: _state.currentSet + 1,
        accumulatedActiveSeconds: updatedAccumulated,
        restTargetEndTime: restEnd,
        isTimedSetRunning: false,
        clearSetTargetEndTime: true,
      );
    } else {
      // Drill is finished! Record DrillResult
      final drillResult = DrillResult(
        drillId: item.drill.id,
        drillName: item.drill.name,
        category: item.drill.category,
        isCompleted: true,
        plannedSets: item.sets,
        actualSets: item.sets,
        plannedTarget: item.drill.type == 'timed'
            ? item.effectiveDurationSeconds
            : item.effectiveReps,
        actualTarget:
            actualReps ??
            (item.drill.type == 'timed'
                ? item.effectiveDurationSeconds
                : item.effectiveReps),
        activeSeconds: setDurationSeconds * item.sets,
        makes: makes,
        attempts: attempts,
      );

      final updatedResults = List<DrillResult>.from(_state.results)
        ..add(drillResult);

      if (_state.isLastDrill) {
        // All drills completed -> Finish workout
        _finishWorkout(
          updatedResults,
          updatedAccumulated,
          isPartial: false,
          now: currentTime,
        );
      } else {
        // Transition to Rest before next drill
        final restSeconds = item.restAfterSeconds;
        final restEnd = currentTime.add(Duration(seconds: restSeconds));

        _state = _state.copyWith(
          phase: WorkoutPhase.resting,
          currentDrillIndex: _state.currentDrillIndex + 1,
          currentSet: 1,
          results: updatedResults,
          accumulatedActiveSeconds: updatedAccumulated,
          restTargetEndTime: restEnd,
          isTimedSetRunning: false,
          clearSetTargetEndTime: true,
        );
      }
    }
  }

  /// Skips the rest timer immediately and starts the next set or drill.
  void skipRest({DateTime? now}) {
    final currentTime = now ?? DateTime.now();
    _state = _state.copyWith(
      phase: WorkoutPhase.drillActive,
      setStartTime: currentTime,
      isTimedSetRunning: false,
      clearRestTargetEndTime: true,
    );
  }

  /// Adds extra rest seconds to the current rest interval.
  void addRestSeconds(int seconds, {DateTime? now}) {
    if (_state.phase != WorkoutPhase.resting) return;
    final currentEnd = _state.restTargetEndTime ?? (now ?? DateTime.now());
    _state = _state.copyWith(
      restTargetEndTime: currentEnd.add(Duration(seconds: seconds)),
    );
  }

  /// Skips the current drill, marks it as skipped (isCompleted = false), and advances.
  void skipDrill({DateTime? now}) {
    final item = _state.currentItem;
    if (item == null) return;

    final currentTime = now ?? DateTime.now();

    final skippedResult = DrillResult(
      drillId: item.drill.id,
      drillName: item.drill.name,
      category: item.drill.category,
      isCompleted: false,
      plannedSets: item.sets,
      actualSets: _state.currentSet - 1,
      plannedTarget: item.drill.type == 'timed'
          ? item.effectiveDurationSeconds
          : item.effectiveReps,
      actualTarget: 0,
      activeSeconds: 0,
    );

    final updatedResults = List<DrillResult>.from(_state.results)
      ..add(skippedResult);

    if (_state.isLastDrill) {
      _finishWorkout(
        updatedResults,
        _state.accumulatedActiveSeconds,
        isPartial: true,
        now: currentTime,
      );
    } else {
      _state = _state.copyWith(
        phase: WorkoutPhase.drillActive,
        currentDrillIndex: _state.currentDrillIndex + 1,
        currentSet: 1,
        results: updatedResults,
        setStartTime: currentTime,
        isTimedSetRunning: false,
        clearSetTargetEndTime: true,
        clearRestTargetEndTime: true,
      );
    }
  }

  /// Modifies sets and target for the current drill on the fly.
  void modifyCurrentDrill(int newSets, int? newTarget) {
    final item = _state.currentItem;
    if (item == null) return;

    final updatedItem = item.drill.type == 'timed'
        ? item.copyWith(sets: newSets, durationSeconds: newTarget)
        : item.copyWith(sets: newSets, reps: newTarget);

    final updatedItems = List<WorkoutItem>.from(_state.drillItems);
    updatedItems[_state.currentDrillIndex] = updatedItem;

    _state = _state.copyWith(drillItems: updatedItems);
  }

  /// Pauses the workout and freezes active timers.
  void pause({DateTime? now}) {
    if (_state.phase == WorkoutPhase.paused ||
        _state.phase == WorkoutPhase.finished) {
      return;
    }

    final currentTime = now ?? DateTime.now();
    _state = _state.copyWith(
      previousPhase: _state.phase,
      phase: WorkoutPhase.paused,
      pausedAt: currentTime,
    );
  }

  /// Resumes from pause, adjusting end timestamps by the paused duration.
  void resume({DateTime? now}) {
    if (_state.phase != WorkoutPhase.paused || _state.pausedAt == null) return;

    final currentTime = now ?? DateTime.now();
    final pauseDuration = currentTime.difference(_state.pausedAt!);

    DateTime? adjustedSetEnd;
    if (_state.setTargetEndTime != null) {
      adjustedSetEnd = _state.setTargetEndTime!.add(pauseDuration);
    }

    DateTime? adjustedRestEnd;
    if (_state.restTargetEndTime != null) {
      adjustedRestEnd = _state.restTargetEndTime!.add(pauseDuration);
    }

    _state = _state.copyWith(
      phase: _state.previousPhase,
      setTargetEndTime: adjustedSetEnd,
      restTargetEndTime: adjustedRestEnd,
      lastPauseDuration: pauseDuration,
      clearPausedAt: true,
    );
  }

  /// Ends workout early (discard or save partial progress).
  void endEarly({required bool saveProgress, DateTime? now}) {
    final currentTime = now ?? DateTime.now();
    if (saveProgress) {
      _finishWorkout(
        _state.results,
        _state.accumulatedActiveSeconds,
        isPartial: true,
        now: currentTime,
      );
    } else {
      _state = _state.copyWith(
        phase: WorkoutPhase.finished,
        sessionResult: null,
      );
    }
  }

  void _finishWorkout(
    List<DrillResult> results,
    int activeSeconds, {
    required bool isPartial,
    required DateTime now,
  }) {
    final start = _state.sessionStartTime ?? now;
    final sessionResult = WorkoutSessionResult(
      workoutId: _state.workout.id,
      workoutName: _state.workout.name,
      category: _state.workout.primaryCategory,
      startTime: start,
      endTime: now,
      totalActiveSeconds: activeSeconds > 0
          ? activeSeconds
          : now.difference(start).inSeconds.clamp(1, 86400),
      drillResults: results,
      isPartial: isPartial,
    );

    _state = _state.copyWith(
      phase: WorkoutPhase.finished,
      results: results,
      accumulatedActiveSeconds: activeSeconds,
      sessionResult: sessionResult,
      clearSetTargetEndTime: true,
      clearRestTargetEndTime: true,
    );
  }
}
