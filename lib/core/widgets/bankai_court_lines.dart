import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';

/// Faint court markings used behind hero surfaces.
///
/// The lines are part of the visual language, not decoration: they echo the
/// painted floor of a gym and give the dark surfaces a sense of place.
class BankaiCourtLines extends StatelessWidget {
  const BankaiCourtLines({
    this.lineColor,
    this.accentColor,
    this.showAccent = true,
    super.key,
  });

  final Color? lineColor;
  final Color? accentColor;
  final bool showAccent;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _CourtLinesPainter(
          lineColor: lineColor ?? AppColors.iceSilver.withValues(alpha: 0.12),
          accentColor: accentColor ?? AppColors.marigold.withValues(alpha: 0.7),
          showAccent: showAccent,
        ),
      ),
    );
  }
}

class _CourtLinesPainter extends CustomPainter {
  const _CourtLinesPainter({
    required this.lineColor,
    required this.accentColor,
    required this.showAccent,
  });

  final Color lineColor;
  final Color accentColor;
  final bool showAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final baselineY = h * 0.24;
    canvas.drawLine(Offset(0, baselineY), Offset(w, baselineY), line);

    for (var i = 1; i <= 7; i++) {
      final x = w * i / 8;
      canvas.drawLine(
        Offset(x, baselineY),
        Offset(x, baselineY + (i.isEven ? 7 : 4)),
        line,
      );
    }

    final arcRect = Rect.fromCircle(
      center: Offset(w * 1.02, h * 0.92),
      radius: w * 0.62,
    );
    canvas.drawArc(arcRect, math.pi, math.pi * 0.62, false, line);

    final keyRect = Rect.fromLTWH(w * 0.66, h * 0.38, w * 0.5, h * 0.9);
    canvas.drawRect(keyRect, line);
    canvas.drawLine(
      Offset(w * 0.88, baselineY),
      Offset(w * 0.88, h * 0.42),
      line,
    );

    if (showAccent) {
      final accent = Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.butt;
      canvas.drawLine(Offset(w * 0.72, 0), Offset(w * 0.9, 0), accent);
    }
  }

  @override
  bool shouldRepaint(covariant _CourtLinesPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.showAccent != showAccent;
  }
}

/// A hairline rule with a short marigold tick, used to separate sections.
///
/// The tick is the structural device of the design system: every section
/// sits on a court baseline rather than inside its own floating card.
class BankaiBaseline extends StatelessWidget {
  const BankaiBaseline({
    this.color,
    this.tickColor = AppColors.marigold,
    this.tickWidth = 28,
    this.indent = 0,
    super.key,
  });

  final Color? color;
  final Color tickColor;
  final double tickWidth;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor =
        color ?? (isDark ? AppColors.courtLineDark : AppColors.courtLineLight);

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: SizedBox(
        height: 1,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: lineColor)),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(width: tickWidth, height: 2, color: tickColor),
            ),
          ],
        ),
      ),
    );
  }
}
