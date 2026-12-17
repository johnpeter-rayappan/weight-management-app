import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';

/// Atom: satisfying press feedback — the child scales down slightly
/// while pressed, on top of the Material ripple the button already
/// provides. Uses a [Listener] so it never consumes the gesture;
/// the wrapped button keeps its full tap/ripple behaviour. No scale
/// when motion is off.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed && Motion.enabled(context) ? 0.965 : 1.0;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: scale,
        duration: Motion.duration(context, DesignTokens.motionFast),
        curve: DesignTokens.motionEmphasized,
        child: widget.child,
      ),
    );
  }
}
