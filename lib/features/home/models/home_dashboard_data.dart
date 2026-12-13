/// Domain view-models for the Home dashboard.
///
/// Follows PRD section 11.1 and provides clean contracts for DB/Gamification
/// integration.
class ActiveSessionSnapshot {
  const ActiveSessionSnapshot({
    required this.sessionId,
    required this.workoutId,
    required this.workoutName,
    required this.category,
    required this.currentDrillIndex,
    required this.totalDrills,
    required this.currentSet,
    required this.accumulatedActiveSeconds,
    required this.savedAt,
  });

  final String sessionId;
  final String workoutId;
  final String workoutName;
  final String category;
  final int currentDrillIndex;
  final int totalDrills;
  final int currentSet;
  final int accumulatedActiveSeconds;
  final DateTime savedAt;

  /// Returns true when the snapshot is older than 24 hours.
  bool isStaleAt(DateTime now) {
    return now.difference(savedAt) > const Duration(hours: 24);
  }

  String get formattedElapsed {
    final minutes = accumulatedActiveSeconds ~/ 60;
    final seconds = accumulatedActiveSeconds % 60;
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
}

class RecommendedWorkoutSummary {
  const RecommendedWorkoutSummary({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.drillsCount,
    required this.description,
  });

  final String id;
  final String title;
  final String category;
  final String difficulty;
  final int durationMinutes;
  final int drillsCount;
  final String description;
}

class HomeChallengePreview {
  const HomeChallengePreview({
    required this.id,
    required this.typeLabel,
    required this.title,
    required this.description,
    required this.currentValue,
    required this.targetValue,
    required this.rewardXp,
  });

  final String id;
  final String typeLabel;
  final String title;
  final String description;
  final int currentValue;
  final int targetValue;
  final int rewardXp;

  double get progressFraction =>
      targetValue <= 0 ? 0.0 : (currentValue / targetValue).clamp(0.0, 1.0);
}

class HomeSessionPreview {
  const HomeSessionPreview({
    required this.id,
    required this.title,
    required this.category,
    required this.completedAt,
    required this.durationMinutes,
    required this.drillsCompleted,
    required this.xpEarned,
    this.isPartial = false,
  });

  final String id;
  final String title;
  final String category;
  final DateTime completedAt;
  final int durationMinutes;
  final int drillsCompleted;
  final int xpEarned;
  final bool isPartial;
}

class HomeDashboardData {
  const HomeDashboardData({
    required this.playerName,
    required this.avatarId,
    required this.level,
    required this.rankTitle,
    required this.currentLevelXp,
    required this.xpToNextLevel,
    required this.totalXp,
    required this.currentStreakDays,
    required this.weeklySessionsCompleted,
    required this.weeklyGoalSessions,
    required this.weeklyMinutesByDay,
    required this.todayIndex,
    this.todayWorkout,
    this.activeChallenge,
    this.recentSessions = const [],
    this.trainingPriorities = const [],
    this.position,
  });

  final String playerName;

  /// Skill labels the personalized plan puts first (empty without a plan).
  final List<String> trainingPriorities;

  /// Stored position code (`PG`..`C`) or null.
  final String? position;
  final int avatarId;
  final int level;
  final String rankTitle;
  final int currentLevelXp;
  final int xpToNextLevel;
  final int totalXp;
  final int currentStreakDays;
  final int weeklySessionsCompleted;
  final int weeklyGoalSessions;
  final List<int> weeklyMinutesByDay;
  final int todayIndex;
  final RecommendedWorkoutSummary? todayWorkout;
  final HomeChallengePreview? activeChallenge;
  final List<HomeSessionPreview> recentSessions;

  double get levelProgressFraction => xpToNextLevel <= 0
      ? 0.0
      : (currentLevelXp / xpToNextLevel).clamp(0.0, 1.0);

  int get totalWeeklyMinutes =>
      weeklyMinutesByDay.fold<int>(0, (sum, m) => sum + m);

  bool get isNewUser =>
      totalXp == 0 && recentSessions.isEmpty && weeklySessionsCompleted == 0;

  factory HomeDashboardData.empty({
    String playerName = 'Hooper',
    int weeklyGoalSessions = 3,
    int todayIndex = 0,
    RecommendedWorkoutSummary? todayWorkout,
    HomeChallengePreview? activeChallenge,
  }) {
    return HomeDashboardData(
      playerName: playerName,
      avatarId: 0,
      level: 1,
      rankTitle: 'Sealed',
      currentLevelXp: 0,
      xpToNextLevel: 100,
      totalXp: 0,
      currentStreakDays: 0,
      weeklySessionsCompleted: 0,
      weeklyGoalSessions: weeklyGoalSessions,
      weeklyMinutesByDay: const [0, 0, 0, 0, 0, 0, 0],
      todayIndex: todayIndex.clamp(0, 6),
      todayWorkout:
          todayWorkout ??
          const RecommendedWorkoutSummary(
            id: 'handle_foundations',
            title: 'Handle Foundations',
            category: 'Ball Handling',
            difficulty: 'Beginner',
            durationMinutes: 20,
            drillsCount: 4,
            description:
                'Build tight ball control, hand speed, and low stance endurance.',
          ),
      activeChallenge:
          activeChallenge ??
          const HomeChallengePreview(
            id: 'daily_show_up',
            typeLabel: 'DAILY CHALLENGE',
            title: 'Show Up',
            description: 'Complete 1 workout session today.',
            currentValue: 0,
            targetValue: 1,
            rewardXp: 30,
          ),
      recentSessions: const [],
    );
  }
}
