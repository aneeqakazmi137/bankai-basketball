import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Foundational Drift database for BANKAI BASKETBALL.
///
/// Follows PRD section 20 and AGENTS.md tech stack specifications.
@DriftDatabase(
  tables: [
    Profiles,
    WorkoutSessions,
    SessionDrillResults,
    XpEvents,
    ChallengeInstances,
    AchievementUnlocks,
    CustomWorkouts,
    CustomWorkoutItems,
    ActiveSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e])
    : super(e ?? driftDatabase(name: 'bankai_basketball'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes all rows from all tables in dependency-safe order inside a transaction.
  Future<void> clearAllTables() async {
    await transaction(() async {
      await delete(sessionDrillResults).go();
      await delete(workoutSessions).go();
      await delete(xpEvents).go();
      await delete(challengeInstances).go();
      await delete(achievementUnlocks).go();
      await delete(customWorkoutItems).go();
      await delete(customWorkouts).go();
      await delete(activeSessions).go();
      await delete(profiles).go();
    });
  }
}
