import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';
import 'package:bankai_basketball/domain/models/workout_session_result.dart';
import 'package:bankai_basketball/features/workout/domain/workout_summary_extras.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Screen displayed upon workout completion.
///
/// Follows PRD section 11.7.
class WorkoutSummaryScreen extends ConsumerStatefulWidget {
  const WorkoutSummaryScreen({super.key});

  @override
  ConsumerState<WorkoutSummaryScreen> createState() =>
      _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends ConsumerState<WorkoutSummaryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _levelUpController;
  bool _levelUpAnimationStarted = false;
  bool _levelUpAnimationSkipped = false;

  @override
  void initState() {
    super.initState();
    _levelUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _levelUpController.dispose();
    super.dispose();
  }

  void _ensureLevelUpAnimationStarted() {
    if (_levelUpAnimationStarted) return;
    _levelUpAnimationStarted = true;
    _levelUpController.forward();
  }

  void _skipLevelUpAnimation() {
    if (_levelUpAnimationSkipped) return;
    setState(() {
      _levelUpAnimationSkipped = true;
    });
    _levelUpController.value = 1.0;
  }

  void _exitToHome() {
    ref.read(workoutRunnerProvider.notifier).clear();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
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
                onPressed: _exitToHome,
              ),
            ],
          ),
        ),
      );
    }

    final extras = state?.summaryExtras;
    final xp =
        extras?.xpBreakdown ?? XpBreakdownData.fromSessionResult(session);
    final levelUp = extras?.levelUp;
    final challengeUpdates = extras?.challengeUpdates ?? const [];
    final unlockedAchievements = extras?.unlockedAchievements ?? const [];

    if (levelUp != null) {
      _ensureLevelUpAnimationStarted();
    }

    final isPartial = session.isPartial;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _exitToHome();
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

                          // 1. Level-Up Celebration Banner (1.2s skippable Marigold diagonal pulse)
                          if (levelUp != null) ...[
                            _LevelUpCelebrationBanner(
                              levelUp: levelUp,
                              animation: _levelUpController,
                              isSkipped: _levelUpAnimationSkipped,
                              onSkip: _skipLevelUpAnimation,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],

                          // 2. Celebration Hero Card
                          _buildHeroCard(session, xp, isPartial),

                          const SizedBox(height: AppSpacing.lg),

                          // 3. Quick Stat Tiles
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

                          // 4. Full XP Breakdown Card
                          _buildXpBreakdownCard(xp, isDark),

                          // 5. Challenge Progress Updates
                          if (challengeUpdates.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.lg),
                            _buildSectionTitle('CHALLENGE PROGRESS'),
                            const SizedBox(height: AppSpacing.sm),
                            ...challengeUpdates.map(
                              (update) => _buildChallengeUpdateCard(update),
                            ),
                          ],

                          // 6. Newly Unlocked Achievements
                          if (unlockedAchievements.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.lg),
                            _buildSectionTitle('NEW ACHIEVEMENTS UNLOCKED'),
                            const SizedBox(height: AppSpacing.sm),
                            ...unlockedAchievements.map(
                              (achievement) => _buildAchievementCard(
                                achievement,
                                isDark,
                              ),
                            ),
                          ],

                          const SizedBox(height: AppSpacing.lg),

                          // 7. Drill Breakdown Header
                          _buildSectionTitle('DRILLS SUMMARY'),

                          const SizedBox(height: AppSpacing.sm),

                          // 8. Drill Results List
                          ...session.drillResults.map((result) {
                            final hasShots =
                                result.makes != null &&
                                result.attempts != null &&
                                result.attempts! > 0;
                            final shotPct = hasShots
                                ? ((result.makes! / result.attempts!) * 100)
                                      .round()
                                : 0;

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
                                            hasShots
                                                ? '${result.actualSets}/${result.plannedSets} Sets • ${result.makes}/${result.attempts} ($shotPct%)'
                                                : '${result.actualSets}/${result.plannedSets} Sets • ${result.category.replaceAll("_", " ").toUpperCase()}',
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

                    // 9. Single Exit Action
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: BankaiPrimaryButton(
                        key: const Key('summary_done_button'),
                        label: 'DONE (RETURN HOME)',
                        icon: Icons.home_rounded,
                        onPressed: _exitToHome,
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTypography.label.copyWith(
        color: AppColors.marigold,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildHeroCard(
    WorkoutSessionResult session,
    XpBreakdownData xp,
    bool isPartial,
  ) {
    return BankaiHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isPartial ? 'PARTIAL WORKOUT' : 'SESSION COMPLETE',
                style: AppTypography.chipLabel.copyWith(
                  color: AppColors.marigold,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.marigold.withValues(alpha: 0.2),
                  borderRadius: AppSpacing.roundedPill,
                  border: Border.all(
                    color: AppColors.marigold.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  '+${xp.awardedXp} XP',
                  style: AppTypography.chipLabel.copyWith(
                    color: AppColors.marigold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isPartial ? 'SESSION RECORDED' : 'WORKOUT COMPLETE!',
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
    );
  }

  Widget _buildXpBreakdownCard(XpBreakdownData xp, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('XP BREAKDOWN'),
        const SizedBox(height: AppSpacing.sm),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              _XpRow(label: 'Drill XP', value: '+${xp.drillXp} XP'),
              const SizedBox(height: AppSpacing.xs),
              _XpRow(
                label: 'Completion Bonus',
                value: '+${xp.completionBonus} XP',
              ),
              const SizedBox(height: AppSpacing.xs),
              _XpRow(label: 'Time Bonus', value: '+${xp.timeBonus} XP'),
              const SizedBox(height: AppSpacing.xs),
              _XpRow(label: 'Streak Bonus', value: '+${xp.streakBonus} XP'),
              Divider(
                height: AppSpacing.lg,
                color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL WORKOUT XP',
                    style: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '+${xp.awardedXp} XP',
                    key: const Key('summary_total_xp'),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.marigold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              if (xp.wasDailyCapReached) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  key: const Key('summary_daily_cap_notice'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.14),
                    borderRadius: AppSpacing.roundedSm,
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.marigold,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Daily 250 XP workout cap reached (${xp.rawTotalXp} XP earned, capped at +${xp.awardedXp} XP). Challenges & achievements still grant full XP.',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChallengeUpdateCard(ChallengeProgressUpdate update) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BankaiCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        borderColor: update.isCompleted
            ? AppColors.marigold.withValues(alpha: 0.7)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    update.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                BankaiChip(
                  label: update.isCompleted
                      ? 'COMPLETED +${update.rewardXp} XP'
                      : '${update.newProgress}/${update.target}',
                  variant: update.isCompleted
                      ? BankaiChipVariant.intermediate
                      : BankaiChipVariant.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            BankaiProgressBar(
              progress: update.progressFraction,
              progressColor: update.isCompleted
                  ? AppColors.success
                  : AppColors.marigold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCard(
    UnlockedAchievementInfo achievement,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BankaiCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        borderColor: AppColors.marigold.withValues(alpha: 0.6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.marigold.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.marigold,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            BankaiChip(
              label: '+${achievement.rewardXp} XP',
              variant: BankaiChipVariant.intermediate,
            ),
          ],
        ),
      ),
    );
  }
}

class _XpRow extends StatelessWidget {
  const _XpRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _LevelUpCelebrationBanner extends StatelessWidget {
  const _LevelUpCelebrationBanner({
    required this.levelUp,
    required this.animation,
    required this.isSkipped,
    required this.onSkip,
  });

  final LevelUpInfo levelUp;
  final Animation<double> animation;
  final bool isSkipped;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('level_up_banner'),
      onTap: onSkip,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = isSkipped ? 1.0 : animation.value;
          final pulse = isSkipped ? 0.0 : math.sin(t * math.pi);
          final sweepBegin = -1.2 + (t * 2.4);

          return Transform.scale(
            scale: 1.0 + (pulse * 0.02),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                borderRadius: AppSpacing.roundedHero,
                gradient: LinearGradient(
                  begin: Alignment(sweepBegin - 0.6, -1.0),
                  end: Alignment(sweepBegin + 0.6, 1.0),
                  colors: [
                    AppColors.deepAubergine,
                    AppColors.marigold.withValues(alpha: 0.35 + (pulse * 0.25)),
                    AppColors.darkSurfaceElevated,
                  ],
                ),
                border: Border.all(
                  color: AppColors.marigold,
                  width: 2.0 + pulse,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.marigold.withValues(
                      alpha: 0.25 + (pulse * 0.25),
                    ),
                    blurRadius: 16 + (pulse * 12),
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.marigold.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: AppColors.marigold,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LEVEL UP! • ${levelUp.newRankTitle.toUpperCase()}',
                          style: AppTypography.chipLabel.copyWith(
                            color: AppColors.marigold,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'LVL ${levelUp.previousLevel} → LVL ${levelUp.newLevel}',
                          style: AppTypography.titleLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isSkipped && animation.isAnimating)
                    TextButton(
                      key: const Key('level_up_skip_button'),
                      onPressed: onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.iceSilver,
                      ),
                      child: const Text('SKIP'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
