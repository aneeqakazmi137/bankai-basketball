import 'package:flutter/material.dart';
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
import 'package:bankai_basketball/core/widgets/bankai_stat_tile.dart';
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
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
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
              padding: AppSpacing.screenPadding,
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
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Set your court name, emblem, skill level, and '
                          'weekly target to personalize your training.',
                          style: AppTypography.bodySmall.copyWith(
                            color: secondaryText,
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
                        children: [
                          AvatarEmblemBadge(
                            avatarId: profile?.avatarId ?? 'hoop',
                            size: 58,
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
                                  style: AppTypography.titleLarge.copyWith(
                                    color: AppColors.darkTextPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _buildRoleSubtitle(
                                    skillLevel:
                                        profile?.skillLevel ?? 'beginner',
                                    position: profile?.position,
                                  ),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.iceSilver,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BankaiChip(
                            label:
                                'LVL ${progress.level} • ${progress.rankTitle}',
                            variant: BankaiChipVariant.intermediate,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'XP TO LEVEL ${progress.level + 1}',
                            style: AppTypography.chipLabel.copyWith(
                              color: AppColors.iceSilver,
                            ),
                          ),
                          Text(
                            '${progress.xpIntoLevel} / ${progress.xpForNextLevel} XP',
                            style: AppTypography.chipLabel.copyWith(
                              color: AppColors.marigold,
                              fontWeight: FontWeight.w800,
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

                // 2. Player Stats Grid
                const BankaiSectionHeader(
                  title: 'CAREER STATS',
                  icon: Icons.bar_chart_rounded,
                ),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.75,
                  children: [
                    BankaiStatTile(
                      label: AppStrings.statTotalXp,
                      value: '${progress.totalXp}',
                      icon: Icons.bolt,
                    ),
                    BankaiStatTile(
                      label: AppStrings.statWorkouts,
                      value: '${progress.totalWorkouts}',
                      icon: Icons.fitness_center,
                    ),
                    BankaiStatTile(
                      label: 'Active Min',
                      value: '${progress.totalMinutes}',
                      unit: 'min',
                      icon: Icons.timer_outlined,
                    ),
                    BankaiStatTile(
                      label: 'Best Streak',
                      value: '${progress.bestStreak}',
                      unit: 'days',
                      icon: Icons.local_fire_department,
                    ),
                  ],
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Weekly Session Goal',
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          BankaiChip(
                            label:
                                '${progress.weeklyWorkoutsCompleted} / ${profile?.weeklyGoalSessions ?? 3} THIS WEEK',
                            variant: BankaiChipVariant.category,
                          ),
                        ],
                      ),
                      if (profile != null &&
                          profile.trainingGoals.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'FOCUS AREAS',
                          style: AppTypography.chipLabel.copyWith(
                            color: secondaryText,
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
                              fontWeight: FontWeight.w700,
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
                                      ? AppColors.marigold.withValues(
                                          alpha: 0.14,
                                        )
                                      : (isDark
                                            ? AppColors.darkSurfaceElevated
                                            : AppColors.lightSurfaceElevated),
                                  borderRadius: AppSpacing.roundedSm,
                                  border: Border.all(
                                    color: unlocked
                                        ? AppColors.marigold
                                        : (isDark
                                              ? AppColors.darkOutline
                                              : AppColors.lightOutline),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      unlocked
                                          ? Icons.emoji_events
                                          : Icons.lock_outline,
                                      size: 18,
                                      color: unlocked
                                          ? AppColors.marigold
                                          : secondaryText,
                                    ),
                                    const SizedBox(height: 4),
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
