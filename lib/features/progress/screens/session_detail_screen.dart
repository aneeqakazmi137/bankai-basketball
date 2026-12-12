import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';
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
    final entry =
        initialEntry ?? ref.watch(sessionDetailProvider(sessionId));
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
                    description:
                        'This workout session could not be loaded.',
                  )
                : ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      BankaiCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                BankaiChip(
                                  label: entry.category,
                                  variant: BankaiChipVariant.category,
                                ),
                                if (entry.isPartial)
                                  const BankaiChip(
                                    label: 'PARTIAL',
                                    variant: BankaiChipVariant.intermediate,
                                  )
                                else
                                  const BankaiChip(
                                    label: 'COMPLETED',
                                    variant: BankaiChipVariant.beginner,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              entry.workoutName,
                              style: AppTypography.headline.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              DateFormat('EEEE, MMM d • h:mm a')
                                  .format(entry.startedAt),
                              style: AppTypography.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      Row(
                        children: [
                          Expanded(
                            child: BankaiStatTile(
                              value: '+${entry.xpEarned}',
                              label: 'XP Earned',
                              icon: Icons.bolt,
                              iconColor: AppColors.marigold,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: BankaiStatTile(
                              value: '${entry.durationMinutes}',
                              unit: 'MIN',
                              label: 'Duration',
                              icon: Icons.timer_outlined,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: BankaiStatTile(
                              value:
                                  '${entry.completedDrillsCount}/${entry.totalDrillsCount}',
                              label: 'Drills',
                              icon: Icons.check_circle_outline,
                              iconColor: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      const BankaiSectionHeader(
                        title: 'DRILL BREAKDOWN',
                        icon: Icons.format_list_bulleted,
                      ),
                      if (entry.drills.isEmpty)
                        BankaiCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            'Active time: ${_formatDuration(entry.totalActiveSeconds)}',
                            style: AppTypography.bodyMedium.copyWith(
                              color: secondaryText,
                            ),
                          ),
                        )
                      else
                        ...entry.drills.map(
                          (drill) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: BankaiCard(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: [
                                  Icon(
                                    drill.isCompleted
                                        ? Icons.check_circle
                                        : Icons.skip_next_rounded,
                                    color: drill.isCompleted
                                        ? AppColors.success
                                        : secondaryText,
                                    size: 22,
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          drill.drillName,
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${drill.actualSets}/${drill.plannedSets} sets • ${_formatDuration(drill.activeSeconds)}'
                                          '${drill.makes != null && drill.attempts != null ? ' • ${drill.makes}/${drill.attempts} (${((drill.shootingPercentage ?? 0) * 100).round()}%)' : ''}',
                                          style: AppTypography.bodySmall
                                              .copyWith(color: secondaryText),
                                        ),
                                      ],
                                    ),
                                  ),
                                  BankaiChip(
                                    label: drill.isCompleted
                                        ? 'DONE'
                                        : 'SKIPPED',
                                    variant: drill.isCompleted
                                        ? BankaiChipVariant.beginner
                                        : BankaiChipVariant.outline,
                                  ),
                                ],
                              ),
                            ),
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
