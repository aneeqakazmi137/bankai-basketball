import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/widgets/category_filter_chips.dart';
import 'package:bankai_basketball/features/train/widgets/drill_card.dart';
import 'package:bankai_basketball/features/train/widgets/drill_search_bar.dart';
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

                    // 2. Discovery Sections (Recommended Workouts + 2x4 Skill Category Grid)
                    if (!hasActiveFilters) ...[
                      if (recommended.isNotEmpty)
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
                          AppSpacing.md,
                          AppSpacing.screenMarginHorizontal,
                          AppSpacing.xxl * 2,
                        ),
                        sliver: SliverList.separated(
                          itemCount: count,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.md),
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

class _TrainSegmentedToggle extends StatelessWidget {
  const _TrainSegmentedToggle({
    required this.activeTab,
    required this.onChanged,
  });

  final TrainLibraryTab activeTab;
  final ValueChanged<TrainLibraryTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface
            : AppColors.iceSilver.withValues(alpha: 0.7),
        borderRadius: AppSpacing.roundedMd,
        border: Border.all(
          color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
        ),
      ),
      child: Row(
        children: [
          _SegmentButton(
            label: 'Drills',
            isSelected: activeTab == TrainLibraryTab.drills,
            onTap: () => onChanged(TrainLibraryTab.drills),
          ),
          _SegmentButton(
            label: 'Workouts',
            isSelected: activeTab == TrainLibraryTab.workouts,
            onTap: () => onChanged(TrainLibraryTab.workouts),
          ),
        ],
      ),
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
    final selectedBg = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final selectedFg = isDark ? AppColors.deepAubergine : AppColors.iceSilver;
    final unselectedFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.deepAubergine;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            borderRadius: AppSpacing.roundedSm,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              color: isSelected ? selectedFg : unselectedFg,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
