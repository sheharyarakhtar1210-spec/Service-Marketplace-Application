import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/requests/public_requests_screen.dart';
import 'package:service_marketplace/features/services/screens/service_list_screen.dart';

class RoleBrowseScreen extends ConsumerWidget {
  const RoleBrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth is! AuthAuthenticated) {
      return const Center(child: CircularProgressIndicator());
    }
    if (auth.user.role == 'provider' || auth.user.role == 'admin') {
      return const PublicRequestsScreen();
    }
    return const ServiceListScreen();
  }
}
