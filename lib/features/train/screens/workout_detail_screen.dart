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

  BankaiChipVariant _getDifficultyVariant(String diff) {
    switch (diff.toLowerCase()) {
      case 'beginner':
        return BankaiChipVariant.beginner;
      case 'intermediate':
        return BankaiChipVariant.intermediate;
      case 'advanced':
        return BankaiChipVariant.advanced;
      default:
        return BankaiChipVariant.category;
    }
  }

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
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  catInfo.title.toUpperCase(),
                                  style: AppTypography.chipLabel.copyWith(
                                    color: AppColors.marigold,
                                    letterSpacing: 1.0,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                BankaiChip(
                                  label: resolvedTemplate.difficulty,
                                  variant: _getDifficultyVariant(
                                    resolvedTemplate.difficulty,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              resolvedTemplate.name,
                              style: AppTypography.headline.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              resolvedTemplate.description,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.9,
                                ),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                BankaiChip(
                                  label: '$displayMinutes MIN',
                                  variant: BankaiChipVariant.outline,
                                  icon: Icons.timer_outlined,
                                ),
                                BankaiChip(
                                  label:
                                      '${resolvedTemplate.totalDrills} DRILLS',
                                  variant: BankaiChipVariant.outline,
                                  icon: Icons.format_list_numbered,
                                ),
                                BankaiChip(
                                  label: resolvedTemplate.solo
                                      ? 'SOLO'
                                      : 'PARTNER',
                                  variant: BankaiChipVariant.outline,
                                  icon: resolvedTemplate.solo
                                      ? Icons.person_outline
                                      : Icons.group_outlined,
                                ),
                              ],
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
                      for (
                        var i = 0;
                        i < resolvedTemplate.items.length;
                        i++
                      ) ...[
                        _WorkoutStepTile(
                          index: i + 1,
                          item: resolvedTemplate.items[i],
                          drill: drillsById[resolvedTemplate.items[i].drillId],
                          secondaryTextColor: secondaryTextColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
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

class _WorkoutStepTile extends StatelessWidget {
  const _WorkoutStepTile({
    required this.index,
    required this.item,
    required this.drill,
    required this.secondaryTextColor,
    required this.isDark,
  });

  final int index;
  final WorkoutTemplateItem item;
  final Drill? drill;
  final Color secondaryTextColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final drillObj = drill;
    if (drillObj == null) {
      return BankaiCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text('$index. ${item.drillId}'),
      );
    }

    final sets = item.sets ?? drillObj.sets;
    final targetLabel = drillObj.type == 'timed'
        ? '$sets sets × ${item.durationSeconds ?? drillObj.durationSeconds ?? 30}s'
        : '$sets sets × ${item.reps ?? drillObj.reps ?? 10} reps';

    return BankaiCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DrillDetailScreen(drillId: drillObj.id),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.iceSilver,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.marigold.withValues(alpha: 0.6),
              ),
            ),
            child: Text(
              '$index',
              style: AppTypography.label.copyWith(
                fontWeight: FontWeight.w900,
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  drillObj.name,
                  style: AppTypography.titleMedium.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$targetLabel • ${item.restAfterSeconds}s rest after',
                  style: AppTypography.bodySmall.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: secondaryTextColor),
        ],
      ),
    );
  }
}
