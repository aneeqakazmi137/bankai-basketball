/// Domain view-models for Progress & Analytics and Session Detail.
///
/// Follows PRD sections 11.9 and 17.
enum ProgressRange { week, month, all }

class DailyActivityCell {
  const DailyActivityCell({
    required this.date,
    required this.minutes,
    required this.sessions,
  });

  final DateTime date;
  final int minutes;
  final int sessions;
}

class CategoryDistributionItem {
  const CategoryDistributionItem({
    required this.category,
    required this.displayName,
    required this.minutes,
    required this.sessions,
    required this.percentage,
  });

  final String category;
  final String displayName;
  final int minutes;
  final int sessions;
  final double percentage;
}

/// Personal records card data. All fields are nullable so only real,
/// observed records are displayed (no fake metrics per PRD 17.2).
class PersonalRecordsData {
  const PersonalRecordsData({
    this.bestRepsInDrill,
    this.bestRepsDrillName,
    this.bestShootingPercentage,
    this.bestShootingMakesAttempts,
    this.longestSessionMinutes,
    this.longestSessionName,
    this.bestStreakDays,
  });

  final int? bestRepsInDrill;
  final String? bestRepsDrillName;
  final double? bestShootingPercentage;
  final String? bestShootingMakesAttempts;
  final int? longestSessionMinutes;
  final String? longestSessionName;
  final int? bestStreakDays;

  bool get hasAnyRecord =>
      bestRepsInDrill != null ||
      bestShootingPercentage != null ||
      longestSessionMinutes != null ||
      bestStreakDays != null;
}

class DrillLogSummary {
  const DrillLogSummary({
    required this.drillId,
    required this.drillName,
    required this.category,
    required this.isCompleted,
    required this.plannedSets,
    required this.actualSets,
    required this.actualTarget,
    required this.activeSeconds,
    this.makes,
    this.attempts,
  });

  final String drillId;
  final String drillName;
  final String category;
  final bool isCompleted;
  final int plannedSets;
  final int actualSets;
  final int actualTarget;
  final int activeSeconds;
  final int? makes;
  final int? attempts;

  double? get shootingPercentage =>
      (makes != null && attempts != null && attempts! > 0)
          ? (makes! / attempts!).clamp(0.0, 1.0)
          : null;
}

class WorkoutHistoryEntry {
  const WorkoutHistoryEntry({
    required this.sessionId,
    required this.workoutName,
    required this.category,
    required this.startedAt,
    required this.durationMinutes,
    required this.totalActiveSeconds,
    required this.xpEarned,
    required this.completedDrillsCount,
    required this.totalDrillsCount,
    this.isPartial = false,
    this.drills = const [],
  });

  final String sessionId;
  final String workoutName;
  final String category;
  final DateTime startedAt;
  final int durationMinutes;
  final int totalActiveSeconds;
  final int xpEarned;
  final int completedDrillsCount;
  final int totalDrillsCount;
  final bool isPartial;
  final List<DrillLogSummary> drills;
}

class ProgressAnalyticsData {
  const ProgressAnalyticsData({
    required this.range,
    required this.totalWorkouts,
    required this.totalMinutes,
    required this.totalXp,
    required this.currentStreakDays,
    required this.bestStreakDays,
    required this.barChartLabels,
    required this.barChartMinutes,
    required this.activityCalendar,
    required this.categoryDistribution,
    required this.personalRecords,
    required this.workoutHistory,
  });

  final ProgressRange range;
  final int totalWorkouts;
  final int totalMinutes;
  final int totalXp;
  final int currentStreakDays;
  final int bestStreakDays;
  final List<String> barChartLabels;
  final List<int> barChartMinutes;
  final List<DailyActivityCell> activityCalendar;
  final List<CategoryDistributionItem> categoryDistribution;
  final PersonalRecordsData personalRecords;
  final List<WorkoutHistoryEntry> workoutHistory;

  bool get isEmpty => totalWorkouts == 0 && workoutHistory.isEmpty;

  factory ProgressAnalyticsData.empty({
    ProgressRange range = ProgressRange.week,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final calendar = List<DailyActivityCell>.generate(35, (index) {
      final date = today.subtract(Duration(days: 34 - index));
      return DailyActivityCell(date: date, minutes: 0, sessions: 0);
    });

    final labels = switch (range) {
      ProgressRange.week => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      ProgressRange.month => const ['W1', 'W2', 'W3', 'W4'],
      ProgressRange.all => const ['M1', 'M2', 'M3', 'M4'],
    };

    return ProgressAnalyticsData(
      range: range,
      totalWorkouts: 0,
      totalMinutes: 0,
      totalXp: 0,
      currentStreakDays: 0,
      bestStreakDays: 0,
      barChartLabels: labels,
      barChartMinutes: List<int>.filled(labels.length, 0),
      activityCalendar: calendar,
      categoryDistribution: const [],
      personalRecords: const PersonalRecordsData(),
      workoutHistory: const [],
    );
  }
}
