import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Screen displayed upon workout completion.
///
/// Follows PRD section 11.7.
class WorkoutSummaryScreen extends ConsumerWidget {
  const WorkoutSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workoutRunnerProvider);
    final session = state?.sessionResult;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Summary')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No workout session to summarize.'),
              const SizedBox(height: AppSpacing.md),
              BankaiPrimaryButton(
                label: 'RETURN TO HOME',
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      );
    }

    final isPartial = session.isPartial;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ref.read(workoutRunnerProvider.notifier).clear();
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        appBar: AppBar(
          title: const Text('WORKOUT SUMMARY'),
          automaticallyImplyLeading: false,
          elevation: 0,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenMarginHorizontal,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          const SizedBox(height: AppSpacing.md),

                          // 1. Celebration Hero Card
                          BankaiHeroCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isPartial
                                          ? 'PARTIAL WORKOUT'
                                          : 'SESSION COMPLETE',
                                      style: AppTypography.chipLabel.copyWith(
                                        color: AppColors.marigold,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.sports_basketball,
                                      color: AppColors.marigold,
                                      size: 24,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  isPartial
                                      ? 'SESSION RECORDED'
                                      : 'WORKOUT COMPLETE!',
                                  style: AppTypography.headline.copyWith(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  session.workoutName,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.iceSilver,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppSpacing.lg),

                          // 2. Quick Stat Tiles
                          Row(
                            children: [
                              Expanded(
                                child: BankaiStatTile(
                                  label: 'ACTIVE TIME',
                                  value: session.formattedActiveDuration,
                                  unit: '',
                                  icon: Icons.timer_outlined,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: BankaiStatTile(
                                  label: 'COMPLETED',
                                  value:
                                      '${session.completedDrillsCount}/${session.totalDrillsCount}',
                                  unit: 'DRILLS',
                                  icon: Icons.check_circle_outline,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppSpacing.lg),

                          // 3. Drill Breakdown Header
                          Text(
                            'DRILLS SUMMARY',
                            style: AppTypography.label.copyWith(
                              color: AppColors.marigold,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          const SizedBox(height: AppSpacing.sm),

                          // 4. Drill Results List
                          ...session.drillResults.map((result) {
                            return Container(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: BankaiCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Row(
                                  children: [
                                    Icon(
                                      result.isCompleted
                                          ? Icons.check_circle
                                          : Icons.cancel_outlined,
                                      color: result.isCompleted
                                          ? AppColors.success
                                          : AppColors.error,
                                      size: 22,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            result.drillName,
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${result.actualSets}/${result.plannedSets} Sets • ${result.category.replaceAll("_", " ").toUpperCase()}',
                                            style: AppTypography.chipLabel
                                                .copyWith(
                                                  color: isDark
                                                      ? AppColors
                                                            .darkTextSecondary
                                                      : AppColors
                                                            .lightTextSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (result.isCompleted)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.marigold.withValues(
                                            alpha: 0.15,
                                          ),
                                          borderRadius: AppSpacing.roundedSm,
                                        ),
                                        child: Text(
                                          '+10 XP',
                                          style: AppTypography.chipLabel
                                              .copyWith(
                                                color: AppColors.marigold,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),

                    // 5. Bottom Return Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: BankaiPrimaryButton(
                        label: 'DONE (RETURN HOME)',
                        icon: Icons.home_rounded,
                        onPressed: () {
                          ref.read(workoutRunnerProvider.notifier).clear();
                          context.go('/home');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
