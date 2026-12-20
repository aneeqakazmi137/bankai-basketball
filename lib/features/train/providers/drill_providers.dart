import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_builder_item.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/domain/rules/workout_recommender.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/providers/workout_catalog_fallback.dart';

/// Active catalog view mode on the Train screen.
enum TrainLibraryTab { drills, workouts }

/// Context used by [WorkoutRecommender] to personalize recommended workouts.
class WorkoutRecommendationContext {
  const WorkoutRecommendationContext({
    this.skillLevel = 'beginner',
    this.trainingGoals = const [],
    this.categoryLastTrainedAt = const {},
    this.recentWorkoutIds = const [],
  });

  final String skillLevel;
  final List<String> trainingGoals;
  final Map<String, DateTime> categoryLastTrainedAt;
  final List<String> recentWorkoutIds;
}

/// Provider for the singleton drill repository.
final drillRepositoryProvider = Provider<DrillRepository>((ref) {
  return DrillRepository();
});

/// FutureProvider that loads drills asynchronously from asset JSON.
final allDrillsAsyncProvider = FutureProvider<List<Drill>>((ref) async {
  final repository = ref.watch(drillRepositoryProvider);
  return repository.loadDrills();
});

/// Synchronous fallback provider that provides all default drills.
final allDrillsProvider = Provider<List<Drill>>((ref) {
  final asyncValue = ref.watch(allDrillsAsyncProvider);
  return asyncValue.value ?? defaultDrillCatalog;
});

/// Map of drill ID to [Drill] for quick workout hydration.
final drillsByIdMapProvider = Provider<Map<String, Drill>>((ref) {
  final drills = ref.watch(allDrillsProvider);
  return {for (final drill in drills) drill.id: drill};
});

/// Count of drills available in each of the 8 skill categories.
final drillsByCategoryCountProvider = Provider<Map<String, int>>((ref) {
  final drills = ref.watch(allDrillsProvider);
  final counts = <String, int>{for (final cat in kSkillCategories) cat.id: 0};
  for (final drill in drills) {
    final key = drill.category.toLowerCase();
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return counts;
});

/// FutureProvider that loads preset workouts asynchronously from asset JSON.
final allWorkoutsAsyncProvider = FutureProvider<List<WorkoutTemplate>>((
  ref,
) async {
  try {
    final jsonString = await rootBundle.loadString(
      'assets/content/workouts.json',
    );
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => WorkoutTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return defaultWorkoutCatalog;
  }
});

/// Synchronous provider exposing all preset [WorkoutTemplate] items.
final allWorkoutsProvider = Provider<List<WorkoutTemplate>>((ref) {
  final asyncValue = ref.watch(allWorkoutsAsyncProvider);
  return asyncValue.value ?? defaultWorkoutCatalog;
});

/// Lookup provider to find a single preset workout by its unique id.
final workoutByIdProvider = Provider.family<WorkoutTemplate?, String>((
  ref,
  id,
) {
  final workouts = ref.watch(allWorkoutsProvider);
  for (final workout in workouts) {
    if (workout.id == id) return workout;
  }
  return null;
});

/// Notifier managing the segmented toggle (Drills | Workouts) on the Train tab.
class TrainLibraryTabNotifier extends Notifier<TrainLibraryTab> {
  @override
  TrainLibraryTab build() => TrainLibraryTab.drills;

  void setTab(TrainLibraryTab tab) => state = tab;
}

final trainLibraryTabProvider =
    NotifierProvider<TrainLibraryTabNotifier, TrainLibraryTab>(
      TrainLibraryTabNotifier.new,
    );

/// Notifier managing active search text query in the Train tab.
class DrillSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final drillSearchQueryProvider =
    NotifierProvider<DrillSearchQueryNotifier, String>(
      DrillSearchQueryNotifier.new,
    );

/// Notifier managing the active category filter (`null` or `'all'` means all categories).
class SelectedCategoryFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setCategory(String? category) => state = category;
}

final selectedCategoryFilterProvider =
    NotifierProvider<SelectedCategoryFilterNotifier, String?>(
      SelectedCategoryFilterNotifier.new,
    );

