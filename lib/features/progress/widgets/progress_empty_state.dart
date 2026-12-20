import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';

/// Empty Progress preview: shows the shape of the dashboard to come without
/// inventing any numbers, streaks or sessions (PRD 17.2).
class ProgressEmptyState extends StatelessWidget {
  const ProgressEmptyState({required this.onStartTraining, super.key});

  final VoidCallback onStartTraining;

  static const List<double> _ghostBarHeights = [18, 34, 26, 44, 30, 22, 38];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final ghostColor = isDark
        ? AppColors.paintWashDark
        : AppColors.paintWashLight;

    return RefreshIndicator(
      color: AppColors.marigold,
      onRefresh: () async {},
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Your progress dashboard',
            style: AppTypography.headline.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Finish one workout and this screen fills with your minutes, streaks, and records.',
            style: AppTypography.bodyMedium.copyWith(color: secondaryColor),
          ),
          const SizedBox(height: AppSpacing.xl),
          BankaiCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WEEKLY MINUTES',
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 56,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (
                        var index = 0;
                        index < _ghostBarHeights.length;
                        index++
                      )
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                              height: _ghostBarHeights[index],
                              decoration: BoxDecoration(
                                color: ghostColor,
                                borderRadius: AppSpacing.roundedSm,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  height: 1,
                  color: isDark
                      ? AppColors.courtLineDark
                      : AppColors.courtLineLight,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'ACTIVITY',
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List<Widget>.generate(
                    21,
                    (index) => Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: ghostColor,
                        borderRadius: AppSpacing.roundedSm,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          BankaiPrimaryButton(
            label: 'START TRAINING',
            icon: Icons.sports_basketball,
            onPressed: onStartTraining,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
