import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/progress/models/progress_models.dart';

/// 7x5 (35-day) Activity Calendar color grid per PRD section 11.9 & 17.
class ActivityCalendarGrid extends StatelessWidget {
  const ActivityCalendarGrid({required this.cells, super.key});

  final List<DailyActivityCell> cells;

  Color _cellColor(int minutes, bool isDark) {
    if (minutes <= 0) {
      return isDark
          ? AppColors.darkOutline.withValues(alpha: 0.35)
          : AppColors.iceSilver;
    }
    if (minutes < 15) {
      return isDark
          ? AppColors.marigold.withValues(alpha: 0.35)
          : AppColors.deepAubergine.withValues(alpha: 0.35);
    }
    if (minutes < 30) {
      return isDark
          ? AppColors.marigold.withValues(alpha: 0.65)
          : AppColors.deepAubergine.withValues(alpha: 0.68);
    }
    return isDark ? AppColors.marigold : AppColors.deepAubergine;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    // Pad or take up to 35 cells for a clean 7x5 grid
    final normalized = cells.length >= 35
        ? cells.sublist(cells.length - 35)
        : [
            ...List<DailyActivityCell>.generate(
              35 - cells.length,
              (i) => DailyActivityCell(
                date: DateTime.now().subtract(Duration(days: 35 - i)),
                minutes: 0,
                sessions: 0,
              ),
            ),
            ...cells,
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 35,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 1.25,
          ),
          itemBuilder: (context, index) {
            final cell = normalized[index];
            return Tooltip(
              message:
                  '${cell.date.month}/${cell.date.day}: ${cell.minutes} min (${cell.sessions} sessions)',
              child: Container(
                decoration: BoxDecoration(
                  color: _cellColor(cell.minutes, isDark),
                  borderRadius: AppSpacing.roundedSm,
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkOutline.withValues(alpha: 0.4)
                        : AppColors.lightOutline.withValues(alpha: 0.5),
                    width: 0.5,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Less',
              style: AppTypography.chipLabel.copyWith(
                color: secondaryText,
                fontSize: 10,
              ),
            ),
            const SizedBox(width: 6),
            for (final sampleMin in [0, 10, 20, 35]) ...[
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: _cellColor(sampleMin, isDark),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
            const SizedBox(width: 6),
            Text(
              'More',
              style: AppTypography.chipLabel.copyWith(
                color: secondaryText,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
