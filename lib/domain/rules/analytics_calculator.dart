import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';
import 'package:bankai_basketball/domain/rules/streak_calculator.dart';

/// Pure Dart calculator for training analytics, category distribution,
/// activity grouping, and personal records.
///
/// Follows PRD section 17.1.
class AnalyticsCalculator {
  const AnalyticsCalculator({
    this.streakCalculator = const StreakCalculator(),
  });

  final StreakCalculator streakCalculator;

  /// Computes an [AnalyticsSummary] for [range] ending on [todayLocalDate].
  AnalyticsSummary calculate({
    required List<SessionAnalyticsRecord> sessions,
    required AnalyticsRange range,
    required String todayLocalDate,
    int? totalXpOverride,
  }) {
    final today = _parseUtcDate(todayLocalDate);
    final qualifyingAll = sessions.where((s) => s.isQualifying).toList();

    final streakInfo = streakCalculator.calculate(
      activeLocalDates: qualifyingAll.map((s) => s.localDate).toList(),
      todayLocalDate: todayLocalDate,
    );

    final rangeSessions = _filterByRange(
      sessions: sessions,
      range: range,
      today: today,
    );
    final qualifyingInRange = rangeSessions
        .where((s) => s.isQualifying)
        .toList();

    final totalWorkouts = qualifyingInRange.length;
    final totalActiveSeconds = rangeSessions
        .where((s) => s.status != 'abandoned')
        .fold<int>(0, (sum, s) => sum + math.max(0, s.activeSeconds));
    final totalActiveMinutes = totalActiveSeconds ~/ 60;
    final averageSessionSeconds = totalWorkouts > 0
        ? (qualifyingInRange.fold<int>(
                0,
                (sum, s) => sum + math.max(0, s.activeSeconds),
              ) ~/
              totalWorkouts)
        : 0;

    final drillsCompleted = rangeSessions
        .expand((s) => s.drillResults)
        .where((d) => d.isCompleted)
        .length;

    final activeDatesInRange = qualifyingInRange
        .map((s) => s.localDate)
        .toSet();
    final activeDays = activeDatesInRange.length;

    final trainingFrequency = _calculateFrequencyPerWeek(
      range: range,
      activeDays: activeDays,
      qualifyingDates: activeDatesInRange,
      today: today,
    );

    final dailyActiveSeconds = <String, int>{};
    for (final session in rangeSessions) {
      if (session.status == 'abandoned') continue;
      dailyActiveSeconds[session.localDate] =
          (dailyActiveSeconds[session.localDate] ?? 0) +
          math.max(0, session.activeSeconds);
    }

    final categoryDistribution = <String, int>{};
    for (final drill in rangeSessions.expand((s) => s.drillResults)) {
      if (!drill.isCompleted) continue;
      categoryDistribution[drill.category] =
          (categoryDistribution[drill.category] ?? 0) + 1;
    }

    final sessionXpSum = rangeSessions.fold<int>(
      0,
      (sum, s) => sum + math.max(0, s.xpEarned),
    );

    final personalRecords = computePersonalRecords(
      sessions: sessions,
      bestStreak: streakInfo.bestStreak,
    );

    return AnalyticsSummary(
      range: range,
      totalWorkouts: totalWorkouts,
      totalActiveSeconds: totalActiveSeconds,
      totalActiveMinutes: totalActiveMinutes,
      averageSessionSeconds: averageSessionSeconds,
      drillsCompleted: drillsCompleted,
      activeDays: activeDays,
      trainingFrequencyPerWeek: trainingFrequency,
      currentStreak: streakInfo.currentStreak,
      bestStreak: streakInfo.bestStreak,
      dailyActiveSeconds: dailyActiveSeconds,
      categoryDistribution: categoryDistribution,
      totalXp: totalXpOverride ?? sessionXpSum,
      personalRecords: personalRecords,
    );
  }

