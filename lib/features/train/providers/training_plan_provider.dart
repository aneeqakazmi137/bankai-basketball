import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/training_plan.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Personalized plan for the saved profile.
///
/// The plan is derived from stored preferences on every read, so it stays
/// reproducible and no generated content is written to the database.
/// Without a profile the builder still returns a beginner plan.
final personalizedTrainingPlanProvider = Provider<TrainingPlan>((ref) {
  final profile = ref.watch(profileProvider).value;
  final drills = ref.watch(allDrillsProvider);
  final workouts = ref.watch(allWorkoutsProvider);

  return const TrainingPlanBuilder().build(
    playerName: profile?.username ?? 'Hooper',
    drills: drills,
    workouts: workouts,
    position: profile?.position,
    skillLevel: profile?.skillLevel ?? 'beginner',
    goals: profile?.trainingGoals ?? const [],
    weaknesses: profile?.weaknesses ?? const [],
    focus: profile?.focusCategories ?? const [],
  );
});

/// Drills the personalized plan puts first, in plan order.
final recommendedDrillsProvider = Provider<List<Drill>>((ref) {
  return ref.watch(personalizedTrainingPlanProvider).drills;
});

/// Priorities of the personalized plan, strongest first.
final trainingPrioritiesProvider = Provider<List<TrainingPriority>>((ref) {
  return ref.watch(personalizedTrainingPlanProvider).priorities;
});
