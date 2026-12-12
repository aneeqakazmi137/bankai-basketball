import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';

/// Segmented drill progress bar for the top of the workout runner.
///
/// Follows PRD section 11.6.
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

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenMarginHorizontal,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: List.generate(totalDrills, (index) {
          final isCompleted = index < currentDrillIndex;
          final isCurrent = index == currentDrillIndex;

          Color segmentColor;
          if (isCompleted) {
            segmentColor = AppColors.success;
          } else if (isCurrent) {
            segmentColor = AppColors.marigold;
          } else {
            segmentColor = isDark
                ? AppColors.darkOutline.withValues(alpha: 0.5)
                : AppColors.lightOutline;
          }

          return Expanded(
            child: Container(
              height: 4,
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
    );
  }
}
