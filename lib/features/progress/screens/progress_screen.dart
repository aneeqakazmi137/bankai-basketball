import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';
import 'package:bankai_basketball/features/progress/providers/progress_providers.dart';
import 'package:bankai_basketball/features/progress/screens/session_detail_screen.dart';
import 'package:bankai_basketball/features/progress/widgets/activity_calendar_grid.dart';
import 'package:bankai_basketball/features/progress/widgets/minutes_bar_chart.dart';
import 'package:bankai_basketball/features/progress/widgets/progress_empty_state.dart';

/// Progress & Analytics tab screen for BANKAI BASKETBALL.
///
/// Follows PRD sections 11.9 and 17.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(progressRangeProvider);
    final analyticsAsync = ref.watch(progressAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.progressTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.md,
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.sm,
                  ),
                  child: _RangeSelector(
                    selected: range,
                    onChanged: (next) =>
                        ref.read(progressRangeProvider.notifier).setRange(next),
                  ),
                ),
                Expanded(
                  child: analyticsAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.marigold,
                      ),
                    ),
                    error: (error, _) => BankaiEmptyState(
                      icon: Icons.error_outline,
                      title: AppStrings.errorGeneric,
                      description: error.toString(),
                      actionLabel: AppStrings.retry,
                      onAction: () => ref.invalidate(progressAnalyticsProvider),
                    ),
                    data: (data) {
                      if (data.isEmpty) {
                        return ProgressEmptyState(
                          onStartTraining: () => context.go('/train'),
                        );
                      }

                      return RefreshIndicator(
                        color: AppColors.marigold,
                        onRefresh: () => ref
                            .read(progressAnalyticsProvider.notifier)
                            .refresh(),
                        child: ListView(
                          padding: AppSpacing.screenPadding,
                          children: [
                            _SummaryTotalsRow(data: data),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                            _StreaksRow(data: data),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                            _MinutesChartSection(data: data),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                            _ActivityCalendarSection(data: data),
                            if (data.categoryDistribution.isNotEmpty) ...[
                              const SizedBox(
                                height: AppSpacing.sectionGapVertical,
                              ),
                              _CategoryDistributionSection(
                                items: data.categoryDistribution,
                              ),
                            ],
                            if (data.personalRecords.hasAnyRecord) ...[
                              const SizedBox(
                                height: AppSpacing.sectionGapVertical,
                              ),
                              _PersonalRecordsSection(
                                records: data.personalRecords,
                              ),
                            ],
                            if (data.workoutHistory.isNotEmpty) ...[
                              const SizedBox(
                                height: AppSpacing.sectionGapVertical,
                              ),
                              _WorkoutHistorySection(
                                entries: data.workoutHistory,
                                onTapEntry: (entry) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => SessionDetailScreen(
                                        sessionId: entry.sessionId,
                                        initialEntry: entry,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                            const SizedBox(
                              height: AppSpacing.xxl + AppSpacing.lg,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.selected, required this.onChanged});

  final ProgressRange selected;
  final ValueChanged<ProgressRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RangeTab(
          label: 'Week',
          isSelected: selected == ProgressRange.week,
          onTap: () => onChanged(ProgressRange.week),
        ),
        _RangeTab(
          label: 'Month',
          isSelected: selected == ProgressRange.month,
          onTap: () => onChanged(ProgressRange.month),
        ),
        _RangeTab(
          label: 'All',
          isSelected: selected == ProgressRange.all,
          onTap: () => onChanged(ProgressRange.all),
        ),
      ],
    );
  }
}

class _RangeTab extends StatelessWidget {
  const _RangeTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final idleColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.only(top: 4, bottom: 9),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? accentColor : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label.toUpperCase(),
            style: AppTypography.titleSmall.copyWith(
              color: isSelected ? accentColor : idleColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Three stat readings on one board, split by chalk hairlines.
class _SummaryTotalsRow extends StatelessWidget {
  const _SummaryTotalsRow({required this.data});

  final ProgressAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    return BankaiCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _BoardStat(
                value: '${data.totalWorkouts}',
                label: AppStrings.statWorkouts,
                icon: Icons.fitness_center,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: _BoardStat(
                value: '${data.totalMinutes}',
                label: AppStrings.statMinutes,
                unit: 'MIN',
                icon: Icons.timer_outlined,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: _BoardStat(
                value: '${data.totalXp}',
                label: AppStrings.statTotalXp,
                icon: Icons.bolt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreaksRow extends StatelessWidget {
  const _StreaksRow({required this.data});

  final ProgressAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    return BankaiCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _BoardStat(
                value: '${data.currentStreakDays}',
                unit: 'DAYS',
                label: 'Current Streak',
                icon: Icons.local_fire_department,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: _BoardStat(
                value: '${data.bestStreakDays}',
                unit: 'DAYS',
                label: 'Best Streak',
                icon: Icons.emoji_events_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardStat extends StatelessWidget {
  const _BoardStat({
    required this.value,
    required this.label,
    required this.icon,
    this.unit,
  });

  final String value;
  final String label;
  final IconData icon;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                    letterSpacing: 0.7,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 13, color: AppColors.marigold),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppTypography.statNumber.copyWith(fontSize: 28),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 3),
                Text(
                  unit!,
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return VerticalDivider(
      width: 1,
      thickness: 1,
      color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
    );
  }
}

class _MinutesChartSection extends StatelessWidget {
  const _MinutesChartSection({required this.data});

  final ProgressAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final title = switch (data.range) {
      ProgressRange.week => 'WEEKLY MINUTES',
      ProgressRange.month => 'MONTHLY MINUTES',
      ProgressRange.all => 'TRAINING MINUTES',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BankaiSectionHeader(title: title, icon: Icons.bar_chart),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MinutesBarChart(
            labels: data.barChartLabels,
            minutes: data.barChartMinutes,
          ),
        ),
      ],
    );
  }
}

class _ActivityCalendarSection extends StatelessWidget {
  const _ActivityCalendarSection({required this.data});

  final ProgressAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: '35-DAY ACTIVITY',
          icon: Icons.grid_view_rounded,
        ),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ActivityCalendarGrid(cells: data.activityCalendar),
        ),
      ],
    );
  }
}

class _CategoryDistributionSection extends StatelessWidget {
  const _CategoryDistributionSection({required this.items});

  final List<CategoryDistributionItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final barColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: 'CATEGORY DISTRIBUTION',
          icon: Icons.pie_chart_outline,
        ),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final pct = (item.percentage * 100).round();
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? AppSpacing.md : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.displayName,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${item.minutes} min • $pct%',
                          style: AppTypography.chipLabel.copyWith(
                            color: secondaryText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    BankaiProgressBar(
                      progress: item.percentage,
                      progressColor: barColor,
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

/// Personal Records card — renders ONLY records with real data (PRD 17.2).
class _PersonalRecordsSection extends StatelessWidget {
  const _PersonalRecordsSection({required this.records});

  final PersonalRecordsData records;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    final rows = <Widget>[];
    if (records.bestRepsInDrill != null) {
      rows.add(
        _RecordRow(
          icon: Icons.repeat,
          label: 'Best Drill Reps',
          value: '${records.bestRepsInDrill} reps',
          subtitle: records.bestRepsDrillName,
          accentColor: accentColor,
          secondaryText: secondaryText,
        ),
      );
    }
    if (records.bestShootingPercentage != null) {
      final pct = (records.bestShootingPercentage! * 100).round();
      rows.add(
        _RecordRow(
          icon: Icons.gps_fixed,
          label: 'Best Shooting %',
          value: '$pct%',
          subtitle: records.bestShootingMakesAttempts,
          accentColor: accentColor,
          secondaryText: secondaryText,
        ),
      );
    }
    if (records.longestSessionMinutes != null) {
      rows.add(
        _RecordRow(
          icon: Icons.timer,
          label: 'Longest Session',
          value: '${records.longestSessionMinutes} min',
          subtitle: records.longestSessionName,
          accentColor: accentColor,
          secondaryText: secondaryText,
        ),
      );
    }
    if (records.bestStreakDays != null) {
      rows.add(
        _RecordRow(
          icon: Icons.local_fire_department,
          label: 'Best Streak',
          value: '${records.bestStreakDays} days',
          accentColor: accentColor,
          secondaryText: secondaryText,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: 'PERSONAL RECORDS',
          icon: Icons.military_tech_outlined,
        ),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: List.generate(rows.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < rows.length - 1 ? AppSpacing.md : 0,
                ),
                child: rows[index],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.secondaryText,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color accentColor;
  final Color secondaryText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.marigold),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppTypography.bodySmall.copyWith(color: secondaryText),
                ),
            ],
          ),
        ),
        Text(
          value,
          style: AppTypography.titleMedium.copyWith(
            color: accentColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _WorkoutHistorySection extends StatelessWidget {
  const _WorkoutHistorySection({
    required this.entries,
    required this.onTapEntry,
  });

  final List<WorkoutHistoryEntry> entries;
  final ValueChanged<WorkoutHistoryEntry> onTapEntry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: 'WORKOUT HISTORY',
          icon: Icons.history,
        ),
        BankaiCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(entries.length, (index) {
              final entry = entries[index];
              final isLast = index == entries.length - 1;
              return Column(
                children: [
                  InkWell(
                    onTap: () => onTapEntry(entry),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${DateFormat('MMM').format(entry.startedAt).toUpperCase()} ${DateFormat('d').format(entry.startedAt)}',
                                style: AppTypography.chipLabel.copyWith(
                                  color: secondaryText,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                '${entry.durationMinutes}',
                                style: AppTypography.statNumber.copyWith(
                                  color: accentColor,
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        entry.workoutName,
                                        style: AppTypography.titleSmall
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (entry.isPartial) ...[
                                      const SizedBox(width: AppSpacing.xs),
                                      const BankaiChip(
                                        label: 'PARTIAL',
                                        variant: BankaiChipVariant.outline,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${entry.completedDrillsCount}/${entry.totalDrillsCount} drills • ${entry.durationMinutes} min',
                                  style: AppTypography.chipLabel.copyWith(
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '+${entry.xpEarned} XP',
                            style: AppTypography.titleSmall.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: isDark
                          ? AppColors.courtLineDark
                          : AppColors.courtLineLight,
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
