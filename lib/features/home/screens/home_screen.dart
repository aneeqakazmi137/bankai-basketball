import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';
import 'package:bankai_basketball/features/home/models/home_dashboard_data.dart';
import 'package:bankai_basketball/features/home/providers/home_providers.dart';
import 'package:bankai_basketball/features/progress/screens/session_detail_screen.dart';

/// Reactive Home dashboard screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.1.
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
                return RefreshIndicator(
                  color: AppColors.marigold,
                  onRefresh: () =>
                      ref.read(homeDashboardProvider.notifier).refresh(),
                  child: ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      if (snapshot != null) ...[
                        _ResumeWorkoutBanner(
                          snapshot: snapshot,
                          onResume: () => _navigateToRoute(
                            context,
                            '/workout/runner',
                            push: true,
                          ),
                          onSavePartial: () => ref
                              .read(activeSessionSnapshotProvider.notifier)
                              .savePartialSnapshot(),
                          onDiscard: () => ref
                              .read(activeSessionSnapshotProvider.notifier)
                              .discardSnapshot(),
                        ),
                        const SizedBox(height: AppSpacing.sectionGapVertical),
                      ],
                      _HomeHeaderSection(data: data),
                      if (data.isNewUser) ...[
                        const SizedBox(height: AppSpacing.sectionGapVertical),
                        _NewUserPromptBanner(
                          onBrowseTraining: () =>
                              _navigateToRoute(context, '/train'),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      if (data.todayWorkout != null) ...[
                        _TodayWorkoutHeroCard(
                          workout: data.todayWorkout!,
                          onStart: () => _navigateToRoute(
                            context,
                            '/workout/runner',
                            push: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sectionGapVertical),
                      ],
                      _TrainingSummarySection(data: data),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      _WeeklyActivitySection(data: data),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      if (data.activeChallenge != null) ...[
                        _ActiveChallengeSection(
                          challenge: data.activeChallenge!,
                          onSeeAll: () =>
                              _navigateToRoute(context, '/challenges'),
                        ),
                        const SizedBox(height: AppSpacing.sectionGapVertical),
                      ],
                      _RecentWorkoutsSection(
                        sessions: data.recentSessions,
                        onSeeAll: () => _navigateToRoute(context, '/progress'),
                        onBrowseTraining: () =>
                            _navigateToRoute(context, '/train'),
                        onTapSession: (sessionId) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  SessionDetailScreen(sessionId: sessionId),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Resume Workout Banner when an active/interrupted session snapshot exists.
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
      borderColor: accentColor,
      backgroundColor: isDark
          ? AppColors.darkSurfaceElevated
          : AppColors.iceSilver.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isStale ? Icons.schedule : Icons.play_circle_outline,
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isStale
                      ? 'INCOMPLETE SESSION (>24H OLD)'
                      : 'WORKOUT IN PROGRESS',
                  style: AppTypography.label.copyWith(
                    color: isDark
                        ? AppColors.marigold
                        : AppColors.deepAubergine,
                    fontWeight: FontWeight.w800,
                  ),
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
            style: AppTypography.titleMedium.copyWith(
              color: primaryText,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isStale
                ? 'Saved over 24 hours ago • ${snapshot.formattedElapsed} active. Save partial progress or discard.'
                : 'Drill ${snapshot.currentDrillIndex + 1} of ${snapshot.totalDrills} • Set ${snapshot.currentSet} • ${snapshot.formattedElapsed}',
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
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return BankaiCard(
      borderColor: AppColors.marigold.withValues(alpha: 0.6),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.deepAubergine,
              borderRadius: AppSpacing.roundedSm,
            ),
            child: const Icon(
              Icons.sports_basketball,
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
                  'Complete your first workout',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Earn XP, start your training streak, and unlock daily challenges.',
                  style: AppTypography.bodySmall.copyWith(color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: onBrowseTraining,
            child: Text(
              'EXPLORE',
              style: AppTypography.chipLabel.copyWith(
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1. Welcome & Player Level Header Section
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

    return BankaiCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepAubergine,
                  border: Border.all(color: AppColors.marigold, width: 2),
                ),
                child: const Icon(
                  Icons.sports_basketball,
                  color: AppColors.marigold,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greetingForHour(DateTime.now().hour),
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                    Text(
                      data.playerName,
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              BankaiChip(
                label: 'LEVEL ${data.level} • ${data.rankTitle.toUpperCase()}',
                variant: BankaiChipVariant.intermediate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'XP TO LEVEL ${data.level + 1}',
                style: AppTypography.chipLabel.copyWith(
                  color: secondaryTextColor,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '${data.currentLevelXp} / ${data.xpToNextLevel} XP',
                style: AppTypography.chipLabel.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          BankaiProgressBar(progress: data.levelProgressFraction),
        ],
      ),
    );
  }
}

/// 2. Today's Workout Featured Hero Card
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  BankaiChip(
                    label: workout.category,
                    variant: BankaiChipVariant.category,
                  ),
                  BankaiChip(
                    label: workout.difficulty,
                    variant: _difficultyVariant(workout.difficulty),
                  ),
                  BankaiChip(
                    label: '${workout.durationMinutes} Min',
                    variant: BankaiChipVariant.outline,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                workout.title,
                style: AppTypography.headline.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                workout.description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.iceSilver.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.format_list_numbered,
                        size: 16,
                        color: AppColors.marigold,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${workout.drillsCount} Drills',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.iceSilver,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color: AppColors.marigold,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${workout.durationMinutes} Min',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.iceSilver,
                        ),
                      ),
                    ],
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

/// 3. Training Summary (3 Stat Tiles)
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
        Row(
          children: [
            Expanded(
              child: BankaiStatTile(
                value: '${data.totalXp}',
                label: AppStrings.statTotalXp,
                icon: Icons.bolt,
                iconColor: AppColors.marigold,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiStatTile(
                value: '${data.currentStreakDays}',
                unit: 'DAYS',
                label: AppStrings.statStreak,
                icon: Icons.local_fire_department,
                iconColor: const Color(0xFFFF6D00),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiStatTile(
                value:
                    '${data.weeklySessionsCompleted}/${data.weeklyGoalSessions}',
                unit: 'GOAL',
                label: AppStrings.statWeeklyGoal,
                icon: Icons.check_circle_outline,
                iconColor: AppColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 4. Weekly Activity 7-Day Strip
class _WeeklyActivitySection extends StatelessWidget {
  const _WeeklyActivitySection({required this.data});

  final HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${data.totalWeeklyMinutes} MINUTES TOTAL',
                    style: AppTypography.chipLabel.copyWith(
                      color: isDark
                          ? AppColors.marigold
                          : AppColors.deepAubergine,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      '${data.weeklySessionsCompleted} of ${data.weeklyGoalSessions} sessions completed',
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final isToday = index == data.todayIndex;
                  final min = minutes[index];
                  final heightRatio = min > 0
                      ? (min / maxMinute).clamp(0.2, 1.0)
                      : 0.08;
                  final barHeight = 60.0 * heightRatio;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: min > 0
                              ? (isToday
                                    ? AppColors.marigold
                                    : (isDark
                                          ? AppColors.iceSilver
                                          : AppColors.deepAubergine))
                              : (isDark
                                    ? AppColors.darkOutline.withValues(
                                        alpha: 0.4,
                                      )
                                    : AppColors.lightOutline),
                          borderRadius: AppSpacing.roundedSm,
                          border: isToday
                              ? Border.all(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.deepAubergine,
                                  width: 1.5,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        days[index],
                        style: AppTypography.chipLabel.copyWith(
                          color: isToday
                              ? (isDark
                                    ? AppColors.marigold
                                    : AppColors.deepAubergine)
                              : secondaryTextColor,
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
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

/// 5. Active Challenge Preview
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
          padding: const EdgeInsets.all(AppSpacing.lg),
          onTap: onSeeAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BankaiChip(
                    label: challenge.typeLabel,
                    variant: BankaiChipVariant.intermediate,
                  ),
                  Text(
                    '+${challenge.rewardXp} XP',
                    style: AppTypography.label.copyWith(
                      color: isDark
                          ? AppColors.marigold
                          : AppColors.deepAubergine,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                challenge.title,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PROGRESS',
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryTextColor,
                    ),
                  ),
                  Text(
                    '${challenge.currentValue} / ${challenge.targetValue} Completed',
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              BankaiProgressBar(progress: challenge.progressFraction),
            ],
          ),
        ),
      ],
    );
  }
}

/// 6. Recent Workouts Preview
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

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
              children: [
                Text(
                  'No workouts logged yet',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Complete your first workout to track sessions, streaks, and XP.',
                  style: AppTypography.bodySmall.copyWith(
                    color: secondaryTextColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                BankaiSecondaryButton(
                  label: 'BROWSE DRILLS',
                  icon: Icons.fitness_center,
                  onPressed: onBrowseTraining,
                ),
              ],
            ),
          )
        else
          ...List.generate(sessions.length, (index) {
            final session = sessions[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < sessions.length - 1 ? AppSpacing.sm : 0,
              ),
              child: BankaiCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: () => onTapSession(session.id),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.iceSilver.withValues(alpha: 0.6),
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      child: Icon(
                        Icons.sports_basketball,
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.title,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatRelativeDate(session.completedAt)} • ${session.durationMinutes} min • ${session.drillsCompleted} drills',
                            style: AppTypography.bodySmall.copyWith(
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '+${session.xpEarned} XP',
                      style: AppTypography.chipLabel.copyWith(
                        color: isDark
                            ? AppColors.marigold
                            : AppColors.deepAubergine,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
