import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/data/repositories/profile_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:uuid/uuid.dart';

/// Provider for the active [ProfileRepository].
///
/// Defaults to [InMemoryProfileRepository] and can be overridden in
/// `ProviderScope` with [DriftProfileRepository] once Drift DB is wired.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return InMemoryProfileRepository();
});

/// Optional hook for DB integration to supply extra tables during JSON export.
final extraExportDataProvider =
    Provider<Future<Map<String, dynamic>> Function()?>((ref) => null);

/// Optional hook for DB integration to clear non-profile tables on full reset.
final onResetExtraDataProvider = Provider<Future<void> Function()?>((ref) {
  return null;
});

/// Local theme mode string override (`'system'`, `'light'`, `'dark'`),
/// used when theme is toggled before a profile record exists.
class ThemeModeOverrideNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setOverride(String? mode) => state = mode;
}

final themeModeOverrideProvider =
    NotifierProvider<ThemeModeOverrideNotifier, String?>(
      ThemeModeOverrideNotifier.new,
    );

/// Async state notifier managing the local [PlayerProfile].
class ProfileNotifier extends AsyncNotifier<PlayerProfile?> {
  static const _uuid = Uuid();

  @override
  Future<PlayerProfile?> build() async {
    final repo = ref.watch(profileRepositoryProvider);
    return repo.getProfile();
  }

  /// Saves a complete [PlayerProfile] and updates reactive state.
  Future<void> saveProfile(PlayerProfile profile) async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.saveProfile(profile);
    ref.read(themeModeOverrideProvider.notifier).setOverride(null);
    state = AsyncData(profile);
  }

  /// Creates and persists a new [PlayerProfile] from onboarding inputs.
  Future<PlayerProfile> createProfile({
    required String username,
    required String avatarId,
    required String skillLevel,
    String? position,
    required int weeklyGoalSessions,
    required List<String> trainingGoals,
    List<String> weaknesses = const [],
    List<String> focusCategories = const [],
    String? themeMode,
  }) async {
    final trimmedUsername = username.trim();
    final effectiveTheme =
        themeMode ?? ref.read(themeModeOverrideProvider) ?? 'system';
    final profile = PlayerProfile(
      userId: _uuid.v4(),
      username: trimmedUsername,
      avatarId: avatarId,
      skillLevel: skillLevel,
      position: (position == null || position.isEmpty) ? null : position,
      weeklyGoalSessions: weeklyGoalSessions,
      trainingGoals: List<String>.unmodifiable(trainingGoals),
      weaknesses: List<String>.unmodifiable(weaknesses),
      focusCategories: List<String>.unmodifiable(focusCategories),
      themeMode: effectiveTheme,
      createdAt: DateTime.now(),
    );
    await saveProfile(profile);
    return profile;
  }

  /// Updates editable fields on the existing profile (or creates one if absent).
  Future<PlayerProfile> updateProfile({
    required String username,
    required String avatarId,
    required String skillLevel,
    String? position,
    bool clearPosition = false,
    required int weeklyGoalSessions,
    required List<String> trainingGoals,
    List<String>? weaknesses,
    List<String>? focusCategories,
  }) async {
    final current = state.value;
    if (current == null) {
      return createProfile(
        username: username,
        avatarId: avatarId,
        skillLevel: skillLevel,
        position: clearPosition ? null : position,
        weeklyGoalSessions: weeklyGoalSessions,
        trainingGoals: trainingGoals,
        weaknesses: weaknesses ?? const [],
        focusCategories: focusCategories ?? const [],
      );
    }

    final updated = current.copyWith(
      username: username.trim(),
      avatarId: avatarId,
      skillLevel: skillLevel,
      position: position,
      clearPosition: clearPosition,
      weeklyGoalSessions: weeklyGoalSessions,
      trainingGoals: List<String>.unmodifiable(trainingGoals),
      weaknesses: List<String>.unmodifiable(weaknesses ?? current.weaknesses),
      focusCategories: List<String>.unmodifiable(
        focusCategories ?? current.focusCategories,
      ),
    );
    await saveProfile(updated);
    return updated;
  }

  /// Persists and applies a new theme mode (`'system'`, `'light'`, `'dark'`).
  Future<void> setThemeMode(String themeMode) async {
    if (!ProfileValidation.isValidThemeMode(themeMode)) {
      throw ArgumentError.value(themeMode, 'themeMode', 'Invalid theme mode');
    }
    ref.read(themeModeOverrideProvider.notifier).setOverride(themeMode);
    final repo = ref.read(profileRepositoryProvider);
    await repo.updateThemeMode(themeMode);
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(themeMode: themeMode));
    }
  }

  /// Persists and applies a new weekly training goal (`1..7`).
  Future<void> setWeeklyGoal(int weeklyGoalSessions) async {
    final error = ProfileValidation.validateWeeklyGoal(weeklyGoalSessions);
    if (error != null) {
      throw ArgumentError.value(
        weeklyGoalSessions,
        'weeklyGoalSessions',
        error,
      );
    }
    final repo = ref.read(profileRepositoryProvider);
    await repo.updateWeeklyGoal(weeklyGoalSessions);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(weeklyGoalSessions: weeklyGoalSessions),
      );
    }
  }

  /// Exports player profile and any DB tables as a formatted JSON string.
  Future<String> exportJson() async {
    final repo = ref.read(profileRepositoryProvider);
    final extraLoader = ref.read(extraExportDataProvider);
    final additionalData = extraLoader != null ? await extraLoader() : null;
    return repo.exportDataJson(additionalData: additionalData);
  }

  /// Wipes all user data and resets profile state back to `null`.
  Future<void> resetAllData() async {
    final extraReset = ref.read(onResetExtraDataProvider);
    if (extraReset != null) {
      await extraReset();
    }
    final repo = ref.read(profileRepositoryProvider);
    await repo.resetAllData();
    ref.read(themeModeOverrideProvider.notifier).setOverride(null);
    state = const AsyncData(null);
  }
}

