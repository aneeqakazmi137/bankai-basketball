import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/domain/workout_runner.dart';
import 'package:bankai_basketball/features/workout/domain/workout_summary_extras.dart';

/// Callback hook invoked after every runner state transition so the DB layer
/// can persist `state.toSnapshotJson()` into `active_session`.
typedef ActiveSessionSaveCallback = FutureOr<void> Function(
  WorkoutExecutionState state,
);

/// Callback hook invoked when an active session ends, discards, or clears.
typedef ActiveSessionClearCallback = FutureOr<void> Function();

/// Callback hook invoked when a workout finishes with a [WorkoutSessionResult].
///
/// The DB/gamification integration can persist the session, award XP, update
/// streaks/challenges/achievements, and return [WorkoutSummaryExtras] for
/// [WorkoutSummaryScreen].
typedef WorkoutCompleteCallback = FutureOr<WorkoutSummaryExtras?> Function(
  WorkoutSessionResult result,
);

/// Callback hook to toggle device screen-awake state during active workouts.
///
/// Ready to wire to `WakelockPlus.toggle(enable: enabled)` once `wakelock_plus`
/// is added to `pubspec.yaml`.
typedef WakelockToggleCallback = FutureOr<void> Function(bool enabled);

/// Override in [ProviderScope] to persist active workout snapshots after each state change.
final activeSessionSaveHookProvider = Provider<ActiveSessionSaveCallback?>(
  (ref) => null,
);

/// Override in [ProviderScope] to clear persisted `active_session` snapshots.
final activeSessionClearHookProvider = Provider<ActiveSessionClearCallback?>(
  (ref) => null,
);

/// Override in [ProviderScope] to persist completed sessions and compute gamification extras.
final workoutCompleteHookProvider = Provider<WorkoutCompleteCallback?>(
  (ref) => null,
);

/// Override in [ProviderScope] to bind `WakelockPlus.toggle(enable: enabled)`.
final wakelockToggleProvider = Provider<WakelockToggleCallback>(
  (ref) => _noopWakelockToggle,
);

void _noopWakelockToggle(bool enabled) {}

/// Riverpod Notifier managing the active workout runner lifecycle.
///
/// Follows AGENTS.md Riverpod 3.x Notifier pattern without code generation.
class WorkoutRunnerNotifier extends Notifier<WorkoutExecutionState?> {
  WorkoutRunner? _runner;
  Timer? _tickerTimer;
  bool _completionDispatched = false;

  @override
  WorkoutExecutionState? build() {
    ref.onDispose(() {
      _tickerTimer?.cancel();
    });
    return null;
  }

  void initializeWorkout(Workout workout) {
    _tickerTimer?.cancel();
    _completionDispatched = false;
    final initialState = WorkoutExecutionState.initial(workout);
    _runner = WorkoutRunner(initialState);
    _commitRunnerState();
    _startTicker();
  }

  /// Restores an interrupted workout session from a serialized `active_session`
  /// snapshot in a paused state. Returns `false` if the snapshot is invalid or
  /// finished.
  bool restoreFromSnapshot(Map<String, dynamic> json, {DateTime? now}) {
    final restored = WorkoutRunner.fromSnapshotJson(json, now: now);
    if (restored == null) return false;
    _tickerTimer?.cancel();
    _completionDispatched = false;
    _runner = restored;
    _commitRunnerState();
    _startTicker();
    return true;
  }

  void start() {
    if (_runner == null) return;
    _runner!.startWorkout();
    _commitRunnerState();
    HapticFeedback.lightImpact();
  }

  void startTimedSet() {
    if (_runner == null) return;
    _runner!.startTimedSet();
    _commitRunnerState();
    HapticFeedback.selectionClick();
  }

  void completeSet({int? actualReps, int? makes, int? attempts}) {
    if (_runner == null) return;
    _runner!.completeSet(
      actualReps: actualReps,
      makes: makes,
      attempts: attempts,
    );
    _commitRunnerState();
    HapticFeedback.mediumImpact();
  }

  void skipRest() {
    if (_runner == null) return;
    _runner!.skipRest();
    _commitRunnerState();
    HapticFeedback.selectionClick();
  }

  void addRest(int seconds) {
    if (_runner == null) return;
    _runner!.addRestSeconds(seconds);
    _commitRunnerState();
    HapticFeedback.selectionClick();
  }

