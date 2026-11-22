import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

enum BankaiChipVariant { beginner, intermediate, advanced, category, outline }

/// Pill-shaped chip badge for difficulty levels, categories, and tags.
///
/// Follows PRD section 12.5.
class BankaiChip extends StatelessWidget {
  const BankaiChip({
    required this.label,
    this.variant = BankaiChipVariant.category,
    this.icon,
    super.key,
  });

  final String label;
  final BankaiChipVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    Border? border;

    switch (variant) {
      case BankaiChipVariant.beginner:
        bg = AppColors.success.withValues(alpha: isDark ? 0.2 : 0.15);
        fg = isDark ? const Color(0xFF66E2A3) : const Color(0xFF1E7048);
        border = Border.all(color: AppColors.success.withValues(alpha: 0.4));
      case BankaiChipVariant.intermediate:
        bg = AppColors.marigold.withValues(alpha: isDark ? 0.2 : 0.18);
        fg = isDark ? AppColors.marigold : const Color(0xFF8A6400);
        border = Border.all(color: AppColors.marigold.withValues(alpha: 0.5));
      case BankaiChipVariant.advanced:
        bg = AppColors.error.withValues(alpha: isDark ? 0.2 : 0.15);
        fg = isDark ? const Color(0xFFFF7A7A) : AppColors.error;
        border = Border.all(color: AppColors.error.withValues(alpha: 0.4));
      case BankaiChipVariant.category:
        bg = isDark ? AppColors.darkSurfaceElevated : AppColors.iceSilver;
        fg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        border = Border.all(
          color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
        );
      case BankaiChipVariant.outline:
        bg = Colors.transparent;
        fg = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        border = Border.all(
          color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
        );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.roundedPill,
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label.toUpperCase(),
            style: AppTypography.chipLabel.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
