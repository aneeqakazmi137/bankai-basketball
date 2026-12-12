import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';

/// Polished Home dashboard screen for BANKAI BASKETBALL.
///
/// Follows PRD section 11.1 and Phase 2 requirements.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: const [
                _HomeHeaderSection(),
                SizedBox(height: AppSpacing.sectionGapVertical),
                _TodayWorkoutHeroCard(),
                SizedBox(height: AppSpacing.sectionGapVertical),
                _TrainingSummarySection(),
                SizedBox(height: AppSpacing.sectionGapVertical),
                _WeeklyActivitySection(),
                SizedBox(height: AppSpacing.sectionGapVertical),
                _ActiveChallengeSection(),
                SizedBox(height: AppSpacing.sectionGapVertical),
                _RecentWorkoutsSection(),
                SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 1. Welcome & Player Level Header Section
class _HomeHeaderSection extends StatelessWidget {
  const _HomeHeaderSection();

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
              // Avatar Emblem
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
                      AppStrings.greetingMorning,
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                    Text(
                      AppStrings.defaultPlayerName,
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              // Rank Badge
              const BankaiChip(
                label: 'LEVEL 3 • SEALED',
                variant: BankaiChipVariant.intermediate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // XP Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'XP TO LEVEL 4',
                style: AppTypography.chipLabel.copyWith(
                  color: secondaryTextColor,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                '180 / 250 XP',
                style: AppTypography.chipLabel.copyWith(
                  color: AppColors.marigold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const BankaiProgressBar(progress: 180 / 250),
        ],
      ),
    );
  }
}

/// 2. Today's Workout Featured Hero Card (Highest visual weight)
class _TodayWorkoutHeroCard extends StatelessWidget {
  const _TodayWorkoutHeroCard();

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
              // Badges Row
              const Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  BankaiChip(
                    label: AppStrings.sampleWorkoutCategory,
                    variant: BankaiChipVariant.category,
                  ),
                  BankaiChip(
                    label: AppStrings.difficultyBeginner,
                    variant: BankaiChipVariant.beginner,
                  ),
                  BankaiChip(
                    label: AppStrings.sampleWorkoutDuration,
                    variant: BankaiChipVariant.outline,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // Workout Title
              Text(
                AppStrings.sampleWorkoutTitle,
                style: AppTypography.headline.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              // Description
              Text(
                AppStrings.sampleWorkoutDescription,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.iceSilver.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Meta items row (responsive Wrap)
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
                        AppStrings.sampleWorkoutDrillsCount,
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
                        AppStrings.sampleWorkoutDuration,
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.iceSilver,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Primary Action
              BankaiPrimaryButton(
                label: AppStrings.startWorkout,
                icon: Icons.play_arrow_rounded,
                onPressed: () {},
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
  const _TrainingSummarySection();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BankaiSectionHeader(
          title: AppStrings.sectionTrainingSummary,
          icon: Icons.analytics_outlined,
        ),
        Row(
          children: [
            Expanded(
              child: BankaiStatTile(
                value: '420',
                label: AppStrings.statTotalXp,
                icon: Icons.bolt,
                iconColor: AppColors.marigold,
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiStatTile(
                value: '3',
                unit: 'DAYS',
                label: AppStrings.statStreak,
                icon: Icons.local_fire_department,
                iconColor: Color(0xFFFF6D00),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiStatTile(
                value: '2/3',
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
  const _WeeklyActivitySection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    // Sample training data for the 7 days (minutes trained)
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const minutes = [20, 0, 22, 0, 0, 0, 0];
    const todayIndex = 2; // Wednesday is today in this snapshot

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
                    '42 MINUTES TOTAL',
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
                      '2 of 3 sessions completed',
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
              // 7 Day Bars
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final isToday = index == todayIndex;
                  final min = minutes[index];
                  final heightRatio = min > 0
                      ? (min / 40.0).clamp(0.2, 1.0)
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
                                    : AppColors.deepAubergine)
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
                              ? AppColors.marigold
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
  const _ActiveChallengeSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: AppStrings.sectionActiveChallenge,
          icon: Icons.emoji_events_outlined,
          actionLabel: AppStrings.seeAll,
        ),
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const BankaiChip(
                    label: AppStrings.sampleChallengeType,
                    variant: BankaiChipVariant.intermediate,
                  ),
                  Text(
                    AppStrings.sampleChallengeReward,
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
                AppStrings.sampleChallengeTitle,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.sampleChallengeDesc,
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
                    AppStrings.sampleChallengeProgress,
                    style: AppTypography.chipLabel.copyWith(
                      color: secondaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              const BankaiProgressBar(progress: 0.0),
            ],
          ),
        ),
      ],
    );
  }
}

/// 6. Recent Workouts Preview
class _RecentWorkoutsSection extends StatelessWidget {
  const _RecentWorkoutsSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BankaiSectionHeader(
          title: AppStrings.sectionRecentSessions,
          icon: Icons.history,
          actionLabel: AppStrings.seeAll,
        ),
        // Item 1
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.md),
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
                  Icons.fitness_center,
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.sampleRecent1Title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.sampleRecent1Meta,
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                AppStrings.sampleRecent1Xp,
                style: AppTypography.chipLabel.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Item 2
        BankaiCard(
          padding: const EdgeInsets.all(AppSpacing.md),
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
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.sampleRecent2Title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.sampleRecent2Meta,
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                AppStrings.sampleRecent2Xp,
                style: AppTypography.chipLabel.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