  /// Derives personal records from [sessions] and [bestStreak], omitting
  /// any record category for which valid data does not yet exist.
  List<PersonalRecordItem> computePersonalRecords({
    required List<SessionAnalyticsRecord> sessions,
    required int bestStreak,
  }) {
    final records = <PersonalRecordItem>[];

    PersonalRecordItem? bestReps;
    PersonalRecordItem? bestShootingPct;
    var bestShootingAttempts = 0;
    PersonalRecordItem? longestSession;

    for (final session in sessions) {
      if (session.status == 'abandoned') continue;

      if (session.isQualifying && session.activeSeconds > 0) {
        if (longestSession == null ||
            session.activeSeconds > longestSession.value) {
          longestSession = PersonalRecordItem(
            type: 'longest_session',
            label: 'Longest Session',
            value: session.activeSeconds.toDouble(),
            localDate: session.localDate,
          );
        }
      }

      for (final drill in session.drillResults) {
        if (!drill.isCompleted) continue;

        if (drill.tracking == 'reps' && drill.actualRepsTotal > 0) {
          if (bestReps == null || drill.actualRepsTotal > bestReps.value) {
            bestReps = PersonalRecordItem(
              type: 'best_reps',
              label: 'Best Reps',
              value: drill.actualRepsTotal.toDouble(),
              drillId: drill.drillId,
              drillName: drill.drillName,
              localDate: session.localDate,
            );
          }
        }

        if (drill.tracking == 'makes' &&
            drill.attempts >=
                GamificationConstants.minShootingAttemptsForRecord) {
          final pct = ((drill.makes / drill.attempts) * 100.0).clamp(
            0.0,
            100.0,
          );
          final isBetter =
              bestShootingPct == null ||
              pct > bestShootingPct.value ||
              (pct == bestShootingPct.value &&
                  drill.attempts > bestShootingAttempts);
          if (isBetter) {
            bestShootingPct = PersonalRecordItem(
              type: 'best_shooting_pct',
              label: 'Best Shooting %',
              value: pct,
              drillId: drill.drillId,
              drillName: drill.drillName,
              localDate: session.localDate,
            );
            bestShootingAttempts = drill.attempts;
          }
        }
      }
    }

    if (bestReps != null) records.add(bestReps);
    if (bestShootingPct != null) records.add(bestShootingPct);
    if (longestSession != null) records.add(longestSession);
    if (bestStreak > 0) {
      records.add(
        PersonalRecordItem(
          type: 'best_streak',
          label: 'Best Streak',
          value: bestStreak.toDouble(),
        ),
      );
    }

    return records;
  }

  List<SessionAnalyticsRecord> _filterByRange({
    required List<SessionAnalyticsRecord> sessions,
    required AnalyticsRange range,
    required DateTime? today,
  }) {
    if (range == AnalyticsRange.all || today == null) {
      return sessions;
    }

    final windowDays = range == AnalyticsRange.week ? 7 : 30;
    final startDate = today.subtract(Duration(days: windowDays - 1));

    return sessions.where((session) {
      final parsed = _parseUtcDate(session.localDate);
      if (parsed == null) return false;
      return !parsed.isBefore(startDate) && !parsed.isAfter(today);
    }).toList();
  }

  double _calculateFrequencyPerWeek({
    required AnalyticsRange range,
    required int activeDays,
    required Set<String> qualifyingDates,
    required DateTime? today,
  }) {
    if (activeDays == 0) return 0.0;
    switch (range) {
      case AnalyticsRange.week:
        return activeDays.toDouble();
      case AnalyticsRange.month:
        return activeDays / (30 / 7);
      case AnalyticsRange.all:
        if (today == null || qualifyingDates.isEmpty) {
          return activeDays.toDouble();
        }
        DateTime? earliest;
        for (final dateStr in qualifyingDates) {
          final parsed = _parseUtcDate(dateStr);
          if (parsed == null) continue;
          if (earliest == null || parsed.isBefore(earliest)) {
            earliest = parsed;
          }
        }
        if (earliest == null) return activeDays.toDouble();
        final spanDays = math.max(1, today.difference(earliest).inDays + 1);
        final weeks = math.max(1.0, spanDays / 7.0);
        return activeDays / weeks;
    }
  }

  DateTime? _parseUtcDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }
}
