import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_images.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/screens/category_detail_screen.dart';

/// 2x4 grid of the 8 basketball skill categories showing drill counts.
///
/// Rendered as one chalk-lined table rather than eight floating cards, so it
/// reads like a roster board on the gym wall.
class SkillCategoryGrid extends ConsumerWidget {
  const SkillCategoryGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(drillsByCategoryCountProvider);

    final rows = <Widget>[];
    for (var index = 0; index < kSkillCategories.length; index += 2) {
      final left = kSkillCategories[index];
      final right = index + 1 < kSkillCategories.length
          ? kSkillCategories[index + 1]
          : null;

      if (rows.isNotEmpty) {
        rows.add(const _CategoryDivider());
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CategoryTile(
                  category: left,
                  drillCount: counts[left.id] ?? 0,
                ),
              ),
              if (right != null) ...[
                const _CategoryDivider(vertical: true),
                Expanded(
                  child: _CategoryTile(
                    category: right,
                    drillCount: counts[right.id] ?? 0,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return BankaiCard(
      padding: EdgeInsets.zero,
      child: Column(children: rows),
    );
  }
}

class _CategoryDivider extends StatelessWidget {
  const _CategoryDivider({this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.courtLineDark : AppColors.courtLineLight;

    if (vertical) {
      return VerticalDivider(width: 1, thickness: 1, color: color);
    }
    return Divider(height: 1, thickness: 1, color: color);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.drillCount});

  final SkillCategoryInfo category;
  final int drillCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final countColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CategoryDetailScreen(categoryId: category.id),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppSpacing.roundedSm,
              child: Image.asset(
                AppImages.forCategory(category.id),
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: AppTypography.titleSmall.copyWith(
                      color: countColor,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$drillCount ${drillCount == 1 ? 'drill' : 'drills'}',
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryColor,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$drillCount',
              style: AppTypography.statNumber.copyWith(
                color: accentColor,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
