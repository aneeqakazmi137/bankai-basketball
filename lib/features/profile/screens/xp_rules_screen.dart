import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';

/// Displays the BANKAI BASKETBALL XP earning rules, level formula, and rank
/// progression tiers per PRD section 15.1.
class XpRulesScreen extends StatelessWidget {
  const XpRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(title: const Text('XP & Rank Rules')),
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
                        'PROGRESSION SYSTEM',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.marigold,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'How You Earn XP',
                        style: AppTypography.headline.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontSize: 32,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Every completed drill, full session, active minute, '
                        'and streak day fuels your rank from Sealed to Bankai.',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.iceSilver.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'WORKOUT XP BREAKDOWN',
                  icon: Icons.calculate_outlined,
                ),
                BankaiCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      _RuleRow(
                        title: 'Completed Drill',
                        value: '+10 XP',
                        subtitle:
                            'Full credit per drill. Partial drills (≥ 50% work) earn +5 XP; skipped drills earn 0 XP.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RuleRow(
                        title: 'Full Completion Bonus',
                        value: '+20 XP',
                        subtitle:
                            'Awarded when every planned drill in a workout is completed with zero skips.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RuleRow(
                        title: 'Active Time Bonus',
                        value: '+1 XP / 2 MIN',
                        subtitle:
                            'Earned for active training time, capped at +15 XP per workout.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RuleRow(
                        title: 'Streak Bonus',
                        value: '+2 XP x STREAK',
                        subtitle:
                            'Multiplies up to a 7-day streak (+14 XP max per workout). Rest-day tolerance R = 1 day.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RuleRow(
                        title: 'Daily Workout XP Cap',
                        value: '250 XP / DAY',
                        subtitle:
                            'Protects balanced training. Challenge & achievement XP rewards are additive above this cap.',
                        secondaryColor: secondaryText,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'LEVEL FORMULA',
                  icon: Icons.trending_up,
                ),
                BankaiCard(
                  accentColor: AppColors.marigold,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total XP for Level L = 25 × (L − 1) × (L + 2)',
                        style: AppTypography.titleSmall.copyWith(
                          color: isDark
                              ? AppColors.marigold
                              : AppColors.deepAubergine,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Level 1 starts at 0 XP. Reaching Level 2 requires 100 XP, '
                        'Level 5 requires 700 XP, and Level 20 requires 10,450 XP.',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'RANK TIERS',
                  icon: Icons.workspace_premium_outlined,
                ),
                BankaiCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      _RankTierRow(
                        rank: 'Sealed',
                        levels: 'Levels 1 – 4',
                        description: 'Learning fundamentals and building form.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RankTierRow(
                        rank: 'Awakened',
                        levels: 'Levels 5 – 9',
                        description: 'Consistent habits and crisp execution.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RankTierRow(
                        rank: 'Released',
                        levels: 'Levels 10 – 14',
                        description: 'High-speed skills across multiple areas.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RankTierRow(
                        rank: 'Ascended',
                        levels: 'Levels 15 – 19',
                        description: 'Relentless work ethic and game mastery.',
                        secondaryColor: secondaryText,
                      ),
                      Divider(height: 1),
                      _RankTierRow(
                        rank: 'Bankai',
                        levels: 'Level 20+',
                        description: 'Peak court discipline unlocked.',
                        highlight: true,
                        secondaryColor: secondaryText,
                      ),
                    ],
                  ),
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

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.secondaryColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                value,
                style: AppTypography.statNumber.copyWith(
                  color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(color: secondaryColor),
          ),
        ],
      ),
    );
  }
}

class _RankTierRow extends StatelessWidget {
  const _RankTierRow({
    required this.rank,
    required this.levels,
    required this.description,
    required this.secondaryColor,
    this.highlight = false,
  });

  final String rank;
  final String levels;
  final String description;
  final Color secondaryColor;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 30,
            color: highlight
                ? AppColors.marigold
                : (isDark ? AppColors.courtLineDark : AppColors.courtLineLight),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rank,
                        style: AppTypography.titleSmall.copyWith(
                          color: highlight ? AppColors.marigold : null,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      levels,
                      style: AppTypography.chipLabel.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
