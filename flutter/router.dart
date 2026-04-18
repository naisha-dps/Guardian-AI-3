// Guardian AI — App Router
// =========================
// GoRouter declarative navigation with bottom nav shell.

import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/map_screen.dart';
import 'screens/control_panel_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/sahayak_ai_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/shell_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => ShellScaffold(child: child),
      routes: [
        GoRoute(path: '/',         builder: (c, s) => const DashboardScreen()),
        GoRoute(path: '/alerts',   builder: (c, s) => const AlertsScreen()),
        GoRoute(path: '/map',      builder: (c, s) => const MapScreen()),
        GoRoute(path: '/control',  builder: (c, s) => const ControlPanelScreen()),
        GoRoute(path: '/analytics',builder: (c, s) => const AnalyticsScreen()),
        GoRoute(path: '/sahayak',  builder: (c, s) => const SahayakAIScreen()),
        GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
      ],
    ),
  ],
);