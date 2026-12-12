import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Card displaying a single basketball drill in the training library.
class DrillCard extends ConsumerWidget {
  const DrillCard({required this.drill, super.key});

  final Drill drill;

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

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'ball_handling':
        return Icons.sports_basketball;
      case 'shooting':
        return Icons.adjust;
      case 'finishing':
        return Icons.sports_handball;
      case 'defense':
        return Icons.shield_outlined;
      case 'athleticism':
        return Icons.bolt;
      case 'conditioning':
        return Icons.speed;
      case 'passing':
        return Icons.swap_horiz;
      default:
        return Icons.fitness_center;
    }
  }

  String _formatCategory(String cat) {
    return cat.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final isSelected = ref
        .watch(workoutBuilderProvider)
        .any((item) => item.drill.id == drill.id);

    return BankaiCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () {
        context.push('/train/drill/${drill.id}');
      },
      borderColor: isSelected
          ? AppColors.marigold
          : (isDark ? AppColors.darkOutline : AppColors.lightOutline),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category Icon, Name, and Quick Add Toggle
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
                    color: isSelected
                        ? AppColors.marigold
                        : (isDark
                              ? AppColors.darkOutline
                              : AppColors.lightOutline),
                  ),
                ),
                child: Icon(
                  _getCategoryIcon(drill.category),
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
                      _formatCategory(drill.category),
                      style: AppTypography.chipLabel.copyWith(
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      drill.name,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Add / Remove from Workout Builder Button
              IconButton(
                icon: Icon(
                  isSelected ? Icons.check_circle : Icons.add_circle_outline,
                  color: isSelected
                      ? AppColors.marigold
                      : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightPrimary),
                  size: 26,
                ),
                tooltip: isSelected ? 'Remove from workout' : 'Add to workout',
                onPressed: () {
                  ref.read(workoutBuilderProvider.notifier).toggleDrill(drill);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Short description
          Text(
            drill.description,
            style: AppTypography.bodySmall.copyWith(color: secondaryTextColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          // Footer chips row
          Row(
            children: [
              BankaiChip(
                label: drill.difficulty,
                variant: _getDifficultyVariant(drill.difficulty),
              ),
              const SizedBox(width: AppSpacing.xs),
              BankaiChip(
                label: drill.formattedTarget,
                variant: BankaiChipVariant.outline,
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 14,
                    color: AppColors.marigold,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    drill.formattedDuration,
                    style: AppTypography.chipLabel.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
