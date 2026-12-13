import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Represents a structured workout session plan.
///
/// Follows PRD section 13.6 and AGENTS.md conventions.
class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryCategory,
    required this.difficulty,
    required this.items,
    this.goals = const [],
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String description;
  final String primaryCategory;
  final String difficulty;
  final List<WorkoutItem> items;
  final List<String> goals;
  final bool isCustom;

  int get totalDrills => items.length;

  int get estimatedTotalSeconds {
    return items.fold<int>(0, (sum, item) => sum + item.estimatedTotalSeconds);
  }

  int get estimatedMinutes => (estimatedTotalSeconds / 60).ceil();

  /// Creates a single-drill temporary workout.
  factory Workout.fromSingleDrill(Drill drill) {
    return Workout(
      id: 'single_${drill.id}',
      name: drill.name,
      description: drill.description,
      primaryCategory: drill.category,
      difficulty: drill.difficulty,
      items: [
        WorkoutItem(
          drill: drill,
          sets: drill.sets,
          reps: drill.reps,
          durationSeconds: drill.durationSeconds,
          restBetweenSetsSeconds: drill.restSeconds,
        ),
      ],
      goals: drill.goals,
    );
  }

  /// Creates a workout from user-selected workout builder items.
  factory Workout.fromBuilderItems({
    required String name,
    required List<WorkoutItem> items,
    String? category,
    String? difficulty,
  }) {
    final primaryCat =
        category ??
        (items.isNotEmpty ? items.first.drill.category : 'ball_handling');
    final diff =
        difficulty ??
        (items.isNotEmpty ? items.first.drill.difficulty : 'intermediate');

    return Workout(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: 'Custom tailored workout plan.',
      primaryCategory: primaryCat,
      difficulty: diff,
      items: items,
      isCustom: true,
    );
  }
}
