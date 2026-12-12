import 'package:flutter_test/flutter_test.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/domain/rules/workout_recommender.dart';

void main() {
  const recommender = WorkoutRecommender();
  final now = DateTime(2026, 12, 12, 12, 0);

  WorkoutTemplate makeWorkout({
    required String id,
    required String category,
    String difficulty = 'intermediate',
    List<String> goals = const [],
  }) {
    return WorkoutTemplate(
      id: id,
      name: 'Workout $id',
      description: 'Desc',
      primaryCategory: category,
      difficulty: difficulty,
      estimatedMinutes: 18,
      goals: goals,
      items: const [WorkoutTemplateItem(drillId: 'bh_two_ball_pound')],
    );
  }

  group('WorkoutRecommender (PRD 14.5)', () {
    test('computes exact recency*2 + level + goal + repeatPenalty formula', () {
      final w = makeWorkout(
        id: 'wk_shoot',
        category: 'shooting',
        difficulty: 'intermediate',
        goals: const ['shooting', 'range'],
      );

      final scored = recommender.scoreWorkouts(
        workouts: [w],
        skillLevel: 'intermediate',
        trainingGoals: const ['shooting', 'range'],
        categoryLastTrainedAt: {
          'shooting': now.subtract(const Duration(days: 4)),
        },
        recentWorkoutIds: const ['other_wk', 'wk_shoot'],
        now: now,
      );

      expect(scored.length, 1);
      final s = scored.first;
      expect(s.recencyScore, 4.0);
      expect(s.levelScore, 5.0);
      expect(s.goalScore, 8.0); // +4 primaryCategory + 2*2 goal matches
      expect(s.repeatPenalty, -6.0); // in top 3 recent, not first
      expect(s.score, 4.0 * 2 + 5.0 + 8.0 - 6.0);
    });

    test('prioritizes overdue or never-trained categories via recency * 2', () {
      final recentCat = makeWorkout(id: 'wk_a', category: 'ball_handling');
      final overdueCat = makeWorkout(id: 'wk_b', category: 'defense');

      final recommended = recommender.recommend(
        workouts: [recentCat, overdueCat],
        skillLevel: 'intermediate',
        categoryLastTrainedAt: {
          'ball_handling': now, // 0 days ago -> 0
          // defense omitted -> 10 days -> 20
        },
        now: now,
      );

      expect(recommended.first.id, 'wk_b');
    });

    test(
      'applies heavy repeat penalty to the immediately previous workout',
      () {
        final w1 = makeWorkout(id: 'wk_1', category: 'shooting');
        final w2 = makeWorkout(id: 'wk_2', category: 'finishing');

        final scored = recommender.scoreWorkouts(
          workouts: [w1, w2],
          skillLevel: 'intermediate',
          recentWorkoutIds: const ['wk_1'],
          now: now,
        );

        expect(scored.first.workout.id, 'wk_2');
        expect(scored.last.repeatPenalty, -12.0);
      },
    );

    test('scores level fit and goal alignment when recency ties', () {
      final exact = makeWorkout(
        id: 'wk_exact',
        category: 'passing',
        difficulty: 'beginner',
        goals: const ['passing'],
      );
      final mismatch = makeWorkout(
        id: 'wk_hard',
        category: 'footwork',
        difficulty: 'advanced',
        goals: const ['footwork'],
      );

      final recommended = recommender.recommend(
        workouts: [mismatch, exact],
        skillLevel: 'beginner',
        trainingGoals: const ['passing'],
        now: now,
      );

      expect(recommended.first.id, 'wk_exact');
    });

    test(
      'uses deterministic tie-break by ascending id when scores are equal',
      () {
        final wZ = makeWorkout(id: 'wk_z', category: 'passing');
        final wA = makeWorkout(id: 'wk_a', category: 'defense');
        final wM = makeWorkout(id: 'wk_m', category: 'footwork');

        final recommended = recommender.recommend(
          workouts: [wZ, wA, wM],
          skillLevel: 'intermediate',
          now: now,
        );

        expect(recommended.map((w) => w.id).toList(), ['wk_a', 'wk_m', 'wk_z']);
      },
    );

    test('mixed workouts average recency across covered categories', () {
      final mixed = makeWorkout(
        id: 'wk_mixed',
        category: 'mixed',
        goals: const ['ball_handling', 'shooting'],
      );

      final scored = recommender.scoreWorkouts(
        workouts: [mixed],
        skillLevel: 'intermediate',
        categoryLastTrainedAt: {
          'ball_handling': now.subtract(const Duration(days: 2)),
          'shooting': now.subtract(const Duration(days: 6)),
        },
        now: now,
      );

      expect(scored.first.recencyScore, 4.0);
    });
  });
}
