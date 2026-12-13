import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/screens/drill_detail_screen.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Detail view for a preset [WorkoutTemplate], showing its drill sequence and launch CTA.
///
/// Follows PRD section 11.3 / 11.5.
class WorkoutDetailScreen extends ConsumerWidget {
  const WorkoutDetailScreen({required this.workoutId, this.workout, super.key});

  final String workoutId;
  final WorkoutTemplate? workout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resolvedTemplate =
        workout ?? ref.watch(workoutByIdProvider(workoutId));
    final drillsById = ref.watch(drillsByIdMapProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    if (resolvedTemplate == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout Details')),
        body: const Center(child: Text('Workout not found.')),
      );
    }

    final catInfo = getSkillCategoryInfo(resolvedTemplate.primaryCategory);
    final runnableWorkout = resolvedTemplate.toWorkout(drillsById);
    final displayMinutes = runnableWorkout.items.isNotEmpty
        ? runnableWorkout.estimatedMinutes
        : resolvedTemplate.estimatedMinutes;

    return Scaffold(
      appBar: AppBar(
        title: Text(resolvedTemplate.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go('/train');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      // Hero Summary Card
                      BankaiHeroCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  catInfo.icon,
                                  color: AppColors.marigold,
                                  size: 16,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    '${catInfo.title.toUpperCase()} • ${resolvedTemplate.difficulty.toUpperCase()}',
                                    style: AppTypography.chipLabel.copyWith(
                                      color: AppColors.marigold,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              resolvedTemplate.name,
                              style: AppTypography.headline.copyWith(
                                color: AppColors.darkTextPrimary,
                                fontSize: 31,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              resolvedTemplate.description,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.78,
                                ),
                                height: 1.45,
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
                                children: [
                                  _HeroStat(
                                    value: '$displayMinutes',
                                    label: 'MINUTES',
                                  ),
                                  _HeroDivider(),
                                  _HeroStat(
                                    value: '${resolvedTemplate.totalDrills}',
                                    label: 'DRILLS',
                                  ),
                                  _HeroDivider(),
                                  _HeroStat(
                                    value: resolvedTemplate.solo
                                        ? 'SOLO'
                                        : 'PAIR',
                                    label: 'FORMAT',
                                    isText: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionGapVertical),

                      // Equipment & Goals
                      if (resolvedTemplate.equipment.isNotEmpty) ...[
                        const BankaiSectionHeader(title: 'EQUIPMENT NEEDED'),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: resolvedTemplate.equipment
                              .map(
                                (eq) => BankaiChip(
                                  label: eq == 'none' ? 'NO GEAR' : eq,
                                  variant: BankaiChipVariant.category,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: AppSpacing.sectionGapVertical),
                      ],

                      // Drill Sequence
                      BankaiSectionHeader(
                        title:
                            'WORKOUT SEQUENCE (${resolvedTemplate.totalDrills})',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      BankaiCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < resolvedTemplate.items.length;
                              i++
                            )
                              _WorkoutStepRow(
                                index: i + 1,
                                item: resolvedTemplate.items[i],
                                drill:
                                    drillsById[resolvedTemplate
                                        .items[i]
                                        .drillId],
                                secondaryTextColor: secondaryTextColor,
                                isLast: i == resolvedTemplate.items.length - 1,
                                dividerColor: isDark
                                    ? AppColors.courtLineDark
                                    : AppColors.courtLineLight,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),

                // Sticky Bottom CTA Bar
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : AppColors.lightSurface,
                    border: Border(
                      top: BorderSide(
                        color: isDark
                            ? AppColors.darkOutline
                            : AppColors.lightOutline,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BankaiPrimaryButton(
                        label: AppStrings.startWorkout,
                        icon: Icons.play_arrow_rounded,
                        onPressed: runnableWorkout.items.isEmpty
                            ? null
                            : () {
                                ref
                                    .read(workoutRunnerProvider.notifier)
                                    .initializeWorkout(runnableWorkout);
                                context.push('/workout/runner');
                              },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      BankaiSecondaryButton(
                        label: 'LOAD INTO BUILDER',
                        icon: Icons.tune,
                        onPressed: () {
                          ref
                              .read(workoutBuilderProvider.notifier)
                              .loadFromWorkoutTemplate(
                                resolvedTemplate,
                                drillsById,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${resolvedTemplate.name} loaded into Workout Builder.',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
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

class _WorkoutStepRow extends StatelessWidget {
  const _WorkoutStepRow({
    required this.index,
    required this.item,
    required this.drill,
    required this.secondaryTextColor,
    required this.isLast,
    required this.dividerColor,
  });

  final int index;
  final WorkoutTemplateItem item;
  final Drill? drill;
  final Color secondaryTextColor;
  final bool isLast;
  final Color dividerColor;

  @override
  Widget build(BuildContext context) {
    final drillObj = drill;
    if (drillObj == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text('$index. ${item.drillId}'),
      );
    }

    final sets = item.sets ?? drillObj.sets;
    final targetLabel = drillObj.type == 'timed'
        ? '$sets × ${item.durationSeconds ?? drillObj.durationSeconds ?? 30}s'
        : '$sets × ${item.reps ?? drillObj.reps ?? 10} reps';

    return Column(
      children: [
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DrillDetailScreen(drillId: drillObj.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: AppTypography.statNumber.copyWith(
                      color: AppColors.marigold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        drillObj.name,
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '$targetLabel • ${item.restAfterSeconds}s rest after',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: secondaryTextColor, size: 20),
              ],
            ),
          ),
        ),
        if (!isLast) Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    this.isText = false,
  });

  final String value;
  final String label;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style:
                (isText ? AppTypography.sectionTitle : AppTypography.statNumber)
                    .copyWith(
                      color: AppColors.darkTextPrimary,
                      fontSize: isText ? 19 : 22,
                    ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              color: AppColors.iceSilver.withValues(alpha: 0.6),
              letterSpacing: 0.9,
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _HeroDivider extends StatelessWidget {
  const _HeroDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 26, color: AppColors.courtLineDark);
  }
}
