import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';

enum _AchievementFilter { all, unlocked, locked }

/// Grid screen displaying all locked and unlocked achievements per PRD 11.10.
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  _AchievementFilter _filter = _AchievementFilter.all;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(achievementsCatalogProvider);
    final unlockedMap = ref.watch(unlockedAchievementsProvider);
    final unlockedCount = catalog
        .where((item) => unlockedMap.containsKey(item.id))
        .length;

    final filtered = catalog.where((item) {
      final isUnlocked = unlockedMap.containsKey(item.id);
      return switch (_filter) {
        _AchievementFilter.all => true,
        _AchievementFilter.unlocked => isUnlocked,
        _AchievementFilter.locked => !isUnlocked,
      };
    }).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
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
                BankaiHeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$unlockedCount / ${catalog.length} UNLOCKED',
                            style: AppTypography.label.copyWith(
                              color: AppColors.marigold,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const Icon(
                            Icons.emoji_events,
                            color: AppColors.marigold,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      BankaiProgressBar(
                        progress: catalog.isEmpty
                            ? 0
                            : unlockedCount / catalog.length,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        unlockedCount == 0
                            ? 'Complete workouts and build streaks to unlock badges.'
                            : 'Keep stacking sessions to complete your badge vault.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.iceSilver,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == _AchievementFilter.all,
                      selectedColor: AppColors.marigold,
                      labelStyle: AppTypography.chipLabel.copyWith(
                        color: _filter == _AchievementFilter.all
                            ? AppColors.deepAubergine
                            : null,
                      ),
                      onSelected: (_) =>
                          setState(() => _filter = _AchievementFilter.all),
                    ),
                    ChoiceChip(
                      label: Text('Unlocked ($unlockedCount)'),
                      selected: _filter == _AchievementFilter.unlocked,
                      selectedColor: AppColors.marigold,
                      labelStyle: AppTypography.chipLabel.copyWith(
                        color: _filter == _AchievementFilter.unlocked
                            ? AppColors.deepAubergine
                            : null,
                      ),
                      onSelected: (_) =>
                          setState(() => _filter = _AchievementFilter.unlocked),
                    ),
                    ChoiceChip(
                      label: Text('Locked (${catalog.length - unlockedCount})'),
                      selected: _filter == _AchievementFilter.locked,
                      selectedColor: AppColors.marigold,
                      labelStyle: AppTypography.chipLabel.copyWith(
                        color: _filter == _AchievementFilter.locked
                            ? AppColors.deepAubergine
                            : null,
                      ),
                      onSelected: (_) =>
                          setState(() => _filter = _AchievementFilter.locked),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (filtered.isEmpty)
                  BankaiCard(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'No achievements match this filter yet.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 560 ? 3 : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final unlockedAt = unlockedMap[item.id];
                          return _AchievementTile(
                            item: item,
                            unlockedAt: unlockedAt,
                          );
                        },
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
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.item, this.unlockedAt});

  final AchievementItem item;
  final DateTime? unlockedAt;

  @override
  Widget build(BuildContext context) {
    final isUnlocked = unlockedAt != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final iconData = switch (item.category) {
      'streak' => Icons.local_fire_department,
      'category' => Icons.sports_basketball,
      'mastery' => Icons.auto_awesome,
      'volume' => Icons.timer,
      'rank' => Icons.workspace_premium,
      _ => Icons.emoji_events,
    };

    return BankaiCard(
      borderColor: isUnlocked ? AppColors.marigold : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Opacity(
        opacity: isUnlocked ? 1.0 : 0.65,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isUnlocked
                        ? AppColors.marigold.withValues(alpha: 0.18)
                        : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                  ),
                  child: Icon(
                    isUnlocked ? iconData : Icons.lock_outline,
                    size: 20,
                    color: isUnlocked ? AppColors.marigold : secondaryText,
                  ),
                ),
                BankaiChip(
                  label: '+${item.rewardXp} XP',
                  variant: isUnlocked
                      ? BankaiChipVariant.intermediate
                      : BankaiChipVariant.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.title,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: Text(
                item.description,
                style: AppTypography.bodySmall.copyWith(color: secondaryText),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isUnlocked
                  ? 'Unlocked ${DateFormat.yMMMd().format(unlockedAt!)}'
                  : 'Locked',
              style: AppTypography.chipLabel.copyWith(
                color: isUnlocked ? AppColors.success : secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
