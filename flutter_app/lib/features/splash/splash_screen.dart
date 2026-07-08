import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/utils/storage_helper.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final auth = ref.read(authProvider);
    if (auth is AuthAuthenticated) {
      context.go(_homeForRole(auth.user.role));
    } else {
      final token = await StorageHelper.getToken();
      if (!mounted) return;
      if (token != null) {
        context.go('/app/home');
      } else {
        context.go('/onboarding');
      }
    }
  }

  String _homeForRole(String role) {
    switch (role) {
      case 'admin':
        return '/app/home';
      case 'provider':
        return '/app/home';
      default:
        return '/app/home';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00647c), // AppTheme.primary
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.white,
              child: Icon(Icons.shield_outlined, color: Color(0xFF00647c), size: 48),
            ),
            const SizedBox(height: 24),
            Text(
              'Veylo',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Premium Service Marketplace',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
