import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/app/app_providers.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_images.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_court_lines.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_reveal.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/domain/models/workout.dart';
import 'package:bankai_basketball/features/home/models/home_dashboard_data.dart';
import 'package:bankai_basketball/features/home/providers/home_providers.dart';
import 'package:bankai_basketball/features/progress/screens/session_detail_screen.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/workout/providers/workout_runner_provider.dart';

/// Reactive Home dashboard screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.1. The screen opens like a scoreboard: player
/// identity, the level numeral and the XP lane. Everything below sits on
/// court baselines instead of floating cards.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _navigateToRoute(
    BuildContext context,
    String route, {
    bool push = false,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (push) {
        router.push(route);
      } else {
        router.go(route);
      }
    }
  }

  Future<void> _resumeActiveWorkout(BuildContext context, WidgetRef ref) async {
    final runnerNotifier = ref.read(workoutRunnerProvider.notifier);
    if (ref.read(workoutRunnerProvider) == null &&
        ref.read(onboardingGateEnabledProvider)) {
      final row = await ref
          .read(sessionRepositoryProvider)
          .loadActiveSnapshot();
      if (row != null) {
        try {
          final decoded = jsonDecode(row.snapshotJson) as Map<String, dynamic>;
          runnerNotifier.restoreFromSnapshot(decoded);
        } catch (_) {}
      }
    }
    if (context.mounted) {
      _navigateToRoute(context, '/workout/runner', push: true);
    }
  }

  Future<void> _startTodayWorkout(
    BuildContext context,
    WidgetRef ref,
    RecommendedWorkoutSummary summary,
  ) async {
    final templates = ref.read(allWorkoutsProvider);
    final drills = ref.read(allDrillsProvider);
    final drillsById = {for (final d in drills) d.id: d};
    Workout? workout;
    for (final t in templates) {
      if (t.id == summary.id) {
        workout = t.toWorkout(drillsById);
        break;
      }
    }
    if (workout == null && drills.isNotEmpty) {
      workout = Workout.fromSingleDrill(drills.first);
    }
    if (workout != null) {
      ref.read(workoutRunnerProvider.notifier).initializeWorkout(workout);
    }
    if (context.mounted) {
      _navigateToRoute(context, '/workout/runner', push: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(homeDashboardProvider);
    final snapshotAsync = ref.watch(activeSessionSnapshotProvider);

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: dashboardAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.marigold),
              ),
              error: (error, _) => BankaiEmptyState(
                icon: Icons.error_outline,
                title: AppStrings.errorGeneric,
                description: error.toString(),
                actionLabel: AppStrings.retry,
                onAction: () => ref.invalidate(homeDashboardProvider),
              ),
              data: (data) {
                final snapshot = snapshotAsync.value;
                return Stack(
                  children: [
                    const Positioned(
                      top: -30,
                      left: 0,
                      right: 0,
                      height: 280,
                      child: BankaiCourtLines(showAccent: false),
                    ),
                    RefreshIndicator(
                      color: AppColors.marigold,
                      backgroundColor: AppColors.darkSurface,
                      onRefresh: () =>
                          ref.read(homeDashboardProvider.notifier).refresh(),
                      child: ListView(
                        padding: AppSpacing.screenPadding,
                        children: [
                          if (snapshot != null) ...[
                            _ResumeWorkoutBanner(
                              snapshot: snapshot,
                              onResume: () =>
                                  _resumeActiveWorkout(context, ref),
                              onSavePartial: () => ref
                                  .read(activeSessionSnapshotProvider.notifier)
                                  .savePartialSnapshot(),
                              onDiscard: () => ref
                                  .read(activeSessionSnapshotProvider.notifier)
                                  .discardSnapshot(),
                            ),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                          ],
                          BankaiReveal(child: _HomeHeaderSection(data: data)),
                          if (data.trainingPriorities.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _TrainingPriorityStrip(
                              priorities: data.trainingPriorities,
                              onOpenTrain: () =>
                                  _navigateToRoute(context, '/train'),
                            ),
                          ],
                          if (data.isNewUser) ...[
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                            _NewUserPromptBanner(
                              onBrowseTraining: () =>
                                  _navigateToRoute(context, '/train'),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sectionGapVertical),
                          BankaiReveal(
                            index: 1,
                            child: _TrainingSummarySection(data: data),
                          ),
                          const SizedBox(height: AppSpacing.sectionGapVertical),
                          if (data.todayWorkout != null) ...[
                            BankaiReveal(
                              index: 2,
                              child: _TodayWorkoutHeroCard(
                                workout: data.todayWorkout!,
                                onStart: () => _startTodayWorkout(
                                  context,
                                  ref,
                                  data.todayWorkout!,
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                          ],
                          BankaiReveal(
                            index: 3,
                            child: _WeeklyActivitySection(data: data),
                          ),
                          const SizedBox(height: AppSpacing.sectionGapVertical),
                          if (data.activeChallenge != null) ...[
                            BankaiReveal(
                              index: 4,
                              child: _ActiveChallengeSection(
                                challenge: data.activeChallenge!,
                                onSeeAll: () =>
                                    _navigateToRoute(context, '/challenges'),
                              ),
                            ),
                            const SizedBox(
                              height: AppSpacing.sectionGapVertical,
                            ),
                          ],
                          BankaiReveal(
                            index: 5,
                            child: _RecentWorkoutsSection(
                              sessions: data.recentSessions,
                              onSeeAll: () =>
                                  _navigateToRoute(context, '/progress'),
                              onBrowseTraining: () =>
                                  _navigateToRoute(context, '/train'),
                              onTapSession: (sessionId) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SessionDetailScreen(
                                      sessionId: sessionId,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Resume Workout banner when an active/interrupted session snapshot exists.
class _ResumeWorkoutBanner extends StatelessWidget {
  const _ResumeWorkoutBanner({
    required this.snapshot,
    required this.onResume,
    required this.onSavePartial,
    required this.onDiscard,
  });

  final ActiveSessionSnapshot snapshot;
  final VoidCallback onResume;
  final VoidCallback onSavePartial;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isStale = snapshot.isStaleAt(DateTime.now());
    final accentColor = isStale ? AppColors.warning : AppColors.marigold;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return BankaiCard(
      backgroundColor: isDark
          ? AppColors.darkSurfaceElevated
          : AppColors.iceSilver.withValues(alpha: 0.45),
      accentColor: accentColor,
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isStale ? Icons.schedule : Icons.play_circle_outline,
                  color: isDark ? accentColor : AppColors.deepAubergine,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    isStale
                        ? 'INCOMPLETE SESSION (>24H OLD)'
                        : 'WORKOUT IN PROGRESS',
                    style: AppTypography.chipLabel.copyWith(
                      color: isDark ? accentColor : AppColors.deepAubergine,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                BankaiChip(
                  label: snapshot.category,
                  variant: BankaiChipVariant.category,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              snapshot.workoutName,
              style: AppTypography.titleLarge.copyWith(
                color: primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isStale
                  ? 'Saved over 24 hours ago, ${snapshot.formattedElapsed} active. Save what you did or discard it.'
                  : 'Drill ${snapshot.currentDrillIndex + 1} of ${snapshot.totalDrills} · Set ${snapshot.currentSet} · ${snapshot.formattedElapsed}',
              style: AppTypography.bodySmall.copyWith(color: secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            if (isStale)
              Row(
                children: [
                  Expanded(
                    child: BankaiPrimaryButton(
                      label: 'SAVE PARTIAL',
                      icon: Icons.save_outlined,
                      onPressed: onSavePartial,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: BankaiSecondaryButton(
                      label: 'DISCARD',
                      icon: Icons.delete_outline,
                      onPressed: onDiscard,
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: BankaiPrimaryButton(
                      label: AppStrings.resumeWorkout,
                      icon: Icons.play_arrow_rounded,
                      onPressed: onResume,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: BankaiSecondaryButton(
                      label: 'DISCARD',
                      onPressed: onDiscard,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// New-user prompt banner per PRD 11.1.
class _NewUserPromptBanner extends StatelessWidget {
  const _NewUserPromptBanner({required this.onBrowseTraining});

  final VoidCallback onBrowseTraining;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BankaiCard(
      borderColor: AppColors.marigold.withValues(alpha: 0.5),
      backgroundColor: isDark
          ? AppColors.paintWashDark
          : AppColors.paintWashLight,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.marigold,
              borderRadius: AppSpacing.roundedSm,
            ),
            child: const Icon(
              Icons.sports_basketball,
              color: AppColors.deepAubergine,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete your first workout',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: onBrowseTraining,
            child: Text(
              'Explore',
              style: AppTypography.label.copyWith(
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1. Player identity, level numeral and XP lane.
class _HomeHeaderSection extends StatelessWidget {
  const _HomeHeaderSection({required this.data});

  final HomeDashboardData data;

  String _greetingForHour(int hour) {
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 17) return AppStrings.greetingAfternoon;
    return AppStrings.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(width: 20, height: 2, color: accentColor),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _greetingForHour(DateTime.now().hour),
                        style: AppTypography.bodyMedium.copyWith(
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    data.playerName,
                    style: AppTypography.display.copyWith(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: accentColor, width: 3),
                      ),
                    ),
                    child: Text(
                      'LEVEL ${data.level} • ${data.rankTitle.toUpperCase()}',
                      style: AppTypography.chipLabel.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${data.currentStreakDays}',
                  style: AppTypography.scoreboardNumber.copyWith(
                    color: isDark
                        ? AppColors.iceSilver
                        : AppColors.deepAubergine,
                    fontSize: 52,
                  ),
                ),
                Text(
                  'DAY STREAK',
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryTextColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'XP to level ${data.level + 1}',
              style: AppTypography.bodySmall.copyWith(
                color: secondaryTextColor,
              ),
            ),
            Text(
              '${data.currentLevelXp} / ${data.xpToNextLevel} XP',
              style: AppTypography.label.copyWith(
                color: isDark ? AppColors.iceSilver : AppColors.deepAubergine,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        BankaiProgressBar(
          progress: data.levelProgressFraction,
          height: 10,
          showTicks: true,
        ),
      ],
    );
  }
}

/// Training priorities from the personalized plan: a short strip under the
/// player header, not a full card, so the hero workout stays first.
class _TrainingPriorityStrip extends StatelessWidget {
  const _TrainingPriorityStrip({
    required this.priorities,
    required this.onOpenTrain,
  });

  final List<String> priorities;
  final VoidCallback onOpenTrain;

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
            Text(
              'YOUR PRIORITIES',
              style: AppTypography.chipLabel.copyWith(
                color: secondary,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onOpenTrain,
              child: Text(
                'Plan',
                style: AppTypography.chipLabel.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: priorities
              .map((label) => BankaiChip(label: label))
              .toList(),
        ),
      ],
    );
  }
}

/// 2. Today's Workout featured hero.
class _TodayWorkoutHeroCard extends StatelessWidget {
  const _TodayWorkoutHeroCard({required this.workout, required this.onStart});

  final RecommendedWorkoutSummary workout;
  final VoidCallback onStart;

  BankaiChipVariant _difficultyVariant(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return BankaiChipVariant.beginner;
      case 'advanced':
        return BankaiChipVariant.advanced;
      default:
        return BankaiChipVariant.intermediate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: AppStrings.sectionTodayWorkout,
          icon: Icons.flash_on,
        ),
        BankaiHeroCard(
          imageAsset: AppImages.forCategory(workout.category),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  const BankaiChip(
                    label: 'Recommended',
                    variant: BankaiChipVariant.intermediate,
                  ),
                  BankaiChip(label: workout.category),
                  BankaiChip(
                    label: workout.difficulty,
                    variant: _difficultyVariant(workout.difficulty),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                workout.title,
                style: AppTypography.headline.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontSize: 34,
                  height: 36 / 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                height: 1,
                color: AppColors.iceSilver.withValues(alpha: 0.18),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _HeroMetric(value: '${workout.drillsCount}', label: 'drills'),
                  _HeroMetric(
                    value: '${workout.durationMinutes}',
                    label: 'minutes',
                  ),
                  _HeroMetric(
                    value: workout.difficulty,
                    label: 'level',
                    isText: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              BankaiPrimaryButton(
                label: AppStrings.startWorkout,
                icon: Icons.play_arrow_rounded,
                onPressed: onStart,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.value,
    required this.label,
    this.isText = false,
  });

  final String value;
  final String label;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              value,
              style: isText
                  ? AppTypography.titleMedium.copyWith(
                      color: AppColors.iceSilver,
                    )
                  : AppTypography.statNumber.copyWith(
                      color: AppColors.iceSilver,
                      fontSize: 26,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!isText) ...[
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                label,
                style: AppTypography.chipLabel.copyWith(
                  color: AppColors.iceSilver.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 3. Training summary board.
class _TrainingSummarySection extends StatelessWidget {
  const _TrainingSummarySection({required this.data});

  final HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: AppStrings.sectionTrainingSummary,
          icon: Icons.analytics_outlined,
        ),
        BankaiCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BoardCell(
                  value: '${data.totalXp}',
                  label: AppStrings.statTotalXp,
                ),
                const _BoardSeparator(),
                _BoardCell(
                  value: '${data.currentStreakDays}',
                  unit: 'days',
                  label: AppStrings.statStreak,
                ),
                const _BoardSeparator(),
                _BoardCell(
                  value:
                      '${data.weeklySessionsCompleted}/${data.weeklyGoalSessions}',
                  label: AppStrings.statWeeklyGoal,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({required this.value, required this.label, this.unit});

  final String value;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: AppTypography.chipLabel.copyWith(
                color: secondary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: AppTypography.statNumber.copyWith(fontSize: 28),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 3),
                  Text(
                    unit!,
                    style: AppTypography.chipLabel.copyWith(color: secondary),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Container(
              width: 14,
              height: 2,
              color: isDark ? AppColors.marigold : AppColors.deepAubergine,
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardSeparator extends StatelessWidget {
  const _BoardSeparator();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      color: isDark ? AppColors.courtLineDark : AppColors.courtLineLight,
    );
  }
}

/// 4. Weekly Activity strip.
class _WeeklyActivitySection extends StatelessWidget {
  const _WeeklyActivitySection({required this.data});

  final HomeDashboardData data;

  static const _dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final minutes = data.weeklyMinutesByDay.length == 7
        ? data.weeklyMinutesByDay
        : const [0, 0, 0, 0, 0, 0, 0];
    final maxMinute = minutes.fold<int>(40, (m, v) => v > m ? v : m);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: AppStrings.sectionWeeklyActivity,
          icon: Icons.calendar_view_week_outlined,
        ),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      '${data.totalWeeklyMinutes} MINUTES TOTAL',
                      style: AppTypography.statNumber.copyWith(fontSize: 22),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      '${data.weeklySessionsCompleted} of ${data.weeklyGoalSessions} sessions',
                      style: AppTypography.label.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final isToday = index == data.todayIndex;
                  final min = minutes[index];
                  final heightRatio = min > 0
                      ? (min / maxMinute).clamp(0.22, 1.0)
                      : 0.06;
                  final barHeight = 64.0 * heightRatio;

                  return Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          min > 0 ? '$min' : '',
                          style: AppTypography.chipLabel.copyWith(
                            color: isToday ? accentColor : secondaryTextColor,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 16,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: min > 0
                                ? (isToday
                                      ? AppColors.marigold
                                      : (isDark
                                            ? AppColors.iceSilver.withValues(
                                                alpha: 0.35,
                                              )
                                            : AppColors.deepAubergine
                                                  .withValues(alpha: 0.35)))
                                : (isDark
                                      ? AppColors.darkOutline.withValues(
                                          alpha: 0.35,
                                        )
                                      : AppColors.lightOutline.withValues(
                                          alpha: 0.5,
                                        )),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          width: 20,
                          height: 2,
                          color: isToday
                              ? AppColors.marigold
                              : Colors.transparent,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _dayInitials[index],
                          style: AppTypography.chipLabel.copyWith(
                            fontFamily: AppTypography.scoreboardFamily,
                            color: isToday ? accentColor : secondaryTextColor,
                            fontSize: 12,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 5. Active Challenge preview.
class _ActiveChallengeSection extends StatelessWidget {
  const _ActiveChallengeSection({
    required this.challenge,
    required this.onSeeAll,
  });

  final HomeChallengePreview challenge;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BankaiSectionHeader(
          title: AppStrings.sectionActiveChallenge,
          icon: Icons.emoji_events_outlined,
          actionLabel: AppStrings.seeAll,
          onAction: onSeeAll,
        ),
        BankaiCard(
          padding: EdgeInsets.zero,
          accentColor: AppColors.marigold,
          onTap: onSeeAll,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BankaiChip(
                      label: challenge.typeLabel,
                      variant: BankaiChipVariant.intermediate,
                    ),
                    const Spacer(),
                    Text(
                      '+${challenge.rewardXp} XP',
                      style: AppTypography.statNumber.copyWith(
                        color: accentColor,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  challenge.title,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  challenge.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${challenge.currentValue}',
                      style: AppTypography.statNumber.copyWith(fontSize: 26),
                    ),
                    const SizedBox(width: 3),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        'of ${challenge.targetValue} complete',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                BankaiProgressBar(
                  progress: challenge.progressFraction,
                  showTicks: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 6. Recent workouts as a training log, not a stack of cards.
class _RecentWorkoutsSection extends StatelessWidget {
  const _RecentWorkoutsSection({
    required this.sessions,
    required this.onSeeAll,
    required this.onBrowseTraining,
    required this.onTapSession,
  });

  final List<HomeSessionPreview> sessions;
  final VoidCallback onSeeAll;
  final VoidCallback onBrowseTraining;
  final ValueChanged<String> onTapSession;

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;
    if (diffDays <= 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    return '$diffDays days ago';
  }

  String _weekday(DateTime date) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return labels[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BankaiSectionHeader(
          title: AppStrings.sectionRecentSessions,
          icon: Icons.history,
          actionLabel: sessions.isNotEmpty ? AppStrings.seeAll : null,
          onAction: sessions.isNotEmpty ? onSeeAll : null,
        ),
        if (sessions.isEmpty)
          BankaiCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No workouts logged yet',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                BankaiSecondaryButton(
                  label: 'Browse drills',
                  icon: Icons.fitness_center,
                  onPressed: onBrowseTraining,
                ),
              ],
            ),
          )
        else
          BankaiCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(sessions.length, (index) {
                final session = sessions[index];
                return Column(
                  children: [
                    InkWell(
                      onTap: () => onTapSession(session.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 42,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${session.completedAt.day}',
                                    style: AppTypography.statNumber.copyWith(
                                      fontSize: 26,
                                      color: isDark
                                          ? AppColors.iceSilver
                                          : AppColors.deepAubergine,
                                    ),
                                  ),
                                  Text(
                                    _weekday(session.completedAt),
                                    style: AppTypography.chipLabel.copyWith(
                                      color: secondaryTextColor,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.title,
                                    style: AppTypography.titleSmall.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_formatRelativeDate(session.completedAt)} · ${session.durationMinutes} min · ${session.drillsCompleted} drills',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: secondaryTextColor,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '+${session.xpEarned}',
                              style: AppTypography.statNumber.copyWith(
                                fontSize: 20,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'XP',
                              style: AppTypography.chipLabel.copyWith(
                                color: secondaryTextColor,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index < sessions.length - 1)
                      Divider(
                        height: 1,
                        indent: AppSpacing.lg,
                        endIndent: AppSpacing.lg,
                        color: isDark
                            ? AppColors.courtLineDark
                            : AppColors.courtLineLight,
                      ),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}
