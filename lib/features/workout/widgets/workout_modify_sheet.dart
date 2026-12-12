import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Modal bottom sheet allowing on-the-fly adjustment of sets and reps/duration.
///
/// Follows PRD section 14.3.
class WorkoutModifySheet extends StatefulWidget {
  const WorkoutModifySheet({
    required this.item,
    required this.onSave,
    super.key,
  });

  final WorkoutItem item;
  final void Function(int newSets, int? newTarget) onSave;

  @override
  State<WorkoutModifySheet> createState() => _WorkoutModifySheetState();
}

class _WorkoutModifySheetState extends State<WorkoutModifySheet> {
  late int _sets;
  late int _target;

  @override
  void initState() {
    super.initState();
    _sets = widget.item.sets;
    _target = widget.item.drill.type == 'timed'
        ? widget.item.effectiveDurationSeconds
        : widget.item.effectiveReps;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTimed = widget.item.drill.type == 'timed';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkOutline
                      : AppColors.lightOutline,
                  borderRadius: AppSpacing.roundedPill,
                ),
              ),
            ),
            Text(
              'MODIFY DRILL TARGETS',
              style: AppTypography.label.copyWith(
                color: AppColors.marigold,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.item.drill.name,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Stepper: Sets
            Row(
              children: [
                const BankaiChip(
                  label: 'TOTAL SETS',
                  variant: BankaiChipVariant.outline,
                ),
                const Spacer(),
                IconButton.outlined(
                  onPressed: _sets > 1 ? () => setState(() => _sets--) : null,
                  icon: const Icon(Icons.remove, size: 16),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$_sets',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: _sets < 10 ? () => setState(() => _sets++) : null,
                  icon: const Icon(Icons.add, size: 16),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Stepper: Target (Seconds or Reps)
            Row(
              children: [
                BankaiChip(
                  label: isTimed ? 'DURATION (SEC)' : 'TARGET REPS',
                  variant: BankaiChipVariant.outline,
                ),
                const Spacer(),
                IconButton.outlined(
                  onPressed: _target > (isTimed ? 10 : 2)
                      ? () => setState(() => _target -= (isTimed ? 5 : 2))
                      : null,
                  icon: const Icon(Icons.remove, size: 16),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    isTimed ? '${_target}s' : '$_target',
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: _target < (isTimed ? 300 : 100)
                      ? () => setState(() => _target += (isTimed ? 5 : 2))
                      : null,
                  icon: const Icon(Icons.add, size: 16),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),

            BankaiPrimaryButton(
              label: 'APPLY MODIFICATIONS',
              icon: Icons.check,
              onPressed: () {
                widget.onSave(_sets, _target);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
