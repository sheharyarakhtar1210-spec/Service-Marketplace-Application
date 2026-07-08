import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth is! AuthAuthenticated) {
      return const Scaffold(body: Center(child: Text('Not signed in')));
    }
    final u = auth.user;
    final isClient = u.role == 'client';
    final isProvider = u.role == 'provider';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/app/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // User Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: AppTheme.primaryContainer,
                    child: Text(
                      u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppTheme.onPrimaryContainer,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    u.name.isEmpty ? 'User' : u.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${u.role.toUpperCase()} • ${u.email}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: VeyloButton(
                      text: 'Edit Profile',
                      type: VeyloButtonType.outlined,
                      isFullWidth: false,
                      onPressed: () {
                        context.push('/app/profile/edit');
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Account Activity
            _buildSectionHeader(context, 'My Activity'),
            if (isClient) ...[
              _buildListTile(context, Icons.post_add, 'My Job Posts', () => context.push('/app/my-requests')),
              _buildListTile(context, Icons.add_circle_outline, 'Create Job Post', () => context.push('/app/requests/new')),
            ],
            if (isProvider) ...[
              _buildListTile(context, Icons.design_services_outlined, 'My Services', () => context.push('/app/provider/services')),
              _buildListTile(context, Icons.gavel_outlined, 'My Bids', () => context.push('/app/provider/bids')),
            ],
            _buildListTile(context, Icons.gavel, 'Disputes', () => context.push('/app/disputes/list')),

            const SizedBox(height: 24),

            // Support & About
            _buildSectionHeader(context, 'Support & Info'),
            _buildListTile(context, Icons.description_outlined, 'Agreements & Terms', () => context.push('/app/extras/agreements')),
            _buildListTile(context, Icons.help_outline, 'Help Center', () => context.push('/app/extras/help')),
            _buildListTile(context, Icons.support_agent_outlined, 'Contact Support', () => context.push('/app/extras/support')),

            const SizedBox(height: 32),
            
            // Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: VeyloButton(
                text: 'Sign Out',
                type: VeyloButtonType.ghost,
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go('/login');
                },
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppTheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.onSurface, size: 24),
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          trailing: const Icon(Icons.chevron_right, color: AppTheme.outline),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: 72, endIndent: 24),
      ],
    );
  }
}
