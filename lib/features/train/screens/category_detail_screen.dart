import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/widgets/drill_card.dart';
import 'package:bankai_basketball/features/train/widgets/workout_builder_bottom_bar.dart';
import 'package:bankai_basketball/features/train/widgets/workout_card.dart';

/// Category subview listing all drills and preset workouts in a single skill category.
///
/// Follows PRD section 11.2 / 11.3.
class CategoryDetailScreen extends ConsumerWidget {
  const CategoryDetailScreen({required this.categoryId, super.key});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = getSkillCategoryInfo(categoryId);
    final allDrills = ref.watch(allDrillsProvider);
    final allWorkouts = ref.watch(allWorkoutsProvider);

    final categoryDrills = allDrills
        .where((d) => d.category.toLowerCase() == categoryId.toLowerCase())
        .toList();
    final categoryWorkouts = allWorkouts
        .where(
          (w) =>
              w.primaryCategory.toLowerCase() == categoryId.toLowerCase() ||
              w.goals.any((g) => g.toLowerCase() == categoryId.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(info.title),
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
      body: Stack(
        children: [
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.md,
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.xxl * 2,
                  ),
                  children: [
                    // Category Hero Banner
                    BankaiHeroCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                info.icon,
                                color: AppColors.marigold,
                                size: 17,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'SKILL CATEGORY',
                                style: AppTypography.chipLabel.copyWith(
                                  color: AppColors.marigold,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            info.title,
                            style: AppTypography.headline.copyWith(
                              color: AppColors.darkTextPrimary,
                              fontSize: 32,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            info.description,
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
                                _CategoryCount(
                                  value: '${categoryDrills.length}',
                                  label: 'DRILLS',
                                ),
                                Container(
                                  width: 1,
                                  height: 26,
                                  color: AppColors.courtLineDark,
                                ),
                                _CategoryCount(
                                  value: '${categoryWorkouts.length}',
                                  label: 'WORKOUTS',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (categoryWorkouts.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      const BankaiSectionHeader(title: 'RECOMMENDED WORKOUTS'),
                      const SizedBox(height: AppSpacing.sm),
                      for (final workout in categoryWorkouts) ...[
                        WorkoutCard(workout: workout),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],

                    const SizedBox(height: AppSpacing.sectionGapVertical),
                    BankaiSectionHeader(
                      title:
                          'ALL ${info.title.toUpperCase()} DRILLS (${categoryDrills.length})',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (categoryDrills.isEmpty)
                      const BankaiEmptyState(
                        icon: Icons.sports_basketball_outlined,
                        title: 'No Drills Yet',
                        description:
                            'No drills are available for this category right now.',
                      )
                    else
                      for (final drill in categoryDrills) ...[
                        DrillCard(drill: drill),
                        const SizedBox(height: AppSpacing.md),
                      ],
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: WorkoutBuilderBottomBar(),
          ),
        ],
      ),
    );
  }
}

class _CategoryCount extends StatelessWidget {
  const _CategoryCount({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Text(
            value,
            style: AppTypography.statNumber.copyWith(
              color: AppColors.darkTextPrimary,
              fontSize: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              color: AppColors.iceSilver.withValues(alpha: 0.6),
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}