/// Notifier managing the active difficulty filter (`null` means all difficulties).
class SelectedDifficultyFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setDifficulty(String? difficulty) => state = difficulty;
}

final selectedDifficultyFilterProvider =
    NotifierProvider<SelectedDifficultyFilterNotifier, String?>(
      SelectedDifficultyFilterNotifier.new,
    );

/// Notifier managing the duration bucket filter (`null`, `'short'`, `'medium'`, `'long'`).
class SelectedDurationFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setDuration(String? duration) => state = duration;
}

final selectedDurationFilterProvider =
    NotifierProvider<SelectedDurationFilterNotifier, String?>(
      SelectedDurationFilterNotifier.new,
    );

/// Notifier managing the equipment filter (`null`, `'ball'`, `'hoop'`, `'cones'`, `'wall'`, `'none'`).
class SelectedEquipmentFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setEquipment(String? equipment) => state = equipment;
}

final selectedEquipmentFilterProvider =
    NotifierProvider<SelectedEquipmentFilterNotifier, String?>(
      SelectedEquipmentFilterNotifier.new,
    );

/// Notifier managing whether only solo-capable drills/workouts are shown.
class SoloOnlyFilterNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setSoloOnly(bool value) => state = value;

  void toggle() => state = !state;
}

final soloOnlyFilterProvider = NotifierProvider<SoloOnlyFilterNotifier, bool>(
  SoloOnlyFilterNotifier.new,
);

/// Clears all active Train screen search and filter selections.
void clearAllTrainFilters(WidgetRef ref) {
  ref.read(drillSearchQueryProvider.notifier).setQuery('');
  ref.read(selectedCategoryFilterProvider.notifier).setCategory(null);
  ref.read(selectedDifficultyFilterProvider.notifier).setDifficulty(null);
  ref.read(selectedDurationFilterProvider.notifier).setDuration(null);
  ref.read(selectedEquipmentFilterProvider.notifier).setEquipment(null);
  ref.read(soloOnlyFilterProvider.notifier).setSoloOnly(false);
}

bool _matchesEquipment(List<String> itemEquipment, String? filterEquipment) {
  if (filterEquipment == null) return true;
  final normalized = filterEquipment.toLowerCase();
  if (normalized == 'none') {
    return itemEquipment.isEmpty ||
        (itemEquipment.length == 1 &&
            itemEquipment.first.toLowerCase() == 'none') ||
        itemEquipment.every((e) => e.toLowerCase() == 'none');
  }
  return itemEquipment.any((e) => e.toLowerCase() == normalized);
}

bool _matchesDrillDuration(Drill drill, String? durationFilter) {
  if (durationFilter == null) return true;
  final mins = drill.estimatedMinutes;
  switch (durationFilter) {
    case 'short':
      return mins <= 3;
    case 'medium':
      return mins >= 4 && mins <= 5;
    case 'long':
      return mins >= 6;
    default:
      return true;
  }
}

bool _matchesWorkoutDuration(WorkoutTemplate workout, String? durationFilter) {
  if (durationFilter == null) return true;
  final mins = workout.estimatedMinutes;
  switch (durationFilter) {
    case 'short':
      return mins <= 15;
    case 'medium':
      return mins >= 16 && mins <= 22;
    case 'long':
      return mins >= 23;
    default:
      return true;
  }
}

