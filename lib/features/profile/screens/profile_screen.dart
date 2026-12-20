import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';
import 'package:bankai_basketball/features/onboarding/models/onboarding_options.dart';
import 'package:bankai_basketball/features/onboarding/screens/onboarding_screen.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/screens/achievements_screen.dart';
import 'package:bankai_basketball/features/profile/screens/edit_profile_screen.dart';
import 'package:bankai_basketball/features/profile/screens/settings_screen.dart';
import 'package:bankai_basketball/features/profile/widgets/avatar_emblem.dart';

/// Player Profile tab screen for BANKAI BASKETBALL.
///
/// Displays level/rank/XP summary, stats, Achievements preview & link,
/// Edit Profile button, and Settings button per PRD section 11.10.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final profile = profileAsync.value;
    final progress = ref.watch(playerProgressSummaryProvider);
    final catalog = ref.watch(achievementsCatalogProvider);
    final unlockedMap = ref.watch(unlockedAchievementsProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final unlockedCount = catalog
        .where((a) => unlockedMap.containsKey(a.id))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
        actions: [
          IconButton(
            key: const Key('profile_settings_icon_btn'),
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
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
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenMarginHorizontal,
                AppSpacing.lg,
                AppSpacing.screenMarginHorizontal,
                AppSpacing.xxl * 2 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (profile == null) ...[
                  BankaiCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Complete Your Player Profile',
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        BankaiPrimaryButton(
                          key: const Key('profile_start_onboarding_btn'),
                          label: 'SET UP PROFILE',
                          icon: Icons.person_add_alt_1,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => OnboardingScreen(
                                  onCompleted: () {
                                    Navigator.of(context).maybePop();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGapVertical),
                ],
                // 1. Level / Rank / XP Hero Summary Card
                BankaiHeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AvatarEmblemBadge(
                            avatarId: profile?.avatarId ?? 'hoop',
                            size: 56,
                            selected: true,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile?.username ??
                                      AppStrings.defaultPlayerName,
                                  key: const Key('profile_username_text'),
                                  style: AppTypography.headline.copyWith(
                                    color: AppColors.darkTextPrimary,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  _buildRoleSubtitle(
                                    skillLevel:
                                        profile?.skillLevel ?? 'beginner',
                                    position: profile?.position,
                                  ),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.iceSilver.withValues(
                                      alpha: 0.72,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _LevelStamp(
                            level: progress.level,
                            rankTitle: progress.rankTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${progress.xpIntoLevel}',
                            style: AppTypography.statNumber.copyWith(
                              color: AppColors.marigold,
                              fontSize: 32,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '/ ${progress.xpForNextLevel} XP',
                              style: AppTypography.chipLabel.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.72,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              'TO LEVEL ${progress.level + 1}',
                              style: AppTypography.chipLabel.copyWith(
                                color: AppColors.iceSilver.withValues(
                                  alpha: 0.72,
                                ),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      BankaiProgressBar(progress: progress.levelProgress),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),

                // 2. Player Stats Board
                const BankaiSectionHeader(
                  title: 'CAREER STATS',
                  icon: Icons.bar_chart_rounded,
                ),
                BankaiCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCell(
                                label: AppStrings.statTotalXp,
                                value: '${progress.totalXp}',
                                unit: 'XP',
                              ),
                            ),
                            const _BoardDivider(vertical: true),
                            Expanded(
                              child: _StatCell(
                                label: AppStrings.statWorkouts,
                                value: '${progress.totalWorkouts}',
                                unit: 'sessions',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const _BoardDivider(),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCell(
                                label: 'Active Min',
                                value: '${progress.totalMinutes}',
                                unit: 'min',
                              ),
                            ),
                            const _BoardDivider(vertical: true),
                            Expanded(
                              child: _StatCell(
                                label: 'Best Streak',
                                value: '${progress.bestStreak}',
                                unit: 'days',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),

                // 3. Weekly Goal & Focus Areas
                const BankaiSectionHeader(
                  title: 'TRAINING PREFERENCES',
                  icon: Icons.tune,
                ),
                BankaiCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${progress.weeklyWorkoutsCompleted}',
                            style: AppTypography.statNumber.copyWith(
                              color: isDark
                                  ? AppColors.marigold
                                  : AppColors.deepAubergine,
                              fontSize: 28,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              ' / ${profile?.weeklyGoalSessions ?? 3} '
                              'WEEKLY SESSIONS',
                              style: AppTypography.chipLabel.copyWith(
                                color: secondaryText,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Weekly Session Goal',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'POSITION',
                        style: AppTypography.chipLabel.copyWith(
                          color: secondaryText,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      BankaiChip(
                        key: const Key('profile_position_chip'),
                        label: positionLabel(profile?.position),
                        variant: BankaiChipVariant.outline,
                      ),
                      if (profile != null &&
                          profile.trainingGoals.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'GOALS',
                          style: AppTypography.chipLabel.copyWith(
                            color: secondaryText,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: profile.trainingGoals
                              .map(
                                (g) => BankaiChip(
                                  label: ProfileLabels.trainingGoal(g),
                                  variant: BankaiChipVariant.outline,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (profile != null && profile.weaknesses.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'WORKING ON',
                          style: AppTypography.chipLabel.copyWith(
                            color: secondaryText,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: profile.weaknesses
                              .map(
                                (w) => BankaiChip(
                                  label:
                                      TrainingPlanBuilder.weaknessLabels[w] ??
                                      w.replaceAll('_', ' '),
                                  variant: BankaiChipVariant.intermediate,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (profile != null &&
                          profile.focusCategories.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'TRAINING FOCUS',
                          style: AppTypography.chipLabel.copyWith(
                            color: secondaryText,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: profile.focusCategories
                              .map(
                                (f) => BankaiChip(
                                  label:
                                      TrainingPlanBuilder.focusLabels[f] ??
                                      f.replaceAll('_', ' '),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),

                // 4. Achievements Preview & Link
                BankaiSectionHeader(
                  title: 'ACHIEVEMENTS',
                  icon: Icons.emoji_events_outlined,
                  actionLabel: AppStrings.seeAll,
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AchievementsScreen(),
                      ),
                    );
                  },
                ),
                BankaiCard(
                  key: const Key('profile_achievements_preview_card'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AchievementsScreen(),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$unlockedCount of ${catalog.length} Unlocked',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(Icons.chevron_right, color: secondaryText),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      BankaiProgressBar(
                        progress: catalog.isEmpty
                            ? 0
                            : unlockedCount / catalog.length,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: catalog.take(3).map((item) {
                          final unlocked = unlockedMap.containsKey(item.id);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.xs,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm,
                                  horizontal: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? AppColors.paintWashDark
                                      : Colors.transparent,
                                  borderRadius: AppSpacing.roundedSm,
                                  border: Border.all(
                                    color: unlocked
                                        ? AppColors.marigold
                                        : (isDark
                                              ? AppColors.courtLineDark
                                              : AppColors.courtLineLight),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      unlocked
                                          ? Icons.emoji_events
                                          : Icons.lock_outline,
                                      size: 17,
                                      color: unlocked
                                          ? AppColors.marigold
                                          : secondaryText,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.title,
                                      style: AppTypography.chipLabel.copyWith(
                                        color: unlocked ? null : secondaryText,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // 5. Primary Actions: Edit Profile & Settings
                BankaiPrimaryButton(
                  key: const Key('profile_edit_btn'),
                  label: 'EDIT PROFILE',
                  icon: Icons.edit_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                BankaiSecondaryButton(
                  key: const Key('profile_settings_btn'),
                  label: 'SETTINGS',
                  icon: Icons.settings_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _buildRoleSubtitle({required String skillLevel, String? position}) {
    final levelText = ProfileLabels.skillLevel(skillLevel);
    if (position != null && position.isNotEmpty) {
      return '$levelText • $position';
    }
    return levelText;
  }
}

/// Compact level plate in the hero: the number is the loud element, the rank
/// runs underneath like a title on a scoreboard nameplate.
class _LevelStamp extends StatelessWidget {
  const _LevelStamp({required this.level, required this.rankTitle});

  final int level;
  final String rankTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.deepAubergine.withValues(alpha: 0.55),
        borderRadius: AppSpacing.roundedSm,
        border: Border.all(color: AppColors.marigold.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$level',
            style: AppTypography.statNumber.copyWith(
              color: AppColors.marigold,
              fontSize: 24,
            ),
          ),
          Text(
            rankTitle.toUpperCase(),
            style: AppTypography.chipLabel.copyWith(
              color: AppColors.iceSilver.withValues(alpha: 0.8),
              fontSize: 9.5,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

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
            label.toUpperCase(),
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
                  style: AppTypography.statNumber.copyWith(fontSize: 28),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: AppTypography.chipLabel.copyWith(color: secondaryColor),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            width: 16,
            height: 2,
            color: isDark ? AppColors.marigold : AppColors.deepAubergine,
          ),
        ],
      ),
    );
  }
}

class _BoardDivider extends StatelessWidget {
  const _BoardDivider({this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.courtLineDark : AppColors.courtLineLight;

    if (vertical) {
      return VerticalDivider(width: 1, thickness: 1, color: color);
    }
    return Divider(height: 1, thickness: 1, color: color);
  }
}
