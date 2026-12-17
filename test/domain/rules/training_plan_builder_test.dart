import 'package:flutter_test/flutter_test.dart';

import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/training_plan.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';
import 'package:bankai_basketball/features/train/providers/workout_catalog_fallback.dart';

void main() {
  const builder = TrainingPlanBuilder();

  TrainingPlan buildPlan({
    String playerName = 'Tester',
    String? position,
    String skillLevel = 'beginner',
    List<String> goals = const [],
    List<String> weaknesses = const [],
    List<String> focus = const [],
  }) {
    return builder.build(
      playerName: playerName,
      drills: defaultDrillCatalog,
      workouts: defaultWorkoutCatalog,
      position: position,
      skillLevel: skillLevel,
      goals: goals,
      weaknesses: weaknesses,
      focus: focus,
    );
  }

  List<String> idsOf(TrainingPlan plan) =>
      plan.drills.map((drill) => drill.id).toList();

  test(
    'point guard with weak left hand and handles goal gets handle drills',
    () {
      final plan = buildPlan(
        playerName: 'Player A',
        position: 'PG',
        goals: const ['ball_handling', 'shooting'],
        weaknesses: const ['weak_left_hand', 'handles_under_pressure'],
        focus: const ['basketball_skills', 'shooting_off_dribble'],
      );

      expect(plan.priorities.first.category, 'ball_handling');
      expect(idsOf(plan), contains('bh_basic_control'));
      expect(idsOf(plan), contains('bh_crossover'));
      expect(plan.drills.length, lessThanOrEqualTo(6));
      expect(plan.welcomeMessage, contains('Player A'));
      expect(plan.welcomeMessage, contains('PG'));
    },
  );

  test('center with poor finishing and low stamina gets finishing first', () {
    final plan = buildPlan(
      playerName: 'Player B',
      position: 'C',
      goals: const ['finishing', 'conditioning', 'defense'],
      weaknesses: const ['poor_finishing', 'low_stamina'],
      focus: const ['big_man', 'strength_conditioning'],
    );

    expect(plan.priorities.first.category, 'finishing');
    expect(idsOf(plan), contains('fn_mikan_layup'));
    expect(idsOf(plan), contains('fn_finishing_move'));
    expect(
      plan.workouts.every(
        (workout) => defaultWorkoutCatalog.any((item) => item.id == workout.id),
      ),
      isTrue,
    );
  });

  test('shooting guard with inconsistent shooting gets shooting drafts', () {
    final plan = buildPlan(
      position: 'SG',
      goals: const ['shooting', 'athleticism'],
      weaknesses: const ['inconsistent_shooting', 'slow_first_step'],
      focus: const ['shooting_off_dribble', 'triple_threat'],
    );

    expect(plan.priorities.first.category, isIn(['shooting', 'athleticism']));
    expect(idsOf(plan), contains('sh_close_form'));
    expect(idsOf(plan), contains('sh_one_dribble_pull_up'));
  });

  test('skipped preferences still return a useful beginner plan', () {
    final plan = buildPlan();

    expect(plan.isEmpty, isFalse);
    expect(plan.priorities, isEmpty);
    expect(plan.drills, isNotEmpty);
    expect(
      plan.drills.every((drill) => drill.difficulty == 'beginner'),
      isTrue,
    );
  });

  test('advanced player is not pushed towards beginner drills first', () {
    final plan = buildPlan(skillLevel: 'advanced');

    expect(plan.drills.first.difficulty, 'advanced');
  });

  test('no drill is repeated and no category fills the whole plan', () {
    final plan = buildPlan(
      position: 'PG',
      goals: const ['ball_handling'],
      weaknesses: const ['weak_left_hand'],
    );

    final ids = idsOf(plan);
    expect(ids.toSet().length, ids.length);
    final perCategory = <String, int>{};
    for (final drill in plan.drills) {
      perCategory[drill.category] = (perCategory[drill.category] ?? 0) + 1;
    }
    expect(perCategory.values.every((count) => count <= 2), isTrue);
    expect(perCategory.length, greaterThanOrEqualTo(3));
  });

  test('the same answers always build the same plan', () {
    final first = buildPlan(position: 'SG', goals: const ['shooting']);
    final second = buildPlan(position: 'SG', goals: const ['shooting']);

    expect(idsOf(first), idsOf(second));
    expect(
      first.priorities.map((p) => p.category),
      second.priorities.map((p) => p.category),
    );
  });

  test('an empty drill catalog returns an empty plan without crashing', () {
    final plan = builder.build(playerName: 'Nobody', drills: const []);

    expect(plan.isEmpty, isTrue);
    expect(plan.priorities, isEmpty);
  });
}
