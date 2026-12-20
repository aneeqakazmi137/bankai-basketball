import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Compact filter controls for difficulty, solo-only, duration, and equipment.
///
/// Only the difficulty row is visible by default so the drill list stays close
/// to the top of the screen. The remaining filters sit behind one toggle.
class TrainFilterBar extends ConsumerStatefulWidget {
  const TrainFilterBar({required this.resultCountLabel, super.key});

  final String resultCountLabel;

  @override
  ConsumerState<TrainFilterBar> createState() => _TrainFilterBarState();
}

class _TrainFilterBarState extends ConsumerState<TrainFilterBar> {
  bool _showMoreFilters = false;

  @override
  Widget build(BuildContext context) {
    final selectedDifficulty = ref.watch(selectedDifficultyFilterProvider);
    final selectedDuration = ref.watch(selectedDurationFilterProvider);
    final selectedEquipment = ref.watch(selectedEquipmentFilterProvider);
    final soloOnly = ref.watch(soloOnlyFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final hasExtraFilters =
        soloOnly || selectedDuration != null || selectedEquipment != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.resultCountLabel,
              style: AppTypography.titleSmall.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
            const Spacer(),
            _FilterPill(
              label: 'ALL',
              isSelected: selectedDifficulty == null,
              onTap: () => ref
                  .read(selectedDifficultyFilterProvider.notifier)
                  .setDifficulty(null),
            ),
            const SizedBox(width: 4),
            _FilterPill(
              label: 'BEG',
              isSelected: selectedDifficulty == 'beginner',
              onTap: () => ref
                  .read(selectedDifficultyFilterProvider.notifier)
                  .setDifficulty(
                    selectedDifficulty == 'beginner' ? null : 'beginner',
                  ),
            ),
            const SizedBox(width: 4),
            _FilterPill(
              label: 'INT',
              isSelected: selectedDifficulty == 'intermediate',
              onTap: () => ref
                  .read(selectedDifficultyFilterProvider.notifier)
                  .setDifficulty(
                    selectedDifficulty == 'intermediate'
                        ? null
                        : 'intermediate',
                  ),
            ),
            const SizedBox(width: 4),
            _FilterPill(
              label: 'ADV',
              isSelected: selectedDifficulty == 'advanced',
              onTap: () => ref
                  .read(selectedDifficultyFilterProvider.notifier)
                  .setDifficulty(
                    selectedDifficulty == 'advanced' ? null : 'advanced',
                  ),
            ),
            const SizedBox(width: 6),
            _FilterPill(
              label: 'MORE',
              isSelected: _showMoreFilters || hasExtraFilters,
              mutedColor: secondaryColor,
              onTap: () => setState(() => _showMoreFilters = !_showMoreFilters),
            ),
          ],
        ),
        if (_showMoreFilters) ...[
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 27,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterPill(
                  label: 'SOLO ONLY',
                  isSelected: soloOnly,
                  mutedColor: secondaryColor,
                  onTap: () =>
                      ref.read(soloOnlyFilterProvider.notifier).toggle(),
                ),
                const SizedBox(width: 6),
                _FilterPill(
                  label: 'SHORT',
                  isSelected: selectedDuration == 'short',
                  mutedColor: secondaryColor,
                  onTap: () => ref
                      .read(selectedDurationFilterProvider.notifier)
                      .setDuration(
                        selectedDuration == 'short' ? null : 'short',
                      ),
                ),
                const SizedBox(width: 6),
                _FilterPill(
                  label: 'MEDIUM',
                  isSelected: selectedDuration == 'medium',
                  mutedColor: secondaryColor,
                  onTap: () => ref
                      .read(selectedDurationFilterProvider.notifier)
                      .setDuration(
                        selectedDuration == 'medium' ? null : 'medium',
                      ),
                ),
                const SizedBox(width: 6),
                _FilterPill(
                  label: 'LONG',
                  isSelected: selectedDuration == 'long',
                  mutedColor: secondaryColor,
                  onTap: () => ref
                      .read(selectedDurationFilterProvider.notifier)
                      .setDuration(selectedDuration == 'long' ? null : 'long'),
                ),
                const SizedBox(width: 10),
                for (final equip in const [
                  ('ball', 'BALL'),
                  ('hoop', 'HOOP'),
                  ('wall', 'WALL'),
                  ('none', 'NO GEAR'),
                ]) ...[
                  _FilterPill(
                    label: equip.$2,
                    isSelected: selectedEquipment == equip.$1,
                    mutedColor: secondaryColor,
                    onTap: () => ref
                        .read(selectedEquipmentFilterProvider.notifier)
                        .setEquipment(
                          selectedEquipment == equip.$1 ? null : equip.$1,
                        ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.mutedColor,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? mutedColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final selectedFg = isDark ? AppColors.deepAubergine : AppColors.iceSilver;
    final idleColor =
        mutedColor ??
        (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final borderColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: AppSpacing.roundedSm,
          border: Border.all(
            color: isSelected ? selectedBg : borderColor,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            fontSize: 10.5,
            color: isSelected ? selectedFg : idleColor,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}
