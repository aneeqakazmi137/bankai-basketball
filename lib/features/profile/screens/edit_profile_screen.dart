import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_card.dart';
import 'package:bankai_basketball/core/widgets/bankai_step_button.dart';
import 'package:bankai_basketball/domain/models/player_profile.dart';
import 'package:bankai_basketball/features/onboarding/models/onboarding_options.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';
import 'package:bankai_basketball/features/profile/widgets/avatar_emblem.dart';

/// Screen for editing an existing [PlayerProfile] (username, emblem avatar,
/// skill level, optional position, weekly goal, and training goals).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;

  late String _selectedAvatarId;
  late String _selectedSkillLevel;
  String? _selectedPosition;
  late int _weeklyGoal;
  late Set<String> _selectedGoals;
  late Set<String> _selectedWeaknesses;
  late Set<String> _selectedFocus;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    _usernameController = TextEditingController(
      text: profile?.username ?? 'Hooper',
    );
    _selectedAvatarId = profile?.avatarId ?? ProfileValidation.avatarIds.first;
    _selectedSkillLevel = profile?.skillLevel ?? 'beginner';
    _selectedPosition = profile?.position;
    _weeklyGoal = profile?.weeklyGoalSessions ?? 3;
    _selectedGoals = Set<String>.from(profile?.trainingGoals ?? const []);
    _selectedWeaknesses = Set<String>.from(profile?.weaknesses ?? const []);
    _selectedFocus = Set<String>.from(profile?.focusCategories ?? const []);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .updateProfile(
            username: _usernameController.text,
            avatarId: _selectedAvatarId,
            skillLevel: _selectedSkillLevel,
            position: _selectedPosition,
            clearPosition: _selectedPosition == null,
            weeklyGoalSessions: _weeklyGoal,
            trainingGoals: _selectedGoals.toList(),
            weaknesses: _selectedWeaknesses.toList(),
            focusCategories: _selectedFocus.toList(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated')));
      Navigator.of(context).maybePop();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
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
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.maxContentWidth,
            ),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  const _FormSectionLabel('USERNAME'),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    key: const Key('edit_profile_username_field'),
                    controller: _usernameController,
                    maxLength: ProfileValidation.maxUsernameLength,
                    decoration: InputDecoration(
                      hintText: 'Player name (3-20 chars)',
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
                    ),
                    validator: ProfileValidation.validateUsername,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _FormSectionLabel('EMBLEM AVATAR'),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AvatarEmblems.all.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 0.9,
                        ),
                    itemBuilder: (context, index) {
                      final emblem = AvatarEmblems.all[index];
                      final isSelected = emblem.id == _selectedAvatarId;
                      return InkWell(
                        key: Key('edit_avatar_${emblem.id}'),
                        borderRadius: BorderRadius.circular(4),
                        onTap: () =>
                            setState(() => _selectedAvatarId = emblem.id),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark
                                      ? AppColors.paintWashDark
                                      : AppColors.paintWashLight)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.marigold
                                  : (isDark
                                        ? AppColors.courtLineDark
                                        : AppColors.courtLineLight),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AvatarEmblemBadge(
                                avatarId: emblem.id,
                                size: 40,
                                selected: isSelected,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                emblem.label,
                                style: AppTypography.chipLabel.copyWith(
                                  color: secondaryText,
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
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('SKILL LEVEL'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: ProfileValidation.skillLevels.map((level) {
                      final selected = _selectedSkillLevel == level;
                      return ChoiceChip(
                        key: Key('edit_skill_$level'),
                        label: Text(ProfileLabels.skillLevel(level)),
                        selected: selected,
                        selectedColor: AppColors.marigold,
                        labelStyle: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.deepAubergine : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedSkillLevel = level),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('POSITION (OPTIONAL)'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: ProfileValidation.positions.map((pos) {
                      final selected = _selectedPosition == pos;
                      return ChoiceChip(
                        key: Key('edit_position_$pos'),
                        label: Text(pos),
                        selected: selected,
                        selectedColor: AppColors.marigold,
                        labelStyle: AppTypography.label.copyWith(
                          color: selected ? AppColors.deepAubergine : null,
                        ),
                        onSelected: (isSel) => setState(
                          () => _selectedPosition = isSel ? pos : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('WEEKLY GOAL (SESSIONS)'),
                  const SizedBox(height: AppSpacing.sm),
                  BankaiCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        BankaiStepButton(
                          key: const Key('edit_goal_decrement'),
                          icon: Icons.remove,
                          onPressed:
                              _weeklyGoal > ProfileValidation.minWeeklyGoal
                              ? () => setState(() => _weeklyGoal -= 1)
                              : null,
                        ),
                        Text(
                          '$_weeklyGoal / week',
                          key: const Key('edit_goal_value'),
                          style: AppTypography.statNumber.copyWith(
                            fontSize: 26,
                          ),
                        ),
                        BankaiStepButton(
                          key: const Key('edit_goal_increment'),
                          icon: Icons.add,
                          onPressed:
                              _weeklyGoal < ProfileValidation.maxWeeklyGoal
                              ? () => setState(() => _weeklyGoal += 1)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('TRAINING FOCUS AREAS'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: ProfileValidation.trainingGoalOptions.map((goal) {
                      final selected = _selectedGoals.contains(goal);
                      return FilterChip(
                        key: Key('edit_goal_chip_$goal'),
                        label: Text(ProfileLabels.trainingGoal(goal)),
                        selected: selected,
                        selectedColor: AppColors.marigold,
                        checkmarkColor: AppColors.deepAubergine,
                        labelStyle: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.deepAubergine : null,
                        ),
                        onSelected: (isSel) {
                          setState(() {
                            if (isSel) {
                              _selectedGoals.add(goal);
                            } else {
                              _selectedGoals.remove(goal);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('WEAKNESSES'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: kWeaknessOptions.map((option) {
                      final selected = _selectedWeaknesses.contains(option.id);
                      return FilterChip(
                        key: Key('edit_weakness_chip_${option.id}'),
                        label: Text(option.label),
                        selected: selected,
                        selectedColor: AppColors.marigold,
                        checkmarkColor: AppColors.deepAubergine,
                        labelStyle: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.deepAubergine : null,
                        ),
                        onSelected: (isSel) {
                          setState(() {
                            if (isSel) {
                              _selectedWeaknesses.add(option.id);
                            } else {
                              _selectedWeaknesses.remove(option.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FormSectionLabel('TRAINING FOCUS'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: kFocusOptions.map((option) {
                      final selected = _selectedFocus.contains(option.id);
                      return FilterChip(
                        key: Key('edit_focus_chip_${option.id}'),
                        label: Text(option.label),
                        selected: selected,
                        selectedColor: AppColors.marigold,
                        checkmarkColor: AppColors.deepAubergine,
                        labelStyle: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.deepAubergine : null,
                        ),
                        onSelected: (isSel) {
                          setState(() {
                            if (isSel) {
                              _selectedFocus.add(option.id);
                            } else {
                              _selectedFocus.remove(option.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  BankaiPrimaryButton(
                    key: const Key('edit_profile_save_btn'),
                    label: 'SAVE CHANGES',
                    icon: Icons.check,
                    isLoading: _isSaving,
                    onPressed: _save,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small marigold tick that marks a new block on the editing sheet.
class _FormSectionLabel extends StatelessWidget {
  const _FormSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Row(
      children: [
        Container(width: 3, height: 14, color: AppColors.marigold),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: secondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}
