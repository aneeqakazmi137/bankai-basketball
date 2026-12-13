import 'package:drift/drift.dart';

import 'package:bankai_basketball/data/db/app_database.dart';

/// Repository for managing daily and weekly challenge instances and completions.
class ChallengeRepository {
  ChallengeRepository(this._db);

  final AppDatabase _db;

  /// Inserts or updates a challenge instance.
  Future<void> upsertChallengeInstance(ChallengeInstancesCompanion entry) {
    return _db.into(_db.challengeInstances).insertOnConflictUpdate(entry);
  }

  /// Inserts multiple challenge instances in a single batch/transaction.
  Future<void> insertChallengeInstances(
    List<ChallengeInstancesCompanion> entries,
  ) async {
    if (entries.isEmpty) return;
    await _db.transaction(() async {
      for (final entry in entries) {
        await _db.into(_db.challengeInstances).insert(entry);
      }
    });
  }

  /// Returns all challenge instances for a given [periodKey] (e.g. `2026-12-12` or `2026-W50`).
  Future<List<ChallengeInstanceRow>> getChallengesByPeriodKey(
    String periodKey,
  ) {
    return (_db.select(
      _db.challengeInstances,
    )..where((t) => t.periodKey.equals(periodKey))).get();
  }

  /// Returns all incomplete challenges whose date window includes [todayLocalDate].
  Future<List<ChallengeInstanceRow>> getActiveChallenges(
    String todayLocalDate,
  ) {
    return (_db.select(_db.challengeInstances)..where(
          (t) =>
              t.completedAt.isNull() &
              t.startDate.isSmallerOrEqualValue(todayLocalDate) &
              t.endDate.isBiggerOrEqualValue(todayLocalDate),
        ))
        .get();
  }

  /// Returns all completed challenges ordered most-recently completed first.
  Future<List<ChallengeInstanceRow>> getCompletedChallenges() {
    return (_db.select(_db.challengeInstances)
          ..where((t) => t.completedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .get();
  }

  /// Returns all challenge instances.
  Future<List<ChallengeInstanceRow>> getAllChallenges() {
    return _db.select(_db.challengeInstances).get();
  }

  /// Marks [challengeId] as completed and records its XP event atomically.
  ///
  /// Returns `true` if the challenge transitioned from incomplete to completed,
  /// or `false` if it was already completed or not found.
  Future<bool> markChallengeCompleted({
    required String challengeId,
    required DateTime completedAt,
    required String localDate,
  }) async {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.challengeInstances,
      )..where((t) => t.id.equals(challengeId))).getSingleOrNull();
      if (existing == null || existing.completedAt != null) {
        return false;
      }

      await (_db.update(_db.challengeInstances)
            ..where((t) => t.id.equals(challengeId)))
          .write(ChallengeInstancesCompanion(completedAt: Value(completedAt)));

      if (existing.rewardXp > 0) {
        await _db
            .into(_db.xpEvents)
            .insert(
              XpEventsCompanion.insert(
                source: 'challenge',
                sourceRef: challengeId,
                amount: existing.rewardXp,
                localDate: localDate,
                createdAt: completedAt,
              ),
            );
      }

      return true;
    });
  }
}
