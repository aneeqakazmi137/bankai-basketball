import 'package:bankai_basketball/core/constants/gamification_constants.dart';
import 'package:bankai_basketball/domain/models/gamification_models.dart';

/// Pure Dart scheduler that deterministically picks daily and weekly
/// challenge instances for the current local period.
///
/// Follows PRD sections 16.2 and 16.3.
class ChallengeScheduler {
  const ChallengeScheduler();

  /// Returns newly needed [ChallengeInstanceSpec] items for the current day
  /// and Monday-to-Sunday week that do not yet exist in [existingInstances].
  List<ChallengeInstanceSpec> ensureCurrent({
    required DateTime now,
    required List<ChallengeTemplateSpec> templates,
    required List<ChallengeInstanceSpec> existingInstances,
    required List<SessionAnalyticsRecord> recentSessions,
    String? yesterdayDailyTemplateId,
  }) {
    final toCreate = <ChallengeInstanceSpec>[];
    final today = DateTime.utc(now.year, now.month, now.day);
    final dateKey = formatDateKey(today);
    final yesterdayKey = formatDateKey(
      today.subtract(const Duration(days: 1)),
    );
    final weekKey = formatWeekKey(today);
    final bounds = weekBounds(today);

    final hasDaily = existingInstances.any(
      (c) =>
          c.period == GamificationConstants.periodDaily &&
          c.periodKey == dateKey,
    );

    if (!hasDaily) {
      final dailyTemplates = templates
          .where((t) => t.period == GamificationConstants.periodDaily)
          .toList();
      if (dailyTemplates.isNotEmpty) {
        final priorTemplateId =
            yesterdayDailyTemplateId ??
            _findTemplateIdForPeriod(
              existingInstances: existingInstances,
              period: GamificationConstants.periodDaily,
              periodKey: yesterdayKey,
            );
        final picked = pickDailyTemplate(
          dateKey: dateKey,
          dailyTemplates: dailyTemplates,
          yesterdayTemplateId: priorTemplateId,
        );
        toCreate.add(
          ChallengeInstanceSpec(
            id: '${picked.id}_$dateKey',
            templateId: picked.id,
            period: GamificationConstants.periodDaily,
            periodKey: dateKey,
            startDate: dateKey,
            endDate: dateKey,
            metric: picked.metric,
            target: picked.target,
            rewardXp: picked.rewardXp,
          ),
        );
      }
    }

    final existingWeekly = existingInstances
        .where(
          (c) =>
              c.period == GamificationConstants.periodWeekly &&
              c.periodKey == weekKey,
        )
        .toList();

    final weeklyTemplates = templates
        .where((t) => t.period == GamificationConstants.periodWeekly)
        .toList();

    final hasVolumeWeekly = existingWeekly.any(
      (c) => c.metric != GamificationConstants.metricCategoryDrills,
    );

    if (!hasVolumeWeekly) {
      final volumeTemplates = weeklyTemplates
          .where((t) => t.metric != GamificationConstants.metricCategoryDrills)
          .toList();
      if (volumeTemplates.isNotEmpty) {
        final index = deterministicHash(weekKey) % volumeTemplates.length;
        final picked = volumeTemplates[index];
        if (!existingWeekly.any((c) => c.templateId == picked.id)) {
          toCreate.add(
            ChallengeInstanceSpec(
              id: '${picked.id}_$weekKey',
              templateId: picked.id,
              period: GamificationConstants.periodWeekly,
              periodKey: weekKey,
              startDate: bounds.startDate,
              endDate: bounds.endDate,
              metric: picked.metric,
              target: picked.target,
              rewardXp: picked.rewardXp,
            ),
          );
        }
      }
    }

    final hasCategoryWeekly = existingWeekly.any(
      (c) => c.metric == GamificationConstants.metricCategoryDrills,
    );

    if (!hasCategoryWeekly) {
      final categoryTemplates = weeklyTemplates
          .where((t) => t.metric == GamificationConstants.metricCategoryDrills)
          .toList();
      if (categoryTemplates.isNotEmpty) {
        final picked = categoryTemplates.first;
        if (!existingWeekly.any((c) => c.templateId == picked.id)) {
          final leastCategory = pickLeastTrainedCategory(
            today: today,
            recentSessions: recentSessions,
          );
          toCreate.add(
            ChallengeInstanceSpec(
              id: '${picked.id}_$weekKey',
              templateId: picked.id,
              period: GamificationConstants.periodWeekly,
              periodKey: weekKey,
              startDate: bounds.startDate,
              endDate: bounds.endDate,
              metric: picked.metric,
              category: leastCategory,
              target: picked.target,
              rewardXp: picked.rewardXp,
            ),
          );
        }
      }
    }

    return toCreate;
  }

