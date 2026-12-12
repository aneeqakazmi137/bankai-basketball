import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_section_header.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/screens/xp_rules_screen.dart';
import 'package:bankai_basketball/features/profile/widgets/avatar_emblem.dart';

/// Settings screen covering theme switching, weekly goal adjustment,
/// XP & rank rules, JSON export, two-step typed "RESET" data wipe, and About.
///
/// Follows PRD section 11.10 and 18.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({this.onDataReset, this.onExportJson, super.key});

  /// Optional callback invoked after full data reset completes.
  final VoidCallback? onDataReset;

  /// Optional hook for platform sharing (e.g. `share_plus` once wired).
  final Future<void> Function(String jsonPayload)? onExportJson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final themeOverride = ref.watch(themeModeOverrideProvider);
    final activeThemeKey = themeOverride ?? profile?.themeMode ?? 'system';
    final weeklyGoal = profile?.weeklyGoalSessions ?? 3;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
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
                const BankaiSectionHeader(
                  title: 'APPEARANCE',
                  icon: Icons.palette_outlined,
                ),
                BankaiCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme Mode',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Choose System, Light, or Dark appearance.',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<String>(
                        key: const Key('settings_theme_segmented'),
                        segments: ProfileValidation.themeModes
                            .map(
                              (mode) => ButtonSegment<String>(
                                value: mode,
                                label: Text(ProfileLabels.themeMode(mode)),
                                icon: Icon(switch (mode) {
                                  'light' => Icons.light_mode_outlined,
                                  'dark' => Icons.dark_mode_outlined,
                                  _ => Icons.brightness_auto_outlined,
                                }, size: 18),
                              ),
                            )
                            .toList(),
                        selected: {activeThemeKey},
                        onSelectionChanged: (selection) {
                          final selected = selection.first;
                          ref
                              .read(profileProvider.notifier)
                              .setThemeMode(selected);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'TRAINING GOAL',
                  icon: Icons.flag_outlined,
                ),
                BankaiCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Session Target',
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$weeklyGoal sessions per week',
                              key: const Key('settings_weekly_goal_text'),
                              style: AppTypography.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('settings_goal_decrement'),
                        onPressed: weeklyGoal > ProfileValidation.minWeeklyGoal
                            ? () => ref
                                  .read(profileProvider.notifier)
                                  .setWeeklyGoal(weeklyGoal - 1)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.marigold,
                      ),
                      Text('$weeklyGoal', style: AppTypography.titleLarge),
                      IconButton(
                        key: const Key('settings_goal_increment'),
                        onPressed: weeklyGoal < ProfileValidation.maxWeeklyGoal
                            ? () => ref
                                  .read(profileProvider.notifier)
                                  .setWeeklyGoal(weeklyGoal + 1)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                        color: AppColors.marigold,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'PROGRESSION',
                  icon: Icons.bolt_outlined,
                ),
                BankaiCard(
                  key: const Key('settings_xp_rules_tile'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const XpRulesScreen(),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.marigold.withValues(alpha: 0.16),
                          borderRadius: AppSpacing.roundedSm,
                        ),
                        child: const Icon(
                          Icons.rule_folder_outlined,
                          color: AppColors.marigold,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'XP & Rank Rules',
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'View drill XP, bonuses, daily cap, and rank tiers.',
                              style: AppTypography.bodySmall.copyWith(
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: secondaryText),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'DATA & PORTABILITY',
                  icon: Icons.storage_outlined,
                ),
                BankaiCard(
                  child: Column(
                    children: [
                      InkWell(
                        key: const Key('settings_export_json_btn'),
                        borderRadius: AppSpacing.roundedSm,
                        onTap: () => _handleExportJson(context, ref),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.download_outlined,
                                color: AppColors.marigold,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Export Data (JSON)',
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Generate a local JSON backup of your profile and training history.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: secondaryText),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: AppSpacing.lg),
                      InkWell(
                        key: const Key('settings_reset_data_btn'),
                        borderRadius: AppSpacing.roundedSm,
                        onTap: () => _startResetFlow(context, ref),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.delete_forever_outlined,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Reset All Data',
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.error,
                                      ),
                                    ),
                                    Text(
                                      'Permanently erase workouts, XP, streaks, achievements, and profile.',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.error,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGapVertical),
                const BankaiSectionHeader(
                  title: 'ABOUT',
                  icon: Icons.info_outline,
                ),
                BankaiCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.appName,
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Version 1.0.0 • Offline-First Local Training',
                        style: AppTypography.chipLabel.copyWith(
                          color: AppColors.marigold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${AppStrings.appTagline} Built for solo court '
                        'sessions with zero account barriers and full local '
                        'data ownership.',
                        style: AppTypography.bodySmall.copyWith(
                          color: secondaryText,
                        ),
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

  Future<void> _handleExportJson(BuildContext context, WidgetRef ref) async {
    final jsonString = await ref.read(profileProvider.notifier).exportJson();
    if (onExportJson != null) {
      await onExportJson!(jsonString);
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Exported JSON Data'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: SelectableText(
                jsonString,
                style: AppTypography.bodySmall.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: jsonString));
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('JSON copied to clipboard')),
                );
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy JSON'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startResetFlow(BuildContext context, WidgetRef ref) async {
    // Step 1: Initial warning confirmation
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset All Training Data?'),
          content: const Text(
            'This will permanently delete your player profile, workout '
            'history, XP, streaks, challenges, and unlocked achievements. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              key: const Key('reset_step1_cancel_btn'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              key: const Key('reset_step1_continue_btn'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (proceed != true || !context.mounted) return;

    // Step 2: Typed "RESET" confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const _TypedResetConfirmDialog(),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(profileProvider.notifier).resetAllData();
    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('All local data reset')));

    onDataReset?.call();
    if (onDataReset == null) {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.go('/onboarding');
      } else {
        Navigator.of(context).maybePop();
      }
    }
  }
}

class _TypedResetConfirmDialog extends StatefulWidget {
  const _TypedResetConfirmDialog();

  @override
  State<_TypedResetConfirmDialog> createState() =>
      _TypedResetConfirmDialogState();
}

class _TypedResetConfirmDialogState extends State<_TypedResetConfirmDialog> {
  final _controller = TextEditingController();

  bool get _canConfirm => _controller.text.trim() == 'RESET';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Type RESET to Confirm'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'To confirm permanent deletion of all local data, type RESET below:',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('reset_confirm_text_field'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              hintText: 'RESET',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('reset_step2_cancel_btn'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.cancel),
        ),
        ElevatedButton(
          key: const Key('reset_final_confirm_btn'),
          onPressed: _canConfirm
              ? () => Navigator.of(context).pop(true)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
            minimumSize: const Size(0, 44),
          ),
          child: const Text('ERASE EVERYTHING'),
        ),
      ],
    );
  }
}
