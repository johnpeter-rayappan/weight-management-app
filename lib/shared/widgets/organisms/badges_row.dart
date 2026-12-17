import 'package:flutter/material.dart' hide Badge;

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/motion.dart';
import '../../../domain/services/motivation_service.dart';
import '../../../l10n/app_localizations.dart';

/// Organism: horizontally scrolling achievement badges.
/// Locked badges are dimmed but visible, so the next milestone is
/// clear. Achieved vs locked is conveyed by icon fill + label text,
/// never color alone (WCAG 1.4.1), and locked text keeps AA
/// contrast. Card height grows with the user's text scale instead
/// of clipping (WCAG 1.4.4).
///
/// When a badge flips locked -> achieved while on screen it pops
/// with a scale bounce and a shine sweep — the unlock moment.
/// Already-achieved badges on first load stay calm (no replay).
class BadgesRow extends StatelessWidget {
  const BadgesRow({super.key, required this.badges});

  final List<Badge> badges;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height = 104 * (textScale > 1 ? textScale.clamp(1.0, 1.8) : 1.0);

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: badges.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: DesignTokens.spaceSm),
        itemBuilder: (context, index) => _BadgeCard(badge: badges[index]),
      ),
    );
  }
}

class _BadgeCard extends StatefulWidget {
  const _BadgeCard({required this.badge});

  final Badge badge;

  @override
  State<_BadgeCard> createState() => _BadgeCardState();
}

class _BadgeCardState extends State<_BadgeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignTokens.motionCelebration,
    );
  }

  @override
  void didUpdateWidget(_BadgeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Unlock moment only: locked -> achieved while visible.
    if (!oldWidget.badge.achieved &&
        widget.badge.achieved &&
        Motion.enabled(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final badge = widget.badge;
    final foreground = badge.achieved
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurfaceVariant;

    final card = Container(
      width: 104,
      padding: const EdgeInsets.all(DesignTokens.spaceSm),
      decoration: BoxDecoration(
        color: badge.achieved
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            badge.achieved
                ? Icons.emoji_events
                : Icons.emoji_events_outlined,
            color: badge.achieved
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            size: 28,
          ),
          const SizedBox(height: DesignTokens.spaceXs),
          Flexible(
            child: Text(
              badge.title,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: '${badge.title}: ${badge.description}'
          '${badge.achieved ? '' : ' (${l10n.badgeLocked})'}',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            if (t == 0 || t == 1) return child!;
            // Scale bounce in the first half, shine sweep across
            // the whole timeline.
            final bounce = t < 0.5
                ? Curves.easeOut.transform(t / 0.5)
                : 1 - Curves.elasticOut.transform((t - 0.5) / 0.5);
            final scale = 1 + 0.14 * bounce;
            return Transform.scale(
              scale: scale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                child: Stack(
                  children: [
                    child!,
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(-1.6 + 3.2 * t, -0.4),
                              end: Alignment(-0.6 + 3.2 * t, 0.4),
                              colors: [
                                theme.colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0),
                                theme.colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0.28),
                                theme.colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          child: card,
        ),
      ),
    );
  }
}
