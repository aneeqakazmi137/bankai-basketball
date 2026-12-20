import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Square, hairline stepper button used for every numeric control in the app.
///
/// Court-marking language: a thin chalk box that only shows its border while
/// the step is available, so disabled ends of a range read as empty floor.
class BankaiStepButton extends StatelessWidget {
  const BankaiStepButton({
    required this.icon,
    required this.onPressed,
    this.size = 38,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnabled = onPressed != null;
    final lineColor = isDark
        ? AppColors.courtLineDark
        : AppColors.courtLineLight;

    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: size * 0.47),
      style: IconButton.styleFrom(
        minimumSize: Size(size, size),
        padding: EdgeInsets.zero,
        foregroundColor: isDark ? AppColors.marigold : AppColors.deepAubergine,
        disabledForegroundColor: isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary,
        side: BorderSide(color: isEnabled ? lineColor : Colors.transparent),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}
