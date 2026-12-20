import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

enum BankaiChipVariant { beginner, intermediate, advanced, category, outline }

/// Compact tag for difficulty levels, categories and status.
///
/// Follows PRD section 12.5 (pill shape) but reduces visual noise: category
/// tags are chalk outlines, difficulty tags are tinted paint.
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
    Color borderColor;

    switch (variant) {
      case BankaiChipVariant.beginner:
        bg = AppColors.success.withValues(alpha: isDark ? 0.18 : 0.14);
        fg = isDark ? const Color(0xFF7BE3AE) : const Color(0xFF135A37);
        borderColor = AppColors.success.withValues(alpha: isDark ? 0.35 : 0.45);
      case BankaiChipVariant.intermediate:
        bg = AppColors.marigold.withValues(alpha: isDark ? 0.18 : 0.20);
        fg = isDark ? AppColors.marigold : AppColors.deepAubergine;
        borderColor = AppColors.marigold.withValues(
          alpha: isDark ? 0.42 : 0.65,
        );
      case BankaiChipVariant.advanced:
        bg = AppColors.error.withValues(alpha: isDark ? 0.18 : 0.14);
        fg = isDark ? const Color(0xFFFF8E8E) : const Color(0xFFA11F1F);
        borderColor = AppColors.error.withValues(alpha: isDark ? 0.35 : 0.45);
      case BankaiChipVariant.category:
        bg = Colors.transparent;
        fg = isDark ? AppColors.iceSilver : AppColors.deepAubergine;
        borderColor = isDark
            ? AppColors.courtLineDark
            : AppColors.courtLineLight;
      case BankaiChipVariant.outline:
        bg = Colors.transparent;
        fg = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        borderColor = isDark ? AppColors.darkOutline : AppColors.lightOutline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.roundedPill,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: AppTypography.chipLabel.copyWith(
                fontFamily: AppTypography.scoreboardFamily,
                color: fg,
                fontSize: 12,
                height: 15 / 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
