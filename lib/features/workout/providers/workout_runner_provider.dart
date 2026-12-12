import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/features/workout/domain/workout_execution_state.dart';
import 'package:bankai_basketball/features/workout/domain/workout_runner.dart';

/// Riverpod Notifier managing the active workout runner lifecycle.
///
/// Follows AGENTS.md Riverpod 3.x Notifier pattern without code generation.
class WorkoutRunnerNotifier extends Notifier<WorkoutExecutionState?> {
  WorkoutRunner? _runner;
  Timer? _tickerTimer;

  @override
  WorkoutExecutionState? build() {
    ref.onDispose(() {
      _tickerTimer?.cancel();
    });
    return null;
  }

  void initializeWorkout(Workout workout) {
    _tickerTimer?.cancel();
    final initialState = WorkoutExecutionState.initial(workout);
    _runner = WorkoutRunner(initialState);
    state = _runner!.state;
    _startTicker();
  }

  void start() {
    if (_runner == null) return;
    _runner!.startWorkout();
    state = _runner!.state;
    HapticFeedback.lightImpact();
  }

  void startTimedSet() {
    if (_runner == null) return;
    _runner!.startTimedSet();
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void completeSet({int? actualReps, int? makes, int? attempts}) {
    if (_runner == null) return;
    _runner!.completeSet(
      actualReps: actualReps,
      makes: makes,
      attempts: attempts,
    );
    state = _runner!.state;
    HapticFeedback.mediumImpact();
  }

  void skipRest() {
    if (_runner == null) return;
    _runner!.skipRest();
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void addRest(int seconds) {
    if (_runner == null) return;
    _runner!.addRestSeconds(seconds);
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void skipDrill() {
    if (_runner == null) return;
    _runner!.skipDrill();
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void modifyCurrentDrill(int newSets, int? newTarget) {
    if (_runner == null) return;
    _runner!.modifyCurrentDrill(newSets, newTarget);
    state = _runner!.state;
  }

  void pause() {
    if (_runner == null) return;
    _runner!.pause();
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void resume() {
    if (_runner == null) return;
    _runner!.resume();
    state = _runner!.state;
    HapticFeedback.selectionClick();
  }

  void endWorkout({required bool saveProgress}) {
    if (_runner == null) return;
    _runner!.endEarly(saveProgress: saveProgress);
    state = _runner!.state;
    _tickerTimer?.cancel();
    HapticFeedback.heavyImpact();
  }

  void clear() {
    _tickerTimer?.cancel();
    _runner = null;
    state = null;
  }

  void _startTicker() {
    _tickerTimer?.cancel();
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = state;
      if (current == null || current.phase == WorkoutPhase.paused) return;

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

      // Pulse state update for UI countdown re-render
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
