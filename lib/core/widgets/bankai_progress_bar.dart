import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';

/// Rounded progress bar for XP, workouts, and challenge milestones.
///
/// Follows PRD section 12.5: 8 dp tall, Marigold on outline track, rounded.
class BankaiProgressBar extends StatelessWidget {
  const BankaiProgressBar({
    required this.progress,
    this.height = 8.0,
    this.progressColor = AppColors.marigold,
    this.backgroundColor,
    super.key,
  });

  /// Progress fraction from 0.0 to 1.0.
  final double progress;
  final double height;
  final Color progressColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor =
        backgroundColor ??
        (isDark
            ? AppColors.darkOutline.withValues(alpha: 0.6)
            : AppColors.lightOutline);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final filledWidth = totalWidth * clamped;

        return Container(
          height: height,
          width: totalWidth,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: AppSpacing.roundedPill,
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: filledWidth,
            height: height,
            decoration: BoxDecoration(
              color: progressColor,
              borderRadius: AppSpacing.roundedPill,
              boxShadow: [
                if (isDark && clamped > 0.05)
                  BoxShadow(
                    color: progressColor.withValues(alpha: 0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
