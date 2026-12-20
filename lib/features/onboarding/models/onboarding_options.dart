import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/domain/rules/training_plan_builder.dart';

/// One selectable option on an onboarding step.
class OnboardingOption {
  const OnboardingOption({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
}

/// Playing position cards (Screen 3). The ids match [ProfileValidation].
const List<OnboardingOption> kPositionOptions = [
  OnboardingOption(
    id: 'PG',
    label: 'Point Guard',
    description: 'Floor general, runs the offense.',
    icon: Icons.settings_remote,
  ),
  OnboardingOption(
    id: 'SG',
    label: 'Shooting Guard',
    description: 'Perimeter scorer.',
    icon: Icons.adjust,
  ),
  OnboardingOption(
    id: 'SF',
    label: 'Small Forward',
    description: 'Versatile two-way player.',
    icon: Icons.swap_horiz,
  ),
  OnboardingOption(
    id: 'PF',
    label: 'Power Forward',
    description: 'Physical interior player.',
    icon: Icons.fitness_center,
  ),
  OnboardingOption(
    id: 'C',
    label: 'Center',
    description: 'Rim protector and finisher.',
    icon: Icons.shield_outlined,
  ),
];

/// Improvement goals (Screen 4). Ids are the 8 training categories.
const List<OnboardingOption> kGoalOptions = [
  OnboardingOption(
    id: 'shooting',
    label: 'Shooting',
    description: 'Form, balance and range.',
    icon: Icons.adjust,
  ),
  OnboardingOption(
    id: 'ball_handling',
    label: 'Ball Handling',
    description: 'Control and change of pace.',
    icon: Icons.sports_basketball,
  ),
  OnboardingOption(
    id: 'passing',
    label: 'Passing',
    description: 'Accuracy and vision.',
    icon: Icons.swap_horiz,
  ),
  OnboardingOption(
    id: 'finishing',
    label: 'Finishing',
    description: 'Touch at the rim.',
    icon: Icons.sports_handball,
  ),
  OnboardingOption(
    id: 'defense',
    label: 'Defense',
    description: 'Slides, closeouts and stops.',
    icon: Icons.shield_outlined,
  ),
  OnboardingOption(
    id: 'footwork',
    label: 'Footwork',
    description: 'Pivots, jab steps and balance.',
    icon: Icons.directions_walk,
  ),
  OnboardingOption(
    id: 'athleticism',
    label: 'Speed & Agility',
    description: 'First step and vertical pop.',
    icon: Icons.bolt,
  ),
  OnboardingOption(
    id: 'conditioning',
    label: 'Conditioning',
    description: 'Stamina for the fourth quarter.',
    icon: Icons.speed,
  ),
];

/// Weaknesses (Screen 5). Ids match [TrainingPlanBuilder].
const List<OnboardingOption> kWeaknessOptions = [
  OnboardingOption(
    id: 'weak_left_hand',
    label: 'Weak Left Hand',
    description: 'Handles and finishes break down on the left.',
    icon: Icons.pan_tool_alt_outlined,
  ),
  OnboardingOption(
    id: 'poor_finishing',
    label: 'Poor Finishing',
    description: 'Misses contact layups and paint looks.',
    icon: Icons.sports_handball,
  ),
  OnboardingOption(
    id: 'slow_first_step',
    label: 'Slow First Step',
    description: 'Struggles to beat the defender off the dribble.',
    icon: Icons.bolt,
  ),
  OnboardingOption(
    id: 'low_stamina',
    label: 'Low Stamina',
    description: 'Fades late in games and long sets.',
    icon: Icons.battery_1_bar,
  ),
  OnboardingOption(
    id: 'low_vertical',
    label: 'Low Vertical',
    description: 'Cannot reach the rim or win the rebound.',
    icon: Icons.arrow_upward,
  ),
  OnboardingOption(
    id: 'defensive_footwork',
    label: 'Defensive Footwork',
    description: 'Gets beaten on slides and closeouts.',
    icon: Icons.directions_walk,
  ),
  OnboardingOption(
    id: 'handles_under_pressure',
    label: 'Handles Under Pressure',
    description: 'Loses the ball against pressure.',
    icon: Icons.sports_basketball,
  ),
  OnboardingOption(
    id: 'decision_making',
    label: 'Decision Making',
    description: 'Holds the ball too long or forces passes.',
    icon: Icons.psychology_outlined,
  ),
  OnboardingOption(
    id: 'inconsistent_shooting',
    label: 'Inconsistent Shooting',
    description: 'Shot comes and goes between sessions.',
    icon: Icons.adjust,
  ),
];

/// Training focus cards (Screen 6). Ids match [TrainingPlanBuilder].
const List<OnboardingOption> kFocusOptions = [
  OnboardingOption(
    id: 'basketball_skills',
    label: 'Basketball Skills',
    description: 'Handles, passing and control.',
    icon: Icons.sports_basketball,
  ),
  OnboardingOption(
    id: 'finishing',
    label: 'Finishing',
    description: 'Layups, floaters and contact.',
    icon: Icons.sports_handball,
  ),
  OnboardingOption(
    id: 'big_man',
    label: 'Big Man Training',
    description: 'Post touch, footwork and rim protection.',
    icon: Icons.fitness_center,
  ),
  OnboardingOption(
    id: 'vertical_jump',
    label: 'Vertical Jump Training',
    description: 'Explosiveness and landing strength.',
    icon: Icons.arrow_upward,
  ),
  OnboardingOption(
    id: 'triple_threat',
    label: 'Triple Threat & Driving',
    description: 'Jab steps, rips and first step.',
    icon: Icons.directions_run,
  ),
  OnboardingOption(
    id: 'strength_conditioning',
    label: 'Strength & Conditioning',
    description: 'Wind and body control.',
    icon: Icons.speed,
  ),
  OnboardingOption(
    id: 'shooting_off_dribble',
    label: 'Shooting Off the Dribble',
    description: 'Pull-ups and step-backs.',
    icon: Icons.track_changes,
  ),
  OnboardingOption(
    id: 'defensive_footwork',
    label: 'Defensive Footwork & Speed',
    description: 'Lateral slides and recovery.',
    icon: Icons.shield_outlined,
  ),
];

/// Human label for a stored position code.
String positionLabel(String? code) {
  if (code == null) return 'No position set';
  for (final option in kPositionOptions) {
    if (option.id == code.toUpperCase()) return option.label;
  }
  return code;
}
