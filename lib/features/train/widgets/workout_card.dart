import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/screens/workout_detail_screen.dart';

/// Card displaying a preset [WorkoutTemplate] in the Train library or rail.
///
/// The estimate is the loudest element: this is a session you can schedule,
/// so the minute count reads like a tip-off time on the board.
class WorkoutCard extends StatelessWidget {
  const WorkoutCard({
    required this.workout,
    this.reasonBadge,
    this.compact = false,
    this.onTap,
    super.key,
  });

  final WorkoutTemplate workout;
  final String? reasonBadge;
  final bool compact;
  final VoidCallback? onTap;

  void _openDetail(BuildContext context) {
    if (onTap != null) {
      onTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            WorkoutDetailScreen(workoutId: workout.id, workout: workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final catInfo = getSkillCategoryInfo(workout.primaryCategory);

    if (compact) {
      return SizedBox(
        width: 224,
        child: BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => _openDetail(context),
          accentColor: AppColors.marigold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(catInfo.icon, size: 14, color: accentColor),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      (reasonBadge ?? catInfo.title).toUpperCase(),
                      style: AppTypography.chipLabel.copyWith(
                        color: secondaryColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Text(
                workout.name,
                style: AppTypography.titleMedium.copyWith(
                  color: primaryColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${workout.estimatedMinutes}',
                    style: AppTypography.statNumber.copyWith(
                      color: accentColor,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      'MIN',
                      style: AppTypography.chipLabel.copyWith(
                        color: secondaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${workout.totalDrills} DRILLS',
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return BankaiCard(
      padding: EdgeInsets.zero,
      onTap: () => _openDetail(context),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MinuteBlock(
              minutes: workout.estimatedMinutes,
              accentColor: accentColor,
              isDark: isDark,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    catInfo.title.toUpperCase(),
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    workout.name,
                    style: AppTypography.titleMedium.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    workout.description,
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _MetaText(
                        label:
                            '${workout.difficulty.toUpperCase()} • ${workout.totalDrills} DRILLS',
                        color: secondaryColor,
                      ),
                      if (reasonBadge != null)
                        BankaiChip(
                          label: reasonBadge!,
                          variant: BankaiChipVariant.intermediate,
                          icon: Icons.auto_awesome,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.chevron_right, size: 20, color: secondaryColor),
          ],
        ),
      ),
    );
  }
}

class _MinuteBlock extends StatelessWidget {
  const _MinuteBlock({
    required this.minutes,
    required this.accentColor,
    required this.isDark,
  });

  final int minutes;
  final Color accentColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.paintWashDark : AppColors.paintWashLight,
        borderRadius: AppSpacing.roundedSm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$minutes',
            style: AppTypography.statNumber.copyWith(
              color: accentColor,
              fontSize: 25,
            ),
          ),
          Text(
            'MIN',
            style: AppTypography.chipLabel.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.chipLabel.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
