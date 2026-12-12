import 'package:bankai_basketball/domain/models/workout_session_result.dart';

/// Breakdown of XP earned from a completed or partial workout session.
///
/// Mirrors PRD section 15.1–15.2 rules for display on [WorkoutSummaryScreen].
class XpBreakdownData {
  const XpBreakdownData({
    required this.drillXp,
    required this.completionBonus,
    required this.timeBonus,
    required this.streakBonus,
    required this.rawTotalXp,
    required this.awardedXp,
    this.wasDailyCapReached = false,
    this.dailyCapRemaining,
  });

  final int drillXp;
  final int completionBonus;
  final int timeBonus;
  final int streakBonus;
  final int rawTotalXp;
  final int awardedXp;
  final bool wasDailyCapReached;
  final int? dailyCapRemaining;

  /// Fallback calculation from [WorkoutSessionResult] when DB/gamification
  /// hooks are not attached (e.g. standalone runner preview).
  factory XpBreakdownData.fromSessionResult(WorkoutSessionResult session) {
    final completed = session.completedDrillsCount;
    final drillXp = completed * 10;
    final completionBonus = (!session.isPartial && completed > 0) ? 20 : 0;
    final timeBonus = (session.totalActiveSeconds ~/ 120).clamp(0, 15);
    const streakBonus = 0;
    final total = drillXp + completionBonus + timeBonus + streakBonus;

    return XpBreakdownData(
      drillXp: drillXp,
      completionBonus: completionBonus,
      timeBonus: timeBonus,
      streakBonus: streakBonus,
      rawTotalXp: total,
      awardedXp: total,
    );
  }
}

/// Level-up milestone achieved as a result of the completed session.
class LevelUpInfo {
  const LevelUpInfo({
    required this.previousLevel,
    required this.newLevel,
    required this.newRankTitle,
  });

  final int previousLevel;
  final int newLevel;
  final String newRankTitle;
}

/// Progress delta on an active daily or weekly challenge from this workout.
class ChallengeProgressUpdate {
  const ChallengeProgressUpdate({
    required this.challengeId,
    required this.title,
    required this.previousProgress,
    required this.newProgress,
    required this.target,
    required this.isCompleted,
    required this.rewardXp,
  });

  final String challengeId;
  final String title;
  final int previousProgress;
  final int newProgress;
  final int target;
  final bool isCompleted;
  final int rewardXp;

  double get progressFraction =>
      target <= 0 ? 0.0 : (newProgress / target).clamp(0.0, 1.0);
}

/// Achievement unlocked upon completing the workout session.
class UnlockedAchievementInfo {
  const UnlockedAchievementInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardXp,
  });

  final String id;
  final String title;
  final String description;
  final int rewardXp;
}

/// Gamification and progression payload attached to a finished workout summary.
///
/// Populated via [workoutCompleteHookProvider] once DB/gamification rules
/// evaluate the completed [WorkoutSessionResult].
class WorkoutSummaryExtras {
  const WorkoutSummaryExtras({
    required this.xpBreakdown,
    this.levelUp,
    this.challengeUpdates = const [],
    this.unlockedAchievements = const [],
  });

  final XpBreakdownData xpBreakdown;
  final LevelUpInfo? levelUp;
  final List<ChallengeProgressUpdate> challengeUpdates;
  final List<UnlockedAchievementInfo> unlockedAchievements;
}