/// Filtered drill list derived from search, category, difficulty, duration, equipment, and solo filters.
final filteredDrillsProvider = Provider<List<Drill>>((ref) {
  final drills = ref.watch(allDrillsProvider);
  final query = ref.watch(drillSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);
  final difficulty = ref.watch(selectedDifficultyFilterProvider);
  final duration = ref.watch(selectedDurationFilterProvider);
  final equipment = ref.watch(selectedEquipmentFilterProvider);
  final soloOnly = ref.watch(soloOnlyFilterProvider);

  return drills.where((drill) {
    if (category != null &&
        category != 'all' &&
        drill.category.toLowerCase() != category.toLowerCase()) {
      return false;
    }

    if (difficulty != null &&
        drill.difficulty.toLowerCase() != difficulty.toLowerCase()) {
      return false;
    }

    if (soloOnly && !drill.solo) {
      return false;
    }

    if (!_matchesDuration(drill, duration)) {
      return false;
    }

    if (!_matchesEquipment(drill.equipment, equipment)) {
      return false;
    }

    if (query.isNotEmpty) {
      final nameMatches = drill.name.toLowerCase().contains(query);
      final descMatches = drill.description.toLowerCase().contains(query);
      final tagMatches = drill.tags.any((t) => t.toLowerCase().contains(query));
      final goalMatches = drill.goals.any(
        (g) => g.toLowerCase().contains(query),
      );
      final catMatches = drill.category.toLowerCase().contains(query);

      if (!nameMatches &&
          !descMatches &&
          !tagMatches &&
          !goalMatches &&
          !catMatches) {
        return false;
      }
    }

    return true;
  }).toList();
});

bool _matchesDuration(Drill drill, String? duration) =>
    _matchesDrillDuration(drill, duration);

/// Filtered workout templates derived from search, category, difficulty, duration, equipment, and solo filters.
final filteredWorkoutsProvider = Provider<List<WorkoutTemplate>>((ref) {
  final workouts = ref.watch(allWorkoutsProvider);
  final query = ref.watch(drillSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);
  final difficulty = ref.watch(selectedDifficultyFilterProvider);
  final duration = ref.watch(selectedDurationFilterProvider);
  final equipment = ref.watch(selectedEquipmentFilterProvider);
  final soloOnly = ref.watch(soloOnlyFilterProvider);

  return workouts.where((workout) {
    if (category != null &&
        category != 'all' &&
        workout.primaryCategory.toLowerCase() != category.toLowerCase()) {
      return false;
    }

    if (difficulty != null &&
        workout.difficulty.toLowerCase() != difficulty.toLowerCase()) {
      return false;
    }

    if (soloOnly && !workout.solo) {
      return false;
    }

    if (!_matchesWorkoutDuration(workout, duration)) {
      return false;
    }

    if (!_matchesEquipment(workout.equipment, equipment)) {
      return false;
    }

    if (query.isNotEmpty) {
      final nameMatches = workout.name.toLowerCase().contains(query);
      final descMatches = workout.description.toLowerCase().contains(query);
      final tagMatches = workout.tags.any(
        (t) => t.toLowerCase().contains(query),
      );
      final goalMatches = workout.goals.any(
        (g) => g.toLowerCase().contains(query),
      );
      final catMatches = workout.primaryCategory.toLowerCase().contains(query);

      if (!nameMatches &&
          !descMatches &&
          !tagMatches &&
          !goalMatches &&
          !catMatches) {
        return false;
      }
    }

    return true;
  }).toList();
});

/// Overridable context provider for personalized workout recommendations.
final workoutRecommendationContextProvider =
    Provider<WorkoutRecommendationContext>((ref) {
      return const WorkoutRecommendationContext();
    });

/// Top recommended preset workouts scored by [WorkoutRecommender].
final recommendedWorkoutsProvider = Provider<List<ScoredWorkout>>((ref) {
  final workouts = ref.watch(allWorkoutsProvider);
  final ctx = ref.watch(workoutRecommendationContextProvider);
  const recommender = WorkoutRecommender();
  return recommender
      .scoreWorkouts(
        workouts: workouts,
        skillLevel: ctx.skillLevel,
        trainingGoals: ctx.trainingGoals,
        categoryLastTrainedAt: ctx.categoryLastTrainedAt,
        recentWorkoutIds: ctx.recentWorkoutIds,
      )
      .take(5)
      .toList();
});

/// Lookup provider to find a single drill by its unique id.
final drillByIdProvider = Provider.family<Drill?, String>((ref, id) {
  final drills = ref.watch(allDrillsProvider);
  try {
    return drills.firstWhere((d) => d.id == id);
  } catch (_) {
    return null;
  }
});

/// Notifier for the Custom Workout Builder.
///
/// Follows AGENTS.md section 4 using pure Notifier without code generation.
class WorkoutBuilderNotifier extends Notifier<List<WorkoutBuilderItem>> {
  @override
  List<WorkoutBuilderItem> build() => [];

