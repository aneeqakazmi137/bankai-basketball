import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_images.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_photo.dart';
import 'package:bankai_basketball/core/widgets/bankai_progress_bar.dart';
import 'package:bankai_basketball/data/repositories/drill_repository.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/domain/models/training_plan.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';
import 'package:bankai_basketball/features/onboarding/models/onboarding_options.dart';
import 'package:bankai_basketball/features/onboarding/widgets/onboarding_selection.dart';
import 'package:bankai_basketball/features/onboarding/widgets/plan_building_view.dart';
import 'package:bankai_basketball/features/onboarding/widgets/training_plan_preview.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/widgets/avatar_emblem.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';
import 'package:bankai_basketball/features/train/providers/workout_catalog_fallback.dart';

/// Seven step onboarding journey for new BANKAI BASKETBALL players.
///
/// Welcome, name, position, goals, weaknesses, training focus, then the
/// locally generated plan. Answers stay in memory while the player moves back
/// and forward, and the profile is saved only when the player starts training.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.onCompleted, super.key});

  /// Optional callback invoked after the profile is saved.
  /// When omitted, navigates to `/home` if a [GoRouter] is present.
  final VoidCallback? onCompleted;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 7;
  static const int _planStep = 6;

  final _usernameController = TextEditingController();
  final _identityFormKey = GlobalKey<FormState>();

  int _currentStep = 0;
  String _selectedAvatarId = ProfileValidation.avatarIds.first;
  String _selectedSkillLevel = 'beginner';
  String? _selectedPosition;
  int _weeklyGoal = 3;
  final Set<String> _selectedGoals = {'ball_handling', 'shooting'};
  final Set<String> _selectedWeaknesses = {};
  final Set<String> _selectedFocus = {};
  String? _usernameError;
  bool _isBuilding = false;
  bool _isSubmitting = false;
  int _planPhase = 0;
  double _planProgress = 0;
  TrainingPlan? _plan;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1) {
      final error = ProfileValidation.validateUsername(
        _usernameController.text,
      );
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
    if (_currentStep == 0) return;
    setState(() {
      if (_currentStep == _planStep) _plan = null;
      _currentStep -= 1;
    });
  }

  void _skipStep() {
    if (_currentStep >= _totalSteps - 1) return;
    setState(() => _currentStep += 1);
  }

  Future<void> _buildPlan() async {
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

    setState(() {
      _isBuilding = true;
      _currentStep = _planStep;
      _planPhase = 0;
      _planProgress = 0.08;
    });

    var drills = defaultDrillCatalog;
    var workouts = defaultWorkoutCatalog;
    const assetTimeout = Duration(seconds: 5);
    final drillsFuture = ref
        .read(allDrillsAsyncProvider.future)
        .timeout(assetTimeout)
        .catchError((_) => defaultDrillCatalog);
    final workoutsFuture = ref
        .read(allWorkoutsAsyncProvider.future)
        .timeout(assetTimeout)
        .catchError((_) => defaultWorkoutCatalog);

    await _advancePlanPhase(1, 0.32);
    drills = await drillsFuture;

    await _advancePlanPhase(2, 0.58);
    workouts = await workoutsFuture;

    await _advancePlanPhase(3, 0.82);

    final plan = const TrainingPlanBuilder().build(
      playerName: _usernameController.text,
      drills: drills,
      workouts: workouts,
      position: _selectedPosition,
      skillLevel: _selectedSkillLevel,
      goals: _selectedGoals.toList(),
      weaknesses: _selectedWeaknesses.toList(),
      focus: _selectedFocus.toList(),
    );

    if (!mounted) return;
    setState(() {
      _plan = plan;
      _isBuilding = false;
      _planProgress = 1;
    });
  }

  Future<void> _advancePlanPhase(int phase, double progress) async {
    if (!mounted) return;
    setState(() {
      _planPhase = phase;
      _planProgress = progress;
    });
    await Future<void>.delayed(const Duration(milliseconds: 420));
  }

  Future<void> _finish() async {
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
            weaknesses: _selectedWeaknesses.toList(),
            focusCategories: _selectedFocus.toList(),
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
    final showStepChrome = _currentStep > 0 && _currentStep < _planStep;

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
                if (showStepChrome)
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
                              key: const Key('onboarding_back_btn'),
                              onPressed: _previousStep,
                              icon: const Icon(Icons.arrow_back),
                              tooltip: 'Back',
                            ),
                            Text(
                              'STEP ${_currentStep + 1} OF $_totalSteps',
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
                      0 => _buildWelcomeStep(context),
                      1 => _buildNameStep(context),
                      2 => _buildPositionStep(context),
                      3 => _buildGoalsStep(context),
                      4 => _buildWeaknessStep(context),
                      5 => _buildFocusStep(context),
                      _ => _buildPlanStep(context),
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenMarginHorizontal,
                    AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: _buildFooter(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    if (_currentStep == 0) {
      return BankaiPrimaryButton(
        key: const Key('onboarding_get_started_btn'),
        label: "LET'S GET STARTED",
        icon: Icons.arrow_forward,
        onPressed: _nextStep,
      );
    }

    if (_currentStep == _planStep) {
      if (_plan == null) {
        return const SizedBox(height: 52);
      }
      return BankaiPrimaryButton(
        key: const Key('onboarding_start_training_btn'),
        label: 'START TRAINING',
        icon: Icons.play_arrow_rounded,
        isLoading: _isSubmitting,
        onPressed: _finish,
      );
    }

    final isLastQuestion = _currentStep == _planStep - 1;
    return Row(
      children: [
        Expanded(
          child: BankaiPrimaryButton(
            key: isLastQuestion
                ? const Key('onboarding_complete_btn')
                : const Key('onboarding_next_btn'),
            label: isLastQuestion ? 'BUILD MY PLAN' : 'CONTINUE',
            icon: isLastQuestion ? Icons.auto_awesome : Icons.arrow_forward,
            onPressed: isLastQuestion ? _buildPlan : _nextStep,
          ),
        ),
        if (_currentStep >= 2) ...[
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            key: const Key('onboarding_skip_btn'),
            onPressed: _skipStep,
            child: Text(
              'Skip',
              style: AppTypography.label.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.iceSilver
                    : AppColors.deepAubergine,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWelcomeStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        BankaiPhoto(
          asset: AppImages.welcomeHero,
          height: 300,
          borderRadius: AppSpacing.roundedHero,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 36, height: 3, color: AppColors.marigold),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppStrings.appName,
                    style: AppTypography.headline.copyWith(
                      color: AppColors.darkTextPrimary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Your Game. Your Training. Your Progress.',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.marigold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        BankaiCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const _IntroHighlightRow(
                index: '01',
                title: 'Tell us how you play',
              ),
              _OnboardingDivider(
                color: isDark
                    ? AppColors.courtLineDark
                    : AppColors.courtLineLight,
              ),
              const _IntroHighlightRow(
                index: '02',
                title: 'Get a plan built for you',
              ),
              _OnboardingDivider(
                color: isDark
                    ? AppColors.courtLineDark
                    : AppColors.courtLineLight,
              ),
              const _IntroHighlightRow(
                index: '03',
                title: 'Train offline, track everything',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNameStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Form(
      key: _identityFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const OnboardingStepHeader(
            title: 'Hey, what should we call you?',
            supporting:
                'Your name shows on the dashboard, the profile and the plan.',
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'PLAYER NAME',
            style: AppTypography.label.copyWith(color: secondaryText),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            key: const Key('onboarding_username_field'),
            controller: _usernameController,
            maxLength: ProfileValidation.maxUsernameLength,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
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
                        ? (isDark
                              ? AppColors.paintWashDark
                              : AppColors.paintWashLight)
                        : Colors.transparent,
                    borderRadius: AppSpacing.roundedMd,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.marigold
                          : (isDark
                                ? AppColors.courtLineDark
                                : AppColors.courtLineLight),
                      width: isSelected ? 1.6 : 1,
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

  Widget _buildPositionStep(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OnboardingStepHeader(
          title:
              'What position do you play, '
              '${_displayName()}?',
          supporting:
              'Pick one, or skip if you play everywhere. Position only guides '
              'the plan, it never locks content.',
        ),
        const SizedBox(height: AppSpacing.lg),
        ...kPositionOptions.map(
          (option) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: OnboardingOptionCard(
              option: option,
              keyPrefix: 'position_chip',
              photoAsset: AppImages.forPosition(option.id),
              selected: _selectedPosition == option.id,
              onTap: () => setState(
                () => _selectedPosition = _selectedPosition == option.id
                    ? null
                    : option.id,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'YOUR LEVEL',
          style: AppTypography.label.copyWith(color: secondaryText),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: ProfileValidation.skillLevels.map((level) {
            final isSelected = _selectedSkillLevel == level;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: InkWell(
                  key: Key('skill_option_$level'),
                  borderRadius: AppSpacing.roundedMd,
                  onTap: () => setState(() => _selectedSkillLevel = level),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.marigold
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
                      ),
                    ),
                    child: Center(
                      child: Text(
                        ProfileLabels.skillLevel(level),
                        style: AppTypography.label.copyWith(
                          color: isSelected
                              ? AppColors.deepAubergine
                              : (isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Drills above your level stay in the library, but the plan starts '
          'where you are.',
          style: AppTypography.bodySmall.copyWith(color: secondaryText),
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
        OnboardingStepHeader(
          title:
              'What do you want to improve, '
              '${_displayName()}?',
          supporting:
              'Pick as many as you like. These goals decide which skills the '
              'plan puts first.',
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: BankaiPhoto(
                asset: AppImages.forCategory('ball_handling'),
                height: 86,
                borderRadius: AppSpacing.roundedSm,
                scrimOpacity: 0.45,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiPhoto(
                asset: AppImages.forCategory('shooting'),
                height: 86,
                borderRadius: AppSpacing.roundedSm,
                scrimOpacity: 0.45,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: BankaiPhoto(
                asset: AppImages.forCategory('finishing'),
                height: 86,
                borderRadius: AppSpacing.roundedSm,
                scrimOpacity: 0.45,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: kGoalOptions.map((option) {
            return OnboardingChoiceChip(
              key: Key('goal_chip_${option.id}'),
              option: option,
              selected: _selectedGoals.contains(option.id),
              onToggle: () => setState(() {
                if (!_selectedGoals.remove(option.id)) {
                  _selectedGoals.add(option.id);
                }
              }),
            );
          }).toList(),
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
                      style: AppTypography.scoreboardNumber.copyWith(
                        color: AppColors.marigold,
                        fontSize: 52,
                        height: 1,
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
      ],
    );
  }

  Widget _buildWeaknessStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OnboardingStepHeader(
          title: "What's holding your game back?",
          supporting:
              'Be honest, this is not a label. Weaknesses only tell the plan '
              'which drills to put first.',
        ),
        const SizedBox(height: AppSpacing.lg),
        ...kWeaknessOptions.map(
          (option) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: OnboardingOptionCard(
              option: option,
              keyPrefix: 'weakness_option',
              compact: true,
              selected: _selectedWeaknesses.contains(option.id),
              onTap: () => setState(() {
                if (!_selectedWeaknesses.remove(option.id)) {
                  _selectedWeaknesses.add(option.id);
                }
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFocusStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OnboardingStepHeader(
          title:
              'Where do you want to start, '
              '${_displayName()}?',
          supporting:
              'Choose the training focus for your first weeks. You can pick '
              'more than one.',
        ),
        const SizedBox(height: AppSpacing.lg),
        ...kFocusOptions.map(
          (option) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: OnboardingOptionCard(
              option: option,
              keyPrefix: 'focus_option',
              compact: true,
              selected: _selectedFocus.contains(option.id),
              onTap: () => setState(() {
                if (!_selectedFocus.remove(option.id)) {
                  _selectedFocus.add(option.id);
                }
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanStep(BuildContext context) {
    final plan = _plan;

    if (_isBuilding || plan == null) {
      return PlanBuildingView(phase: _planPhase, progress: _planProgress);
    }

    return TrainingPlanPreview(
      plan: plan,
      goals: _selectedGoals.toList(),
      weaknesses: _selectedWeaknesses.toList(),
      focus: _selectedFocus.toList(),
    );
  }

  String _displayName() {
    final name = _usernameController.text.trim();
    return name.isEmpty ? 'player' : name;
  }
}

class _IntroHighlightRow extends StatelessWidget {
  const _IntroHighlightRow({required this.index, required this.title});

  final String index;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index,
            style: AppTypography.statNumber.copyWith(
              color: AppColors.marigold,
              fontSize: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w600,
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

class _OnboardingDivider extends StatelessWidget {
  const _OnboardingDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: color);
  }
}
