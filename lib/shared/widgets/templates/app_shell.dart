import 'package:flutter/material.dart';

import '../../../core/theme/breakpoints.dart';
import '../../../features/dashboard/presentation/dashboard_page.dart';
import '../../../features/goals/presentation/goals_page.dart';
import '../../../features/insights/presentation/insights_page.dart';
import '../../../features/profile/presentation/profile_page.dart';
import '../../../features/settings/presentation/settings_page.dart';
import '../../../features/weight_log/presentation/weight_log_page.dart';
import '../../../l10n/app_localizations.dart';

/// Template: the app frame. Opens straight onto the dashboard — no
/// sign-in, no sign-up, no onboarding.
///
/// Adaptive navigation per Material 3 window size classes:
/// - compact (<600dp): bottom navigation bar, single column.
/// - medium (600–840dp): navigation rail with labels.
/// - expanded (>840dp): extended navigation rail (drawer-style).
/// Page content caps its own width (see AdaptivePage), so tablets
/// and desktops use their space instead of a phone-width column.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _showProfile = false;

  void _selectTab(int index) {
    setState(() {
      _index = index;
      _showProfile = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sizeClass = Breakpoints.of(context);
    final destinations = <({IconData icon, IconData selectedIcon, String label})>[
      (
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: l10n.navDashboard,
      ),
      (
        icon: Icons.list_alt_outlined,
        selectedIcon: Icons.list_alt,
        label: l10n.navLog,
      ),
      (
        icon: Icons.show_chart_outlined,
        selectedIcon: Icons.show_chart,
        label: l10n.navInsights,
      ),
      (
        icon: Icons.flag_outlined,
        selectedIcon: Icons.flag,
        label: l10n.navGoals,
      ),
      (
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: l10n.navSettings,
      ),
    ];

    final pages = <Widget>[
      DashboardPage(onOpenGoals: () => _selectTab(3)),
      const WeightLogPage(),
      const InsightsPage(),
      const GoalsPage(),
      SettingsPage(
        onOpenProfile: () => setState(() => _showProfile = true),
      ),
    ];

    // Keep every tab's state/scroll position (IndexedStack semantics)
    // while cross-fading the incoming page. Hidden pages are removed
    // from semantics and hit-testing. Reduced-motion = instant swap.
    final activeIndex = _showProfile ? pages.length : _index;
    final allPages = [...pages, const ProfilePage()];
    final body = Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < allPages.length; i++)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: i != activeIndex,
              child: ExcludeSemantics(
                excluding: i != activeIndex,
                child: AnimatedOpacity(
                  opacity: i == activeIndex ? 1 : 0,
                  duration: Breakpoints.motion(
                    context,
                    const Duration(milliseconds: 200),
                  ),
                  curve: Curves.easeOut,
                  // Pause tickers in hidden tabs: the empty-state
                  // floating animation must not run (or schedule
                  // frames) offscreen — battery on device, and
                  // pumpAndSettle() in widget tests.
                  child: TickerMode(
                    enabled: i == activeIndex,
                    child: allPages[i],
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final title = _showProfile ? l10n.profile : destinations[_index].label;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: Text(title)),
        leading: _showProfile
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => setState(() => _showProfile = false),
              )
            : null,
      ),
      body: Row(
        children: [
          if (sizeClass.isWide)
            NavigationRail(
              selectedIndex: _showProfile ? null : _index,
              onDestinationSelected: _selectTab,
              extended: sizeClass.isExpanded,
              labelType: sizeClass.isExpanded
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: sizeClass.isCompact
          ? NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: destination.label,
                  ),
              ],
            )
          : null,
    );
  }
}