  void skipDrill() {
    if (_runner == null) return;
    _runner!.skipDrill();
    _commitRunnerState();
    HapticFeedback.selectionClick();
  }

  void modifyCurrentDrill(int newSets, int? newTarget) {
    if (_runner == null) return;
    _runner!.modifyCurrentDrill(newSets, newTarget);
    _commitRunnerState();
  }

  void pause() {
    if (_runner == null) return;
    final previousPhase = _runner!.state.phase;
    _runner!.pause();
    if (_runner!.state.phase != previousPhase) {
      _commitRunnerState();
      HapticFeedback.selectionClick();
    }
  }

  void resume() {
    if (_runner == null) return;
    final previousPhase = _runner!.state.phase;
    _runner!.resume();
    if (_runner!.state.phase != previousPhase) {
      _commitRunnerState();
      HapticFeedback.selectionClick();
    }
  }

  void endWorkout({required bool saveProgress}) {
    if (_runner == null) return;
    _runner!.endEarly(saveProgress: saveProgress);
    _commitRunnerState();
    _tickerTimer?.cancel();
    HapticFeedback.heavyImpact();
  }

  void attachSummaryExtras(WorkoutSummaryExtras extras) {
    if (_runner == null) return;
    _runner!.attachSummaryExtras(extras);
    state = _runner!.state;
  }

  void clear() {
    _tickerTimer?.cancel();
    _runner = null;
    _completionDispatched = false;
    state = null;
    _invokeClearHook();
  }

  void _commitRunnerState() {
    final nextState = _runner?.state;
    state = nextState;
    if (nextState == null) return;

    if (nextState.phase == WorkoutPhase.finished) {
      _tickerTimer?.cancel();
      _invokeClearHook();
      final result = nextState.sessionResult;
      if (result != null && !_completionDispatched) {
        _completionDispatched = true;
        _dispatchCompletionHook(result);
      }
    } else {
      _invokeSaveHook(nextState);
    }
  }

  void _invokeSaveHook(WorkoutExecutionState current) {
    final saveHook = ref.read(activeSessionSaveHookProvider);
    if (saveHook != null) {
      unawaited(Future.value(saveHook(current)));
    }
  }

  void _invokeClearHook() {
    final clearHook = ref.read(activeSessionClearHookProvider);
    if (clearHook != null) {
      unawaited(Future.value(clearHook()));
    }
  }

  void _dispatchCompletionHook(WorkoutSessionResult result) {
    final completeHook = ref.read(workoutCompleteHookProvider);
    if (completeHook == null) return;

    final outcome = completeHook(result);
    if (outcome is Future<WorkoutSummaryExtras?>) {
      unawaited(
        outcome.then((extras) {
          if (extras != null &&
              _runner != null &&
              _runner!.state.sessionResult == result) {
            _runner!.attachSummaryExtras(extras);
            state = _runner!.state;
          }
        }),
      );
    } else if (outcome != null) {
      _runner?.attachSummaryExtras(outcome);
      state = _runner?.state;
    }
  }

  void _startTicker() {
    _tickerTimer?.cancel();
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = state;
      if (current == null ||
          current.phase == WorkoutPhase.paused ||
          current.phase == WorkoutPhase.finished) {
        return;
      }

      // Handle auto-completion of timed sets
      if (current.phase == WorkoutPhase.drillActive &&
          current.isTimedSetRunning &&
          current.setTargetEndTime != null) {
        final remaining = current.setTargetEndTime!
            .difference(DateTime.now())
            .inSeconds;
        if (remaining <= 0) {
          completeSet();
          return;
        }
      }

      // Handle auto-completion of rest intervals
      if (current.phase == WorkoutPhase.resting &&
          current.restTargetEndTime != null) {
        final remaining = current.restTargetEndTime!
            .difference(DateTime.now())
            .inSeconds;
        if (remaining <= 0) {
          skipRest();
          return;
        }
      }

      // Pulse state update for UI countdown re-render without triggering snapshot persistence.
      if (state != null) {
        state = state!.copyWith();
      }
    });
  }
}

final workoutRunnerProvider =
    NotifierProvider<WorkoutRunnerNotifier, WorkoutExecutionState?>(
      WorkoutRunnerNotifier.new,
    );
