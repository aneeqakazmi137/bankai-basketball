import 'package:drift/drift.dart';

import 'package:bankai_basketball/data/db/app_database.dart';

/// Repository for querying and unlocking player achievements.
class AchievementRepository {
  AchievementRepository(this._db);

  final AppDatabase _db;

  /// Returns all unlocked achievement records ordered most-recent first.
  Future<List<AchievementUnlockRow>> getUnlockedAchievements() {
    return (_db.select(
      _db.achievementUnlocks,
    )..orderBy([(t) => OrderingTerm.desc(t.unlockedAt)])).get();
  }

  /// Returns `true` if [achievementId] has already been unlocked.
  Future<bool> isUnlocked(String achievementId) async {
    final row = await (_db.select(
      _db.achievementUnlocks,
    )..where((t) => t.achievementId.equals(achievementId))).getSingleOrNull();
    return row != null;
  }

  /// Unlocks [achievementId] idempotently and optionally records an XP event.
  ///
  /// Returns `true` if newly unlocked, or `false` if already unlocked.
  Future<bool> unlockAchievement({
    required String achievementId,
    required DateTime unlockedAt,
    String? sessionId,
    int rewardXp = 0,
    String? localDate,
  }) async {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.achievementUnlocks,
      )..where((t) => t.achievementId.equals(achievementId))).getSingleOrNull();
      if (existing != null) {
        return false;
      }

      await _db
          .into(_db.achievementUnlocks)
          .insert(
            AchievementUnlocksCompanion.insert(
              achievementId: achievementId,
              unlockedAt: unlockedAt,
              sessionId: Value(sessionId),
            ),
          );

      if (rewardXp > 0 && localDate != null) {
        await _db
            .into(_db.xpEvents)
            .insert(
              XpEventsCompanion.insert(
                source: 'achievement',
                sourceRef: achievementId,
                amount: rewardXp,
                localDate: localDate,
                createdAt: unlockedAt,
              ),
            );
      }

      return true;
    });
  }
}
