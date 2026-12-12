import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Full-screen rest interval view displayed between sets or drills.
///
/// Follows PRD section 11.6 and 14.3.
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

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rest Header
            Text(
              'REST & RECOVER',
              style: AppTypography.label.copyWith(
                color: AppColors.marigold,
                letterSpacing: 2.0,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Big Rest Countdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: AppSpacing.roundedHero,
                border: Border.all(color: AppColors.marigold, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.marigold.withValues(alpha: 0.15),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Text(
                _formatTime(remaining),
                style: AppTypography.display.copyWith(
                  fontSize: 68,
                  fontWeight: FontWeight.w900,
                  color: AppColors.marigold,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Controls: +15s and Skip Rest
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onAdd15Seconds,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('+15 SEC'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: isDark
                        ? AppColors.iceSilver
                        : AppColors.deepAubergine,
                    side: BorderSide(
                      color: isDark
                          ? AppColors.darkOutline
                          : AppColors.lightOutline,
                      width: 1.5,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                ElevatedButton.icon(
                  onPressed: onSkipRest,
                  icon: const Icon(Icons.skip_next, size: 20),
                  label: const Text('SKIP REST'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: AppColors.marigold,
                    foregroundColor: AppColors.deepAubergine,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Next Drill Preview
            if (nextItem != null) ...[
              BankaiCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.marigold.withValues(alpha: 0.15),
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      child: const Icon(
                        Icons.sports_basketball,
                        color: AppColors.marigold,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UP NEXT',
                            style: AppTypography.chipLabel.copyWith(
                              color: AppColors.marigold,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            nextItem!.drill.name,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
