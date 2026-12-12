import 'package:bankai_basketball/domain/models/workout_template.dart';

/// Scored workout recommendation entry produced by [WorkoutRecommender].
class ScoredWorkout {
  const ScoredWorkout({
    required this.workout,
    required this.score,
    required this.recencyScore,
    required this.levelScore,
    required this.goalScore,
    required this.repeatPenalty,
    required this.reason,
  });

  final WorkoutTemplate workout;
  final double score;
  final double recencyScore;
  final double levelScore;
  final double goalScore;
  final double repeatPenalty;
  final String reason;
}

/// Pure Dart workout recommendation engine implementing PRD section 14.5.
///
/// Computes `recencyScore * 2 + levelScore + goalScore + repeatPenalty`
/// with a deterministic tie-break by ascending `workout.id`.
class WorkoutRecommender {
  const WorkoutRecommender();

  static const List<String> _allSkillCategories = [
    'ball_handling',
    'shooting',
    'finishing',
    'passing',
    'footwork',
    'defense',
    'athleticism',
    'conditioning',
  ];

  /// Scores and ranks all candidate [workouts] for the player's context.
  List<ScoredWorkout> scoreWorkouts({
    required List<WorkoutTemplate> workouts,
    String skillLevel = 'beginner',
    List<String> trainingGoals = const [],
    Map<String, DateTime> categoryLastTrainedAt = const {},
    List<String> recentWorkoutIds = const [],
    DateTime? now,
  }) {
    final referenceTime = now ?? DateTime.now();
    final normalizedGoals = trainingGoals
        .map((g) => g.trim().toLowerCase())
        .where((g) => g.isNotEmpty)
        .toSet();

    final scored = workouts.map((workout) {
      final recency = _computeRecencyScore(
        workout: workout,
        categoryLastTrainedAt: categoryLastTrainedAt,
        now: referenceTime,
      );
      final level = _computeLevelScore(
        userSkillLevel: skillLevel,
        workoutDifficulty: workout.difficulty,
      );
      final goal = _computeGoalScore(
        workout: workout,
        normalizedGoals: normalizedGoals,
      );
      final repeat = _computeRepeatPenalty(
        workoutId: workout.id,
        recentWorkoutIds: recentWorkoutIds,
      );

      final total = (recency * 2.0) + level + goal + repeat;
      final reason = _pickReason(
        recencyScore: recency,
        levelScore: level,
        goalScore: goal,
        repeatPenalty: repeat,
      );

      return ScoredWorkout(
        workout: workout,
        score: total,
        recencyScore: recency,
        levelScore: level,
        goalScore: goal,
        repeatPenalty: repeat,
        reason: reason,
      );
    }).toList();

    scored.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.workout.id.compareTo(b.workout.id);
    });

    return scored;
  }

  /// Returns the top [limit] recommended [WorkoutTemplate] items.
  List<WorkoutTemplate> recommend({
    required List<WorkoutTemplate> workouts,
    String skillLevel = 'beginner',
    List<String> trainingGoals = const [],
    Map<String, DateTime> categoryLastTrainedAt = const {},
    List<String> recentWorkoutIds = const [],
    DateTime? now,
    int limit = 5,
  }) {
    final ranked = scoreWorkouts(
      workouts: workouts,
      skillLevel: skillLevel,
      trainingGoals: trainingGoals,
      categoryLastTrainedAt: categoryLastTrainedAt,
      recentWorkoutIds: recentWorkoutIds,
      now: now,
    );
    if (limit <= 0) return const [];
    return ranked.take(limit).map((s) => s.workout).toList();
  }

  double _computeRecencyScore({
    required WorkoutTemplate workout,
    required Map<String, DateTime> categoryLastTrainedAt,
    required DateTime now,
  }) {
    final category = workout.primaryCategory.toLowerCase();
    if (category != 'mixed') {
      return _daysSinceForCategory(category, categoryLastTrainedAt, now);
    }

    if (categoryLastTrainedAt.containsKey('mixed')) {
      return _daysSinceForCategory('mixed', categoryLastTrainedAt, now);
    }

    // For mixed workouts, average the recency of covered goal categories (or all 8).
    final coveredCategories = workout.goals
        .map((g) => g.toLowerCase())
        .where((g) => _allSkillCategories.contains(g))
        .toList();
    final categoriesToCheck = coveredCategories.isNotEmpty
        ? coveredCategories
        : _allSkillCategories;

    var sum = 0.0;
    for (final cat in categoriesToCheck) {
      sum += _daysSinceForCategory(cat, categoryLastTrainedAt, now);
    }
    return sum / categoriesToCheck.length;
  }

  double _daysSinceForCategory(
    String category,
    Map<String, DateTime> categoryLastTrainedAt,
    DateTime now,
  ) {
    final last = categoryLastTrainedAt[category];
    if (last == null) return 10.0;
    final days = now.difference(last).inDays;
    if (days < 0) return 0.0;
    if (days > 10) return 10.0;
    return days.toDouble();
  }

  double _computeLevelScore({
    required String userSkillLevel,
    required String workoutDifficulty,
  }) {
    final userRank = _difficultyRank(userSkillLevel);
    final workoutRank = _difficultyRank(workoutDifficulty);
    final diff = (userRank - workoutRank).abs();
    if (diff == 0) return 5.0;
    if (diff == 1) return 2.0;
    return 0.0;
  }

  int _difficultyRank(String level) {
    switch (level.trim().toLowerCase()) {
      case 'beginner':
        return 0;
      case 'intermediate':
        return 1;
      case 'advanced':
        return 2;
      default:
        return 1;
    }
  }

  double _computeGoalScore({
    required WorkoutTemplate workout,
    required Set<String> normalizedGoals,
  }) {
    if (normalizedGoals.isEmpty) return 0.0;
    var score = 0.0;
    if (normalizedGoals.contains(workout.primaryCategory.toLowerCase())) {
      score += 4.0;
    }
    var goalMatches = 0;
    for (final goal in workout.goals) {
      if (normalizedGoals.contains(goal.toLowerCase())) {
        goalMatches++;
      }
    }
    if (goalMatches > 0) {
      score += (goalMatches * 2.0).clamp(0.0, 4.0);
    }
    return score;
  }

  double _computeRepeatPenalty({
    required String workoutId,
    required List<String> recentWorkoutIds,
  }) {
    if (recentWorkoutIds.isEmpty) return 0.0;
    if (recentWorkoutIds.first == workoutId) return -12.0;
    if (recentWorkoutIds.take(3).contains(workoutId)) return -6.0;
    if (recentWorkoutIds.contains(workoutId)) return -2.0;
    return 0.0;
  }

  String _pickReason({
    required double recencyScore,
    required double levelScore,
    required double goalScore,
    required double repeatPenalty,
  }) {
    if (repeatPenalty <= -6.0) return 'Recently Completed';
    if (goalScore >= 4.0) return 'Goal Match';
    if (recencyScore >= 7.0) return 'Overdue Skill';
    if (levelScore >= 5.0) return 'Level Fit';
    return 'Balanced Pick';
  }
}
