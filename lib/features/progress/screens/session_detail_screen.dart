import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';
import 'package:bankai_basketball/features/progress/providers/progress_providers.dart';

/// Detailed breakdown of a completed or partial workout session.
///
/// Follows PRD section 11.9.
class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({
    required this.sessionId,
    this.initialEntry,
    super.key,
  });

  final String sessionId;
  final WorkoutHistoryEntry? initialEntry;

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = initialEntry ?? ref.watch(sessionDetailProvider(sessionId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Details')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: entry == null
                ? const BankaiEmptyState(
                    icon: Icons.history,
                    title: 'Session not found',
                    description: 'This workout session could not be loaded.',
                  )
                : ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      BankaiHeroCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.isPartial
                                  ? 'PARTIAL SESSION'
                                  : 'COMPLETED SESSION',
                              style: AppTypography.chipLabel.copyWith(
                                color: entry.isPartial
                                    ? AppColors.marigold
                                    : AppColors.successBright,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.3,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              entry.workoutName,
                              style: AppTypography.headline.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontSize: 31,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              DateFormat(
                                'EEEE, MMM d • h:mm a',
                              ).format(entry.startedAt),
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.72,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.sm,
                              ),
                              decoration: const BoxDecoration(
                                border: Border.symmetric(
                                  horizontal: BorderSide(
                                    color: AppColors.courtLineDark,
                                  ),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _SessionStat(
                                    value: '+${entry.xpEarned}',
                                    label: 'XP EARNED',
                                    highlight: true,
                                  ),
                                  const _SessionStatDivider(),
                                  _SessionStat(
                                    value: _formatDuration(
                                      entry.totalActiveSeconds,
                                    ),
                                    label: 'ACTIVE TIME',
                                  ),
                                  const _SessionStatDivider(),
                                  _SessionStat(
                                    value:
                                        '${entry.completedDrillsCount}/${entry.totalDrillsCount}',
                                    label: 'DRILLS CLEARED',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              entry.category.toUpperCase(),
                              style: AppTypography.chipLabel.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.6,
                                ),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      const BankaiSectionHeader(
                        title: 'DRILL BREAKDOWN',
                        icon: Icons.format_list_bulleted,
                      ),
                      if (entry.drills.isEmpty)
                        BankaiCard(
                          child: Text(
                            'Active time: ${_formatDuration(entry.totalActiveSeconds)}',
                            style: AppTypography.bodySmall.copyWith(
                              color: secondaryText,
                            ),
                          ),
                        )
                      else
                        BankaiCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < entry.drills.length; i++)
                                _SessionDrillRow(
                                  index: i + 1,
                                  drill: entry.drills[i],
                                  secondaryText: secondaryText,
                                  isLast: i == entry.drills.length - 1,
                                  dividerColor: isDark
                                      ? AppColors.courtLineDark
                                      : AppColors.courtLineLight,
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _SessionStat extends StatelessWidget {
  const _SessionStat({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.statNumber.copyWith(
              color: highlight ? AppColors.marigold : AppColors.darkTextPrimary,
              fontSize: highlight ? 27 : 20,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              color: AppColors.iceSilver.withValues(alpha: 0.6),
              letterSpacing: 0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SessionStatDivider extends StatelessWidget {
  const _SessionStatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      color: AppColors.courtLineDark,
    );
  }
}

class _SessionDrillRow extends StatelessWidget {
  const _SessionDrillRow({
    required this.index,
    required this.drill,
    required this.secondaryText,
    required this.isLast,
    required this.dividerColor,
  });

  final int index;
  final DrillLogSummary drill;
  final Color secondaryText;
  final bool isLast;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shotDetail = drill.makes != null && drill.attempts != null
        ? ' • ${drill.makes}/${drill.attempts} (${((drill.shootingPercentage ?? 0) * 100).round()}%)'
        : '';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: AppTypography.statNumber.copyWith(
                    color: drill.isCompleted
                        ? AppColors.marigold
                        : secondaryText,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drill.drillName,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${drill.actualSets}/${drill.plannedSets} sets • ${_formatDurationText(drill.activeSeconds)}$shotDetail',
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                drill.isCompleted ? 'DONE' : 'SKIPPED',
                style: AppTypography.chipLabel.copyWith(
                  color: drill.isCompleted
                      ? (isDark
                            ? AppColors.successBright
                            : AppColors.successDeep)
                      : secondaryText,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }
}

String _formatDurationText(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
}
