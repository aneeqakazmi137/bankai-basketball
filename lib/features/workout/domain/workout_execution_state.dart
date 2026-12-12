import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/drill_result.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/workout/domain/workout_summary_extras.dart';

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
    this.currentDrillActiveSeconds = 0,
    this.currentDrillMakes = 0,
    this.currentDrillAttempts = 0,
    this.isCurrentDrillModified = false,
    this.sessionStartTime,
    this.setStartTime,
    this.setTargetEndTime,
    this.restTargetEndTime,
    this.pausedAt,
    this.lastPauseDuration = Duration.zero,
    this.isTimedSetRunning = false,
    this.previousPhase = WorkoutPhase.preview,
    this.sessionResult,
    this.summaryExtras,
  });

  static const int snapshotSchemaVersion = 1;
  static const Duration staleSnapshotThreshold = Duration(hours: 24);

  final Workout workout;
  final WorkoutPhase phase;
  final int currentDrillIndex;
  final int currentSet;
  final List<WorkoutItem> drillItems;
  final List<DrillResult> results;
  final int accumulatedActiveSeconds;
  final int currentDrillActiveSeconds;
  final int currentDrillMakes;
  final int currentDrillAttempts;
  final bool isCurrentDrillModified;
  final DateTime? sessionStartTime;
  final DateTime? setStartTime;
  final DateTime? setTargetEndTime;
  final DateTime? restTargetEndTime;
  final DateTime? pausedAt;
  final Duration lastPauseDuration;
  final bool isTimedSetRunning;
  final WorkoutPhase previousPhase;
  final WorkoutSessionResult? sessionResult;
  final WorkoutSummaryExtras? summaryExtras;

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
    int? currentDrillActiveSeconds,
    int? currentDrillMakes,
    int? currentDrillAttempts,
    bool? isCurrentDrillModified,
    DateTime? sessionStartTime,
    DateTime? setStartTime,
    DateTime? setTargetEndTime,
    DateTime? restTargetEndTime,
    DateTime? pausedAt,
    Duration? lastPauseDuration,
    bool? isTimedSetRunning,
    WorkoutPhase? previousPhase,
    WorkoutSessionResult? sessionResult,
    WorkoutSummaryExtras? summaryExtras,
    bool clearSetTargetEndTime = false,
    bool clearRestTargetEndTime = false,
    bool clearPausedAt = false,
    bool clearSessionResult = false,
    bool clearSummaryExtras = false,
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
      currentDrillActiveSeconds:
          currentDrillActiveSeconds ?? this.currentDrillActiveSeconds,
      currentDrillMakes: currentDrillMakes ?? this.currentDrillMakes,
      currentDrillAttempts: currentDrillAttempts ?? this.currentDrillAttempts,
      isCurrentDrillModified:
          isCurrentDrillModified ?? this.isCurrentDrillModified,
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
      sessionResult: clearSessionResult
          ? null
          : (sessionResult ?? this.sessionResult),
      summaryExtras: clearSummaryExtras
          ? null
          : (summaryExtras ?? this.summaryExtras),
    );
  }

  /// Serializes the active execution state for `active_session` persistence.
  ///
  /// Follows PRD section 14.3: persisted after every state change so an
  /// interrupted workout can be restored cleanly in a paused state.
  Map<String, dynamic> toSnapshotJson({DateTime? savedAt}) {
    final timestamp = savedAt ?? DateTime.now();
    return {
      'schemaVersion': snapshotSchemaVersion,
      'savedAt': timestamp.toIso8601String(),
      'workout': _workoutToJson(workout),
      'phase': phase.name,
      'previousPhase': previousPhase.name,
      'currentDrillIndex': currentDrillIndex,
      'currentSet': currentSet,
      'drillItems': drillItems.map(_workoutItemToJson).toList(),
      'results': results.map(_drillResultToJson).toList(),
      'accumulatedActiveSeconds': accumulatedActiveSeconds,
      'currentDrillActiveSeconds': currentDrillActiveSeconds,
      'currentDrillMakes': currentDrillMakes,
      'currentDrillAttempts': currentDrillAttempts,
      'isCurrentDrillModified': isCurrentDrillModified,
      'sessionStartTime': sessionStartTime?.toIso8601String(),
      'setStartTime': setStartTime?.toIso8601String(),
      'setTargetEndTime': setTargetEndTime?.toIso8601String(),
      'restTargetEndTime': restTargetEndTime?.toIso8601String(),
      'pausedAt': pausedAt?.toIso8601String(),
      'lastPauseDurationMs': lastPauseDuration.inMilliseconds,
      'isTimedSetRunning': isTimedSetRunning,
    };
  }

  /// Parses the `savedAt` timestamp from a serialized snapshot.
  static DateTime? parseSnapshotSavedAt(Map<String, dynamic> json) {
    final raw = json['savedAt'];
    if (raw is! String) return null;
    return DateTime.tryParse(raw);
  }

  /// Returns `true` when the snapshot is older than [staleSnapshotThreshold] (>24h)
  /// or lacks a valid `savedAt` timestamp.
  static bool isSnapshotStale(Map<String, dynamic> json, {DateTime? now}) {
    final savedAt = parseSnapshotSavedAt(json);
    if (savedAt == null) return true;
    final currentTime = now ?? DateTime.now();
    return currentTime.difference(savedAt) > staleSnapshotThreshold;
  }

  /// Restores a [WorkoutExecutionState] from a persisted snapshot JSON map.
  ///
  /// Returns `null` if the snapshot is invalid, incompatible, or represents a
  /// finished session. When [forceRestorePaused] is `true` (default), active
  /// phases (`drillActive`, `resting`) are restored into [WorkoutPhase.paused]
  /// with `pausedAt` anchored so resuming shifts timer targets accurately.
  static WorkoutExecutionState? fromSnapshotJson(
    Map<String, dynamic> json, {
    DateTime? now,
    bool forceRestorePaused = true,
  }) {
    try {
      final version = json['schemaVersion'] as int?;
      if (version != snapshotSchemaVersion) return null;

      final workoutMap = json['workout'];
      if (workoutMap is! Map<String, dynamic>) return null;
      final workout = _workoutFromJson(workoutMap);

      final phaseName = json['phase'] as String?;
      final savedPhase = _phaseFromName(phaseName);
      if (savedPhase == null || savedPhase == WorkoutPhase.finished) {
        return null;
      }

      final previousPhase =
          _phaseFromName(json['previousPhase'] as String?) ??
          WorkoutPhase.preview;

      final rawItems = json['drillItems'];
      final drillItems = rawItems is List
          ? List<WorkoutItem>.unmodifiable(
              rawItems.map(
                (item) => _workoutItemFromJson(item as Map<String, dynamic>),
              ),
            )
          : List<WorkoutItem>.unmodifiable(workout.items);

      final rawResults = json['results'];
      final results = rawResults is List
          ? List<DrillResult>.unmodifiable(
              rawResults.map(
                (res) => _drillResultFromJson(res as Map<String, dynamic>),
              ),
            )
          : const <DrillResult>[];

      final savedAt = parseSnapshotSavedAt(json);
      final currentTime = now ?? DateTime.now();
      final savedPausedAt = _parseDateTime(json['pausedAt']);

      WorkoutPhase restoredPhase = savedPhase;
      WorkoutPhase restoredPreviousPhase = previousPhase;
      DateTime? restoredPausedAt = savedPausedAt;

      if (forceRestorePaused &&
          (savedPhase == WorkoutPhase.drillActive ||
              savedPhase == WorkoutPhase.resting)) {
        restoredPreviousPhase = savedPhase;
        restoredPhase = WorkoutPhase.paused;
        restoredPausedAt = savedPausedAt ?? savedAt ?? currentTime;
      } else if (savedPhase == WorkoutPhase.paused) {
        restoredPausedAt = savedPausedAt ?? savedAt ?? currentTime;
      }

      final currentDrillIndex = (json['currentDrillIndex'] as int? ?? 0).clamp(
        0,
        drillItems.isEmpty ? 0 : drillItems.length - 1,
      );
      final currentSet = (json['currentSet'] as int? ?? 1).clamp(1, 99);

      return WorkoutExecutionState(
        workout: workout,
        phase: restoredPhase,
        previousPhase: restoredPreviousPhase,
        currentDrillIndex: currentDrillIndex,
        currentSet: currentSet,
        drillItems: drillItems,
        results: results,
        accumulatedActiveSeconds: json['accumulatedActiveSeconds'] as int? ?? 0,
        currentDrillActiveSeconds:
            json['currentDrillActiveSeconds'] as int? ?? 0,
        currentDrillMakes: json['currentDrillMakes'] as int? ?? 0,
        currentDrillAttempts: json['currentDrillAttempts'] as int? ?? 0,
        isCurrentDrillModified:
            json['isCurrentDrillModified'] as bool? ?? false,
        sessionStartTime: _parseDateTime(json['sessionStartTime']),
        setStartTime: _parseDateTime(json['setStartTime']),
        setTargetEndTime: _parseDateTime(json['setTargetEndTime']),
        restTargetEndTime: _parseDateTime(json['restTargetEndTime']),
        pausedAt: restoredPausedAt,
        lastPauseDuration: Duration(
          milliseconds: json['lastPauseDurationMs'] as int? ?? 0,
        ),
        isTimedSetRunning: json['isTimedSetRunning'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  static DateTime? _parseDateTime(dynamic raw) {
    if (raw is! String) return null;
    return DateTime.tryParse(raw);
  }

  static WorkoutPhase? _phaseFromName(String? name) {
    if (name == null) return null;
    for (final value in WorkoutPhase.values) {
      if (value.name == name) return value;
    }
    return null;
  }

  static Map<String, dynamic> _workoutToJson(Workout workout) {
    return {
      'id': workout.id,
      'name': workout.name,
      'description': workout.description,
      'primaryCategory': workout.primaryCategory,
      'difficulty': workout.difficulty,
      'goals': workout.goals,
      'isCustom': workout.isCustom,
      'items': workout.items.map(_workoutItemToJson).toList(),
    };
  }

  static Workout _workoutFromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      primaryCategory: json['primaryCategory'] as String? ?? 'ball_handling',
      difficulty: json['difficulty'] as String? ?? 'beginner',
      goals:
          (json['goals'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isCustom: json['isCustom'] as bool? ?? false,
      items: rawItems
          .map((item) => _workoutItemFromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  static Map<String, dynamic> _workoutItemToJson(WorkoutItem item) {
    return {
      'drill': item.drill.toJson(),
      'sets': item.sets,
      'reps': item.reps,
      'durationSeconds': item.durationSeconds,
      'restAfterSeconds': item.restAfterSeconds,
      'restBetweenSetsSeconds': item.restBetweenSetsSeconds,
    };
  }

  static WorkoutItem _workoutItemFromJson(Map<String, dynamic> json) {
    return WorkoutItem(
      drill: Drill.fromJson(json['drill'] as Map<String, dynamic>),
      sets: json['sets'] as int? ?? 1,
      reps: json['reps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      restAfterSeconds: json['restAfterSeconds'] as int? ?? 45,
      restBetweenSetsSeconds: json['restBetweenSetsSeconds'] as int? ?? 30,
    );
  }

  static Map<String, dynamic> _drillResultToJson(DrillResult result) {
    return {
      'drillId': result.drillId,
      'drillName': result.drillName,
      'category': result.category,
      'isCompleted': result.isCompleted,
      'plannedSets': result.plannedSets,
      'actualSets': result.actualSets,
      'plannedTarget': result.plannedTarget,
      'actualTarget': result.actualTarget,
      'activeSeconds': result.activeSeconds,
      'makes': result.makes,
      'attempts': result.attempts,
      'isModified': result.isModified,
    };
  }

  static DrillResult _drillResultFromJson(Map<String, dynamic> json) {
    return DrillResult(
      drillId: json['drillId'] as String,
      drillName: json['drillName'] as String,
      category: json['category'] as String,
      isCompleted: json['isCompleted'] as bool,
      plannedSets: json['plannedSets'] as int,
      actualSets: json['actualSets'] as int,
      plannedTarget: json['plannedTarget'] as int,
      actualTarget: json['actualTarget'] as int,
      activeSeconds: json['activeSeconds'] as int,
      makes: json['makes'] as int?,
      attempts: json['attempts'] as int?,
      isModified: json['isModified'] as bool? ?? false,
    );
  }
}
