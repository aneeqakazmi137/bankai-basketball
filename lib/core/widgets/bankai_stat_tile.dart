import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';

/// Single metric stat tile (Big Number + Label + optional icon).
///
/// Follows PRD section 12.5.
class BankaiStatTile extends StatelessWidget {
  const BankaiStatTile({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.unit,
    super.key,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return BankaiCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: AppTypography.chipLabel.copyWith(
                  color: labelColor,
                  letterSpacing: 0.6,
                ),
              ),
              if (icon != null)
                Icon(icon, size: 16, color: iconColor ?? AppColors.marigold),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppTypography.statNumber.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    fontSize: 22,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  unit!,
                  style: AppTypography.chipLabel.copyWith(color: labelColor),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
