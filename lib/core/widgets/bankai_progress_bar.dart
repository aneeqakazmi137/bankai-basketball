import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Progress track styled as a painted lane.
///
/// Follows PRD section 12.5: 8 dp tall, Marigold on an outline track.
class BankaiProgressBar extends StatelessWidget {
  const BankaiProgressBar({
    required this.progress,
    this.height = 8.0,
    this.progressColor = AppColors.marigold,
    this.backgroundColor,
    this.showTicks = false,
    this.ticks = 10,
    super.key,
  });

  /// Progress fraction from 0.0 to 1.0.
  final double progress;
  final double height;
  final Color progressColor;
  final Color? backgroundColor;

  /// Adds scoreboard hash marks across the track.
  final bool showTicks;
  final int ticks;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor =
        backgroundColor ??
        (isDark
            ? AppColors.darkOutline.withValues(alpha: 0.5)
            : AppColors.lightOutline.withValues(alpha: 0.6));
    final tickColor = isDark
        ? AppColors.scoreboard.withValues(alpha: 0.35)
        : Colors.white.withValues(alpha: 0.55);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final filledWidth = totalWidth * clamped;

        return SizedBox(
          height: height,
          width: totalWidth,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                width: filledWidth,
                height: height,
                decoration: BoxDecoration(
                  color: progressColor,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    if (isDark && clamped > 0.05)
                      BoxShadow(
                        color: progressColor.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 1),
                      ),
                  ],
                ),
              ),
              if (showTicks)
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      ticks,
                      (_) =>
                          Container(width: 1, height: height, color: tickColor),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
