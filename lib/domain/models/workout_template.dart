import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Immutable template item representing a drill prescription inside a preset workout.
///
/// Follows PRD section 13.6.
class WorkoutTemplateItem {
  const WorkoutTemplateItem({
    required this.drillId,
    this.sets,
    this.reps,
    this.durationSeconds,
    this.restAfterSeconds = 45,
    this.restBetweenSetsSeconds = 30,
  });

  final String drillId;
  final int? sets;
  final int? reps;
  final int? durationSeconds;
  final int restAfterSeconds;
  final int restBetweenSetsSeconds;

  factory WorkoutTemplateItem.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplateItem(
      drillId: json['drillId'] as String,
      sets: json['sets'] as int?,
      reps: json['reps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      restAfterSeconds: json['restAfterSeconds'] as int? ?? 45,
      restBetweenSetsSeconds: json['restBetweenSetsSeconds'] as int? ?? 30,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'drillId': drillId,
      'sets': sets,
      'reps': reps,
      'durationSeconds': durationSeconds,
      'restAfterSeconds': restAfterSeconds,
      'restBetweenSetsSeconds': restBetweenSetsSeconds,
    };
  }

  /// Resolves this template item against a [Drill] into a runnable [WorkoutItem].
  WorkoutItem toWorkoutItem(Drill drill) {
    return WorkoutItem(
      drill: drill,
      sets: sets ?? drill.sets,
      reps: reps ?? drill.reps,
      durationSeconds: durationSeconds ?? drill.durationSeconds,
      restAfterSeconds: restAfterSeconds,
      restBetweenSetsSeconds: restBetweenSetsSeconds,
    );
  }
}

/// Immutable preset workout blueprint loaded from `assets/content/workouts.json`.
///
/// Follows PRD section 13.6 and 14.5.
class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryCategory,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.items,
    this.equipment = const ['ball'],
    this.solo = true,
    this.goals = const [],
    this.tags = const [],
  });

  final String id;
  final String name;
  final String description;
  final String primaryCategory;
  final String difficulty;
  final int estimatedMinutes;
  final List<String> equipment;
  final bool solo;
  final List<String> goals;
  final List<String> tags;
  final List<WorkoutTemplateItem> items;

  int get totalDrills => items.length;

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) {
    return WorkoutTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      primaryCategory: json['primaryCategory'] as String,
      difficulty: json['difficulty'] as String,
      estimatedMinutes: json['estimatedMinutes'] as int? ?? 15,
      equipment:
          (json['equipment'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const ['ball'],
      solo: json['solo'] as bool? ?? true,
      goals:
          (json['goals'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      items: (json['items'] as List<dynamic>)
          .map((e) => WorkoutTemplateItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'primaryCategory': primaryCategory,
      'difficulty': difficulty,
      'estimatedMinutes': estimatedMinutes,
      'equipment': equipment,
      'solo': solo,
      'goals': goals,
      'tags': tags,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  /// Hydrates this template into a runnable [Workout] using [drillsById].
  ///
  /// Items whose [drillId] is missing from [drillsById] are safely omitted.
  Workout toWorkout(Map<String, Drill> drillsById) {
    final resolvedItems = <WorkoutItem>[];
    for (final item in items) {
      final drill = drillsById[item.drillId];
      if (drill != null) {
        resolvedItems.add(item.toWorkoutItem(drill));
      }
    }
    return Workout(
      id: id,
      name: name,
      description: description,
      primaryCategory: primaryCategory,
      difficulty: difficulty,
      items: resolvedItems,
      goals: goals,
      isCustom: false,
    );
  }
}
