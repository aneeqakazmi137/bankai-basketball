import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Navigation shell scaffold hosting the scoreboard-style bottom bar.
///
/// Follows PRD section 10 and AGENTS.md navigation architecture using
/// StatefulShellRoute. The selected tab is marked with a marigold notch on
/// the baseline, echoing the section rules used across the app.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _ScoreboardNavBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}

class _ScoreboardNavBar extends StatelessWidget {
  const _ScoreboardNavBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _destinations = [
    (
      icon: Icons.home_outlined,
      activeIcon: Icons.sports_basketball,
      label: AppStrings.navHome,
    ),
    (
      icon: Icons.fitness_center_outlined,
      activeIcon: Icons.fitness_center,
      label: AppStrings.navTrain,
    ),
    (
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events,
      label: AppStrings.navChallenges,
    ),
    (
      icon: Icons.insights_outlined,
      activeIcon: Icons.insights,
      label: AppStrings.navProgress,
    ),
    (
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: AppStrings.navProfile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final lineColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;
    final inactive = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final active = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: lineColor, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_destinations.length, (index) {
              final item = _destinations[index];
              final isSelected = index == selectedIndex;
              final color = isSelected ? active : inactive;

              return Expanded(
                child: Semantics(
                  selected: isSelected,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    splashColor: AppColors.marigold.withValues(alpha: 0.08),
                    highlightColor: Colors.transparent,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          width: isSelected ? 34 : 0,
                          height: 2,
                          color: AppColors.marigold,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSelected ? item.activeIcon : item.icon,
                                size: 21,
                                color: color,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                style: AppTypography.chipLabel.copyWith(
                                  fontFamily: AppTypography.scoreboardFamily,
                                  fontSize: 12,
                                  color: color,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
