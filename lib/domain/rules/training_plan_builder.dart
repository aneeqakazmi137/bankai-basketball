import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/training_plan.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/domain/rules/workout_recommender.dart';

/// Pure Dart, offline rule engine that turns onboarding answers into a plan.
///
/// The player's weaknesses weigh the most, then training goals, then the
/// chosen training focus, and the playing position adds a smaller signal.
/// Difficulty is respected: drills above the player's level lose points but
/// are never removed from the catalog.
class TrainingPlanBuilder {
  const TrainingPlanBuilder();

  static const List<String> weaknessIds = [
    'weak_left_hand',
    'poor_finishing',
    'slow_first_step',
    'low_stamina',
    'low_vertical',
    'defensive_footwork',
    'handles_under_pressure',
    'decision_making',
    'inconsistent_shooting',
  ];

  static const Map<String, String> weaknessLabels = {
    'weak_left_hand': 'Weak left hand',
    'poor_finishing': 'Poor finishing',
    'slow_first_step': 'Slow first step',
    'low_stamina': 'Low stamina',
    'low_vertical': 'Low vertical',
    'defensive_footwork': 'Defensive footwork',
    'handles_under_pressure': 'Handles under pressure',
    'decision_making': 'Decision making',
    'inconsistent_shooting': 'Inconsistent shooting',
  };

  static const Map<String, List<String>> _weaknessCategories = {
    'weak_left_hand': ['ball_handling', 'finishing'],
    'poor_finishing': ['finishing'],
    'slow_first_step': ['footwork', 'athleticism'],
    'low_stamina': ['conditioning'],
    'low_vertical': ['athleticism'],
    'defensive_footwork': ['defense', 'footwork'],
    'handles_under_pressure': ['ball_handling'],
    'decision_making': ['passing'],
    'inconsistent_shooting': ['shooting'],
  };

  static const Map<String, List<String>> _weaknessKeywords = {
    'weak_left_hand': ['left', 'handle', 'control', 'change of direction'],
    'poor_finishing': ['finishing', 'touch', 'paint'],
    'slow_first_step': ['first step', 'quickness', 'change of direction'],
    'low_stamina': ['stamina', 'conditioning'],
    'low_vertical': ['jump', 'quickness', 'ankle'],
    'defensive_footwork': ['lateral', 'recovery', 'stance'],
    'handles_under_pressure': ['handle', 'combos', 'control'],
    'decision_making': ['passing', 'accuracy', 'vision'],
    'inconsistent_shooting': ['form', 'accuracy', 'balance', 'pull-up'],
  };

  static const List<String> focusIds = [
    'basketball_skills',
    'finishing',
    'big_man',
    'vertical_jump',
    'triple_threat',
    'strength_conditioning',
    'shooting_off_dribble',
    'defensive_footwork',
  ];

  static const Map<String, String> focusLabels = {
    'basketball_skills': 'Basketball Skills',
    'finishing': 'Finishing',
    'big_man': 'Big Man Training',
    'vertical_jump': 'Vertical Jump Training',
    'triple_threat': 'Triple Threat & Driving',
    'strength_conditioning': 'Strength & Conditioning',
    'shooting_off_dribble': 'Shooting Off the Dribble',
    'defensive_footwork': 'Defensive Footwork & Speed',
  };

  static const Map<String, List<String>> _focusCategories = {
    'basketball_skills': ['ball_handling', 'passing'],
    'finishing': ['finishing'],
    'big_man': ['finishing', 'footwork', 'defense'],
    'vertical_jump': ['athleticism'],
    'triple_threat': ['footwork', 'ball_handling'],
    'strength_conditioning': ['conditioning', 'athleticism'],
    'shooting_off_dribble': ['shooting', 'ball_handling'],
    'defensive_footwork': ['defense', 'footwork'],
  };

  static const Map<String, List<String>> _positionCategories = {
    'PG': ['ball_handling', 'passing'],
    'SG': ['shooting', 'defense'],
    'SF': ['shooting', 'defense', 'footwork'],
    'PF': ['finishing', 'defense', 'footwork'],
    'C': ['finishing', 'defense', 'athleticism'],
  };

