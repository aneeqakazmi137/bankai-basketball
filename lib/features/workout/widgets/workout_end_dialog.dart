import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';

/// Confirmation dialog when exiting or ending an in-progress workout early.
///
/// Follows PRD section 14.4.
class WorkoutEndDialog extends StatelessWidget {
  const WorkoutEndDialog({
    required this.canSaveProgress,
    required this.onKeepGoing,
    required this.onSaveProgress,
    required this.onDiscard,
    super.key,
  });

  final bool canSaveProgress;
  final VoidCallback onKeepGoing;
  final VoidCallback onSaveProgress;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: AppSpacing.roundedHero),
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 26, height: 3, color: AppColors.marigold),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'End Workout Early?',
            style: AppTypography.sectionTitle.copyWith(
              fontSize: 22,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
      content: Text(
        canSaveProgress
            ? 'You have completed drills. You can save your partial progress or discard this session.'
            : 'No drills were completed yet. Exiting will discard this session.',
        style: AppTypography.bodySmall.copyWith(
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
          height: 1.5,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BankaiPrimaryButton(
              label: 'KEEP GOING',
              onPressed: () {
                Navigator.of(context).pop();
                onKeepGoing();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            if (canSaveProgress) ...[
              BankaiSecondaryButton(
                label: 'SAVE PARTIAL PROGRESS',
                icon: Icons.save_outlined,
                onPressed: () {
                  Navigator.of(context).pop();
                  onSaveProgress();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDiscard();
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('DISCARD WORKOUT'),
            ),
          ],
        ),
      ],
    );
  }
}
