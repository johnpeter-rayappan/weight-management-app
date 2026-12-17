import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import 'app_button.dart';
import 'floating_icon.dart';

/// Atom: friendly placeholder for screens with no data yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.spaceLg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decorative: the title/message carry the meaning.
              // Gently floats so an empty screen still feels alive;
              // static when motion is off.
              FloatingIcon(icon: icon),
              const SizedBox(height: DesignTokens.spaceMd),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: DesignTokens.spaceMd),
                // Full width within the measure, like every other
                // primary action on phone.
                AppButton(
                  label: actionLabel!,
                  expand: true,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
