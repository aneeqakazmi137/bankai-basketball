import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_step_button.dart';
import 'package:bankai_basketball/domain/models/workout_item.dart';

/// Result returned from [ShootingLogSheet] when completing a shooting set.
class ShootingLogResult {
  const ShootingLogResult({required this.makes, required this.attempts});

  final int makes;
  final int attempts;
}

/// Modal bottom sheet for logging shooting makes and attempts on drills
/// with `tracking == 'makes'`.
///
/// Follows PRD section 11.6 and 14.3.
class ShootingLogSheet extends StatefulWidget {
  const ShootingLogSheet({
    required this.item,
    required this.currentSet,
    super.key,
  });

  final WorkoutItem item;
  final int currentSet;

  @override
  State<ShootingLogSheet> createState() => _ShootingLogSheetState();
}

class _ShootingLogSheetState extends State<ShootingLogSheet> {
  late int _attempts;
  late int _makes;

  @override
  void initState() {
    super.initState();
    _attempts = widget.item.drill.type == 'reps'
        ? widget.item.effectiveReps.clamp(1, 200)
        : 10;
    _makes = 0;
  }

  void _updateAttempts(int delta) {
    setState(() {
      _attempts = (_attempts + delta).clamp(1, 200);
      if (_makes > _attempts) {
        _makes = _attempts;
      }
    });
  }

  void _updateMakes(int delta) {
    setState(() {
      _makes = (_makes + delta).clamp(0, _attempts);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final percentage = _attempts > 0 ? ((_makes / _attempts) * 100).round() : 0;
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LOG SHOOTING SET ${widget.currentSet}/${widget.item.sets}',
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
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  '$percentage%',
                  key: const Key('shooting_percentage_label'),
                  style: AppTypography.statNumber.copyWith(
                    color: isDark
                        ? AppColors.marigold
                        : AppColors.deepAubergine,
                    fontSize: 40,
                    height: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, thickness: 1, color: lineColor),
            _CounterRow(
              label: 'MAKES',
              value: _makes,
              valueKey: const Key('shooting_makes_value'),
              decrementKey: const Key('shooting_makes_dec'),
              incrementKey: const Key('shooting_makes_inc'),
              canDecrement: _makes > 0,
              canIncrement: _makes < _attempts,
              onDecrement: () => _updateMakes(-1),
              onIncrement: () => _updateMakes(1),
              onQuickAdd: _makes + 5 <= _attempts
                  ? () => _updateMakes(5)
                  : null,
              secondaryColor: secondary,
            ),
            Divider(height: 1, thickness: 1, color: lineColor),
            _CounterRow(
              label: 'ATTEMPTS',
              value: _attempts,
              valueKey: const Key('shooting_attempts_value'),
              decrementKey: const Key('shooting_attempts_dec'),
              incrementKey: const Key('shooting_attempts_inc'),
              canDecrement: _attempts > 1,
              canIncrement: _attempts < 200,
              onDecrement: () => _updateAttempts(-1),
              onIncrement: () => _updateAttempts(1),
              onQuickAdd: _attempts + 5 <= 200
                  ? () => _updateAttempts(5)
                  : null,
              secondaryColor: secondary,
            ),
            Divider(height: 1, thickness: 1, color: lineColor),
            const SizedBox(height: AppSpacing.lg),
            BankaiPrimaryButton(
              key: const Key('shooting_log_submit'),
              label: 'LOG & COMPLETE SET',
              icon: Icons.check_circle_outline,
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(ShootingLogResult(makes: _makes, attempts: _attempts));
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              key: const Key('shooting_log_skip'),
              onPressed: () => Navigator.of(context).pop(null),
              style: TextButton.styleFrom(foregroundColor: secondary),
              child: const Text('SKIP SHOT LOG'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.decrementKey,
    required this.incrementKey,
    required this.canDecrement,
    required this.canIncrement,
    required this.onDecrement,
    required this.onIncrement,
    required this.secondaryColor,
    this.onQuickAdd,
  });

  final String label;
  final int value;
  final Key valueKey;
  final Key decrementKey;
  final Key incrementKey;
  final bool canDecrement;
  final bool canIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final Color secondaryColor;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.marigold : AppColors.deepAubergine;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.chipLabel.copyWith(
                    color: secondaryColor,
                    letterSpacing: 1.0,
                  ),
                ),
                if (onQuickAdd != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: GestureDetector(
                      onTap: onQuickAdd,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: isDark
                                ? AppColors.courtLineDark
                                : AppColors.courtLineLight,
                          ),
                        ),
                        child: Text(
                          '+5',
                          style: AppTypography.chipLabel.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 2),
              ],
            ),
          ),
          BankaiStepButton(
            key: decrementKey,
            icon: Icons.remove,
            onPressed: canDecrement ? onDecrement : null,
          ),
          SizedBox(
            width: 62,
            child: Text(
              '$value',
              key: valueKey,
              textAlign: TextAlign.center,
              style: AppTypography.statNumber.copyWith(
                fontSize: 28,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
          BankaiStepButton(
            key: incrementKey,
            icon: Icons.add,
            onPressed: canIncrement ? onIncrement : null,
          ),
        ],
      ),
    );
  }
}
