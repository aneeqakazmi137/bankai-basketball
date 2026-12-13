import 'package:drift/drift.dart';

import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';

/// Repository for persisting and querying workout sessions, drill results,
/// XP events, and interrupted active session snapshots.
class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  /// Persists a completed or partial workout session, all its drill results,
  /// and the corresponding XP event atomically in a single transaction.
  ///
  /// Optionally clears the singleton `active_session` snapshot.
  /// If any database operation fails, the entire transaction rolls back.
  Future<void> saveSession({
    required String sessionId,
    required WorkoutSessionResult result,
    required String source,
    required String localDate,
    required int totalXpEarned,
    List<int>? drillXpEarned,
    bool clearActiveSnapshot = true,
  }) async {
    await _db.transaction(() async {
      await _db
          .into(_db.workoutSessions)
          .insert(
            WorkoutSessionsCompanion.insert(
              id: sessionId,
              workoutId: result.workoutId,
              workoutNameSnapshot: result.workoutName,
              source: source,
              primaryCategory: result.category,
              startedAt: result.startTime,
              endedAt: Value(result.endTime),
              localDate: localDate,
              status: result.isPartial ? 'partial' : 'completed',
              activeSeconds: Value(result.totalActiveSeconds),
              drillsPlanned: Value(result.totalDrillsCount),
              drillsCompleted: Value(result.completedDrillsCount),
              drillsSkipped: Value(result.skippedDrillsCount),
              xpEarned: Value(totalXpEarned),
            ),
          );

      for (var i = 0; i < result.drillResults.length; i++) {
        final drill = result.drillResults[i];
        final drillXp = (drillXpEarned != null && i < drillXpEarned.length)
            ? drillXpEarned[i]
            : 0;
        final status = drill.isCompleted ? 'completed' : 'skipped';

        await _db
            .into(_db.sessionDrillResults)
            .insert(
              SessionDrillResultsCompanion.insert(
                sessionId: sessionId,
                orderIndex: i,
                drillId: drill.drillId,
                drillNameSnapshot: drill.drillName,
                category: drill.category,
                status: status,
                plannedSets: drill.plannedSets,
                plannedReps: Value(drill.plannedTarget),
                plannedDurationSeconds: Value(null),
                actualSets: Value(drill.actualSets),
                actualRepsTotal: Value(drill.makes ?? drill.actualTarget),
                attemptsTotal: Value(drill.attempts),
                activeSeconds: Value(drill.activeSeconds),
                modified: Value(drill.isModified),
                xpEarned: Value(drillXp),
              ),
            );
      }

      if (totalXpEarned > 0) {
        await _db
            .into(_db.xpEvents)
            .insert(
              XpEventsCompanion.insert(
                source: 'workout',
                sourceRef: sessionId,
                amount: totalXpEarned,
                localDate: localDate,
                createdAt: result.endTime,
              ),
            );
      }

      if (clearActiveSnapshot) {
        await (_db.delete(
          _db.activeSessions,
        )..where((t) => t.id.equals(1))).go();
      }
    });
  }

  /// Returns workout sessions ordered most-recent first.
  Future<List<WorkoutSessionRow>> getSessionHistory({
    int? limit,
    int offset = 0,
  }) {
    final query = _db.select(_db.workoutSessions)
      ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]);
    if (limit != null) {
      query.limit(limit, offset: offset);
    }
    return query.get();
  }

  /// Returns a single workout session by [sessionId], or null if not found.
  Future<WorkoutSessionRow?> getSessionById(String sessionId) {
    return (_db.select(
      _db.workoutSessions,
    )..where((t) => t.id.equals(sessionId))).getSingleOrNull();
  }

  /// Returns all drill results for [sessionId] ordered by [orderIndex].
  Future<List<SessionDrillResultRow>> getDrillResultsForSession(
    String sessionId,
  ) {
    return (_db.select(_db.sessionDrillResults)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  /// Returns sessions whose [localDate] falls within `[startLocalDate, endLocalDate]`.
  Future<List<WorkoutSessionRow>> getSessionsInDateRange(
    String startLocalDate,
    String endLocalDate,
  ) {
    return (_db.select(_db.workoutSessions)
          ..where(
            (t) =>
                t.localDate.isBiggerOrEqualValue(startLocalDate) &
                t.localDate.isSmallerOrEqualValue(endLocalDate),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  /// Returns XP events optionally filtered by [localDate] and/or [source].
  Future<List<XpEventRow>> getXpEvents({String? localDate, String? source}) {
    final query = _db.select(_db.xpEvents);
    if (localDate != null) {
      query.where((t) => t.localDate.equals(localDate));
    }
    if (source != null) {
      query.where((t) => t.source.equals(source));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  /// Returns the sum of all XP events across all sources.
  Future<int> getTotalXp() async {
    final rows = await _db.select(_db.xpEvents).get();
    return rows.fold<int>(0, (sum, row) => sum + row.amount);
  }

  /// Returns total workout XP earned on [localDate].
  Future<int> getDailyWorkoutXp(String localDate) async {
    final rows =
        await (_db.select(_db.xpEvents)..where(
              (t) => t.localDate.equals(localDate) & t.source.equals('workout'),
            ))
            .get();
    return rows.fold<int>(0, (sum, row) => sum + row.amount);
  }

  /// Saves or overwrites the singleton active session snapshot (`id = 1`).
  Future<void> saveActiveSnapshot(
    String snapshotJson, {
    DateTime? updatedAt,
  }) async {
    await _db
        .into(_db.activeSessions)
        .insertOnConflictUpdate(
          ActiveSessionsCompanion(
            id: const Value(1),
            snapshotJson: Value(snapshotJson),
            updatedAt: Value(updatedAt ?? DateTime.now()),
          ),
        );
  }

  /// Loads the singleton active session snapshot, or null if none exists.
  Future<ActiveSessionRow?> loadActiveSnapshot() {
    return (_db.select(
      _db.activeSessions,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
  }

  /// Deletes the singleton active session snapshot.
  Future<void> clearActiveSnapshot() async {
    await (_db.delete(_db.activeSessions)..where((t) => t.id.equals(1))).go();
  }
}
