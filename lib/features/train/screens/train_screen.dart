import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/widgets/category_filter_chips.dart';
import 'package:bankai_basketball/features/train/widgets/drill_card.dart';
import 'package:bankai_basketball/features/train/widgets/drill_search_bar.dart';
import 'package:bankai_basketball/features/train/widgets/workout_builder_bottom_bar.dart';

/// Full Train tab screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.2 and Phase 3 requirements.
class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drills = ref.watch(filteredDrillsProvider);
    final selectedDifficulty = ref.watch(selectedDifficultyFilterProvider);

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
                child: Column(
                  children: [
                    // 1. Search Bar
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.screenMarginHorizontal,
                        AppSpacing.xs,
                        AppSpacing.screenMarginHorizontal,
                        AppSpacing.sm,
                      ),
                      child: DrillSearchBar(),
                    ),

                    // 2. Category Filter Chips
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenMarginHorizontal,
                      ),
                      child: CategoryFilterChips(),
                    ),

                    const SizedBox(height: AppSpacing.sm),

                    // 3. Difficulty Quick Filter Pills & Result Count
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenMarginHorizontal,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${drills.length} ${drills.length == 1 ? "DRILL" : "DRILLS"}',
                            style: AppTypography.chipLabel.copyWith(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.marigold
                                  : AppColors.deepAubergine,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Spacer(),
                          // Difficulty filter dropdown / pills
                          _DifficultyPill(
                            label: 'ALL',
                            isSelected: selectedDifficulty == null,
                            onTap: () {
                              ref
                                  .read(
                                    selectedDifficultyFilterProvider.notifier,
                                  )
                                  .setDifficulty(null);
                            },
                          ),
                          const SizedBox(width: 4),
                          _DifficultyPill(
                            label: 'BEG',
                            isSelected: selectedDifficulty == 'beginner',
                            onTap: () {
                              ref
                                  .read(
                                    selectedDifficultyFilterProvider.notifier,
                                  )
                                  .setDifficulty(
                                    selectedDifficulty == 'beginner'
                                        ? null
                                        : 'beginner',
                                  );
                            },
                          ),
                          const SizedBox(width: 4),
                          _DifficultyPill(
                            label: 'INT',
                            isSelected: selectedDifficulty == 'intermediate',
                            onTap: () {
                              ref
                                  .read(
                                    selectedDifficultyFilterProvider.notifier,
                                  )
                                  .setDifficulty(
                                    selectedDifficulty == 'intermediate'
                                        ? null
                                        : 'intermediate',
                                  );
                            },
                          ),
                          const SizedBox(width: 4),
                          _DifficultyPill(
                            label: 'ADV',
                            isSelected: selectedDifficulty == 'advanced',
                            onTap: () {
                              ref
                                  .read(
                                    selectedDifficultyFilterProvider.notifier,
                                  )
                                  .setDifficulty(
                                    selectedDifficulty == 'advanced'
                                        ? null
                                        : 'advanced',
                                  );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xs),
                    const Divider(height: 1),

                    // 4. Drill List or Empty State
                    Expanded(
                      child: drills.isEmpty
                          ? BankaiEmptyState(
                              icon: Icons.search_off,
                              title: 'No Drills Found',
                              description:
                                  'Try clearing your search query or selecting a different skill category.',
                              actionLabel: 'CLEAR FILTERS',
                              onAction: () {
                                ref
                                    .read(drillSearchQueryProvider.notifier)
                                    .setQuery('');
                                ref
                                    .read(
                                      selectedCategoryFilterProvider.notifier,
                                    )
                                    .setCategory(null);
                                ref
                                    .read(
                                      selectedDifficultyFilterProvider.notifier,
                                    )
                                    .setDifficulty(null);
                              },
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.screenMarginHorizontal,
                                AppSpacing.md,
                                AppSpacing.screenMarginHorizontal,
                                AppSpacing.xxl *
                                    2, // Space for bottom builder bar
                              ),
                              itemCount: drills.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: AppSpacing.md),
                              itemBuilder: (context, index) {
                                return DrillCard(drill: drills[index]);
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

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({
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
    final unselectedBg = isDark
        ? Colors.transparent
        : AppColors.iceSilver.withValues(alpha: 0.6);
    final unselectedFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.deepAubergine;
    final borderColor = isSelected
        ? (isDark ? AppColors.marigold : AppColors.deepAubergine)
        : (isDark ? AppColors.darkOutline : AppColors.lightOutline);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : unselectedBg,
          borderRadius: AppSpacing.roundedPill,
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            fontSize: 10,
            color: isSelected ? selectedFg : unselectedFg,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
