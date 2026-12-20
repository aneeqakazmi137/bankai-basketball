import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Primary action button for BANKAI BASKETBALL.
///
/// Follows PRD section 12.5: Marigold fill, dark text, 52 dp tall,
/// 12 dp radius, scoreboard label. It scales down slightly while pressed.
class BankaiPrimaryButton extends StatelessWidget {
  const BankaiPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return _PressScale(
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.marigold,
            foregroundColor: AppColors.deepAubergine,
            disabledBackgroundColor: AppColors.marigold.withValues(alpha: 0.45),
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            textStyle: AppTypography.button,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.deepAubergine,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20, color: AppColors.deepAubergine),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: AppTypography.button.copyWith(
                          color: AppColors.deepAubergine,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Outlined secondary button for BANKAI BASKETBALL.
class BankaiSecondaryButton extends StatelessWidget {
  const BankaiSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.iceSilver : AppColors.deepAubergine;
    final borderColor = isDark
        ? AppColors.darkOutline
        : AppColors.deepAubergine.withValues(alpha: 0.35);

    return _PressScale(
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: borderColor, width: 1.2),
            shape: const RoundedRectangleBorder(
              borderRadius: AppSpacing.roundedMd,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            textStyle: AppTypography.button.copyWith(fontSize: 15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: color),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.button.copyWith(
                    color: color,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gives the button a short press-in scale without taking over its gestures.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.child});

  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
