import 'dart:math' as math;

import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart calculator for current and best training streaks with rest-day
/// tolerance R = 1.
///
/// Follows PRD section 15.5.
class StreakCalculator {
  const StreakCalculator();

  static const int _maxAllowedGapDays =
      GamificationConstants.restDayTolerance + 1;

  StreakInfo calculate({
    required List<String> activeLocalDates,
    required String todayLocalDate,
  }) {
    final today = _parseUtcDate(todayLocalDate);
    if (today == null) {
      return const StreakInfo(
        currentStreak: 0,
        bestStreak: 0,
        isActiveToday: false,
        distinctActiveDates: [],
      );
    }

    final uniqueDates = <DateTime>{};
    for (final raw in activeLocalDates) {
      final parsed = _parseUtcDate(raw);
      if (parsed != null && !parsed.isAfter(today)) {
        uniqueDates.add(parsed);
      }
    }

    if (uniqueDates.isEmpty) {
      return const StreakInfo(
        currentStreak: 0,
        bestStreak: 0,
        isActiveToday: false,
        distinctActiveDates: [],
      );
    }

    final sortedDesc = uniqueDates.toList()..sort((a, b) => b.compareTo(a));
    final formattedDates = sortedDesc.map(_formatUtcDate).toList();
    final isActiveToday = sortedDesc.first == today;

    final daysSinceLastActive = today.difference(sortedDesc.first).inDays;
    var currentStreak = 0;
    if (daysSinceLastActive <= _maxAllowedGapDays) {
      currentStreak = 1;
      for (var i = 1; i < sortedDesc.length; i++) {
        final gap = sortedDesc[i - 1].difference(sortedDesc[i]).inDays;
        if (gap <= _maxAllowedGapDays) {
          currentStreak++;
        } else {
          break;
        }
      }
    }

    var bestStreak = 1;
    var running = 1;
    for (var i = 1; i < sortedDesc.length; i++) {
      final gap = sortedDesc[i - 1].difference(sortedDesc[i]).inDays;
      if (gap <= _maxAllowedGapDays) {
        running++;
        bestStreak = math.max(bestStreak, running);
      } else {
        running = 1;
      }
    }

    return StreakInfo(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      isActiveToday: isActiveToday,
      distinctActiveDates: formattedDates,
    );
  }

  DateTime? _parseUtcDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  String _formatUtcDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
