import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Custom minutes bar chart widget for ProgressScreen.
///
/// Cleanly isolated so it can be upgraded to `fl_chart` if added later.
class MinutesBarChart extends StatelessWidget {
  const MinutesBarChart({
    required this.labels,
    required this.minutes,
    super.key,
  });

  final List<String> labels;
  final List<int> minutes;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final gridColor = isDark
        ? AppColors.darkOutline.withValues(alpha: 0.45)
        : AppColors.lightOutline;
    final barActiveColor = isDark
        ? AppColors.marigold
        : AppColors.deepAubergine;
    final barEmptyColor = isDark
        ? AppColors.darkOutline.withValues(alpha: 0.35)
        : AppColors.iceSilver;

    final count = labels.length < minutes.length
        ? labels.length
        : minutes.length;
    if (count == 0) return const SizedBox.shrink();

    final maxVal = minutes.take(count).fold<int>(0, (m, v) => v > m ? v : m);
    final scaleMax = maxVal > 0 ? maxVal : 30;
    const chartHeight = 120.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: chartHeight + 28,
          child: Stack(
            children: [
              // Subtle horizontal reference grid lines
              Positioned.fill(
                bottom: 24,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _GridLine(
                      label: '${scaleMax}m',
                      color: gridColor,
                      textColor: secondaryText,
                    ),
                    _GridLine(
                      label: '${(scaleMax / 2).round()}m',
                      color: gridColor,
                      textColor: secondaryText,
                    ),
                    _GridLine(
                      label: '0m',
                      color: gridColor,
                      textColor: secondaryText,
                    ),
                  ],
                ),
              ),
              // Bars row
              Positioned.fill(
                left: 36,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(count, (index) {
                    final val = minutes[index];
                    final ratio = val > 0
                        ? (val / scaleMax).clamp(0.1, 1.0)
                        : 0.04;
                    final maxBarHeight = (chartHeight - 14).clamp(
                      24.0,
                      chartHeight,
                    );
                    final barHeight = maxBarHeight * ratio;

                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (val > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text(
                                '$val',
                                style: AppTypography.chipLabel.copyWith(
                                  fontSize: 10,
                                  color: barActiveColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          Container(
                            width: count > 7 ? 16 : 24,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: val > 0 ? barActiveColor : barEmptyColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                                bottom: Radius.circular(3),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            labels[index],
                            style: AppTypography.chipLabel.copyWith(
                              color: secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GridLine extends StatelessWidget {
  const _GridLine({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              fontSize: 10,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Container(height: 1, color: color)),
      ],
    );
  }
}
