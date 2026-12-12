import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Horizontal scrolling category selector chips for the Train tab.
class CategoryFilterChips extends ConsumerWidget {
  const CategoryFilterChips({this.includeMixed = false, super.key});

  final bool includeMixed;

  static const List<Map<String, String>> categories = [
    {'id': 'all', 'label': 'ALL'},
    {'id': 'shooting', 'label': 'SHOOTING'},
    {'id': 'ball_handling', 'label': 'BALL HANDLING'},
    {'id': 'finishing', 'label': 'FINISHING'},
    {'id': 'passing', 'label': 'PASSING'},
    {'id': 'footwork', 'label': 'FOOTWORK'},
    {'id': 'defense', 'label': 'DEFENSE'},
    {'id': 'athleticism', 'label': 'ATHLETICISM'},
    {'id': 'conditioning', 'label': 'CONDITIONING'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryFilterProvider) ?? 'all';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = includeMixed
        ? [
            ...categories,
            const {'id': 'mixed', 'label': 'MIXED'},
          ]
        : categories;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final cat = items[index];
          final catId = cat['id']!;
          final isSelected = selectedCategory == catId;

          return GestureDetector(
            onTap: () {
              ref
                  .read(selectedCategoryFilterProvider.notifier)
                  .setCategory(catId == 'all' ? null : catId);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.marigold
                    : (isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.iceSilver),
                borderRadius: AppSpacing.roundedPill,
                border: Border.all(
                  color: isSelected
                      ? AppColors.marigold
                      : (isDark
                            ? AppColors.darkOutline
                            : AppColors.lightOutline),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                cat['label']!,
                style: AppTypography.chipLabel.copyWith(
                  color: isSelected
                      ? AppColors.deepAubergine
                      : (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.deepAubergine),
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
