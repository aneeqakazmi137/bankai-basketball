import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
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

                          // 3. Session stat line
                          _buildStatStrip(session),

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
                              (achievement) =>
                                  _buildAchievementCard(achievement, isDark),
                            ),
                          ],

                          const SizedBox(height: AppSpacing.lg),

                          // 7. Drill Breakdown Header
                          _buildSectionTitle('DRILLS SUMMARY'),

                          const SizedBox(height: AppSpacing.sm),

                          // 8. Drill Results List
                          _buildDrillResults(session, isDark),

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
    return Row(
      children: [
        Container(width: 3, height: 16, color: AppColors.marigold),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: AppTypography.sectionTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(
    WorkoutSessionResult session,
    XpBreakdownData xp,
    bool isPartial,
  ) {
    final completion = session.totalDrillsCount == 0
        ? 0.0
        : session.completedDrillsCount / session.totalDrillsCount;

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
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppSpacing.roundedPill,
                  border: Border.all(
                    color: AppColors.marigold.withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  '+${xp.awardedXp} XP',
                  style: AppTypography.chipLabel.copyWith(
                    color: AppColors.marigold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            session.workoutName,
            style: AppTypography.headline.copyWith(
              color: AppColors.darkTextPrimary,
              fontSize: 32,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${session.completedDrillsCount}',
                style: AppTypography.scoreboardNumber.copyWith(
                  color: AppColors.marigold,
                  fontSize: 52,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/ ${session.totalDrillsCount} DRILLS',
                style: AppTypography.chipLabel.copyWith(
                  color: AppColors.iceSilver.withValues(alpha: 0.72),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          BankaiProgressBar(progress: completion),
        ],
      ),
    );
  }

  Widget _buildStatStrip(WorkoutSessionResult session) {
    return BankaiCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _SummaryStatCell(
                label: 'ACTIVE TIME',
                value: session.formattedActiveDuration,
              ),
            ),
            const _SummaryDivider(),
            Expanded(
              child: _SummaryStatCell(
                label: 'COMPLETED',
                value: '${session.completedDrillsCount}',
                unit: '/ ${session.totalDrillsCount} DRILLS',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrillResults(WorkoutSessionResult session, bool isDark) {
    final dividerColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;

    return BankaiCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List.generate(session.drillResults.length, (index) {
          final result = session.drillResults[index];
          final hasShots =
              result.makes != null &&
              result.attempts != null &&
              result.attempts! > 0;
          final shotPct = hasShots
              ? ((result.makes! / result.attempts!) * 100).round()
              : 0;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Icon(
                      result.isCompleted
                          ? Icons.check_circle
                          : Icons.cancel_outlined,
                      color: result.isCompleted
                          ? AppColors.success
                          : AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.drillName,
                            style: AppTypography.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            hasShots
                                ? '${result.actualSets}/${result.plannedSets} Sets • ${result.makes}/${result.attempts} ($shotPct%)'
                                : '${result.actualSets}/${result.plannedSets} Sets • ${result.category.replaceAll("_", " ").toUpperCase()}',
                            style: AppTypography.chipLabel.copyWith(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (result.isCompleted)
                      Text(
                        '+10 XP',
                        style: AppTypography.titleSmall.copyWith(
                          color: isDark
                              ? AppColors.marigold
                              : AppColors.deepAubergine,
                        ),
                      ),
                  ],
                ),
              ),
              if (index < session.drillResults.length - 1)
                Divider(height: 1, thickness: 1, color: dividerColor),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildXpBreakdownCard(XpBreakdownData xp, bool isDark) {
    final dividerColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('XP BREAKDOWN'),
        const SizedBox(height: AppSpacing.sm),
        BankaiCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            children: [
              _XpRow(label: 'Drill XP', value: '+${xp.drillXp} XP'),
              Divider(height: 1, thickness: 1, color: dividerColor),
              _XpRow(
                label: 'Completion Bonus',
                value: '+${xp.completionBonus} XP',
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              _XpRow(label: 'Time Bonus', value: '+${xp.timeBonus} XP'),
              Divider(height: 1, thickness: 1, color: dividerColor),
              _XpRow(label: 'Streak Bonus', value: '+${xp.streakBonus} XP'),
              Divider(height: 1, thickness: 2, color: dividerColor),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'TOTAL WORKOUT XP',
                        style: AppTypography.label.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Text(
                      '+${xp.awardedXp}',
                      key: const Key('summary_total_xp'),
                      style: AppTypography.statNumber.copyWith(
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        fontSize: 30,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'XP',
                      style: AppTypography.chipLabel.copyWith(
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (xp.wasDailyCapReached) ...[
                Container(
                  key: const Key('summary_daily_cap_notice'),
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.marigold.withValues(alpha: 0.1),
                    borderRadius: AppSpacing.roundedSm,
                    border: Border.all(
                      color: AppColors.marigold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.marigold,
                        size: 16,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Daily 250 XP workout cap reached (${xp.rawTotalXp} XP earned, capped at +${xp.awardedXp} XP). Challenges & achievements still grant full XP.',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BankaiCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        accentColor: update.isCompleted ? AppColors.marigold : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    update.title,
                    style: AppTypography.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  update.isCompleted
                      ? 'COMPLETED +${update.rewardXp} XP'
                      : '${update.newProgress}/${update.target}',
                  style: AppTypography.chipLabel.copyWith(
                    color: update.isCompleted
                        ? (isDark
                              ? AppColors.successBright
                              : AppColors.successDeep)
                        : (isDark
                              ? AppColors.marigold
                              : AppColors.deepAubergine),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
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
        accentColor: AppColors.marigold,
        child: Row(
          children: [
            const Icon(
              Icons.emoji_events_outlined,
              color: AppColors.marigold,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: AppTypography.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    achievement.description,
                    style: AppTypography.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '+${achievement.rewardXp} XP',
              style: AppTypography.titleSmall.copyWith(
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A reading on the session stat line, split by a chalk hairline.
class _SummaryStatCell extends StatelessWidget {
  const _SummaryStatCell({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.chipLabel.copyWith(
              color: secondaryColor,
              letterSpacing: 0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: AppTypography.statNumber.copyWith(fontSize: 26),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return VerticalDivider(
      width: 1,
      thickness: 1,
      color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
    );
  }
}

class _XpRow extends StatelessWidget {
  const _XpRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