/// Primary reactive provider for the player's profile.
final profileProvider = AsyncNotifierProvider<ProfileNotifier, PlayerProfile?>(
  ProfileNotifier.new,
);

/// Reactive Flutter [ThemeMode] derived from [profileProvider] and any
/// pre-onboarding override.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final override = ref.watch(themeModeOverrideProvider);
  final profileMode = ref.watch(profileProvider).value?.themeMode;
  final raw = override ?? profileMode ?? 'system';
  return switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// True once a [PlayerProfile] exists (onboarding completed).
final hasCompletedOnboardingProvider = Provider<bool>((ref) {
  return ref.watch(profileProvider).value != null;
});

/// Summary metrics displayed on [ProfileScreen].
///
/// Overridable by DB + Gamification integration during app wiring.
class PlayerProgressSummary {
  const PlayerProgressSummary({
    this.totalXp = 0,
    this.level = 1,
    this.rankTitle = 'Sealed',
    this.xpIntoLevel = 0,
    this.xpForNextLevel = 100,
    this.totalWorkouts = 0,
    this.totalMinutes = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.weeklyWorkoutsCompleted = 0,
  });

  final int totalXp;
  final int level;
  final String rankTitle;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final int totalWorkouts;
  final int totalMinutes;
  final int currentStreak;
  final int bestStreak;
  final int weeklyWorkoutsCompleted;

  double get levelProgress {
    if (xpForNextLevel <= 0) return 0;
    return (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);
  }
}

/// Provider for player level, rank, XP, and lifetime stats on ProfileScreen.
final playerProgressSummaryProvider = Provider<PlayerProgressSummary>((ref) {
  return const PlayerProgressSummary();
});

/// Metadata for an achievement badge displayed in [AchievementsScreen].
class AchievementItem {
  const AchievementItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.rewardXp = 50,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int rewardXp;
}

