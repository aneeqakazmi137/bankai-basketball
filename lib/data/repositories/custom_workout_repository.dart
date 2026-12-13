import 'package:drift/drift.dart';

import 'package:bankai_basketball/data/db/app_database.dart';

/// Repository for managing user-created custom workouts and their ordered items.
class CustomWorkoutRepository {
  CustomWorkoutRepository(this._db);

  final AppDatabase _db;

  /// Creates or updates a custom workout and replaces its ordered drill items
  /// atomically inside a single transaction.
  Future<void> saveCustomWorkout({
    required String id,
    required String name,
    String description = '',
    required String primaryCategory,
    String difficulty = 'intermediate',
    required List<CustomWorkoutItemsCompanion> items,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.customWorkouts,
      )..where((t) => t.id.equals(id))).getSingleOrNull();

      await _db
          .into(_db.customWorkouts)
          .insertOnConflictUpdate(
            CustomWorkoutsCompanion(
              id: Value(id),
              name: Value(name),
              description: Value(description),
              primaryCategory: Value(primaryCategory),
              difficulty: Value(difficulty),
              createdAt: Value(existing?.createdAt ?? timestamp),
              updatedAt: Value(timestamp),
            ),
          );

      await (_db.delete(
        _db.customWorkoutItems,
      )..where((t) => t.customWorkoutId.equals(id))).go();

      for (final item in items) {
        await _db.into(_db.customWorkoutItems).insert(item);
      }
    });
  }

  /// Returns all custom workouts ordered most-recently updated first.
  Future<List<CustomWorkoutRow>> getAllCustomWorkouts() {
    return (_db.select(
      _db.customWorkouts,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();
  }

  /// Returns a single custom workout by [id], or null if not found.
  Future<CustomWorkoutRow?> getCustomWorkoutById(String id) {
    return (_db.select(
      _db.customWorkouts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Returns ordered drill items for [customWorkoutId].
  Future<List<CustomWorkoutItemRow>> getCustomWorkoutItems(
    String customWorkoutId,
  ) {
    return (_db.select(_db.customWorkoutItems)
          ..where((t) => t.customWorkoutId.equals(customWorkoutId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  /// Deletes a custom workout (cascades to its items).
  Future<void> deleteCustomWorkout(String id) async {
    await (_db.delete(_db.customWorkouts)..where((t) => t.id.equals(id))).go();
  }
}