  static const Map<String, String> categoryLabels = {
    'ball_handling': 'Ball Handling',
    'shooting': 'Shooting',
    'finishing': 'Finishing',
    'passing': 'Passing',
    'footwork': 'Footwork',
    'defense': 'Defense',
    'athleticism': 'Athleticism',
    'conditioning': 'Conditioning',
  };

  static const List<String> _difficultyOrder = [
    'beginner',
    'intermediate',
    'advanced',
  ];

  /// Builds a deterministic [TrainingPlan] from the collected preferences.
  TrainingPlan build({
    required String playerName,
    required List<Drill> drills,
    List<WorkoutTemplate> workouts = const [],
    String? position,
    String skillLevel = 'beginner',
    List<String> goals = const [],
    List<String> weaknesses = const [],
    List<String> focus = const [],
    Map<String, DateTime> categoryLastTrainedAt = const {},
    List<String> recentWorkoutIds = const [],
    int maxDrills = 6,
  }) {
    final name = playerName.trim().isEmpty ? 'Hooper' : playerName.trim();
    if (drills.isEmpty) {
      return TrainingPlan(
        welcomeMessage: _welcomeMessage(name, position),
        priorities: const [],
        drills: const [],
        workouts: const [],
        playerName: name,
        position: position,
        skillLevel: skillLevel,
      );
    }

    final selectedWeaknesses = weaknesses
        .map((w) => w.trim().toLowerCase())
        .where(_weaknessCategories.containsKey)
        .toSet();
    final selectedGoals = goals
        .map((g) => g.trim().toLowerCase())
        .where(categoryLabels.containsKey)
        .toSet();
    final selectedFocus = focus
        .map((f) => f.trim().toLowerCase())
        .where(_focusCategories.containsKey)
        .toSet();
    final positionCategories =
        _positionCategories[position?.toUpperCase()] ?? const <String>[];

    final categoryScores = _scoreCategories(
      goals: selectedGoals,
      weaknesses: selectedWeaknesses,
      focus: selectedFocus,
      positionCategories: positionCategories,
    );

    final rankedDrills = drills
        .map(
          (drill) => (
            drill: drill,
            score: _scoreDrill(
              drill: drill,
              weaknessKeywords: _weaknessKeywordsFor(selectedWeaknesses),
              weaknessCategories: _categoriesForWeaknesses(selectedWeaknesses),
              goals: selectedGoals,
              focusCategories: _categoriesForFocus(selectedFocus),
              positionCategories: positionCategories,
              skillLevel: skillLevel,
            ),
          ),
        )
        .toList();

    rankedDrills.sort((a, b) {
      final cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.drill.id.compareTo(b.drill.id);
    });

    final picked = _pickDiverse(rankedDrills, maxDrills);
    final priorities = _buildPriorities(categoryScores);
    final rankedWorkouts = _rankWorkouts(
      workouts: workouts,
      skillLevel: skillLevel,
      categoryLastTrainedAt: categoryLastTrainedAt,
      recentWorkoutIds: recentWorkoutIds,
      goals: {
        ...selectedGoals,
        ..._categoriesForWeaknesses(selectedWeaknesses),
        ..._categoriesForFocus(selectedFocus),
      },
    );

    return TrainingPlan(
      welcomeMessage: _welcomeMessage(name, position),
      priorities: priorities,
      drills: picked,
      workouts: rankedWorkouts,
      playerName: name,
      position: position,
      skillLevel: skillLevel,
    );
  }

  Map<String, double> _scoreCategories({
    required Set<String> goals,
    required Set<String> weaknesses,
    required Set<String> focus,
    required List<String> positionCategories,
  }) {
    final scores = <String, double>{};
    for (final category in categoryLabels.keys) {
      var score = 0.0;
      if (goals.contains(category)) score += 4;
      for (final weakness in weaknesses) {
        if (_weaknessCategories[weakness]!.contains(category)) score += 6;
      }
      for (final item in focus) {
        if (_focusCategories[item]!.contains(category)) score += 3;
      }
      if (positionCategories.contains(category)) score += 2;
      if (score > 0) scores[category] = score;
    }
    return scores;
  }

