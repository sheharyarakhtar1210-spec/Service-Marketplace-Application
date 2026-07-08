import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

class AppShellScreen extends ConsumerWidget {
  const AppShellScreen({super.key, required this.child});

  final Widget child;

  static const _paths = [
    '/app/home',
    '/app/browse',
    '/app/bookings',
    '/app/alerts',
    '/app/profile',
  ];

  int _indexForLocation(String path) {
    for (var i = 0; i < _paths.length; i++) {
      if (path.startsWith(_paths[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final role = auth is AuthAuthenticated ? auth.user.role : 'client';
    final location = GoRouterState.of(context).uri.path;
    final index = _indexForLocation(location);

    final labels = role == 'provider'
        ? const ['Today', 'Leads', 'Jobs', 'Alerts', 'Me']
        : role == 'admin'
            ? const ['Console', 'Catalog', 'Ops', 'Alerts', 'Me']
            : const ['Home', 'Browse', 'Bookings', 'Alerts', 'Me'];

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_paths[i]),
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(
              icon: Icon(_iconFor(i, role, false)),
              selectedIcon: Icon(_iconFor(i, role, true)),
              label: labels[i],
            ),
        ],
      ),
    );
  }

  IconData _iconFor(int i, String role, bool sel) {
    if (role == 'provider') {
      switch (i) {
        case 0:
          return sel ? Icons.dashboard : Icons.dashboard_outlined;
        case 1:
          return sel ? Icons.request_quote : Icons.request_quote_outlined;
        case 2:
          return sel ? Icons.work_history : Icons.work_history_outlined;
        case 3:
          return sel ? Icons.notifications : Icons.notifications_outlined;
        default:
          return sel ? Icons.person : Icons.person_outline;
      }
    }
    if (role == 'admin') {
      switch (i) {
        case 0:
          return sel ? Icons.admin_panel_settings : Icons.admin_panel_settings_outlined;
        case 1:
          return sel ? Icons.home_repair_service : Icons.home_repair_service_outlined;
        case 2:
          return sel ? Icons.event_note : Icons.event_note_outlined;
        case 3:
          return sel ? Icons.notifications : Icons.notifications_outlined;
        default:
          return sel ? Icons.person : Icons.person_outline;
      }
    }
    switch (i) {
      case 0:
        return sel ? Icons.home : Icons.home_outlined;
      case 1:
        return sel ? Icons.search : Icons.search_outlined;
      case 2:
        return sel ? Icons.calendar_month : Icons.calendar_month_outlined;
      case 3:
        return sel ? Icons.notifications : Icons.notifications_outlined;
      default:
        return sel ? Icons.person : Icons.person_outline;
    }
  }
}
