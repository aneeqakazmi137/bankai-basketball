import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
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
                      const BankaiChip(
                        label: 'PROGRESSION SYSTEM',
                        variant: BankaiChipVariant.intermediate,
                        icon: Icons.bolt,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'How You Earn XP',
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Every completed drill, full session, active minute, '
                        'and streak day fuels your rank from Sealed to Bankai.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.iceSilver,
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
                  child: Column(
                    children: [
                      _RuleRow(
                        title: 'Completed Drill',
                        value: '+10 XP',
                        subtitle:
                            'Full credit per drill. Partial drills (≥ 50% work) earn +5 XP; skipped drills earn 0 XP.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.xl),
                      _RuleRow(
                        title: 'Full Completion Bonus',
                        value: '+20 XP',
                        subtitle:
                            'Awarded when every planned drill in a workout is completed with zero skips.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.xl),
                      _RuleRow(
                        title: 'Active Time Bonus',
                        value: '+1 XP / 2 min',
                        subtitle:
                            'Earned for active training time, capped at +15 XP per workout.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.xl),
                      _RuleRow(
                        title: 'Streak Bonus',
                        value: '+2 XP × streak',
                        subtitle:
                            'Multiplies up to a 7-day streak (+14 XP max per workout). Rest-day tolerance R = 1 day.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.xl),
                      _RuleRow(
                        title: 'Daily Workout XP Cap',
                        value: '250 XP / day',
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total XP for Level L = 25 × (L − 1) × (L + 2)',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.marigold,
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
                  child: Column(
                    children: [
                      _RankTierRow(
                        rank: 'Sealed',
                        levels: 'Levels 1 – 4',
                        description: 'Learning fundamentals and building form.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.lg),
                      _RankTierRow(
                        rank: 'Awakened',
                        levels: 'Levels 5 – 9',
                        description: 'Consistent habits and crisp execution.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.lg),
                      _RankTierRow(
                        rank: 'Released',
                        levels: 'Levels 10 – 14',
                        description: 'High-speed skills across multiple areas.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.lg),
                      _RankTierRow(
                        rank: 'Ascended',
                        levels: 'Levels 15 – 19',
                        description: 'Relentless work ethic and game mastery.',
                        secondaryColor: secondaryText,
                      ),
                      const Divider(height: AppSpacing.lg),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            BankaiChip(label: value, variant: BankaiChipVariant.intermediate),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(color: secondaryColor),
        ),
      ],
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
    return Row(
      children: [
        Icon(
          highlight ? Icons.workspace_premium : Icons.shield_outlined,
          color: highlight ? AppColors.marigold : secondaryColor,
          size: 22,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rank,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: highlight ? AppColors.marigold : null,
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
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(color: secondaryColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
