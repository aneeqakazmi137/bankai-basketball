import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/domain/models/drill.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/widgets/drill_animation_demonstration.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Full drill details screen with exemplary movement demonstration.
///
/// Follows PRD section 11.4:
/// Includes side-by-side animated demonstration alongside coaching steps,
/// responsive layout safety, and high-contrast styling.
class DrillDetailScreen extends ConsumerStatefulWidget {
  const DrillDetailScreen({required this.drillId, super.key});

  final String drillId;

  @override
  ConsumerState<DrillDetailScreen> createState() => _DrillDetailScreenState();
}

class _DrillDetailScreenState extends ConsumerState<DrillDetailScreen> {
  bool _forceSideBySide = false;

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

  @override
  Widget build(BuildContext context) {
    final drill = ref.watch(drillByIdProvider(widget.drillId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    if (drill == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Drill Details')),
        body: const Center(child: Text('Drill not found.')),
      );
    }

    final isSelected = ref
        .watch(workoutBuilderProvider)
        .any((item) => item.drill.id == drill.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(drill.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/train');
            }
          },
        ),
        actions: [
          IconButton(
            tooltip: _forceSideBySide
                ? 'Switch to stacked view'
                : 'Switch to side-by-side view',
            icon: Icon(
              _forceSideBySide
                  ? Icons.view_agenda_outlined
                  : Icons.view_column_outlined,
              color: isDark ? AppColors.marigold : AppColors.deepAubergine,
            ),
            onPressed: () {
              setState(() {
                _forceSideBySide = !_forceSideBySide;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Hero Summary Header Card
                  _buildHeroCard(drill),

                  const SizedBox(height: AppSpacing.sectionGapVertical),

                  // 2. Demonstration & Instructions Layout
                  if (MediaQuery.sizeOf(context).width >= 640 ||
                      _forceSideBySide)
                    _buildSideBySideContent(drill, secondaryTextColor)
                  else
                    _buildStackedContent(drill, secondaryTextColor),

                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.center,
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: BankaiSecondaryButton(
                      label: isSelected
                          ? 'IN WORKOUT BUILDER'
                          : 'ADD TO BUILDER',
                      icon: isSelected ? Icons.check : Icons.add,
                      onPressed: () {
                        ref
                            .read(workoutBuilderProvider.notifier)
                            .toggleDrill(drill);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: BankaiPrimaryButton(
                      label: 'START DRILL',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () {
                        final singleDrillWorkout = Workout.fromSingleDrill(
                          drill,
                        );
                        ref
                            .read(workoutRunnerProvider.notifier)
                            .initializeWorkout(singleDrillWorkout);
                        context.push('/workout/runner');
                      },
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

  Widget _buildHeroCard(Drill drill) {
    return BankaiHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chips Row
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              BankaiChip(
                label: drill.category.replaceAll('_', ' '),
                variant: BankaiChipVariant.category,
              ),
              BankaiChip(
                label: drill.difficulty,
                variant: _getDifficultyVariant(drill.difficulty),
              ),
              BankaiChip(
                label: drill.type == 'timed' ? 'TIMED' : 'REPS',
                variant: BankaiChipVariant.outline,
              ),
              if (drill.solo)
                const BankaiChip(
                  label: 'SOLO FRIENDLY',
                  variant: BankaiChipVariant.outline,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            drill.name,
            style: AppTypography.headline.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            drill.description,
            style: AppTypography.body.copyWith(
              color: AppColors.iceSilver.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatColumn(value: '${drill.sets}', label: 'SETS'),
              _StatColumn(
                value: drill.type == 'timed'
                    ? '${drill.durationSeconds}s'
                    : '${drill.reps}',
                label: drill.type == 'timed' ? 'WORK' : 'REPS',
              ),
              _StatColumn(value: '${drill.restSeconds}s', label: 'REST'),
              _StatColumn(value: '~${drill.estimatedMinutes}m', label: 'TOTAL'),
            ],
          ),
        ],
      ),
    );
  }

  /// Side-by-side layout: Demonstration on Left, Coaching Steps on Right
  Widget _buildSideBySideContent(Drill drill, Color secondaryTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Animated Movement Demo + Equipment
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BankaiSectionHeader(
                    title: 'DEMONSTRATION',
                    icon: Icons.sports_basketball,
                  ),
                  DrillAnimationDemonstration(
                    category: drill.category,
                    drillName: drill.name,
                    height: 250,
                  ),
                  const SizedBox(height: AppSpacing.sectionGapVertical),
                  _buildEquipmentAndGoalsCard(drill, secondaryTextColor),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            // Right Column: Instructions & Coaching Tips
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BankaiSectionHeader(
                    title: 'STEP-BY-STEP INSTRUCTIONS',
                    icon: Icons.format_list_numbered,
                  ),
                  _buildInstructionsCard(drill),
                  if (drill.coachingTips.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sectionGapVertical),
                    const BankaiSectionHeader(
                      title: 'COACHING KEYS',
                      icon: Icons.lightbulb_outline,
                    ),
                    _buildCoachingTipsCard(drill),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Standard Stacked layout for compact phone viewports
  Widget _buildStackedContent(Drill drill, Color secondaryTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Exemplary Animated Demonstration Card
        const BankaiSectionHeader(
          title: 'MOVEMENT DEMONSTRATION',
          icon: Icons.sports_basketball,
        ),
        DrillAnimationDemonstration(
          category: drill.category,
          drillName: drill.name,
          height: 220,
        ),

        const SizedBox(height: AppSpacing.sectionGapVertical),

        // 2. Step-by-Step Instructions
        const BankaiSectionHeader(
          title: 'STEP-BY-STEP INSTRUCTIONS',
          icon: Icons.format_list_numbered,
        ),
        _buildInstructionsCard(drill),

        const SizedBox(height: AppSpacing.sectionGapVertical),

        // 3. Coaching Tips
        if (drill.coachingTips.isNotEmpty) ...[
          const BankaiSectionHeader(
            title: 'COACHING KEYS & TECHNIQUE',
            icon: Icons.lightbulb_outline,
          ),
          _buildCoachingTipsCard(drill),
          const SizedBox(height: AppSpacing.sectionGapVertical),
        ],

        // 4. Equipment & Focus Goals
        const BankaiSectionHeader(
          title: 'EQUIPMENT & GOALS',
          icon: Icons.fitness_center_outlined,
        ),
        _buildEquipmentAndGoalsCard(drill, secondaryTextColor),
      ],
    );
  }

  Widget _buildInstructionsCard(Drill drill) {
    return BankaiCard(
      child: Column(
        children: List.generate(drill.instructions.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.marigold,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: AppTypography.chipLabel.copyWith(
                      color: AppColors.deepAubergine,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    drill.instructions[index],
                    style: AppTypography.body.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCoachingTipsCard(Drill drill) {
    return BankaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: drill.coachingTips.map((tip) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.marigold,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(tip, style: AppTypography.bodyMedium)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEquipmentAndGoalsCard(Drill drill, Color secondaryTextColor) {
    return BankaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EQUIPMENT NEEDED',
            style: AppTypography.chipLabel.copyWith(color: secondaryTextColor),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: drill.equipment.map((eq) {
              return BankaiChip(label: eq, variant: BankaiChipVariant.category);
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'TARGET SKILLS & GOALS',
            style: AppTypography.chipLabel.copyWith(color: secondaryTextColor),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: drill.goals.map((goal) {
              return BankaiChip(
                label: goal,
                variant: BankaiChipVariant.outline,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.statNumber.copyWith(
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            color: AppColors.iceSilver.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}