/// Default 17 achievements catalog matching PRD section 15.6.
/// Overridable once `ContentRepository` loads `assets/content/achievements.json`.
const List<AchievementItem> defaultAchievementsCatalog = [
  AchievementItem(
    id: 'first_step',
    title: 'First Step',
    description: 'Complete your very first workout session.',
    category: 'milestone',
    rewardXp: 50,
  ),
  AchievementItem(
    id: 'five_strong',
    title: 'Five Strong',
    description: 'Complete 5 total workout sessions.',
    category: 'milestone',
    rewardXp: 75,
  ),
  AchievementItem(
    id: 'ten_deep',
    title: 'Ten Deep',
    description: 'Complete 10 total workout sessions.',
    category: 'milestone',
    rewardXp: 100,
  ),
  AchievementItem(
    id: 'quarter_century',
    title: 'Quarter Century',
    description: 'Complete 25 total workout sessions.',
    category: 'milestone',
    rewardXp: 150,
  ),
  AchievementItem(
    id: 'fifty_club',
    title: 'Fifty Club',
    description: 'Complete 50 total workout sessions.',
    category: 'milestone',
    rewardXp: 250,
  ),
  AchievementItem(
    id: 'three_day_spark',
    title: 'Three-Day Spark',
    description: 'Build a 3-day training streak.',
    category: 'streak',
    rewardXp: 60,
  ),
  AchievementItem(
    id: 'week_warrior',
    title: 'Week Warrior',
    description: 'Maintain a 7-day training streak.',
    category: 'streak',
    rewardXp: 120,
  ),
  AchievementItem(
    id: 'two_week_lock',
    title: 'Two-Week Lock',
    description: 'Maintain a 14-day training streak.',
    category: 'streak',
    rewardXp: 200,
  ),
  AchievementItem(
    id: 'iron_month',
    title: 'Iron Month',
    description: 'Maintain a 30-day training streak.',
    category: 'streak',
    rewardXp: 350,
  ),
  AchievementItem(
    id: 'handle_specialist',
    title: 'Handle Specialist',
    description: 'Complete 5 ball handling workouts.',
    category: 'category',
    rewardXp: 80,
  ),
  AchievementItem(
    id: 'sharpshooter',
    title: 'Sharpshooter',
    description: 'Complete 5 shooting workouts.',
    category: 'category',
    rewardXp: 80,
  ),
  AchievementItem(
    id: 'rim_attacker',
    title: 'Rim Attacker',
    description: 'Complete 5 finishing workouts.',
    category: 'category',
    rewardXp: 80,
  ),
  AchievementItem(
    id: 'lockdown_defender',
    title: 'Lockdown Defender',
    description: 'Complete 5 defense workouts.',
    category: 'category',
    rewardXp: 80,
  ),
  AchievementItem(
    id: 'all_around_hooper',
    title: 'All-Around Hooper',
    description: 'Train in all 8 skill categories.',
    category: 'mastery',
    rewardXp: 150,
  ),
  AchievementItem(
    id: 'hundred_minutes',
    title: 'Century Clock',
    description: 'Log 100 total active training minutes.',
    category: 'volume',
    rewardXp: 100,
  ),
  AchievementItem(
    id: 'awakened_rank',
    title: 'Awakened',
    description: 'Reach Level 5 and unlock the Awakened rank.',
    category: 'rank',
    rewardXp: 125,
  ),
  AchievementItem(
    id: 'bankai_release',
    title: 'Bankai Release',
    description: 'Reach Level 20 and achieve the Bankai rank.',
    category: 'rank',
    rewardXp: 500,
  ),
];

/// Provider for the list of all achievements.
final achievementsCatalogProvider = Provider<List<AchievementItem>>((ref) {
  return defaultAchievementsCatalog;
});

/// Map of `achievementId -> unlockedAt` for unlocked achievements.
/// Overridable by DB integration.
final unlockedAchievementsProvider = Provider<Map<String, DateTime>>((ref) {
  return const {};
});
