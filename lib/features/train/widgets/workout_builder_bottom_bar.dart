import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/widgets/workout_builder_sheet.dart';

/// Floating bottom tray that appears when drills are selected in the builder.
class WorkoutBuilderBottomBar extends ConsumerWidget {
  const WorkoutBuilderBottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(workoutBuilderCountProvider);
    final duration = ref.watch(workoutBuilderDurationProvider);

    if (count == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.deepAubergine,
        border: Border(
          top: BorderSide(
            color: AppColors.marigold.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.scoreboard.withValues(alpha: 0.5),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    '$count',
                    style: AppTypography.statNumber.copyWith(
                      color: AppColors.marigold,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        count == 1 ? 'DRILL' : 'DRILLS',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.iceSilver,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.7,
                        ),
                      ),
                      Text(
                        '~$duration MIN',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.iceSilver.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const WorkoutBuilderSheet(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      backgroundColor: AppColors.marigold,
                      foregroundColor: AppColors.deepAubergine,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.tune, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'BUILD WORKOUT',
                          style: AppTypography.button.copyWith(
                            color: AppColors.deepAubergine,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
