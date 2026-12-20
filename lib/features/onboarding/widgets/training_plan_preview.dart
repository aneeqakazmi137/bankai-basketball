import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_reveal.dart';
import 'package:bankai_basketball/domain/models/training_plan.dart';
import 'package:bankai_basketball/features/onboarding/models/onboarding_options.dart';

/// Read-only view of the locally generated [TrainingPlan].
class TrainingPlanPreview extends StatelessWidget {
  const TrainingPlanPreview({
    required this.plan,
    required this.goals,
    required this.weaknesses,
    required this.focus,
    super.key,
  });

  final TrainingPlan plan;
  final List<String> goals;
  final List<String> weaknesses;
  final List<String> focus;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 22, height: 2, color: AppColors.marigold),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'PLAN READY',
              style: AppTypography.label.copyWith(
                color: AppColors.marigold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Your plan, ${plan.playerName}', style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          plan.welcomeMessage,
          style: AppTypography.bodyMedium.copyWith(color: secondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            BankaiChip(label: positionLabel(plan.position)),
            BankaiChip(
              label: '${_levelLabel(plan.skillLevel)} level',
              variant: BankaiChipVariant.beginner,
            ),
            BankaiChip(label: '${plan.estimatedMinutes} min of drills'),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('TRAINING PRIORITIES', style: _sectionStyle(secondary)),
        const SizedBox(height: AppSpacing.sm),
        if (plan.priorities.isEmpty)
          Text(
            'No priorities yet. Every skill stays in the library.',
            style: AppTypography.bodySmall.copyWith(color: secondary),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: plan.priorities
                .map(
                  (priority) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.paintWashDark
                          : AppColors.paintWashLight,
                      borderRadius: AppSpacing.roundedSm,
                      border: Border.all(
                        color: AppColors.marigold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      '${priority.label}  ${priority.weight.round()}',
                      style: AppTypography.label.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: AppSpacing.xl),
        Text('RECOMMENDED DRILLS', style: _sectionStyle(secondary)),
        const SizedBox(height: AppSpacing.sm),
        BankaiCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < plan.drills.length; i++) ...[
                _PlanRow(
                  index: i + 1,
                  title: plan.drills[i].name,
                  meta:
                      '${plan.drills[i].category.replaceAll('_', ' ')} · '
                      '${plan.drills[i].difficulty} · '
                      '${plan.drills[i].estimatedMinutes} min',
                ),
                if (i < plan.drills.length - 1)
                  Divider(
                    height: 1,
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                    color: isDark
                        ? AppColors.courtLineDark
                        : AppColors.courtLineLight,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('RECOMMENDED WORKOUTS', style: _sectionStyle(secondary)),
        const SizedBox(height: AppSpacing.sm),
        if (plan.workouts.isEmpty)
          Text(
            'No workout matched the plan. The drill list is ready to use.',
            style: AppTypography.bodySmall.copyWith(color: secondary),
          )
        else
          BankaiCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < plan.workouts.length; i++) ...[
                  _PlanRow(
                    index: i + 1,
                    title: plan.workouts[i].name,
                    meta:
                        '${plan.workouts[i].difficulty} · '
                        '${plan.workouts[i].estimatedMinutes} min · '
                        '${plan.workouts[i].totalDrills} drills',
                  ),
                  if (i < plan.workouts.length - 1)
                    Divider(
                      height: 1,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                      color: isDark
                          ? AppColors.courtLineDark
                          : AppColors.courtLineLight,
                    ),
                ],
              ],
            ),
          ),
        if (weaknesses.isNotEmpty || goals.isNotEmpty || focus.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('WHAT YOU TOLD US', style: _sectionStyle(secondary)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ...weaknesses.map(
                (id) => BankaiChip(
                  label: id.replaceAll('_', ' '),
                  variant: BankaiChipVariant.intermediate,
                ),
              ),
              ...goals.map((id) => BankaiChip(label: id.replaceAll('_', ' '))),
              ...focus.map((id) => BankaiChip(label: id.replaceAll('_', ' '))),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'You can change these answers in Profile at any time.',
            style: AppTypography.bodySmall.copyWith(color: secondary),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  TextStyle _sectionStyle(Color color) =>
      AppTypography.label.copyWith(color: color, letterSpacing: 1.1);

  String _levelLabel(String skillLevel) {
    if (skillLevel.isEmpty) return 'Beginner';
    return '${skillLevel[0].toUpperCase()}${skillLevel.substring(1)}';
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.index,
    required this.title,
    required this.meta,
  });

  final int index;
  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return BankaiReveal(
      index: index,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                index.toString().padLeft(2, '0'),
                style: AppTypography.statNumber.copyWith(
                  fontSize: 17,
                  color: AppColors.marigold,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta.toUpperCase(),
                    style: AppTypography.chipLabel.copyWith(color: secondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