  /// Deterministically picks a daily template by hashing [dateKey], avoiding
  /// [yesterdayTemplateId] when more than one daily template is available.
  ChallengeTemplateSpec pickDailyTemplate({
    required String dateKey,
    required List<ChallengeTemplateSpec> dailyTemplates,
    String? yesterdayTemplateId,
  }) {
    var index = deterministicHash(dateKey) % dailyTemplates.length;
    if (dailyTemplates.length > 1 &&
        yesterdayTemplateId != null &&
        dailyTemplates[index].id == yesterdayTemplateId) {
      index = (index + 1) % dailyTemplates.length;
    }
    return dailyTemplates[index];
  }

  /// Finds the category with the fewest completed drills in the last 14 days,
  /// breaking ties by canonical [GamificationConstants.allCategories] order.
  String pickLeastTrainedCategory({
    required DateTime today,
    required List<SessionAnalyticsRecord> recentSessions,
    List<String> categories = GamificationConstants.allCategories,
  }) {
    final normalizedToday = DateTime.utc(today.year, today.month, today.day);
    final counts = <String, int>{
      for (final category in categories) category: 0,
    };

    for (final session in recentSessions) {
      final sessionDate = _parseUtcDate(session.localDate);
      if (sessionDate == null) continue;
      final ageDays = normalizedToday.difference(sessionDate).inDays;
      if (ageDays < 0 ||
          ageDays >= GamificationConstants.weeklyCategoryLookbackDays) {
        continue;
      }
      for (final drill in session.drillResults) {
        if (!drill.isCompleted) continue;
        if (counts.containsKey(drill.category)) {
          counts[drill.category] = (counts[drill.category] ?? 0) + 1;
        }
      }
    }

    var selected = categories.first;
    var minCount = counts[selected] ?? 0;
    for (final category in categories) {
      final count = counts[category] ?? 0;
      if (count < minCount) {
        minCount = count;
        selected = category;
      }
    }
    return selected;
  }

  /// Formats a date as `YYYY-MM-DD`.
  String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats an ISO-8601 Monday-to-Sunday week key as `YYYY-Www`.
  String formatWeekKey(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day);
    final thursday = utcDate.add(
      Duration(days: DateTime.thursday - utcDate.weekday),
    );
    final jan1 = DateTime.utc(thursday.year, 1, 1);
    final dayOfYear = thursday.difference(jan1).inDays + 1;
    final weekNumber = ((dayOfYear - 1) ~/ 7) + 1;
    final weekPadded = weekNumber.toString().padLeft(2, '0');
    return '${thursday.year}-W$weekPadded';
  }

  /// Returns Monday (`startDate`) and Sunday (`endDate`) of [date]'s week.
  ({String startDate, String endDate}) weekBounds(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day);
    final monday = utcDate.subtract(Duration(days: utcDate.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return (
      startDate: formatDateKey(monday),
      endDate: formatDateKey(sunday),
    );
  }

  /// Stable FNV-1a 32-bit hash returning a non-negative integer.
  int deterministicHash(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  String? _findTemplateIdForPeriod({
    required List<ChallengeInstanceSpec> existingInstances,
    required String period,
    required String periodKey,
  }) {
    for (final instance in existingInstances) {
      if (instance.period == period && instance.periodKey == periodKey) {
        return instance.templateId;
      }
    }
    return null;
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
