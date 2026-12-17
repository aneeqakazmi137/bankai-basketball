import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';

/// One skill category that the personalized plan puts first.
class TrainingPriority {
  const TrainingPriority({
    required this.category,
    required this.label,
    required this.reason,
    required this.weight,
  });

  final String category;
  final String label;
  final String reason;
  final double weight;
}

/// Locally generated training plan built from the player's onboarding answers.
///
/// It only holds content that already exists in the drill and workout catalog.
class TrainingPlan {
  const TrainingPlan({
    required this.welcomeMessage,
    required this.priorities,
    required this.drills,
    required this.workouts,
    this.playerName = 'Hooper',
    this.position,
    this.skillLevel = 'beginner',
  });

  final String welcomeMessage;
  final List<TrainingPriority> priorities;
  final List<Drill> drills;
  final List<WorkoutTemplate> workouts;
  final String playerName;
  final String? position;
  final String skillLevel;

  int get estimatedMinutes =>
      drills.fold<int>(0, (sum, drill) => sum + drill.estimatedMinutes);

  int get totalDrills => drills.length;

  bool get isEmpty => drills.isEmpty && workouts.isEmpty;

  static const TrainingPlan empty = TrainingPlan(
    welcomeMessage: '',
    priorities: [],
    drills: [],
    workouts: [],
  );
}
