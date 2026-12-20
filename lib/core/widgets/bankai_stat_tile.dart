import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';

/// Scoreboard-style metric tile: small label, oversized numeral, unit.
///
/// The marigold tick under the number is the only decoration; it reads as a
/// painted line on a scoreboard rather than a generic dashboard card.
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
    final valueColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final accent = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return BankaiCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.chipLabel.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null)
                Icon(
                  icon,
                  size: 15,
                  color: (iconColor ?? accent).withValues(alpha: 0.9),
                ),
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
                    color: valueColor,
                    fontSize: 30,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 3),
                Text(
                  unit!,
                  style: AppTypography.chipLabel.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Container(width: 18, height: 2, color: accent),
        ],
      ),
    );
  }
}
