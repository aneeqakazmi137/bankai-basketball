/// Immutable domain model representing the local player's profile.
///
/// Follows PRD sections 7.1, 11.10, 18, and 20.2.
class PlayerProfile {
  const PlayerProfile({
    required this.userId,
    required this.username,
    required this.avatarId,
    required this.skillLevel,
    this.position,
    required this.weeklyGoalSessions,
    this.trainingGoals = const [],
    this.weaknesses = const [],
    this.focusCategories = const [],
    this.themeMode = 'system',
    required this.createdAt,
  });

  final String userId;
  final String username;
  final String avatarId;
  final String skillLevel; // beginner, intermediate, advanced
  final String? position; // PG, SG, SF, PF, C, or null
  final int weeklyGoalSessions; // 1..7
  final List<String> trainingGoals;
  final List<String> weaknesses;
  final List<String> focusCategories;
  final String themeMode; // system, light, dark
  final DateTime createdAt;

  PlayerProfile copyWith({
    String? userId,
    String? username,
    String? avatarId,
    String? skillLevel,
    String? position,
    bool clearPosition = false,
    int? weeklyGoalSessions,
    List<String>? trainingGoals,
    List<String>? weaknesses,
    List<String>? focusCategories,
    String? themeMode,
    DateTime? createdAt,
  }) {
    return PlayerProfile(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      avatarId: avatarId ?? this.avatarId,
      skillLevel: skillLevel ?? this.skillLevel,
      position: clearPosition ? null : (position ?? this.position),
      weeklyGoalSessions: weeklyGoalSessions ?? this.weeklyGoalSessions,
      trainingGoals: trainingGoals ?? this.trainingGoals,
      weaknesses: weaknesses ?? this.weaknesses,
      focusCategories: focusCategories ?? this.focusCategories,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'avatarId': avatarId,
      'skillLevel': skillLevel,
      'position': position,
      'weeklyGoalSessions': weeklyGoalSessions,
      'trainingGoals': trainingGoals,
      'weaknesses': weaknesses,
      'focusCategories': focusCategories,
      'themeMode': themeMode,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      userId: json['userId'] as String? ?? 'local_player',
      username: json['username'] as String? ?? 'Hooper',
      avatarId: json['avatarId'] as String? ?? 'blade',
      skillLevel: json['skillLevel'] as String? ?? 'beginner',
      position: json['position'] as String?,
      weeklyGoalSessions: (json['weeklyGoalSessions'] as num?)?.toInt() ?? 3,
      trainingGoals:
          (json['trainingGoals'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      weaknesses:
          (json['weaknesses'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      focusCategories:
          (json['focusCategories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      themeMode: json['themeMode'] as String? ?? 'system',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PlayerProfile) return false;
    if (other.userId != userId ||
        other.username != username ||
        other.avatarId != avatarId ||
        other.skillLevel != skillLevel ||
        other.position != position ||
        other.weeklyGoalSessions != weeklyGoalSessions ||
        other.themeMode != themeMode ||
        other.createdAt != createdAt ||
        other.trainingGoals.length != trainingGoals.length ||
        other.weaknesses.length != weaknesses.length ||
        other.focusCategories.length != focusCategories.length) {
      return false;
    }
    for (var i = 0; i < trainingGoals.length; i++) {
      if (other.trainingGoals[i] != trainingGoals[i]) return false;
    }
    for (var i = 0; i < weaknesses.length; i++) {
      if (other.weaknesses[i] != weaknesses[i]) return false;
    }
    for (var i = 0; i < focusCategories.length; i++) {
      if (other.focusCategories[i] != focusCategories[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    userId,
    username,
    avatarId,
    skillLevel,
    position,
    weeklyGoalSessions,
    Object.hashAll(trainingGoals),
    Object.hashAll(weaknesses),
    Object.hashAll(focusCategories),
    themeMode,
    createdAt,
  );

  @override
  String toString() {
    return 'PlayerProfile(userId: $userId, username: $username, '
        'avatarId: $avatarId, skillLevel: $skillLevel, '
        'position: $position, weeklyGoalSessions: $weeklyGoalSessions, '
        'themeMode: $themeMode)';
  }
}

/// Validation helpers and allowed values for [PlayerProfile].
abstract final class ProfileValidation {
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minWeeklyGoal = 1;
  static const int maxWeeklyGoal = 7;

  static const List<String> skillLevels = [
    'beginner',
    'intermediate',
    'advanced',
  ];

  static const List<String> positions = ['PG', 'SG', 'SF', 'PF', 'C'];

  static const List<String> themeModes = ['system', 'light', 'dark'];

  static const List<String> avatarIds = [
    'blade',
    'hoop',
    'flame',
    'bolt',
    'shield',
    'crown',
    'target',
    'wing',
  ];

  static const List<String> trainingGoalOptions = [
    'ball_handling',
    'shooting',
    'finishing',
    'passing',
    'footwork',
    'defense',
    'athleticism',
    'conditioning',
  ];

  /// Validates a player username (trimmed, 3-20 characters).
  /// Returns null when valid, or an error message string when invalid.
  static String? validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Username is required';
    }
    if (trimmed.length < minUsernameLength) {
      return 'Username must be at least $minUsernameLength characters';
    }
    if (trimmed.length > maxUsernameLength) {
      return 'Username must be $maxUsernameLength characters or less';
    }
    return null;
  }

  /// Returns true if [value] is a valid username.
  static bool isValidUsername(String? value) => validateUsername(value) == null;

  /// Validates weekly goal sessions (1-7).
  /// Returns null when valid, or an error message string when invalid.
  static String? validateWeeklyGoal(int? value) {
    if (value == null) {
      return 'Weekly goal is required';
    }
    if (value < minWeeklyGoal || value > maxWeeklyGoal) {
      return 'Weekly goal must be between $minWeeklyGoal and $maxWeeklyGoal sessions';
    }
    return null;
  }

  /// Returns true if [value] is a valid weekly goal.
  static bool isValidWeeklyGoal(int? value) =>
      validateWeeklyGoal(value) == null;

  /// Validates skill level against [skillLevels].
  static bool isValidSkillLevel(String? value) =>
      value != null && skillLevels.contains(value);

  /// Validates theme mode against [themeModes].
  static bool isValidThemeMode(String? value) =>
      value != null && themeModes.contains(value);

  /// Validates avatar ID against [avatarIds].
  static bool isValidAvatarId(String? value) =>
      value != null && avatarIds.contains(value);
}
