import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Horizontal scrolling category selector chips for the Train tab.
///
/// Unselected chips are bare chalk outlines; the active filter is the only
/// solid marigold block in the row, like a lit panel on the board.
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
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final cat = items[index];
          final catId = cat['id']!;
          final isSelected = selectedCategory == catId;

          return _CategoryChip(
            label: cat['label']!,
            isSelected: isSelected,
            isDark: isDark,
            onTap: () {
              ref
                  .read(selectedCategoryFilterProvider.notifier)
                  .setCategory(catId == 'all' ? null : catId);
            },
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedBg = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final selectedFg = isDark ? AppColors.deepAubergine : AppColors.iceSilver;
    final idleColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: AppSpacing.roundedPill,
          border: Border.all(
            color: isSelected
                ? selectedBg
                : (isDark ? AppColors.courtLineDark : AppColors.courtLineLight),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.button.copyWith(
            color: isSelected ? selectedFg : idleColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}
