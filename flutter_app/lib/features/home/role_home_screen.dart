import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/home/client_discover_screen.dart';
import 'package:service_marketplace/features/home/provider_dashboard_screen.dart';
import 'package:service_marketplace/features/admin/admin_portal_screen.dart';

class RoleHomeScreen extends ConsumerWidget {
  const RoleHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth is! AuthAuthenticated) {
      return const Center(child: CircularProgressIndicator());
    }
    switch (auth.user.role) {
      case 'provider':
        return const ProviderDashboardScreen();
      case 'admin':
        return const AdminPortalScreen();
      default:
        return const ClientDiscoverScreen();
    }
  }
}
