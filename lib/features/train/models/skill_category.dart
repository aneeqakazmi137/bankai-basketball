import 'package:flutter/material.dart';

/// Metadata definition for one of the 8 core basketball skill categories.
class SkillCategoryInfo {
  const SkillCategoryInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
}

/// Canonical 8 skill categories per PRD section 11.2 and 13.
const List<SkillCategoryInfo> kSkillCategories = [
  SkillCategoryInfo(
    id: 'ball_handling',
    title: 'Ball Handling',
    description:
        'Tight control, two-ball rhythm, crossovers, hesitations, and press escape.',
    icon: Icons.sports_basketball,
  ),
  SkillCategoryInfo(
    id: 'shooting',
    title: 'Shooting',
    description:
        'Form calibration, spot-up balance, pull-ups, step-backs, and free throws.',
    icon: Icons.adjust,
  ),
  SkillCategoryInfo(
    id: 'finishing',
    title: 'Finishing',
    description:
        'Ambidextrous touch, Mikan hooks, Euro-steps, floaters, and contact scoops.',
    icon: Icons.sports_handball,
  ),
  SkillCategoryInfo(
    id: 'passing',
    title: 'Passing',
    description:
        'Crisp chest/bounce velocity, outlet passes, and pick-and-roll vision.',
    icon: Icons.swap_horiz,
  ),
  SkillCategoryInfo(
    id: 'footwork',
    title: 'Footwork',
    description:
        'Triple-threat pivots, jab steps, 1-2 catches, and explosive split-step bursts.',
    icon: Icons.directions_walk,
  ),
  SkillCategoryInfo(
    id: 'defense',
    title: 'Defense',
    description:
        'Lateral slides, controlled closeouts, hip turns, and physical box-outs.',
    icon: Icons.shield_outlined,
  ),
  SkillCategoryInfo(
    id: 'athleticism',
    title: 'Athleticism',
    description:
        'Reactive plyometrics, vertical leap, ankle stiffness, and lateral bounds.',
    icon: Icons.bolt,
  ),
  SkillCategoryInfo(
    id: 'conditioning',
    title: 'Conditioning',
    description:
        'Combine lane agility, court sprints, and fourth-quarter stamina.',
    icon: Icons.speed,
  ),
];

/// Looks up [SkillCategoryInfo] by [categoryId], or returns a fallback descriptor.
SkillCategoryInfo getSkillCategoryInfo(String categoryId) {
  final normalized = categoryId.trim().toLowerCase();
  for (final cat in kSkillCategories) {
    if (cat.id == normalized) return cat;
  }
  if (normalized == 'mixed') {
    return const SkillCategoryInfo(
      id: 'mixed',
      title: 'Full Session',
      description:
          'Multi-category training sessions combining complementary court skills.',
      icon: Icons.layers_outlined,
    );
  }
  return SkillCategoryInfo(
    id: normalized,
    title: normalized.replaceAll('_', ' '),
    description: 'Targeted basketball skill training.',
    icon: Icons.fitness_center,
  );
}
