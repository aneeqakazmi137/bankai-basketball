import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_builder_item.dart';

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

/// Filtered drill list derived from search, category, and difficulty filters.
final filteredDrillsProvider = Provider<List<Drill>>((ref) {
  final drills = ref.watch(allDrillsProvider);
  final query = ref.watch(drillSearchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);
  final difficulty = ref.watch(selectedDifficultyFilterProvider);

  return drills.where((drill) {
    // 1. Category Filter
    if (category != null &&
        category != 'all' &&
        drill.category.toLowerCase() != category.toLowerCase()) {
      return false;
    }

    // 2. Difficulty Filter
    if (difficulty != null &&
        drill.difficulty.toLowerCase() != difficulty.toLowerCase()) {
      return false;
    }

    // 3. Search Query Filter (name, category, description, tags, goals)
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
