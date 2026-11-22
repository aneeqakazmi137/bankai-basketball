import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Modal bottom sheet allowing users to reorder drills, customize sets/reps, and start the workout.
///
/// Follows PRD section 11.5 and Phase 3 requirements.
class WorkoutBuilderSheet extends ConsumerWidget {
  const WorkoutBuilderSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(workoutBuilderProvider);
    final totalDuration = ref.watch(workoutBuilderDurationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(
            color: AppColors.marigold.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
              borderRadius: AppSpacing.roundedPill,
            ),
          ),
          // Sheet Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOM WORKOUT BUILDER',
                      style: AppTypography.label.copyWith(
                        color: AppColors.marigold,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${items.length} ${items.length == 1 ? "Drill" : "Drills"} • ~$totalDuration Min',
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    ref.read(workoutBuilderProvider.notifier).clear();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Clear All'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Reorderable list of drills
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'No drills selected.\nAdd drills from the library to build your custom workout.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: items.length,
                    // ignore: deprecated_member_use
                    onReorder: (oldIndex, newIndex) {
                      ref
                          .read(workoutBuilderProvider.notifier)
                          .reorder(oldIndex, newIndex);
                    },
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final drill = item.drill;

                      return Container(
                        key: ValueKey('builder_item_${drill.id}_$index'),
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: BankaiCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  // Drag handle icon
                                  const Icon(
                                    Icons.drag_indicator,
                                    color: AppColors.marigold,
                                    size: 22,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          drill.name,
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${drill.category.replaceAll("_", " ").toUpperCase()} • ~${drill.formattedDuration}',
                                          style: AppTypography.chipLabel
                                              .copyWith(
                                                color: isDark
                                                    ? AppColors
                                                          .darkTextSecondary
                                                    : AppColors
                                                          .lightTextSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Remove Item Button
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      ref
                                          .read(workoutBuilderProvider.notifier)
                                          .removeDrillAt(index);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              // Configure Sets Stepper
                              Row(
                                children: [
                                  const BankaiChip(
                                    label: 'SETS',
                                    variant: BankaiChipVariant.outline,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  IconButton.outlined(
                                    icon: const Icon(Icons.remove, size: 14),
                                    onPressed: item.sets > 1
                                        ? () {
                                            ref
                                                .read(
                                                  workoutBuilderProvider
                                                      .notifier,
                                                )
                                                .updateSets(
                                                  index,
                                                  item.sets - 1,
                                                );
                                          }
                                        : null,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Text(
                                      '${item.sets}',
                                      style: AppTypography.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton.outlined(
                                    icon: const Icon(Icons.add, size: 14),
                                    onPressed: item.sets < 10
                                        ? () {
                                            ref
                                                .read(
                                                  workoutBuilderProvider
                                                      .notifier,
                                                )
                                                .updateSets(
                                                  index,
                                                  item.sets + 1,
                                                );
                                          }
                                        : null,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  const Spacer(),
                                  Text(
                                    drill.type == 'timed'
                                        ? '${item.durationSeconds ?? drill.durationSeconds ?? 30}s / set'
                                        : '${item.reps ?? drill.reps ?? 10} reps / set',
                                    style: AppTypography.chipLabel.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? AppColors.darkOutline
                      : AppColors.lightOutline,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: BankaiPrimaryButton(
                label: 'START WORKOUT (${items.length} DRILLS)',
                icon: Icons.play_arrow_rounded,
                onPressed: items.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.deepAubergine,
                            content: Row(
                              children: [
                                const Icon(
                                  Icons.sports_basketball,
                                  color: AppColors.marigold,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Workout plan with ${items.length} drills prepared! Runner will execute in Phase 4.',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
