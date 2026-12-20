import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:bankai_basketball/core/constants/app_colors.dart';
import 'package:bankai_basketball/core/theme/app_spacing.dart';
import 'package:bankai_basketball/core/theme/app_typography.dart';

/// Lightweight, offline animated basketball drill demonstration widget.
///
/// Follows PRD section 11.4 and UI design requirements:
/// Demonstrates exemplary player movement and ball physics per drill category:
/// shooting, ball_handling, finishing, defense, passing, athleticism, conditioning, footwork.
class DrillAnimationDemonstration extends StatefulWidget {
  const DrillAnimationDemonstration({
    required this.category,
    required this.drillName,
    this.height = 240,
    super.key,
  });

  final String category;
  final String drillName;
  final double height;

  @override
  State<DrillAnimationDemonstration> createState() =>
      _DrillAnimationDemonstrationState();
}

class _DrillAnimationDemonstrationState
    extends State<DrillAnimationDemonstration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPlaying = true;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    // In unit / widget testing, hold at mid-frame without infinite scheduling
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      _controller.value = 0.5;
      _isPlaying = false;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_isPlaying) {
        _controller.stop();
        _isPlaying = false;
      } else {
        _controller.repeat();
        _isPlaying = true;
      }
    });
  }

  void _toggleSpeed() {
    setState(() {
      _playbackSpeed = _playbackSpeed == 1.0 ? 0.5 : 1.0;
      _controller.duration = Duration(
        milliseconds: (2600 / _playbackSpeed).round(),
      );
      if (_isPlaying) {
        _controller.repeat();
      }
    });
  }

  String _getPhaseCue(double t) {
    final cat = widget.category.toLowerCase();
    if (cat.contains('shoot')) {
      if (t < 0.35) return 'PHASE 1: LOAD HIPS & GATHER POCKET';
      if (t < 0.70) return 'PHASE 2: VERTICAL RISE & ALIGNMENT';
      return 'PHASE 3: HIGH RELEASE & FLICK WRIST';
    } else if (cat.contains('ball') || cat.contains('dribbl')) {
      if (t < 0.33) return 'PHASE 1: LOW ATHLETIC STANCE';
      if (t < 0.66) return 'PHASE 2: POUND BELOW KNEE';
      return 'PHASE 3: SHARP CROSSOVER SNAP';
    } else if (cat.contains('finish') || cat.contains('layup')) {
      if (t < 0.35) return 'PHASE 1: HARD DRIVE & 1-FOOT GATHER';
      if (t < 0.70) return 'PHASE 2: HIGH ELEVATION & BODY SHIELD';
      return 'PHASE 3: HIGH GLASS FINGER-ROLL';
    } else if (cat.contains('defen')) {
      if (t < 0.35) return 'PHASE 1: WIDE BASE & DROP STEP';
      if (t < 0.70) return 'PHASE 2: LATERAL PUSH SLIDE';
      return 'PHASE 3: ACTIVE HANDS CONTEST';
    } else if (cat.contains('pass')) {
      if (t < 0.35) return 'PHASE 1: CHEST LOAD & STEP FORWARD';
      if (t < 0.70) return 'PHASE 2: SNAP WRISTS & THUMBS DOWN';
      return 'PHASE 3: FOLLOW-THROUGH TO TARGET';
    } else if (cat.contains('athlet') || cat.contains('plyo')) {
      if (t < 0.35) return 'PHASE 1: DEEP ARM SWING LOAD';
      if (t < 0.70) return 'PHASE 2: EXPLOSIVE VERTICAL DRIVE';
      return 'PHASE 3: SOFT TOE-TO-HEEL LANDING';
    } else if (cat.contains('condit')) {
      if (t < 0.50) return 'PHASE 1: HARD DECELERATION & TOUCH';
      return 'PHASE 2: PUSH-OFF SPRINT ACCELERATION';
    } else {
      // Footwork
      if (t < 0.35) return 'PHASE 1: WEIGHT ON BALLS OF FEET';
      if (t < 0.70) return 'PHASE 2: QUICK PIVOT & DROP STEP';
      return 'PHASE 3: SQUARE SHOULDERS TO RIM';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E071C) : const Color(0xFFD6DDE3),
        borderRadius: AppSpacing.roundedMd,
        border: Border.all(
          color: isDark
              ? AppColors.darkOutline
              : AppColors.deepAubergine.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Canvas Animation
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _DrillDemonstrationPainter(
                  category: widget.category,
                  progress: _controller.value,
                  isDark: isDark,
                ),
              );
            },
          ),

          // 2. Top Header Overlay (Badge + Speed + Play/Pause)
          Positioned(
            top: 8,
            left: 10,
            right: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Live Technique Badge
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepAubergine,
                      borderRadius: AppSpacing.roundedPill,
                      border: Border.all(
                        color: AppColors.marigold.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _isPlaying
                                ? AppColors.marigold
                                : AppColors.iceSilver,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'EXEMPLARY DEMO',
                            style: AppTypography.chipLabel.copyWith(
                              color: AppColors.marigold,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Controls: Speed and Pause
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Slow-mo Toggle
                    GestureDetector(
                      onTap: _toggleSpeed,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _playbackSpeed == 0.5
                              ? AppColors.marigold
                              : AppColors.deepAubergine.withValues(alpha: 0.8),
                          borderRadius: AppSpacing.roundedPill,
                          border: Border.all(
                            color: AppColors.marigold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          _playbackSpeed == 0.5 ? '0.5x' : '1.0x',
                          style: AppTypography.chipLabel.copyWith(
                            color: _playbackSpeed == 0.5
                                ? AppColors.deepAubergine
                                : AppColors.iceSilver,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Play/Pause Button
                    GestureDetector(
                      onTap: _togglePlayPause,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.deepAubergine.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.marigold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: AppColors.marigold,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3. Bottom Coaching Technique Cue Banner
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepAubergine.withValues(alpha: 0.92),
                    borderRadius: AppSpacing.roundedSm,
                    border: Border.all(
                      color: AppColors.marigold.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sports_basketball,
                        size: 13,
                        color: AppColors.marigold,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _getPhaseCue(_controller.value),
                          style: AppTypography.chipLabel.copyWith(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter that draws court markings, animated player figure,
/// basketball trajectory, and equipment.
class _DrillDemonstrationPainter extends CustomPainter {
  _DrillDemonstrationPainter({
    required this.category,
    required this.progress,
    required this.isDark,
  });

  final String category;
  final double progress; // 0.0 to 1.0
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cat = category.toLowerCase();

    // 1. Draw Court Floor Markings
    _drawCourtFloor(canvas, size);

    // 2. Draw Category-Specific Demonstration
    if (cat.contains('shoot')) {
      _paintShooting(canvas, size, progress);
    } else if (cat.contains('ball') || cat.contains('dribbl')) {
      _paintBallHandling(canvas, size, progress);
    } else if (cat.contains('finish') || cat.contains('layup')) {
      _paintFinishing(canvas, size, progress);
    } else if (cat.contains('defen')) {
      _paintDefense(canvas, size, progress);
    } else if (cat.contains('pass')) {
      _paintPassing(canvas, size, progress);
    } else if (cat.contains('athlet') || cat.contains('plyo')) {
      _paintAthleticism(canvas, size, progress);
    } else if (cat.contains('condit')) {
      _paintConditioning(canvas, size, progress);
    } else {
      _paintFootwork(canvas, size, progress);
    }
  }

  void _drawCourtFloor(Canvas canvas, Size size) {
    final floorLinePaint = Paint()
      ..color = isDark
          ? AppColors.darkOutline.withValues(alpha: 0.4)
          : AppColors.deepAubergine.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Baseline at bottom
    canvas.drawLine(
      Offset(0, size.height * 0.88),
      Offset(size.width, size.height * 0.88),
      floorLinePaint,
    );

    // Subtle court key arc / center floor marking
    final keyPaint = Paint()
      ..color = AppColors.marigold.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.5, size.height * 0.90),
        radius: size.width * 0.40,
      ),
      math.pi,
      math.pi,
      false,
      keyPaint,
    );
  }

  // --- 1. SHOOTING DRILL DEMO ---
  void _paintShooting(Canvas canvas, Size size, double t) {
    // Basket on the right side
    final basketX = size.width * 0.82;
    final basketY = size.height * 0.32;
    _drawHoop(canvas, basketX, basketY);

    // Player position
    final playerX = size.width * 0.28;
    final floorY = size.height * 0.86;

    // Knee bend & jump height
    double jumpY = 0;
    double armAngle = 0;
    double ballX;
    double ballY;

    if (t < 0.35) {
      // Gather & Dip
      final phase = t / 0.35;
      jumpY = math.sin(phase * math.pi) * 8; // slight crouch
      armAngle = -0.3;
      ballX = playerX + 16;
      ballY = (floorY - 70) + jumpY;
    } else if (t < 0.65) {
      // Vertical Elevation & Set Point
      final phase = (t - 0.35) / 0.30;
      jumpY = -math.sin(phase * math.pi * 0.5) * 36; // jump up
      armAngle = -0.3 + phase * 0.8;
      ballX = playerX + 18 + phase * 6;
      ballY = (floorY - 95) + jumpY;
    } else {
      // Release & Arc to Basket
      final phase = (t - 0.65) / 0.35;
      jumpY = -36 * (1.0 - phase * 0.6); // hovering & landing
      armAngle = 0.5;

      // Parabolic flight towards hoop
      final startBallX = playerX + 24;
      final startBallY = (floorY - 130);
      ballX = startBallX + (basketX - startBallX) * phase;
      final peakArcY = basketY - 35;
      ballY =
          (1 - phase) * (1 - phase) * startBallY +
          2 * (1 - phase) * phase * peakArcY +
          phase * phase * basketY;

      // Net swish wave
      if (phase > 0.85) {
        _drawNetSwish(canvas, basketX, basketY);
      }
    }

    _drawPlayerFigure(
      canvas,
      x: playerX,
      y: floorY + jumpY,
      armRaiseAngle: armAngle,
      isShooting: true,
    );

    // Draw Basketball
    _drawBasketball(canvas, Offset(ballX, ballY), radius: 8);
  }

  // --- 2. BALL HANDLING / DRIBBLE DEMO ---
  void _paintBallHandling(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final playerX = size.width * 0.50;

    // Crossover cycle (left to right to left)
    final bounceCycle = math.sin(t * math.pi * 4); // 2 full crossovers
    final lateralCycle = math.sin(t * math.pi * 2);

    final ballX = playerX + lateralCycle * 28;
    final ballFloorY = floorY - 8;
    final ballHandY = floorY - 50;
    final ballY = ballFloorY - bounceCycle.abs() * (ballFloorY - ballHandY);

    // Floor bounce ripple when ball hits ground
    if (bounceCycle.abs() < 0.15) {
      final ripplePaint = Paint()
        ..color = AppColors.marigold.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(ballX, floorY - 2),
          width: 22,
          height: 8,
        ),
        ripplePaint,
      );
    }

    _drawPlayerFigure(
      canvas,
      x: playerX + lateralCycle * 6,
      y: floorY,
      armRaiseAngle: lateralCycle * 0.4,
      isWideStance: true,
    );

    _drawBasketball(canvas, Offset(ballX, ballY), radius: 8);
  }

  // --- 3. FINISHING / LAYUP DEMO ---
  void _paintFinishing(Canvas canvas, Size size, double t) {
    final basketX = size.width * 0.84;
    final basketY = size.height * 0.30;
    _drawHoop(canvas, basketX, basketY);

    final floorY = size.height * 0.86;
    final startX = size.width * 0.15;
    final endX = size.width * 0.66;

    final playerX = startX + (endX - startX) * t;
    double jumpY = 0;
    double ballX;
    double ballY;

    if (t < 0.45) {
      // Hard running stride
      jumpY = -math.sin((t / 0.45) * math.pi) * 8;
      ballX = playerX + 16;
      ballY = floorY - 45;
    } else if (t < 0.80) {
      // High Extension Layup elevation
      final phase = (t - 0.45) / 0.35;
      jumpY = -math.sin(phase * math.pi * 0.7) * 48;
      ballX = playerX + 18 + phase * 18;
      ballY = floorY - 70 + jumpY;
    } else {
      // Ball soft finger-roll into backboard & net
      final phase = (t - 0.80) / 0.20;
      jumpY = -48 * (1.0 - phase * 0.5);
      ballX = (endX + 28) + (basketX - (endX + 28)) * phase;
      ballY = (basketY - 20) + phase * 22;
      _drawNetSwish(canvas, basketX, basketY);
    }

    _drawPlayerFigure(
      canvas,
      x: playerX,
      y: floorY + jumpY,
      armRaiseAngle: t > 0.45 ? 0.7 : -0.2,
      isDriving: true,
    );

    _drawBasketball(canvas, Offset(ballX, ballY), radius: 8);
  }

  // --- 4. DEFENSE DRILL DEMO ---
  void _paintDefense(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final centerX = size.width * 0.50;
    final slideOffset = math.sin(t * math.pi * 2) * 50;

    // Floor agility slide indicators
    final conePaint = Paint()..color = AppColors.marigold;
    canvas.drawCircle(Offset(centerX - 50, floorY - 2), 4, conePaint);
    canvas.drawCircle(Offset(centerX + 50, floorY - 2), 4, conePaint);

    // Floor slide dust ripple
    final ripplePaint = Paint()
      ..color = AppColors.iceSilver.withValues(alpha: 0.5)
      ..strokeWidth = 2.0;
    canvas.drawLine(
      Offset(centerX + slideOffset - 12, floorY),
      Offset(centerX + slideOffset + 12, floorY),
      ripplePaint,
    );

    _drawPlayerFigure(
      canvas,
      x: centerX + slideOffset,
      y: floorY,
      isWideStance: true,
      armsDefensive: true,
    );
  }

  // --- 5. PASSING DRILL DEMO ---
  void _paintPassing(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final passerX = size.width * 0.24;
    final receiverX = size.width * 0.76;

    // Draw Teammate Target Silhouette on the right
    final targetPaint = Paint()
      ..color = AppColors.iceSilver.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(receiverX, floorY - 60), 10, targetPaint);
    canvas.drawLine(
      Offset(receiverX, floorY - 50),
      Offset(receiverX, floorY - 15),
      targetPaint,
    );

    double ballX;
    double ballY;

    if (t < 0.35) {
      ballX = passerX + 16;
      ballY = floorY - 45;
    } else {
      final phase = (t - 0.35) / 0.65;
      ballX = (passerX + 22) + (receiverX - 10 - (passerX + 22)) * phase;
      ballY = floorY - 45 - math.sin(phase * math.pi) * 8; // crisp chest line

      // Motion speed line behind pass
      final trailPaint = Paint()
        ..color = AppColors.marigold.withValues(alpha: 0.5)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(ballX - 18, ballY),
        Offset(ballX - 4, ballY),
        trailPaint,
      );
    }

    _drawPlayerFigure(
      canvas,
      x: passerX,
      y: floorY,
      armRaiseAngle: t > 0.35 ? 0.3 : -0.2,
    );

    _drawBasketball(canvas, Offset(ballX, ballY), radius: 7.5);
  }

  // --- 6. ATHLETICISM / VERTICAL DEMO ---
  void _paintAthleticism(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final centerX = size.width * 0.50;

    double jumpY = 0;
    if (t < 0.30) {
      // Crouch load
      final phase = t / 0.30;
      jumpY = math.sin(phase * math.pi) * 12;
    } else if (t < 0.75) {
      // Max height vertical explosion
      final phase = (t - 0.30) / 0.45;
      jumpY = -math.sin(phase * math.pi) * 62;
    } else {
      // Balanced landing absorption
      final phase = (t - 0.75) / 0.25;
      jumpY = math.sin(phase * math.pi) * 8;
    }

    // Height gauge ticks
    final gaugePaint = Paint()
      ..color = AppColors.marigold.withValues(alpha: 0.4)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 4; i++) {
      final gy = floorY - 20 - (i * 15);
      canvas.drawLine(
        Offset(centerX + 35, gy),
        Offset(centerX + 48, gy),
        gaugePaint,
      );
    }

    _drawPlayerFigure(
      canvas,
      x: centerX,
      y: floorY + jumpY,
      armRaiseAngle: jumpY < -20 ? 0.9 : -0.4,
    );
  }

  // --- 7. CONDITIONING DEMO ---
  void _paintConditioning(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final coneLeft = size.width * 0.20;
    final coneRight = size.width * 0.80;

    // Draw Shuttle cones
    final conePaint = Paint()..color = AppColors.marigold;
    canvas.drawCircle(Offset(coneLeft, floorY - 3), 4, conePaint);
    canvas.drawCircle(Offset(coneRight, floorY - 3), 4, conePaint);

    final sprintPhase = math.sin(t * math.pi);
    final px = coneLeft + (coneRight - coneLeft) * sprintPhase;

    // Speed lines
    final speedPaint = Paint()
      ..color = AppColors.marigold.withValues(alpha: 0.3)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(px - (t < 0.5 ? 20 : -20), floorY - 30),
      Offset(px, floorY - 30),
      speedPaint,
    );

    _drawPlayerFigure(
      canvas,
      x: px,
      y: floorY,
      armRaiseAngle: 0.2,
      isDriving: true,
    );
  }

  // --- 8. FOOTWORK DEMO ---
  void _paintFootwork(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.86;
    final centerX = size.width * 0.50;

    // Agility ladder / target spots on floor
    for (int i = -2; i <= 2; i++) {
      final spotX = centerX + i * 26;
      final isCurrentSpot = (i == (math.sin(t * math.pi * 2) * 2).round());
      final spotPaint = Paint()
        ..color = isCurrentSpot
            ? AppColors.marigold
            : AppColors.iceSilver.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(spotX, floorY - 4),
        isCurrentSpot ? 5 : 3,
        spotPaint,
      );
    }

    final footShift = math.sin(t * math.pi * 2) * 36;
    _drawPlayerFigure(
      canvas,
      x: centerX + footShift,
      y: floorY,
      isWideStance: true,
    );
  }

  // --- COMMON BASKETBALL DRAWING HELPERS ---

  void _drawHoop(Canvas canvas, double x, double y) {
    // Backboard
    final boardPaint = Paint()
      ..color = isDark ? Colors.white70 : AppColors.deepAubergine
      ..strokeWidth = 3;
    canvas.drawLine(Offset(x + 12, y - 24), Offset(x + 12, y + 16), boardPaint);

    // Rim
    final rimPaint = Paint()
      ..color = AppColors.marigold
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(x - 12, y), Offset(x + 12, y), rimPaint);

    // Net cords
    final netPaint = Paint()
      ..color = isDark ? Colors.white54 : Colors.grey.shade400
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(x - 10, y), Offset(x - 5, y + 16), netPaint);
    canvas.drawLine(Offset(x + 10, y), Offset(x + 5, y + 16), netPaint);
    canvas.drawLine(Offset(x, y), Offset(x, y + 16), netPaint);
  }

  void _drawNetSwish(Canvas canvas, double x, double y) {
    final swishPaint = Paint()
      ..color = AppColors.marigold.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(x, y + 12), width: 18, height: 12),
      0,
      math.pi,
      false,
      swishPaint,
    );
  }

  void _drawBasketball(Canvas canvas, Offset center, {double radius = 8}) {
    // Ball Shadow on floor
    final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.25);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius + 2),
        width: radius * 1.6,
        height: 4,
      ),
      shadowPaint,
    );

    // Orange/Marigold Ball
    final ballPaint = Paint()
      ..color = AppColors.marigold
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, ballPaint);

    // Ball Seams
    final seamPaint = Paint()
      ..color = AppColors.deepAubergine.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, seamPaint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      seamPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy),
        width: radius * 1.4,
        height: radius * 1.8,
      ),
      -math.pi / 2,
      math.pi,
      false,
      seamPaint,
    );
  }

  void _drawPlayerFigure(
    Canvas canvas, {
    required double x,
    required double y,
    double armRaiseAngle = 0.0,
    bool isShooting = false,
    bool isWideStance = false,
    bool isDriving = false,
    bool armsDefensive = false,
  }) {
    final playerPrimaryPaint = Paint()
      ..color = isDark ? Colors.white : AppColors.deepAubergine
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final jerseyPaint = Paint()
      ..color = AppColors.deepAubergine
      ..style = PaintingStyle.fill;

    final jerseyTrimPaint = Paint()
      ..color = AppColors.marigold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final skinPaint = Paint()
      ..color = const Color(0xFFD49265)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // 1. Head & Hair/Headband
    final headY = y - 72;
    canvas.drawCircle(Offset(x, headY), 7, skinPaint);
    // Headband in Marigold
    final headbandPaint = Paint()
      ..color = AppColors.marigold
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(x - 6, headY - 2),
      Offset(x + 6, headY - 2),
      headbandPaint,
    );

    // 2. Torso (Athletic Jersey)
    final neckY = headY + 7;
    final hipY = y - 35;
    final jerseyPath = Path()
      ..moveTo(x - 9, neckY + 4)
      ..lineTo(x + 9, neckY + 4)
      ..lineTo(x + 7, hipY)
      ..lineTo(x - 7, hipY)
      ..close();
    canvas.drawPath(jerseyPath, jerseyPaint);
    canvas.drawPath(jerseyPath, jerseyTrimPaint);

    // 3. Legs & Basketball Sneakers
    final leftLegX = isWideStance ? x - 18 : (isDriving ? x - 12 : x - 8);
    final rightLegX = isWideStance ? x + 18 : (isDriving ? x + 14 : x + 8);
    final kneeY = y - 18;

    // Left leg
    canvas.drawLine(
      Offset(x - 5, hipY),
      Offset(leftLegX, kneeY),
      playerPrimaryPaint,
    );
    canvas.drawLine(
      Offset(leftLegX, kneeY),
      Offset(leftLegX, y),
      playerPrimaryPaint,
    );
    // Left Sneaker (Marigold accent)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(leftLegX - 3, y - 3, 10, 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.marigold,
    );

    // Right leg
    canvas.drawLine(
      Offset(x + 5, hipY),
      Offset(rightLegX, kneeY),
      playerPrimaryPaint,
    );
    canvas.drawLine(
      Offset(rightLegX, kneeY),
      Offset(rightLegX, y),
      playerPrimaryPaint,
    );
    // Right Sneaker
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rightLegX - 3, y - 3, 10, 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.marigold,
    );

    // 4. Arms & Hands
    final shoulderY = neckY + 6;
    if (armsDefensive) {
      // Wide wingspan contest
      canvas.drawLine(
        Offset(x - 9, shoulderY),
        Offset(x - 26, shoulderY - 14),
        skinPaint,
      );
      canvas.drawLine(
        Offset(x + 9, shoulderY),
        Offset(x + 26, shoulderY - 14),
        skinPaint,
      );
    } else if (isShooting) {
      // Shooting arm extension
      final elbowX = x + 10 + armRaiseAngle * 10;
      final elbowY = shoulderY - 10 - armRaiseAngle * 12;
      final handX = elbowX + 8 + armRaiseAngle * 8;
      final handY = elbowY - 14 - armRaiseAngle * 10;

      canvas.drawLine(
        Offset(x + 6, shoulderY),
        Offset(elbowX, elbowY),
        skinPaint,
      );
      canvas.drawLine(Offset(elbowX, elbowY), Offset(handX, handY), skinPaint);

      // Guide hand
      canvas.drawLine(
        Offset(x - 6, shoulderY),
        Offset(x + 4, shoulderY - 16),
        skinPaint,
      );
    } else {
      // Athletic dribble or running swing
      canvas.drawLine(
        Offset(x - 8, shoulderY),
        Offset(x - 14, shoulderY + 16),
        skinPaint,
      );
      canvas.drawLine(
        Offset(x + 8, shoulderY),
        Offset(x + 16, shoulderY + 12),
        skinPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DrillDemonstrationPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.category != category ||
        oldDelegate.isDark != isDark;
  }
}
