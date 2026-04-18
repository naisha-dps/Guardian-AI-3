// Guardian AI — Shell Scaffold
// ==============================
// Persistent bottom navigation bar that wraps all main screens.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellScaffold extends StatelessWidget {
  final Widget child;
  const ShellScaffold({super.key, required this.child});

  static const _tabs = [
    (path: '/',          icon: Icons.dashboard_outlined,    label: 'Home'),
    (path: '/alerts',    icon: Icons.notifications_outlined, label: 'Alerts'),
    (path: '/map',       icon: Icons.map_outlined,           label: 'Map'),
    (path: '/control',   icon: Icons.tune_outlined,          label: 'Control'),
    (path: '/analytics', icon: Icons.bar_chart_outlined,     label: 'Stats'),
    (path: '/sahayak',   icon: Icons.smart_toy_outlined,     label: 'Sahayak'),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final idx = _tabs.indexWhere((t) => t.path == location);
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex   : _selectedIndex(context),
        onDestinationSelected: (i) => context.go(_tabs[i].path),
        labelBehavior   : NavigationDestinationLabelBehavior.onlyShowSelected,
        height          : 64,
        destinations    : _tabs.map((t) => NavigationDestination(
          icon           : Icon(t.icon),
          selectedIcon   : Icon(t.icon, color: Theme.of(context).colorScheme.primary),
          label          : t.label,
        )).toList(),
      ),
    );
  }
}