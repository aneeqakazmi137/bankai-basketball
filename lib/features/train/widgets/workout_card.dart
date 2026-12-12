import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/workout_template.dart';
import 'package:bankai_basketball/features/train/models/skill_category.dart';
import 'package:bankai_basketball/features/train/screens/workout_detail_screen.dart';

/// Card displaying a preset [WorkoutTemplate] in the Train library or horizontal rail.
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

  BankaiChipVariant _getDifficultyVariant(String diff) {
    switch (diff.toLowerCase()) {
      case 'beginner':
        return BankaiChipVariant.beginner;
      case 'intermediate':
        return BankaiChipVariant.intermediate;
      case 'advanced':
        return BankaiChipVariant.advanced;
      default:
        return BankaiChipVariant.category;
    }
  }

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
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final catInfo = getSkillCategoryInfo(workout.primaryCategory);

    if (compact) {
      return SizedBox(
        width: 224,
        child: BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => _openDetail(context),
          borderColor: AppColors.marigold.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    catInfo.icon,
                    size: 16,
                    color: isDark
                        ? AppColors.marigold
                        : AppColors.deepAubergine,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      (reasonBadge ?? catInfo.title).toUpperCase(),
                      style: AppTypography.chipLabel.copyWith(
                        fontSize: 10,
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                workout.name,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 13,
                    color: secondaryTextColor,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${workout.estimatedMinutes}m',
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '• ${workout.totalDrills} drills',
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryTextColor,
                    ),
                  ),
                  const Spacer(),
                  BankaiChip(
                    label: workout.difficulty.substring(0, 3),
                    variant: _getDifficultyVariant(workout.difficulty),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return BankaiCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => _openDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.iceSilver.withValues(alpha: 0.6),
                  borderRadius: AppSpacing.roundedSm,
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkOutline
                        : AppColors.lightOutline,
                  ),
                ),
                child: Icon(
                  catInfo.icon,
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      workout.description,
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.chevron_right,
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BankaiChip(
                label: catInfo.title.toUpperCase(),
                variant: BankaiChipVariant.category,
              ),
              BankaiChip(
                label: workout.difficulty,
                variant: _getDifficultyVariant(workout.difficulty),
              ),
              BankaiChip(
                label: '${workout.estimatedMinutes} MIN',
                variant: BankaiChipVariant.outline,
                icon: Icons.timer_outlined,
              ),
              BankaiChip(
                label: '${workout.totalDrills} DRILLS',
                variant: BankaiChipVariant.outline,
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
    );
  }
}
