import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const CircleAvatar(
                radius: 80,
                backgroundColor: AppTheme.primaryContainer,
                child: Icon(Icons.handyman_outlined, color: AppTheme.primary, size: 80),
              ),
              const SizedBox(height: 48),
              Text(
                'Find Top Rated Experts',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AppTheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Connect with verified professionals for all your home and business needs.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              VeyloButton(
                text: 'Get Started',
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
