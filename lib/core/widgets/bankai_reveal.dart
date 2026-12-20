import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Fades and lifts its child into place once, with an optional stagger.
///
/// Used for light entrance motion on cards and plan sections. It stops itself
/// when the platform asks for reduced motion.
class BankaiReveal extends StatefulWidget {
  const BankaiReveal({
    required this.child,
    this.index = 0,
    this.delay,
    this.duration = const Duration(milliseconds: 420),
    super.key,
  });

  final Widget child;

  /// Stagger slot. Each slot adds 60 ms, up to 360 ms.
  final int index;
  final Duration? delay;
  final Duration duration;

  @override
  State<BankaiReveal> createState() => _BankaiRevealState();
}

class _BankaiRevealState extends State<BankaiReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.06),
    end: Offset.zero,
  ).animate(_opacity);
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    final stagger = Duration(milliseconds: (widget.index * 60).clamp(0, 360));
    _startTimer = Timer(widget.delay ?? stagger, _controller.forward);
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
