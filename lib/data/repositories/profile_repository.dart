import 'dart:convert';

import 'package:bankai_basketball/domain/models/player_profile.dart';

/// Repository interface for reading, updating, exporting, and resetting
/// the local player's profile and preferences.
///
/// Follows PRD sections 7.1, 11.10, 18, and 20.2.
abstract interface class ProfileRepository {
  /// Returns the current [PlayerProfile], or `null` if onboarding has not
  /// been completed or data was reset.
  Future<PlayerProfile?> getProfile();

  /// Persists the full [PlayerProfile].
  Future<void> saveProfile(PlayerProfile profile);

  /// Updates the persisted theme mode (`'system'`, `'light'`, or `'dark'`).
  Future<void> updateThemeMode(String themeMode);

  /// Updates the weekly goal sessions (`1`..`7`).
  Future<void> updateWeeklyGoal(int weeklyGoalSessions);

  /// Clears all persisted user data (profile, sessions, XP, challenges, etc.).
  Future<void> resetAllData();

  /// Exports profile and optional supplementary app data as formatted JSON.
  Future<String> exportDataJson({Map<String, dynamic>? additionalData});
}

/// Storage backend contract for [DriftProfileRepository].
///
/// Allows `AppDatabase` (Drift) to be plugged in cleanly once database tables
/// are integrated, without coupling [ProfileRepository] to generated Drift code.
abstract interface class ProfileStorageBackend {
  Future<PlayerProfile?> loadProfile();
  Future<void> upsertProfile(PlayerProfile profile);
  Future<void> updateThemeMode(String themeMode);
  Future<void> updateWeeklyGoal(int weeklyGoalSessions);
  Future<void> clearAllTables();
  Future<Map<String, dynamic>> exportDatabaseTables();
}

/// In-memory implementation of [ProfileRepository] used as a clean fallback
/// until Drift database tables are wired in, and in unit/widget tests.
class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository({PlayerProfile? initialProfile})
    : _profile = initialProfile;

  PlayerProfile? _profile;

  @override
  Future<PlayerProfile?> getProfile() async => _profile;

  @override
  Future<void> saveProfile(PlayerProfile profile) async {
    _validateProfile(profile);
    _profile = profile;
  }

  @override
  Future<void> updateThemeMode(String themeMode) async {
    if (!ProfileValidation.isValidThemeMode(themeMode)) {
      throw ArgumentError.value(
        themeMode,
        'themeMode',
        'Must be one of ${ProfileValidation.themeModes}',
      );
    }
    if (_profile != null) {
      _profile = _profile!.copyWith(themeMode: themeMode);
    }
  }

  @override
  Future<void> updateWeeklyGoal(int weeklyGoalSessions) async {
    final error = ProfileValidation.validateWeeklyGoal(weeklyGoalSessions);
    if (error != null) {
      throw ArgumentError.value(
        weeklyGoalSessions,
        'weeklyGoalSessions',
        error,
      );
    }
    if (_profile != null) {
      _profile = _profile!.copyWith(weeklyGoalSessions: weeklyGoalSessions);
    }
  }

  @override
  Future<void> resetAllData() async {
    _profile = null;
  }

  @override
  Future<String> exportDataJson({Map<String, dynamic>? additionalData}) async {
    final payload = <String, dynamic>{
      'app': 'BANKAI BASKETBALL',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'profile': _profile?.toJson(),
      if (additionalData != null) ...additionalData,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}

/// Drift-ready implementation of [ProfileRepository] backed by a
/// [ProfileStorageBackend].
class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._backend);

  final ProfileStorageBackend _backend;

  @override
  Future<PlayerProfile?> getProfile() => _backend.loadProfile();

  @override
  Future<void> saveProfile(PlayerProfile profile) async {
    _validateProfile(profile);
    await _backend.upsertProfile(profile);
  }

  @override
  Future<void> updateThemeMode(String themeMode) async {
    if (!ProfileValidation.isValidThemeMode(themeMode)) {
      throw ArgumentError.value(
        themeMode,
        'themeMode',
        'Must be one of ${ProfileValidation.themeModes}',
      );
    }
    await _backend.updateThemeMode(themeMode);
  }

  @override
  Future<void> updateWeeklyGoal(int weeklyGoalSessions) async {
    final error = ProfileValidation.validateWeeklyGoal(weeklyGoalSessions);
    if (error != null) {
      throw ArgumentError.value(
        weeklyGoalSessions,
        'weeklyGoalSessions',
        error,
      );
    }
    await _backend.updateWeeklyGoal(weeklyGoalSessions);
  }

  @override
  Future<void> resetAllData() => _backend.clearAllTables();

  @override
  Future<String> exportDataJson({Map<String, dynamic>? additionalData}) async {
    final profile = await _backend.loadProfile();
    final dbTables = await _backend.exportDatabaseTables();
    final payload = <String, dynamic>{
      'app': 'BANKAI BASKETBALL',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'profile': profile?.toJson(),
      ...dbTables,
      if (additionalData != null) ...additionalData,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}

void _validateProfile(PlayerProfile profile) {
  final usernameError = ProfileValidation.validateUsername(profile.username);
  if (usernameError != null) {
    throw ArgumentError.value(profile.username, 'username', usernameError);
  }
  final goalError = ProfileValidation.validateWeeklyGoal(
    profile.weeklyGoalSessions,
  );
  if (goalError != null) {
    throw ArgumentError.value(
      profile.weeklyGoalSessions,
      'weeklyGoalSessions',
      goalError,
    );
  }
  if (!ProfileValidation.isValidSkillLevel(profile.skillLevel)) {
    throw ArgumentError.value(
      profile.skillLevel,
      'skillLevel',
      'Must be one of ${ProfileValidation.skillLevels}',
    );
  }
  if (!ProfileValidation.isValidThemeMode(profile.themeMode)) {
    throw ArgumentError.value(
      profile.themeMode,
      'themeMode',
      'Must be one of ${ProfileValidation.themeModes}',
    );
  }
}