  List<TrainingPriority> _buildPriorities(Map<String, double> scores) {
    final entries = scores.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        if (cmp != 0) return cmp;
        return a.key.compareTo(b.key);
      });
    return entries
        .take(4)
        .map(
          (entry) => TrainingPriority(
            category: entry.key,
            label: categoryLabels[entry.key] ?? entry.key,
            reason: 'Builds your ${entry.key.replaceAll('_', ' ')} game',
            weight: entry.value,
          ),
        )
        .toList();
  }

  double _scoreDrill({
    required Drill drill,
    required List<String> weaknessKeywords,
    required Set<String> weaknessCategories,
    required Set<String> goals,
    required Set<String> focusCategories,
    required List<String> positionCategories,
    required String skillLevel,
  }) {
    final category = drill.category.toLowerCase();
    var score = 0.0;

    if (weaknessCategories.contains(category)) score += 6;
    if (goals.contains(category)) score += 4;
    if (focusCategories.contains(category)) score += 3;
    if (positionCategories.contains(category)) score += 2;

    if (weaknessKeywords.isNotEmpty) {
      final haystack = [
        drill.name,
        drill.description,
        ...drill.goals,
        ...drill.tags,
      ].join(' ').toLowerCase();
      if (weaknessKeywords.any(haystack.contains)) score += 3;
    }

    final levelIndex = _difficultyOrder.indexOf(skillLevel.toLowerCase());
    final drillIndex = _difficultyOrder.indexOf(drill.difficulty.toLowerCase());
    if (drillIndex >= 0 && levelIndex >= 0) {
      final diff = drillIndex - levelIndex;
      if (diff == 0) {
        score += 4;
      } else if (diff < 0) {
        score += 2;
      } else if (diff >= 2) {
        score -= 8;
      }
    }

    return score;
  }

  List<String> _weaknessKeywordsFor(Set<String> weaknesses) {
    final keywords = <String>{};
    for (final weakness in weaknesses) {
      keywords.addAll(_weaknessKeywords[weakness] ?? const []);
    }
    return keywords.toList();
  }

  Set<String> _categoriesForWeaknesses(Set<String> weaknesses) {
    final categories = <String>{};
    for (final weakness in weaknesses) {
      categories.addAll(_weaknessCategories[weakness] ?? const []);
    }
    return categories;
  }

  Set<String> _categoriesForFocus(Set<String> focus) {
    final categories = <String>{};
    for (final item in focus) {
      categories.addAll(_focusCategories[item] ?? const []);
    }
    return categories;
  }

  List<Drill> _pickDiverse(
    List<({Drill drill, double score})> ranked,
    int maxDrills,
  ) {
    final picked = <Drill>[];
    final perCategory = <String, int>{};

    for (final entry in ranked) {
      if (picked.length >= maxDrills) break;
      final category = entry.drill.category.toLowerCase();
      final used = perCategory[category] ?? 0;
      if (used >= 2) continue;
      picked.add(entry.drill);
      perCategory[category] = used + 1;
    }

    if (perCategory.length < 3) {
      for (final entry in ranked) {
        if (picked.length >= maxDrills) break;
        if (picked.any((drill) => drill.id == entry.drill.id)) continue;
        final category = entry.drill.category.toLowerCase();
        final used = perCategory[category] ?? 0;
        if (used >= 4) continue;
        picked.add(entry.drill);
        perCategory[category] = used + 1;
      }
    }

    return picked;
  }

  List<WorkoutTemplate> _rankWorkouts({
    required List<WorkoutTemplate> workouts,
    required String skillLevel,
    required Set<String> goals,
    required Map<String, DateTime> categoryLastTrainedAt,
    required List<String> recentWorkoutIds,
  }) {
    if (workouts.isEmpty) return const [];
    final ranked = const WorkoutRecommender().scoreWorkouts(
      workouts: workouts,
      skillLevel: skillLevel,
      trainingGoals: goals.toList(),
      categoryLastTrainedAt: categoryLastTrainedAt,
      recentWorkoutIds: recentWorkoutIds,
    );
    return ranked.take(2).map((entry) => entry.workout).toList();
  }

  String _welcomeMessage(String name, String? position) {
    final role = position == null ? '' : ' at ${position.toUpperCase()}';
    return '$name$role, this plan is built around the parts of your game that '
        'need work first. Start with the first drill, finish the workout, and '
        'the next session will follow the same priorities.';
  }
}
