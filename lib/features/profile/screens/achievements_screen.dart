import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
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
                      Text(
                        'BADGE VAULT',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.marigold,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$unlockedCount / ${catalog.length} UNLOCKED',
                        style: AppTypography.scoreboardNumber.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontSize: 40,
                          letterSpacing: 0.4,
                        ),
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
                          color: AppColors.iceSilver.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _FilterPill(
                        label: 'All',
                        isSelected: _filter == _AchievementFilter.all,
                        onTap: () =>
                            setState(() => _filter = _AchievementFilter.all),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _FilterPill(
                        label: 'Unlocked ($unlockedCount)',
                        isSelected: _filter == _AchievementFilter.unlocked,
                        onTap: () => setState(
                          () => _filter = _AchievementFilter.unlocked,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _FilterPill(
                        label: 'Locked (${catalog.length - unlockedCount})',
                        isSelected: _filter == _AchievementFilter.locked,
                        onTap: () =>
                            setState(() => _filter = _AchievementFilter.locked),
                      ),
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

    final accent = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return BankaiCard(
      borderColor: isUnlocked
          ? AppColors.marigold.withValues(alpha: 0.6)
          : null,
      accentColor: isUnlocked ? AppColors.marigold : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Opacity(
        opacity: isUnlocked ? 1.0 : 0.62,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isUnlocked ? iconData : Icons.lock_outline,
                  size: 18,
                  color: isUnlocked ? AppColors.marigold : secondaryText,
                ),
                const Spacer(),
                Text(
                  '+${item.rewardXp} XP',
                  style: AppTypography.chipLabel.copyWith(
                    color: isUnlocked ? accent : secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.title,
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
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
                color: isUnlocked
                    ? (isDark ? AppColors.successBright : AppColors.successDeep)
                    : secondaryText,
                fontWeight: isUnlocked ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hairline filter pill matching the Train library controls.
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final idleText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 34,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: AppSpacing.roundedPill,
          border: Border.all(
            color: isSelected
                ? selectedBg
                : (isDark ? AppColors.courtLineDark : AppColors.courtLineLight),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: AppTypography.chipLabel.copyWith(
              color: isSelected ? AppColors.deepAubergine : idleText,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
