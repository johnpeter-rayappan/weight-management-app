import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import 'press_scale.dart';

/// Atom: primary/secondary action button. The 48dp minimum target,
/// pill shape and label style come from the component themes; the
/// button's own semantics announce label + role (no wrapper needed).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: DesignTokens.iconSm),
              const SizedBox(width: DesignTokens.spaceSm),
              Flexible(child: Text(label)),
            ],
          );
    final button = filled
        ? FilledButton(onPressed: onPressed, child: child)
        : OutlinedButton(onPressed: onPressed, child: child);
    // Satisfying press feedback on top of the Material ripple;
    // disabled buttons don't scale.
    final pressed = onPressed == null ? button : PressScale(child: button);
    return expand
        ? SizedBox(width: double.infinity, child: pressed)
        : pressed;
  }
}
