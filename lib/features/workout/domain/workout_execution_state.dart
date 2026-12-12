import 'package:bankai_basketball/domain/models/drill_result.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';

enum WorkoutPhase { preview, drillActive, resting, paused, finished }

/// Immutable state representation for the WorkoutRunner.
class WorkoutExecutionState {
  const WorkoutExecutionState({
    required this.workout,
    required this.phase,
    required this.currentDrillIndex,
    required this.currentSet,
    required this.drillItems,
    required this.results,
    required this.accumulatedActiveSeconds,
    this.sessionStartTime,
    this.setStartTime,
    this.setTargetEndTime,
    this.restTargetEndTime,
    this.pausedAt,
    this.lastPauseDuration = Duration.zero,
    this.isTimedSetRunning = false,
    this.previousPhase = WorkoutPhase.preview,
    this.sessionResult,
  });

  final Workout workout;
  final WorkoutPhase phase;
  final int currentDrillIndex;
  final int currentSet;
  final List<WorkoutItem> drillItems;
  final List<DrillResult> results;
  final int accumulatedActiveSeconds;
  final DateTime? sessionStartTime;
  final DateTime? setStartTime;
  final DateTime? setTargetEndTime;
  final DateTime? restTargetEndTime;
  final DateTime? pausedAt;
  final Duration lastPauseDuration;
  final bool isTimedSetRunning;
  final WorkoutPhase previousPhase;
  final WorkoutSessionResult? sessionResult;

  WorkoutItem? get currentItem {
    if (currentDrillIndex >= 0 && currentDrillIndex < drillItems.length) {
      return drillItems[currentDrillIndex];
    }
    return null;
  }

  WorkoutItem? get nextItem {
    final nextIndex = currentDrillIndex + 1;
    if (nextIndex < drillItems.length) {
      return drillItems[nextIndex];
    }
    return null;
  }

  bool get isLastDrill => currentDrillIndex >= drillItems.length - 1;

  bool get isLastSetOfDrill {
    final item = currentItem;
    if (item == null) return true;
    return currentSet >= item.sets;
  }

  double get overallProgress {
    if (drillItems.isEmpty) return 0.0;
    final progress = currentDrillIndex / drillItems.length;
    return progress.clamp(0.0, 1.0);
  }

  factory WorkoutExecutionState.initial(Workout workout) {
    return WorkoutExecutionState(
      workout: workout,
      phase: WorkoutPhase.preview,
      currentDrillIndex: 0,
      currentSet: 1,
      drillItems: List.unmodifiable(workout.items),
      results: const [],
      accumulatedActiveSeconds: 0,
    );
  }

  WorkoutExecutionState copyWith({
    Workout? workout,
    WorkoutPhase? phase,
    int? currentDrillIndex,
    int? currentSet,
    List<WorkoutItem>? drillItems,
    List<DrillResult>? results,
    int? accumulatedActiveSeconds,
    DateTime? sessionStartTime,
    DateTime? setStartTime,
    DateTime? setTargetEndTime,
    DateTime? restTargetEndTime,
    DateTime? pausedAt,
    Duration? lastPauseDuration,
    bool? isTimedSetRunning,
    WorkoutPhase? previousPhase,
    WorkoutSessionResult? sessionResult,
    bool clearSetTargetEndTime = false,
    bool clearRestTargetEndTime = false,
    bool clearPausedAt = false,
  }) {
    return WorkoutExecutionState(
      workout: workout ?? this.workout,
      phase: phase ?? this.phase,
      currentDrillIndex: currentDrillIndex ?? this.currentDrillIndex,
      currentSet: currentSet ?? this.currentSet,
      drillItems: drillItems ?? this.drillItems,
      results: results ?? this.results,
      accumulatedActiveSeconds:
          accumulatedActiveSeconds ?? this.accumulatedActiveSeconds,
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
      setStartTime: setStartTime ?? this.setStartTime,
      setTargetEndTime: clearSetTargetEndTime
          ? null
          : (setTargetEndTime ?? this.setTargetEndTime),
      restTargetEndTime: clearRestTargetEndTime
          ? null
          : (restTargetEndTime ?? this.restTargetEndTime),
      pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
      lastPauseDuration: lastPauseDuration ?? this.lastPauseDuration,
      isTimedSetRunning: isTimedSetRunning ?? this.isTimedSetRunning,
      previousPhase: previousPhase ?? this.previousPhase,
      sessionResult: sessionResult ?? this.sessionResult,
    );
  }
}
