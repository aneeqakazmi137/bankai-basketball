import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Scoreboard readout for the active set: countdown clock or target reps.
///
/// Follows PRD section 11.6. Like a gym scoreboard, the digits are the loudest
/// element on screen, framed by a single painted hairline.
class RunnerTimerDisplay extends StatelessWidget {
  const RunnerTimerDisplay({
    required this.item,
    required this.isTimedSetRunning,
    this.targetEndTime,
    super.key,
  });

  final WorkoutItem item;
  final bool isTimedSetRunning;
  final DateTime? targetEndTime;

  int _calculateRemainingSeconds() {
    if (!isTimedSetRunning || targetEndTime == null) {
      return item.effectiveDurationSeconds;
    }
    final diff = targetEndTime!.difference(DateTime.now()).inSeconds;
    return diff.clamp(0, 7200);
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isTimed = item.drill.type == 'timed';

    if (isTimed) {
      final remaining = _calculateRemainingSeconds();
      final isUrgent = remaining <= 5 && isTimedSetRunning;
      final isLive = isTimedSetRunning && !isUrgent;

      final digitColor = isUrgent
          ? AppColors.error
          : (isLive ? AppColors.marigold : AppColors.darkTextPrimary);
      final labelColor = isUrgent
          ? AppColors.error
          : (isLive
                ? AppColors.marigold
                : AppColors.iceSilver.withValues(alpha: 0.62));

      return _ScoreboardPanel(
        borderColor: isUrgent
            ? AppColors.error.withValues(alpha: 0.8)
            : (isLive
                  ? AppColors.marigold.withValues(alpha: 0.55)
                  : AppColors.courtLineDark),
        label: isUrgent
            ? 'FINAL SECONDS'
            : (isTimedSetRunning ? 'TIME REMAINING' : 'READY TO START'),
        labelColor: labelColor,
        digits: _formatTime(remaining),
        digitColor: digitColor,
      );
    }

    return _ScoreboardPanel(
      borderColor: AppColors.marigold.withValues(alpha: 0.45),
      label: item.drill.tracking == 'makes' ? 'TARGET MAKES' : 'TARGET REPS',
      labelColor: AppColors.iceSilver.withValues(alpha: 0.62),
      digits: '${item.effectiveReps}',
      digitColor: AppColors.marigold,
    );
  }
}

/// A near-black court panel with tabular digits and a marigold tick.
class _ScoreboardPanel extends StatelessWidget {
  const _ScoreboardPanel({
    required this.borderColor,
    required this.label,
    required this.labelColor,
    required this.digits,
    required this.digitColor,
  });

  final Color borderColor;
  final String label;
  final Color labelColor;
  final String digits;
  final Color digitColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.scoreboard,
        borderRadius: AppSpacing.roundedMd,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            digits,
            style: AppTypography.scoreboardNumber.copyWith(
              color: digitColor,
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
    );
  }
}
