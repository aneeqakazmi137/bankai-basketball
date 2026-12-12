import 'package:flutter/material.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';
import 'package:bankai_basketball/core/widgets/bankai_buttons.dart';
import 'package:bankai_basketball/core/widgets/bankai_chip.dart';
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
    final percentage = _attempts > 0 ? ((_makes / _attempts) * 100).round() : 0;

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOG SHOOTING SET ${widget.currentSet}/${widget.item.sets}',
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
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.marigold.withValues(alpha: 0.15),
                    borderRadius: AppSpacing.roundedMd,
                    border: Border.all(
                      color: AppColors.marigold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '$percentage%',
                    key: const Key('shooting_percentage_label'),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.marigold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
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
            ),
            const SizedBox(height: AppSpacing.md),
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
            ),
            const SizedBox(height: AppSpacing.xl),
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
              style: TextButton.styleFrom(
                foregroundColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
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
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BankaiChip(label: label, variant: BankaiChipVariant.outline),
        const Spacer(),
        IconButton.outlined(
          key: decrementKey,
          onPressed: canDecrement ? onDecrement : null,
          icon: const Icon(Icons.remove, size: 18),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '$value',
            key: valueKey,
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        IconButton.outlined(
          key: incrementKey,
          onPressed: canIncrement ? onIncrement : null,
          icon: const Icon(Icons.add, size: 18),
        ),
        const SizedBox(width: AppSpacing.xs),
        TextButton(
          onPressed: onQuickAdd,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            foregroundColor: AppColors.marigold,
          ),
          child: const Text('+5'),
        ),
      ],
    );
  }
}