  /// Adds a drill to the builder tray if not already present.
  void addDrill(Drill drill) {
    if (!containsDrill(drill.id)) {
      state = [...state, WorkoutBuilderItem.fromDrill(drill)];
    }
  }

  /// Replaces the builder items with the drills from a [WorkoutTemplate].
  void loadFromWorkoutTemplate(
    WorkoutTemplate template,
    Map<String, Drill> drillsById,
  ) {
    final loaded = <WorkoutBuilderItem>[];
    for (final item in template.items) {
      final drill = drillsById[item.drillId];
      if (drill != null && !loaded.any((e) => e.drill.id == drill.id)) {
        loaded.add(
          WorkoutBuilderItem(
            drill: drill,
            sets: item.sets ?? drill.sets,
            reps: item.reps ?? drill.reps,
            durationSeconds: item.durationSeconds ?? drill.durationSeconds,
          ),
        );
      }
    }
    state = loaded;
  }

  /// Toggles selection of a drill.
  void toggleDrill(Drill drill) {
    if (containsDrill(drill.id)) {
      removeDrillById(drill.id);
    } else {
      addDrill(drill);
    }
  }

  /// Removes a drill by its unique drill id.
  void removeDrillById(String drillId) {
    state = state.where((item) => item.drill.id != drillId).toList();
  }

  /// Removes an item at a specific index.
  void removeDrillAt(int index) {
    if (index >= 0 && index < state.length) {
      final updated = List<WorkoutBuilderItem>.from(state)..removeAt(index);
      state = updated;
    }
  }

  /// Reorders items in the custom builder list.
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= state.length) return;
    var targetIndex = newIndex;
    if (targetIndex > oldIndex) {
      targetIndex -= 1;
    }
    final updated = List<WorkoutBuilderItem>.from(state);
    final item = updated.removeAt(oldIndex);
    updated.insert(targetIndex, item);
    state = updated;
  }

  /// Updates configured sets for an item.
  void updateSets(int index, int sets) {
    if (index >= 0 && index < state.length && sets > 0) {
      final updated = List<WorkoutBuilderItem>.from(state);
      updated[index] = updated[index].copyWith(sets: sets);
      state = updated;
    }
  }

  /// Updates configured reps for an item.
  void updateReps(int index, int reps) {
    if (index >= 0 && index < state.length && reps > 0) {
      final updated = List<WorkoutBuilderItem>.from(state);
      updated[index] = updated[index].copyWith(reps: reps);
      state = updated;
    }
  }

  /// Updates configured duration for a timed item.
  void updateDuration(int index, int durationSeconds) {
    if (index >= 0 && index < state.length && durationSeconds > 0) {
      final updated = List<WorkoutBuilderItem>.from(state);
      updated[index] = updated[index].copyWith(
        durationSeconds: durationSeconds,
      );
      state = updated;
    }
  }

  /// Resets / clears all drills from the builder.
  void clear() {
    state = [];
  }

  /// Checks if a drill is currently selected in the builder.
  bool containsDrill(String drillId) {
    return state.any((item) => item.drill.id == drillId);
  }
}

/// Provider managing the selected drills in the Workout Builder.
final workoutBuilderProvider =
    NotifierProvider<WorkoutBuilderNotifier, List<WorkoutBuilderItem>>(
      WorkoutBuilderNotifier.new,
    );

/// Total estimated duration of the custom workout in minutes.
final workoutBuilderDurationProvider = Provider<int>((ref) {
  final items = ref.watch(workoutBuilderProvider);
  if (items.isEmpty) return 0;
  final totalSeconds = items.fold<int>(
    0,
    (sum, item) => sum + item.estimatedDurationSeconds,
  );
  final mins = (totalSeconds / 60).ceil();
  return mins < 1 ? 1 : mins;
});

/// Total number of drills in the custom workout builder.
final workoutBuilderCountProvider = Provider<int>((ref) {
  return ref.watch(workoutBuilderProvider).length;
});
