import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/features/train/providers/drill_providers.dart';

/// Filter controls for difficulty, solo-only, duration, and equipment.
class TrainFilterBar extends ConsumerWidget {
  const TrainFilterBar({required this.resultCountLabel, super.key});

  final String resultCountLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDifficulty = ref.watch(selectedDifficultyFilterProvider);
    final selectedDuration = ref.watch(selectedDurationFilterProvider);
    final selectedEquipment = ref.watch(selectedEquipmentFilterProvider);
    final soloOnly = ref.watch(soloOnlyFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Count + Difficulty Quick Pills
        Row(
          children: [
            Text(
              resultCountLabel,
              style: AppTypography.chipLabel.copyWith(
                color: isDark ? AppColors.marigold : AppColors.deepAubergine,
                fontWeight: FontWeight.w900,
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
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        // Row 2: Solo, Duration & Equipment horizontal chips
        SizedBox(
          height: 30,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterPill(
                label: 'SOLO ONLY',
                isSelected: soloOnly,
                onTap: () => ref.read(soloOnlyFilterProvider.notifier).toggle(),
              ),
              const SizedBox(width: 6),
              _FilterPill(
                label: 'SHORT',
                isSelected: selectedDuration == 'short',
                onTap: () => ref
                    .read(selectedDurationFilterProvider.notifier)
                    .setDuration(selectedDuration == 'short' ? null : 'short'),
              ),
              const SizedBox(width: 6),
              _FilterPill(
                label: 'MEDIUM',
                isSelected: selectedDuration == 'medium',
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
                onTap: () => ref
                    .read(selectedDurationFilterProvider.notifier)
                    .setDuration(selectedDuration == 'long' ? null : 'long'),
              ),
              const SizedBox(width: 10),
              for (final equip in const [
                ('ball', 'BALL'),
                ('hoop', 'HOOP'),
                ('cones', 'CONES'),
                ('wall', 'WALL'),
                ('none', 'NO GEAR'),
              ]) ...[
                _FilterPill(
                  label: equip.$2,
                  isSelected: selectedEquipment == equip.$1,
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
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final selectedBg = isDark ? AppColors.marigold : AppColors.deepAubergine;
    final selectedFg = isDark ? AppColors.deepAubergine : AppColors.iceSilver;
    final unselectedBg = isDark
        ? Colors.transparent
        : AppColors.iceSilver.withValues(alpha: 0.6);
    final unselectedFg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.deepAubergine;
    final borderColor = isSelected
        ? (isDark ? AppColors.marigold : AppColors.deepAubergine)
        : (isDark ? AppColors.darkOutline : AppColors.lightOutline);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : unselectedBg,
          borderRadius: AppSpacing.roundedPill,
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Text(
          label,
          style: AppTypography.chipLabel.copyWith(
            fontSize: 10,
            color: isSelected ? selectedFg : unselectedFg,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
