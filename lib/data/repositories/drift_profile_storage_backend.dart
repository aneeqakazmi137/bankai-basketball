import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:bankai_basketball/data/db/app_database.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';

/// Drift-backed implementation of [ProfileStorageBackend] using [AppDatabase].
class DriftProfileStorageBackend implements ProfileStorageBackend {
  DriftProfileStorageBackend(this._db);

  final AppDatabase _db;

  @override
  Future<PlayerProfile?> loadProfile() async {
    final row = await (_db.select(
      _db.profiles,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return null;

    final goals = _decodeList(row.trainingGoals);
    final weaknesses = _decodeList(row.weaknesses);
    final focusCategories = _decodeList(row.focusCategories);

    return PlayerProfile(
      userId: row.userId,
      username: row.username,
      avatarId: row.avatarId,
      skillLevel: row.skillLevel,
      position: row.position,
      weeklyGoalSessions: row.weeklyGoalSessions,
      trainingGoals: goals,
      weaknesses: weaknesses,
      focusCategories: focusCategories,
      themeMode: row.themeMode,
      createdAt: row.createdAt,
    );
  }

  @override
  Future<void> upsertProfile(PlayerProfile profile) async {
    await _db
        .into(_db.profiles)
        .insertOnConflictUpdate(
          ProfilesCompanion(
            id: const Value(1),
            userId: Value(profile.userId),
            username: Value(profile.username),
            avatarId: Value(profile.avatarId),
            skillLevel: Value(profile.skillLevel),
            position: Value(profile.position),
            weeklyGoalSessions: Value(profile.weeklyGoalSessions),
            trainingGoals: Value(jsonEncode(profile.trainingGoals)),
            weaknesses: Value(jsonEncode(profile.weaknesses)),
            focusCategories: Value(jsonEncode(profile.focusCategories)),
            themeMode: Value(profile.themeMode),
            createdAt: Value(profile.createdAt),
          ),
        );
  }

  @override
  Future<void> updateThemeMode(String themeMode) async {
    await (_db.update(_db.profiles)..where((t) => t.id.equals(1))).write(
      ProfilesCompanion(themeMode: Value(themeMode)),
    );
  }

  @override
  Future<void> updateWeeklyGoal(int weeklyGoalSessions) async {
    await (_db.update(_db.profiles)..where((t) => t.id.equals(1))).write(
      ProfilesCompanion(weeklyGoalSessions: Value(weeklyGoalSessions)),
    );
  }

  @override
  Future<void> clearAllTables() => _db.clearAllTables();

  @override
  Future<Map<String, dynamic>> exportDatabaseTables() async {
    final sessions = await _db.select(_db.workoutSessions).get();
    final drillResults = await _db.select(_db.sessionDrillResults).get();
    final xpEvents = await _db.select(_db.xpEvents).get();
    final challenges = await _db.select(_db.challengeInstances).get();
    final achievements = await _db.select(_db.achievementUnlocks).get();

    return {
      'workoutSessions': sessions
          .map(
            (s) => {
              'id': s.id,
              'workoutId': s.workoutId,
              'workoutName': s.workoutNameSnapshot,
              'source': s.source,
              'primaryCategory': s.primaryCategory,
              'localDate': s.localDate,
              'status': s.status,
              'activeSeconds': s.activeSeconds,
              'drillsCompleted': s.drillsCompleted,
              'xpEarned': s.xpEarned,
              'startedAt': s.startedAt.toIso8601String(),
              'endedAt': s.endedAt?.toIso8601String(),
            },
          )
          .toList(),
      'sessionDrillResults': drillResults
          .map(
            (d) => {
              'sessionId': d.sessionId,
              'drillId': d.drillId,
              'drillName': d.drillNameSnapshot,
              'category': d.category,
              'status': d.status,
              'actualSets': d.actualSets,
              'actualRepsTotal': d.actualRepsTotal,
              'attemptsTotal': d.attemptsTotal,
              'activeSeconds': d.activeSeconds,
            },
          )
          .toList(),
      'xpEvents': xpEvents
          .map(
            (e) => {
              'source': e.source,
              'sourceRef': e.sourceRef,
              'amount': e.amount,
              'localDate': e.localDate,
              'createdAt': e.createdAt.toIso8601String(),
            },
          )
          .toList(),
      'challengeInstances': challenges
          .map(
            (c) => {
              'id': c.id,
              'templateId': c.templateId,
              'period': c.period,
              'periodKey': c.periodKey,
              'metric': c.metric,
              'target': c.target,
              'rewardXp': c.rewardXp,
              'completedAt': c.completedAt?.toIso8601String(),
            },
          )
          .toList(),
      'achievementUnlocks': achievements
          .map(
            (a) => {
              'achievementId': a.achievementId,
              'unlockedAt': a.unlockedAt.toIso8601String(),
              'sessionId': a.sessionId,
            },
          )
          .toList(),
    };
  }

  List<String> _decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw) as List<dynamic>?;
      return decoded?.map((e) => e.toString()).toList() ?? const [];
    } catch (_) {
      return const [];
    }
  }
}
