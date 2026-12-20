import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/drill.dart';

/// Horizontal rail of the drills the personalized plan puts first.
class RecommendedDrillRail extends StatelessWidget {
  const RecommendedDrillRail({required this.drills, super.key});

  final List<Drill> drills;

  @override
  Widget build(BuildContext context) {
    if (drills.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 138,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenMarginHorizontal,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: drills.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) =>
            _RecommendedDrillCard(drill: drills[index], index: index),
      ),
    );
  }
}

class _RecommendedDrillCard extends StatelessWidget {
  const _RecommendedDrillCard({required this.drill, required this.index});

  final Drill drill;
  final int index;

  BankaiChipVariant get _difficultyVariant {
    switch (drill.difficulty.toLowerCase()) {
      case 'beginner':
        return BankaiChipVariant.beginner;
      case 'advanced':
        return BankaiChipVariant.advanced;
      default:
        return BankaiChipVariant.intermediate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final primary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return SizedBox(
      width: 236,
      child: BankaiCard(
        key: Key('recommended_drill_${drill.id}'),
        onTap: () => context.push('/train/drill/${drill.id}'),
        accentColor: index == 0 ? AppColors.marigold : null,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RECOMMENDED',
              style: AppTypography.chipLabel.copyWith(
                color: AppColors.marigold,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              drill.name,
              style: AppTypography.titleSmall.copyWith(
                color: primary,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              drill.category.replaceAll('_', ' ').toUpperCase(),
              style: AppTypography.chipLabel.copyWith(color: secondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                BankaiChip(
                  label: drill.difficulty,
                  variant: _difficultyVariant,
                ),
                const Spacer(),
                Text(
                  drill.formattedDuration,
                  style: AppTypography.chipLabel.copyWith(color: secondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
