import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_step_button.dart';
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
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final lineColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 3,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: lineColor,
                  borderRadius: AppSpacing.roundedPill,
                ),
              ),
            ),
            Text(
              'MODIFY DRILL TARGETS',
              style: AppTypography.chipLabel.copyWith(
                color: AppColors.marigold,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.item.drill.name,
              style: AppTypography.titleSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, thickness: 1, color: lineColor),
            _ModifyRow(
              label: 'TOTAL SETS',
              value: '$_sets',
              onDecrement: _sets > 1 ? () => setState(() => _sets--) : null,
              onIncrement: _sets < 10 ? () => setState(() => _sets++) : null,
              secondaryColor: secondary,
            ),
            Divider(height: 1, thickness: 1, color: lineColor),
            _ModifyRow(
              label: isTimed ? 'DURATION (SEC)' : 'TARGET REPS',
              value: isTimed ? '${_target}s' : '$_target',
              onDecrement: _target > (isTimed ? 10 : 2)
                  ? () => setState(() => _target -= (isTimed ? 5 : 2))
                  : null,
              onIncrement: _target < (isTimed ? 300 : 100)
                  ? () => setState(() => _target += (isTimed ? 5 : 2))
                  : null,
              secondaryColor: secondary,
            ),
            Divider(height: 1, thickness: 1, color: lineColor),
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

class _ModifyRow extends StatelessWidget {
  const _ModifyRow({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    required this.secondaryColor,
  });

  final String label;
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final Color secondaryColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.chipLabel.copyWith(
                color: secondaryColor,
                letterSpacing: 1.0,
              ),
            ),
          ),
          BankaiStepButton(icon: Icons.remove, onPressed: onDecrement),
          SizedBox(
            width: 74,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: AppTypography.statNumber.copyWith(
                fontSize: 26,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
          BankaiStepButton(icon: Icons.add, onPressed: onIncrement),
        ],
      ),
    );
  }
}
