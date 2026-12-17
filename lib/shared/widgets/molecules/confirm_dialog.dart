import 'package:flutter/material.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/design_tokens.dart';

/// Molecule: confirmation dialog with aligned actions at every size.
///
/// On compact (phone) widths the confirm/cancel buttons stack
/// full-width — primary action first — instead of shrinking to
/// content-width text buttons in the corner. On medium/expanded
/// widths it uses the standard M3 dialog action row. Resolves to
/// true only when the confirm action is chosen.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required Widget content,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final confirmStyle = destructive
      ? FilledButton.styleFrom(
          backgroundColor: scheme.error,
          foregroundColor: scheme.onError,
        )
      : null;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final compact = Breakpoints.of(dialogContext).isCompact;
      final confirmButton = FilledButton(
        style: confirmStyle,
        onPressed: () => Navigator.pop(dialogContext, true),
        child: Text(confirmLabel),
      );
      final cancelButton = TextButton(
        onPressed: () => Navigator.pop(dialogContext, false),
        child: Text(cancelLabel),
      );
      if (compact) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              const SizedBox(height: DesignTokens.spaceLg),
              confirmButton,
              const SizedBox(height: DesignTokens.spaceSm),
              cancelButton,
            ],
          ),
        );
      }
      return AlertDialog(
        title: Text(title),
        content: content,
        actions: [cancelButton, confirmButton],
      );
    },
  );
  return confirmed ?? false;
}
