import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/providers/training_plan_provider.dart';
import 'package:bankai_basketball/features/train/widgets/category_filter_chips.dart';
import 'package:bankai_basketball/features/train/widgets/drill_card.dart';
import 'package:bankai_basketball/features/train/widgets/drill_search_bar.dart';
import 'package:bankai_basketball/features/train/widgets/recommended_drill_rail.dart';
import 'package:bankai_basketball/features/train/widgets/skill_category_grid.dart';
import 'package:bankai_basketball/features/train/widgets/train_filter_bar.dart';
import 'package:bankai_basketball/features/train/widgets/workout_builder_bottom_bar.dart';
import 'package:bankai_basketball/features/train/widgets/workout_card.dart';

/// Full Train tab screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.2:
/// - Search bar
/// - Drills | Workouts segmented toggle
/// - Recommended Workouts horizontal rail
/// - 2x4 Skill Category Grid with drill counts
/// - Category, difficulty, duration, equipment, and solo filters
/// - Floating Custom Workout Builder tray
class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(trainLibraryTabProvider);
    final drills = ref.watch(filteredDrillsProvider);
    final workouts = ref.watch(filteredWorkoutsProvider);
    final recommended = ref.watch(recommendedWorkoutsProvider);
    final recommendedDrills = ref.watch(recommendedDrillsProvider);

    final searchQuery = ref.watch(drillSearchQueryProvider);
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);
    final selectedDifficulty = ref.watch(selectedDifficultyFilterProvider);
    final selectedDuration = ref.watch(selectedDurationFilterProvider);
    final selectedEquipment = ref.watch(selectedEquipmentFilterProvider);
    final soloOnly = ref.watch(soloOnlyFilterProvider);

    final hasActiveFilters =
        searchQuery.trim().isNotEmpty ||
        selectedCategory != null ||
        selectedDifficulty != null ||
        selectedDuration != null ||
        selectedEquipment != null ||
        soloOnly;

    final isDrillsTab = activeTab == TrainLibraryTab.drills;
    final count = isDrillsTab ? drills.length : workouts.length;
    final countLabel = isDrillsTab
        ? '$count ${count == 1 ? "DRILL" : "DRILLS"}'
        : '$count ${count == 1 ? "WORKOUT" : "WORKOUTS"}';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.trainTitle), elevation: 0),
      body: Stack(
        children: [
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: CustomScrollView(
                  slivers: [
                    // 1. Search Bar + Drills | Workouts Segmented Toggle
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenMarginHorizontal,
                          AppSpacing.xs,
                          AppSpacing.screenMarginHorizontal,
                          AppSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            const DrillSearchBar(),
                            const SizedBox(height: AppSpacing.sm),
                            _TrainSegmentedToggle(
                              activeTab: activeTab,
                              onChanged: (tab) {
                                ref
                                    .read(trainLibraryTabProvider.notifier)
                                    .setTab(tab);
                                if (tab == TrainLibraryTab.drills &&
                                    selectedCategory == 'mixed') {
                                  ref
                                      .read(
                                        selectedCategoryFilterProvider.notifier,
                                      )
                                      .setCategory(null);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. Discovery section: one per tab, so cards stay near the top.
                    if (!hasActiveFilters) ...[
                      if (!isDrillsTab && recommended.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.screenMarginHorizontal,
                                ),
                                child: BankaiSectionHeader(
                                  title: 'RECOMMENDED WORKOUTS',
                                  actionLabel: 'See All',
                                  onAction: () {
                                    ref
                                        .read(trainLibraryTabProvider.notifier)
                                        .setTab(TrainLibraryTab.workouts);
                                  },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SizedBox(
                                height: 132,
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        AppSpacing.screenMarginHorizontal,
                                  ),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: recommended.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: AppSpacing.sm),
                                  itemBuilder: (context, index) {
                                    final rec = recommended[index];
                                    return WorkoutCard(
                                      workout: rec.workout,
                                      reasonBadge: rec.reason,
                                      compact: true,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                          ),
                        ),
                      if (isDrillsTab) ...[
                        if (recommendedDrills.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        AppSpacing.screenMarginHorizontal,
                                  ),
                                  child: BankaiSectionHeader(
                                    title: 'RECOMMENDED FOR YOU',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                RecommendedDrillRail(drills: recommendedDrills),
                                const SizedBox(height: AppSpacing.md),
                              ],
                            ),
                          ),
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenMarginHorizontal,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BankaiSectionHeader(title: 'SKILL CATEGORIES'),
                                SizedBox(height: AppSpacing.xs),
                                SkillCategoryGrid(),
                                SizedBox(height: AppSpacing.md),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],

                    // 3. Category Filter Chips & Multi-Filter Bar
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenMarginHorizontal,
                            ),
                            child: CategoryFilterChips(
                              includeMixed: !isDrillsTab,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.screenMarginHorizontal,
                            ),
                            child: TrainFilterBar(resultCountLabel: countLabel),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const Divider(height: 1),
                        ],
                      ),
                    ),

                    // 4. Drills or Workouts List (or Empty State)
                    if (count == 0)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.xxl,
                          ),
                          child: BankaiEmptyState(
                            icon: Icons.search_off,
                            title: isDrillsTab
                                ? 'No Drills Found'
                                : 'No Workouts Found',
                            description:
                                'Try clearing your search query or adjusting your skill, duration, or equipment filters.',
                            actionLabel: 'CLEAR FILTERS',
                            onAction: () => clearAllTrainFilters(ref),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenMarginHorizontal,
                          AppSpacing.sm,
                          AppSpacing.screenMarginHorizontal,
                          AppSpacing.xxl * 2,
                        ),
                        sliver: SliverList.separated(
                          itemCount: count,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            if (isDrillsTab) {
                              return DrillCard(drill: drills[index]);
                            }
                            return WorkoutCard(workout: workouts[index]);
                          },
                        ),
                      ),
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

/// Scoreboard tab strip: two labels on one chalk baseline, the active one
/// lit with a marigold underline instead of a boxed segment control.
class _TrainSegmentedToggle extends StatelessWidget {
  const _TrainSegmentedToggle({
    required this.activeTab,
    required this.onChanged,
  });

  final TrainLibraryTab activeTab;
  final ValueChanged<TrainLibraryTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SegmentButton(
            label: 'Drills',
            isSelected: activeTab == TrainLibraryTab.drills,
            onTap: () => onChanged(TrainLibraryTab.drills),
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
        Expanded(
          child: _SegmentButton(
            label: 'Workouts',
            isSelected: activeTab == TrainLibraryTab.workouts,
            onTap: () => onChanged(TrainLibraryTab.workouts),
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.only(top: 6, bottom: 8),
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
          label,
          style: AppTypography.titleSmall.copyWith(
            color: isSelected ? accentColor : idleColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.7,
          ),
        ),
      ),
    );
  }
}
