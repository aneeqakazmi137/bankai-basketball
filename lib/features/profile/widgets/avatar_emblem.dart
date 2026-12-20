import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Descriptor for one of the 8 built-in BANKAI emblem avatars.
class AvatarEmblem {
  const AvatarEmblem({
    required this.id,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.badgeBackground,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color accentColor;
  final Color badgeBackground;
}

/// Registry of the 8 built-in emblem avatars using Material Icons and
/// BANKAI brand palette colors.
abstract final class AvatarEmblems {
  static const List<AvatarEmblem> all = [
    AvatarEmblem(
      id: 'blade',
      label: 'Blade',
      icon: Icons.auto_awesome,
      accentColor: AppColors.marigold,
      badgeBackground: AppColors.deepAubergine,
    ),
    AvatarEmblem(
      id: 'hoop',
      label: 'Hoop',
      icon: Icons.sports_basketball,
      accentColor: AppColors.marigold,
      badgeBackground: AppColors.darkSurface,
    ),
    AvatarEmblem(
      id: 'flame',
      label: 'Flame',
      icon: Icons.local_fire_department,
      accentColor: AppColors.marigold,
      badgeBackground: AppColors.deepAubergine,
    ),
    AvatarEmblem(
      id: 'bolt',
      label: 'Surge',
      icon: Icons.flash_on,
      accentColor: AppColors.iceSilver,
      badgeBackground: AppColors.deepAubergine,
    ),
    AvatarEmblem(
      id: 'shield',
      label: 'Lockdown',
      icon: Icons.shield,
      accentColor: AppColors.info,
      badgeBackground: AppColors.darkSurface,
    ),
    AvatarEmblem(
      id: 'crown',
      label: 'Bankai',
      icon: Icons.workspace_premium,
      accentColor: AppColors.marigold,
      badgeBackground: AppColors.darkBackground,
    ),
    AvatarEmblem(
      id: 'target',
      label: 'Sniper',
      icon: Icons.gps_fixed,
      accentColor: AppColors.success,
      badgeBackground: AppColors.darkSurface,
    ),
    AvatarEmblem(
      id: 'wing',
      label: 'Flight',
      icon: Icons.flight_takeoff,
      accentColor: AppColors.iceSilver,
      badgeBackground: AppColors.darkSurfaceElevated,
    ),
  ];

  static AvatarEmblem byId(String? id) {
    for (final emblem in all) {
      if (emblem.id == id) return emblem;
    }
    return all.first;
  }
}

/// Circular emblem avatar widget used across Onboarding, Profile, and Edit Profile.
class AvatarEmblemBadge extends StatelessWidget {
  const AvatarEmblemBadge({
    required this.avatarId,
    this.size = 56,
    this.selected = false,
    super.key,
  });

  final String avatarId;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final emblem = AvatarEmblems.byId(avatarId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = selected
        ? AppColors.marigold
        : (isDark ? AppColors.darkOutline : AppColors.lightOutline);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: emblem.badgeBackground,
        border: Border.all(color: borderColor, width: selected ? 2.5 : 1.5),
        boxShadow: [
          if (selected)
            BoxShadow(
              color: AppColors.marigold.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Icon(emblem.icon, color: emblem.accentColor, size: size * 0.5),
    );
  }
}

/// Human-readable formatting helpers for profile skill levels, positions,
/// and training goals.
abstract final class ProfileLabels {
  static String skillLevel(String level) {
    return switch (level) {
      'beginner' => 'Beginner',
      'intermediate' => 'Intermediate',
      'advanced' => 'Advanced',
      _ => level,
    };
  }

  static String positionFull(String? position) {
    return switch (position) {
      'PG' => 'Point Guard (PG)',
      'SG' => 'Shooting Guard (SG)',
      'SF' => 'Small Forward (SF)',
      'PF' => 'Power Forward (PF)',
      'C' => 'Center (C)',
      null || '' => 'Not specified',
      _ => position,
    };
  }

  static String trainingGoal(String goal) {
    return switch (goal) {
      'ball_handling' => 'Ball Handling',
      'shooting' => 'Shooting',
      'finishing' => 'Finishing',
      'passing' => 'Passing',
      'footwork' => 'Footwork',
      'defense' => 'Defense',
      'athleticism' => 'Athleticism',
      'conditioning' => 'Conditioning',
      _ => goal,
    };
  }

  static String themeMode(String mode) {
    return switch (mode) {
      'light' => 'Light',
      'dark' => 'Dark',
      _ => 'System',
    };
  }
}
