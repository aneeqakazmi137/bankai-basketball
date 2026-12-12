import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/challenges/models/challenge_models.dart';
import 'package:bankai_basketball/features/challenges/providers/challenges_providers.dart';

/// Challenges tab screen for BANKAI BASKETBALL.
///
/// Displays Active (Daily + 2 Weekly), Completed, and Expired challenges
/// per PRD sections 11.8 and 16.
class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengesAsync = ref.watch(challengesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.challengesTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: challengesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.marigold),
              ),
              error: (error, _) => BankaiEmptyState(
                icon: Icons.error_outline,
                title: AppStrings.errorGeneric,
                description: error.toString(),
                actionLabel: AppStrings.retry,
                onAction: () => ref.invalidate(challengesProvider),
              ),
              data: (state) {
                if (state.isEmpty) {
                  return const BankaiEmptyState(
                    icon: Icons.emoji_events_outlined,
                    title: 'No challenges yet',
                    description: AppStrings.challengesSubtitle,
                  );
                }

                return RefreshIndicator(
                  color: AppColors.marigold,
                  onRefresh: () =>
                      ref.read(challengesProvider.notifier).refresh(),
                  child: ListView(
                    padding: AppSpacing.screenPadding,
                    children: [
                      _ChallengesSummaryBanner(state: state),
                      const SizedBox(height: AppSpacing.sectionGapVertical),
                      if (state.active.isNotEmpty) ...[
                        const BankaiSectionHeader(
                          title: 'ACTIVE CHALLENGES',
                          icon: Icons.bolt,
                        ),
                        ...state.active.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _ChallengeCard(item: item),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (state.completed.isNotEmpty) ...[
                        const BankaiSectionHeader(
                          title: 'COMPLETED',
                          icon: Icons.check_circle_outline,
                        ),
                        ...state.completed.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _ChallengeCard(item: item),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (state.expired.isNotEmpty) ...[
                        const BankaiSectionHeader(
                          title: 'EXPIRED',
                          icon: Icons.history_toggle_off,
                        ),
                        ...state.expired.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _ChallengeCard(item: item),
                          ),
                        ),
                      ],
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

class _ChallengesSummaryBanner extends StatelessWidget {
  const _ChallengesSummaryBanner({required this.state});

  final ChallengesState state;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final dailyCount = state.active
        .where((c) => c.period == ChallengePeriod.daily)
        .length;
    final weeklyCount = state.active
        .where((c) => c.period == ChallengePeriod.weekly)
        .length;

    return BankaiCard(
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
              Icons.emoji_events,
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
                  '$dailyCount Daily • $weeklyCount Weekly Active',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.completed.length} completed • ${state.expired.length} expired',
                  style: AppTypography.bodySmall.copyWith(color: secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.item});

  final ChallengeItem item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final isCompleted = item.status == ChallengeStatus.completed;
    final isExpired = item.status == ChallengeStatus.expired;

    final periodChipVariant = switch (item.status) {
      ChallengeStatus.active =>
        item.period == ChallengePeriod.daily
            ? BankaiChipVariant.intermediate
            : BankaiChipVariant.category,
      ChallengeStatus.completed => BankaiChipVariant.beginner,
      ChallengeStatus.expired => BankaiChipVariant.outline,
    };

    final progressColor = switch (item.status) {
      ChallengeStatus.active => AppColors.marigold,
      ChallengeStatus.completed => AppColors.success,
      ChallengeStatus.expired =>
        isDark ? AppColors.darkOutline : AppColors.lightOutline,
    };

    final xpBadgeBg = isCompleted
        ? AppColors.success.withValues(alpha: isDark ? 0.22 : 0.16)
        : (isExpired
              ? Colors.transparent
              : AppColors.marigold.withValues(alpha: isDark ? 0.2 : 0.22));
    final xpBadgeFg = isCompleted
        ? (isDark ? const Color(0xFF66E2A3) : const Color(0xFF135A37))
        : (isExpired
              ? secondaryText
              : (isDark ? AppColors.marigold : AppColors.deepAubergine));

    return Opacity(
      opacity: isExpired ? 0.78 : 1.0,
      child: BankaiCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        borderColor: isCompleted
            ? AppColors.success.withValues(alpha: 0.6)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      BankaiChip(
                        label: item.period == ChallengePeriod.daily
                            ? 'DAILY'
                            : 'WEEKLY',
                        variant: periodChipVariant,
                      ),
                      if (item.category != null)
                        BankaiChip(
                          label: item.category!,
                          variant: BankaiChipVariant.outline,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: xpBadgeBg,
                    borderRadius: AppSpacing.roundedPill,
                    border: Border.all(
                      color: isExpired
                          ? (isDark
                                ? AppColors.darkOutline
                                : AppColors.lightOutline)
                          : xpBadgeFg.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    '+${item.rewardXp} XP',
                    style: AppTypography.chipLabel.copyWith(
                      color: xpBadgeFg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              item.title,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.description,
              style: AppTypography.bodySmall.copyWith(color: secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.remainingLabel,
                  style: AppTypography.chipLabel.copyWith(
                    color: isCompleted
                        ? (isDark
                              ? const Color(0xFF66E2A3)
                              : const Color(0xFF135A37))
                        : secondaryText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${item.currentProgress} / ${item.targetValue}',
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryText,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            BankaiProgressBar(
              progress: item.progressFraction,
              progressColor: progressColor,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  isCompleted
                      ? Icons.verified_outlined
                      : (isExpired ? Icons.timer_off_outlined : Icons.schedule),
                  size: 14,
                  color: secondaryText,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    item.periodLabel,
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryText,
                      fontSize: 12,
                    ),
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
