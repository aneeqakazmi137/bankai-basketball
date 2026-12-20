import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Full-screen rest interval view displayed between sets or drills.
///
/// Follows PRD section 11.6 and 14.3. Rendered as a courtside clock: the
/// countdown owns the center, the next drill waits on a hairline below.
class RunnerRestView extends StatelessWidget {
  const RunnerRestView({
    required this.restTargetEndTime,
    required this.onAdd15Seconds,
    required this.onSkipRest,
    this.nextItem,
    super.key,
  });

  final DateTime? restTargetEndTime;
  final VoidCallback onAdd15Seconds;
  final VoidCallback onSkipRest;
  final WorkoutItem? nextItem;

  int _calculateRemainingSeconds() {
    if (restTargetEndTime == null) return 0;
    final diff = restTargetEndTime!.difference(DateTime.now()).inSeconds;
    return diff.clamp(0, 7200);
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _calculateRemainingSeconds();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'REST & RECOVER',
              style: AppTypography.chipLabel.copyWith(
                color: AppColors.marigold,
                letterSpacing: 2.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: AppColors.scoreboard,
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(
                  color: AppColors.marigold.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _formatTime(remaining),
                    style: AppTypography.scoreboardNumber.copyWith(
                      color: AppColors.marigold,
                      fontSize: 76,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: 36,
                    height: 2,
                    color: AppColors.marigold.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            Row(
              children: [
                Expanded(
                  child: BankaiSecondaryButton(
                    label: '+15 SEC',
                    icon: Icons.add,
                    onPressed: onAdd15Seconds,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: BankaiPrimaryButton(
                    label: 'SKIP REST',
                    icon: Icons.skip_next,
                    onPressed: onSkipRest,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            if (nextItem != null)
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.courtLineDark
                          : AppColors.courtLineLight,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UP NEXT',
                      style: AppTypography.chipLabel.copyWith(
                        color: AppColors.marigold,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        nextItem!.drill.name,
                        style: AppTypography.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      nextItem!.drill.type == 'timed'
                          ? '${(nextItem!.effectiveDurationSeconds / 60).ceil()} MIN'
                          : '${nextItem!.effectiveReps} ${nextItem!.drill.tracking == 'makes' ? 'MAKES' : 'REPS'}',
                      style: AppTypography.chipLabel.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
