import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';

/// Atom: staggered entrance for list/dashboard items — fade plus a
/// small rise, delayed by [index] so items cascade in on first
/// load. Capped: items past [maxStaggered] appear without delay, so
/// long lists never feel slow. Runs once (initState), so tab
/// switches and rebuilds don't replay it. Instant when motion is off.
///
/// The delay is an [Interval] inside one controller — no timers —
/// so it is frame-driven and test-friendly.
class StaggerIn extends StatefulWidget {
  const StaggerIn({
    super.key,
    required this.index,
    required this.child,
  });

  /// Position in the list; drives the entrance delay.
  final int index;
  final Widget child;

  /// Only the first few items stagger; the rest appear immediately.
  static const int maxStaggered = 8;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late final Animation<double> _animation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final step = DesignTokens.motionStaggerStep.inMilliseconds;
    final delayMs = widget.index.clamp(0, StaggerIn.maxStaggered) * step;
    final totalMs = delayMs + DesignTokens.motionMedium.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
      value: Motion.enabled(context) ? 0 : 1,
    );
    _animation = CurvedAnimation(
      parent: _controller!,
      curve: Interval(
        delayMs / totalMs,
        1,
        curve: DesignTokens.motionEmphasized,
      ),
    );
    if (Motion.enabled(context)) _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final t = _animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
