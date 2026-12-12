import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/widgets/avatar_emblem.dart';

/// Multi-step onboarding flow for first-time BANKAI BASKETBALL players.
///
/// Collects username, emblem avatar, skill level, optional position,
/// weekly session goal (1-7), and training focus areas per PRD section 7.1.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.onCompleted, super.key});

  /// Optional callback invoked after profile creation succeeds.
  /// When omitted, navigates to `/home` if a [GoRouter] is present.
  final VoidCallback? onCompleted;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 4;

  final _usernameController = TextEditingController();
  final _identityFormKey = GlobalKey<FormState>();

  int _currentStep = 0;
  String _selectedAvatarId = ProfileValidation.avatarIds.first;
  String _selectedSkillLevel = 'beginner';
  String? _selectedPosition;
  int _weeklyGoal = 3;
  final Set<String> _selectedGoals = {'ball_handling', 'shooting'};
  String? _usernameError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1) {
      final error = ProfileValidation.validateUsername(_usernameController.text);
      if (error != null) {
        setState(() => _usernameError = error);
        _identityFormKey.currentState?.validate();
        return;
      }
      setState(() => _usernameError = null);
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep += 1);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  Future<void> _completeOnboarding() async {
    final usernameError = ProfileValidation.validateUsername(
      _usernameController.text,
    );
    if (usernameError != null) {
      setState(() {
        _currentStep = 1;
        _usernameError = usernameError;
      });
      return;
    }

    final goalError = ProfileValidation.validateWeeklyGoal(_weeklyGoal);
    if (goalError != null) return;

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .createProfile(
            username: _usernameController.text,
            avatarId: _selectedAvatarId,
            skillLevel: _selectedSkillLevel,
            position: _selectedPosition,
            weeklyGoalSessions: _weeklyGoal,
            trainingGoals: _selectedGoals.toList(),
          );
      if (!mounted) return;
      widget.onCompleted?.call();
      if (widget.onCompleted == null) {
        GoRouter.maybeOf(context)?.go('/home');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Column(
              children: [
                if (_currentStep > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenMarginHorizontal,
                      AppSpacing.md,
                      AppSpacing.screenMarginHorizontal,
                      0,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: _previousStep,
                              icon: const Icon(Icons.arrow_back),
                              tooltip: 'Back',
                            ),
                            Text(
                              'STEP $_currentStep OF ${_totalSteps - 1}',
                              style: AppTypography.label.copyWith(
                                color: secondaryText,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        BankaiProgressBar(
                          progress: _currentStep / (_totalSteps - 1),
                          height: 6,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: AppSpacing.screenPadding,
                    child: switch (_currentStep) {
                      0 => _buildIntroStep(context),
                      1 => _buildIdentityStep(context),
                      2 => _buildBasketballStep(context),
                      _ => _buildGoalsStep(context),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.lg,
                  ),
                  child: switch (_currentStep) {
                    0 => BankaiPrimaryButton(
                      key: const Key('onboarding_get_started_btn'),
                      label: 'GET STARTED',
                      icon: Icons.arrow_forward,
                      onPressed: _nextStep,
                    ),
                    1 || 2 => BankaiPrimaryButton(
                      key: const Key('onboarding_next_btn'),
                      label: 'CONTINUE',
                      icon: Icons.arrow_forward,
                      onPressed: _nextStep,
                    ),
                    _ => BankaiPrimaryButton(
                      key: const Key('onboarding_complete_btn'),
                      label: 'COMPLETE SETUP',
                      icon: Icons.check_circle_outline,
                      isLoading: _isSubmitting,
                      onPressed: _completeOnboarding,
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        BankaiHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.marigold,
                ),
                child: const Icon(
                  Icons.sports_basketball,
                  color: AppColors.deepAubergine,
                  size: 34,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.appName,
                style: AppTypography.headline.copyWith(
                  color: AppColors.darkTextPrimary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.appTagline,
                style: AppTypography.body.copyWith(color: AppColors.marigold),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Your solo court companion. Structured drills, real-time '
                'workout pacing, XP progression, and personal records — all '
                'stored locally on your device.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.iceSilver,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _IntroHighlightTile(
          icon: Icons.fitness_center,
          title: '40+ Solo Drills & Guided Workouts',
          subtitle: 'Train ball handling, shooting, finishing, and defense.',
          secondaryColor: secondaryText,
        ),
        const SizedBox(height: AppSpacing.md),
        _IntroHighlightTile(
          icon: Icons.bolt,
          title: 'Earn XP & Unlock Ranks',
          subtitle: 'Ascend from Sealed to Bankai with every completed drill.',
          secondaryColor: secondaryText,
        ),
        const SizedBox(height: AppSpacing.md),
        _IntroHighlightTile(
          icon: Icons.insights,
          title: 'Streaks, Challenges & Analytics',
          subtitle: 'Track weekly consistency and beat your personal bests.',
          secondaryColor: secondaryText,
        ),
      ],
    );
  }

  Widget _buildIdentityStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Form(
      key: _identityFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Claim Your Court Name',
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pick a player name (3–20 characters) and an emblem avatar.',
            style: AppTypography.bodyMedium.copyWith(color: secondaryText),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'USERNAME',
            style: AppTypography.label.copyWith(color: secondaryText),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            key: const Key('onboarding_username_field'),
            controller: _usernameController,
            maxLength: ProfileValidation.maxUsernameLength,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'e.g. CourtPhantom',
              errorText: _usernameError,
              filled: true,
              fillColor: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurface,
              border: OutlineInputBorder(
                borderRadius: AppSpacing.roundedMd,
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkOutline
                      : AppColors.lightOutline,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppSpacing.roundedMd,
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkOutline
                      : AppColors.lightOutline,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: AppSpacing.roundedMd,
                borderSide: BorderSide(color: AppColors.marigold, width: 2),
              ),
            ),
            validator: ProfileValidation.validateUsername,
            onChanged: (_) {
              if (_usernameError != null) {
                setState(
                  () => _usernameError = ProfileValidation.validateUsername(
                    _usernameController.text,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'CHOOSE YOUR EMBLEM',
            style: AppTypography.label.copyWith(color: secondaryText),
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AvatarEmblems.all.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.84,
            ),
            itemBuilder: (context, index) {
              final emblem = AvatarEmblems.all[index];
              final isSelected = emblem.id == _selectedAvatarId;
              return InkWell(
                key: Key('avatar_option_${emblem.id}'),
                borderRadius: AppSpacing.roundedMd,
                onTap: () => setState(() => _selectedAvatarId = emblem.id),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.marigold.withValues(alpha: 0.14)
                        : (isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurface),
                    borderRadius: AppSpacing.roundedMd,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.marigold
                          : (isDark
                                ? AppColors.darkOutline
                                : AppColors.lightOutline),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AvatarEmblemBadge(
                        avatarId: emblem.id,
                        size: 44,
                        selected: isSelected,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        emblem.label,
                        style: AppTypography.chipLabel.copyWith(
                          color: isSelected
                              ? (isDark
                                    ? AppColors.marigold
                                    : AppColors.deepAubergine)
                              : secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBasketballStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Game Profile', style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Used to tailor workout recommendations to your level.',
          style: AppTypography.bodyMedium.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'SKILL LEVEL',
          style: AppTypography.label.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...ProfileValidation.skillLevels.map((level) {
          final isSelected = _selectedSkillLevel == level;
          final subtitle = switch (level) {
            'beginner' => 'Building fundamentals, footwork, and ball control.',
            'intermediate' =>
              'Consistent form; pushing game speed and shot creation.',
            _ => 'High-tempo combos, reads, and conditioning intensity.',
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: BankaiCard(
              key: Key('skill_option_$level'),
              borderColor: isSelected ? AppColors.marigold : null,
              backgroundColor: isSelected
                  ? AppColors.marigold.withValues(alpha: isDark ? 0.14 : 0.12)
                  : null,
              onTap: () => setState(() => _selectedSkillLevel = level),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected ? AppColors.marigold : secondaryText,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ProfileLabels.skillLevel(level),
                          style: AppTypography.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTypography.bodySmall.copyWith(
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'PRIMARY POSITION (OPTIONAL)',
          style: AppTypography.label.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: ProfileValidation.positions.map((pos) {
            final isSelected = _selectedPosition == pos;
            return ChoiceChip(
              key: Key('position_chip_$pos'),
              label: Text(pos),
              selected: isSelected,
              selectedColor: AppColors.marigold,
              labelStyle: AppTypography.label.copyWith(
                color: isSelected
                    ? AppColors.deepAubergine
                    : (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary),
              ),
              onSelected: (selected) {
                setState(() => _selectedPosition = selected ? pos : null);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGoalsStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set Your Standard', style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Choose how many sessions per week you want to hit and what skills '
          'matter most right now.',
          style: AppTypography.bodyMedium.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'WEEKLY SESSION GOAL',
          style: AppTypography.label.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.sm),
        BankaiCard(
          child: Row(
            children: [
              IconButton(
                key: const Key('weekly_goal_decrement'),
                onPressed: _weeklyGoal > ProfileValidation.minWeeklyGoal
                    ? () => setState(() => _weeklyGoal -= 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.marigold,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$_weeklyGoal',
                      key: const Key('weekly_goal_value'),
                      style: AppTypography.display.copyWith(
                        color: AppColors.marigold,
                      ),
                    ),
                    Text(
                      _weeklyGoal == 1
                          ? 'session per week'
                          : 'sessions per week',
                      style: AppTypography.bodySmall.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('weekly_goal_increment'),
                onPressed: _weeklyGoal < ProfileValidation.maxWeeklyGoal
                    ? () => setState(() => _weeklyGoal += 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.marigold,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'TRAINING FOCUS AREAS',
          style: AppTypography.label.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: ProfileValidation.trainingGoalOptions.map((goal) {
            final isSelected = _selectedGoals.contains(goal);
            return FilterChip(
              key: Key('goal_chip_$goal'),
              label: Text(ProfileLabels.trainingGoal(goal)),
              selected: isSelected,
              selectedColor: AppColors.marigold,
              checkmarkColor: AppColors.deepAubergine,
              labelStyle: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppColors.deepAubergine
                    : (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary),
              ),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedGoals.add(goal);
                  } else {
                    _selectedGoals.remove(goal);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _IntroHighlightTile extends StatelessWidget {
  const _IntroHighlightTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.secondaryColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    return BankaiCard(
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.marigold.withValues(alpha: 0.16),
              borderRadius: AppSpacing.roundedSm,
            ),
            child: Icon(icon, color: AppColors.marigold, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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
