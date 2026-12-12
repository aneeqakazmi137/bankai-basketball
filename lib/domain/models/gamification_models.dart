import 'package:bankai_basketball/core/constants/gamification_constants.dart';

/// Breakdown of XP earned from a workout session.
class XpBreakdown {
  const XpBreakdown({
    required this.drillXp,
    required this.completionBonus,
    required this.timeBonus,
    required this.streakBonus,
    required this.rawTotal,
    required this.awardedTotal,
    required this.wasCapped,
    required this.remainingDailyCapAfter,
  });

  final int drillXp;
  final int completionBonus;
  final int timeBonus;
  final int streakBonus;
  final int rawTotal;
  final int awardedTotal;
  final bool wasCapped;
  final int remainingDailyCapAfter;
}

/// Derived level, rank, and progress information from total XP.
class LevelInfo {
  const LevelInfo({
    required this.totalXp,
    required this.level,
    required this.rankTitle,
    required this.currentLevelMinXp,
    required this.nextLevelMinXp,
    required this.xpIntoCurrentLevel,
    required this.xpRequiredForNextLevel,
    required this.progressFraction,
  });

  final int totalXp;
  final int level;
  final String rankTitle;
  final int currentLevelMinXp;
  final int nextLevelMinXp;
  final int xpIntoCurrentLevel;
  final int xpRequiredForNextLevel;
  final double progressFraction;
}

/// Derived current and best streak information from active local dates.
class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.bestStreak,
    required this.isActiveToday,
    required this.distinctActiveDates,
  });

  final int currentStreak;
  final int bestStreak;
  final bool isActiveToday;
  final List<String> distinctActiveDates;
}

/// Aggregated statistics used to evaluate achievement unlocks.
class AchievementStats {
  const AchievementStats({
    required this.qualifyingWorkoutsCount,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalActiveMinutes,
    required this.categoryDrillCounts,
    required this.currentLevel,
    required this.completedChallengesCount,
    required this.personalRecordsBrokenCount,
    this.allCategories = GamificationConstants.allCategories,
  });

  final int qualifyingWorkoutsCount;
  final int currentStreak;
  final int bestStreak;
  final int totalActiveMinutes;
  final Map<String, int> categoryDrillCounts;
  final int currentLevel;
  final int completedChallengesCount;
  final int personalRecordsBrokenCount;
  final List<String> allCategories;
}

/// Pure Dart specification of a challenge template from challenge_templates.json.
class ChallengeTemplateSpec {
  const ChallengeTemplateSpec({
    required this.id,
    required this.period,
    required this.name,
    required this.metric,
    required this.target,
    required this.rewardXp,
  });

  final String id;
  final String period;
  final String name;
  final String metric;
  final int target;
  final int rewardXp;
}

/// Pure Dart representation of a scheduled or active challenge instance.
class ChallengeInstanceSpec {
  const ChallengeInstanceSpec({
    required this.id,
    required this.templateId,
    required this.period,
    required this.periodKey,
    required this.startDate,
    required this.endDate,
    required this.metric,
    required this.target,
    required this.rewardXp,
    this.category,
    this.completedAt,
  });

  final String id;
  final String templateId;
  final String period;
  final String periodKey;
  final String startDate;
  final String endDate;
  final String metric;
  final String? category;
  final int target;
  final int rewardXp;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  ChallengeInstanceSpec copyWith({
    String? id,
    String? templateId,
    String? period,
    String? periodKey,
    String? startDate,
    String? endDate,
    String? metric,
    String? category,
    int? target,
    int? rewardXp,
    DateTime? completedAt,
  }) {
    return ChallengeInstanceSpec(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      period: period ?? this.period,
      periodKey: periodKey ?? this.periodKey,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      metric: metric ?? this.metric,
      category: category ?? this.category,
      target: target ?? this.target,
      rewardXp: rewardXp ?? this.rewardXp,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

/// Result of evaluating a challenge instance against session history.
class ChallengeProgressResult {
  const ChallengeProgressResult({
    required this.challengeId,
    required this.currentProgress,
    required this.target,
    required this.isCompleted,
    required this.newlyCompleted,
    required this.progressFraction,
  });

  final String challengeId;
  final int currentProgress;
  final int target;
  final bool isCompleted;
  final bool newlyCompleted;
  final double progressFraction;
}

/// Pure Dart drill execution record for challenge and analytics evaluation.
class DrillAnalyticsRecord {
  const DrillAnalyticsRecord({
    required this.drillId,
    required this.drillName,
    required this.category,
    required this.status,
    required this.activeSeconds,
    this.tracking = 'none',
    this.actualRepsTotal = 0,
    this.makes = 0,
    this.attempts = 0,
  });

  final String drillId;
  final String drillName;
  final String category;
  final String status; // 'completed' or 'skipped'
  final int activeSeconds;
  final String tracking; // 'none', 'reps', 'makes'
  final int actualRepsTotal;
  final int makes;
  final int attempts;

  bool get isCompleted => status == 'completed';
}

/// Pure Dart session record for challenge and analytics evaluation.
class SessionAnalyticsRecord {
  const SessionAnalyticsRecord({
    required this.id,
    required this.localDate,
    required this.status,
    required this.activeSeconds,
    required this.drillsCompleted,
    required this.xpEarned,
    required this.drillResults,
  });

  final String id;
  final String localDate; // YYYY-MM-DD
  final String status; // 'completed', 'partial', 'abandoned'
  final int activeSeconds;
  final int drillsCompleted;
  final int xpEarned;
  final List<DrillAnalyticsRecord> drillResults;

  bool get isQualifying =>
      status == 'completed' || (status == 'partial' && drillsCompleted > 0);
}

/// Time range filter for progress analytics.
enum AnalyticsRange { week, month, all }

/// Individual personal record item derived from session history.
class PersonalRecordItem {
  const PersonalRecordItem({
    required this.type,
    required this.label,
    required this.value,
    this.drillId,
    this.drillName,
    this.localDate,
  });

  final String type;
  final String label;
  final double value;
  final String? drillId;
  final String? drillName;
  final String? localDate;
}

/// Aggregated analytics summary for a selected time range.
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.range,
    required this.totalWorkouts,
    required this.totalActiveSeconds,
    required this.totalActiveMinutes,
    required this.averageSessionSeconds,
    required this.drillsCompleted,
    required this.activeDays,
    required this.trainingFrequencyPerWeek,
    required this.currentStreak,
    required this.bestStreak,
    required this.dailyActiveSeconds,
    required this.categoryDistribution,
    required this.totalXp,
    required this.personalRecords,
  });

  final AnalyticsRange range;
  final int totalWorkouts;
  final int totalActiveSeconds;
  final int totalActiveMinutes;
  final int averageSessionSeconds;
  final int drillsCompleted;
  final int activeDays;
  final double trainingFrequencyPerWeek;
  final int currentStreak;
  final int bestStreak;
  final Map<String, int> dailyActiveSeconds;
  final Map<String, int> categoryDistribution;
  final int totalXp;
  final List<PersonalRecordItem> personalRecords;
}
