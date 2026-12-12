import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Large digital display showing active countdown seconds or target reps.
///
/// Follows PRD section 11.6 and AGENTS.md big number athletic styling.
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isTimed) {
      final remaining = _calculateRemainingSeconds();
      final isUrgent = remaining <= 5 && isTimedSetRunning;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: AppSpacing.roundedHero,
              border: Border.all(
                color: isUrgent
                    ? AppColors.error
                    : (isTimedSetRunning
                          ? AppColors.marigold
                          : (isDark
                                ? AppColors.darkOutline
                                : AppColors.lightOutline)),
                width: isTimedSetRunning ? 2.5 : 1.5,
              ),
              boxShadow: isTimedSetRunning
                  ? [
                      BoxShadow(
                        color: (isUrgent ? AppColors.error : AppColors.marigold)
                            .withValues(alpha: 0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Text(
              _formatTime(remaining),
              style: AppTypography.display.copyWith(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
                color: isUrgent
                    ? AppColors.error
                    : (isDark ? Colors.white : AppColors.deepAubergine),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isTimedSetRunning ? 'TIME REMAINING' : 'READY TO START',
            style: AppTypography.chipLabel.copyWith(
              color: isTimedSetRunning
                  ? AppColors.marigold
                  : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    // Reps-based Drill Display
    final target = item.effectiveReps;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: AppSpacing.roundedHero,
            border: Border.all(
              color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
              width: 2.0,
            ),
          ),
          child: Text(
            '$target',
            style: AppTypography.display.copyWith(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: AppColors.marigold,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          item.drill.tracking == 'makes' ? 'TARGET MAKES' : 'TARGET REPS',
          style: AppTypography.chipLabel.copyWith(
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
