import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Segmented drill progress rail for the top of the workout runner.
///
/// Follows PRD section 11.6. Reads as a row of chalk hash marks under the
/// courtside scoreboard rather than a generic progress track.
class RunnerProgressBar extends StatelessWidget {
  const RunnerProgressBar({
    required this.totalDrills,
    required this.currentDrillIndex,
    super.key,
  });

  final int totalDrills;
  final int currentDrillIndex;

  @override
  Widget build(BuildContext context) {
    if (totalDrills <= 0) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final currentNumber = (currentDrillIndex + 1).clamp(1, totalDrills);
    final cleared = currentDrillIndex.clamp(0, totalDrills);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMarginHorizontal,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'DRILL ${currentNumber.toString().padLeft(2, '0')}',
                style: AppTypography.chipLabel.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                ' / ${totalDrills.toString().padLeft(2, '0')}',
                style: AppTypography.chipLabel.copyWith(
                  color: secondaryText,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Text(
                '$cleared CLEARED',
                style: AppTypography.chipLabel.copyWith(
                  color: secondaryText,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: List.generate(totalDrills, (index) {
              final isCompleted = index < currentDrillIndex;
              final isCurrent = index == currentDrillIndex;

              Color segmentColor;
              if (isCompleted) {
                segmentColor = AppColors.marigold.withValues(alpha: 0.55);
              } else if (isCurrent) {
                segmentColor = AppColors.marigold;
              } else {
                segmentColor = isDark
                    ? AppColors.courtLineDark
                    : AppColors.courtLineLight;
              }

              return Expanded(
                child: Container(
                  height: isCurrent ? 5 : 3,
                  margin: EdgeInsets.only(
                    right: index < totalDrills - 1 ? AppSpacing.xs : 0,
                  ),
                  decoration: BoxDecoration(
                    color: segmentColor,
                    borderRadius: AppSpacing.roundedPill,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
