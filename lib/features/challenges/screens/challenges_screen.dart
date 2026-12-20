import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_empty_state.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/features/challenges/models/challenge_drill_hint.dart';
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
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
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
      accentColor: AppColors.marigold,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${state.active.length}',
            style: AppTypography.scoreboardNumber.copyWith(
              color: AppColors.marigold,
              fontSize: 52,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$dailyCount Daily • $weeklyCount Weekly Active',
                  style: AppTypography.titleSmall.copyWith(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${state.completed.length} done • ${state.expired.length} expired',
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

class _StartDrillButton extends StatelessWidget {
  const _StartDrillButton({required this.drillName, required this.onTap});

  final String drillName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Semantics(
      button: true,
      label: 'Start $drillName',
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          minimumSize: const Size(0, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'START DRILL',
          style: AppTypography.chipLabel.copyWith(
            color: accentColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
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
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final isCompleted = item.status == ChallengeStatus.completed;
    final isExpired = item.status == ChallengeStatus.expired;
    final hint = drillHintForChallenge(item);

    final statusColor = switch (item.status) {
      ChallengeStatus.active => AppColors.marigold,
      ChallengeStatus.completed => AppColors.success,
      ChallengeStatus.expired =>
        isDark ? AppColors.darkOutline : AppColors.lightOutline,
    };

    final statusTextColor = isCompleted
        ? (isDark ? AppColors.successBright : AppColors.successDeep)
        : (isExpired ? secondaryText : AppColors.marigold);

    final periodLabel = item.period == ChallengePeriod.daily
        ? 'DAILY'
        : 'WEEKLY';

    return Opacity(
      opacity: isExpired ? 0.72 : 1.0,
      child: BankaiCard(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        accentColor: statusColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            periodLabel,
                            style: AppTypography.chipLabel.copyWith(
                              color: statusTextColor,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                            ),
                          ),
                          if (item.category != null) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Text(
                                '•',
                                style: AppTypography.chipLabel.copyWith(
                                  color: secondaryText,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                item.category!.toUpperCase(),
                                style: AppTypography.chipLabel.copyWith(
                                  color: secondaryText,
                                  letterSpacing: 0.6,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.title,
                        style: AppTypography.titleMedium.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '+${item.rewardXp} XP',
                  style: AppTypography.statNumber.copyWith(
                    color: isExpired ? secondaryText : statusTextColor,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.description,
              style: AppTypography.bodySmall.copyWith(color: secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.currentProgress}',
                  style: AppTypography.statNumber.copyWith(
                    color: primaryText,
                    fontSize: 20,
                  ),
                ),
                Text(
                  ' / ${item.targetValue}',
                  style: AppTypography.chipLabel.copyWith(color: secondaryText),
                ),
                const Spacer(),
                Text(
                  item.remainingLabel,
                  style: AppTypography.chipLabel.copyWith(
                    color: statusTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            BankaiProgressBar(
              progress: item.progressFraction,
              progressColor: statusColor,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 13, color: secondaryText),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    hint.cue,
                    style: AppTypography.bodySmall.copyWith(
                      color: secondaryText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!isCompleted && !isExpired) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _StartDrillButton(
                    drillName: hint.drillName,
                    onTap: () => context.go('/train/drill/${hint.drillId}'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
