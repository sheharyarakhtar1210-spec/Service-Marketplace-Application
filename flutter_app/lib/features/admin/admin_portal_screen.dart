import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';

class AdminPortalScreen extends StatelessWidget {
  const AdminPortalScreen({super.key});

  static const _tiles = <Map<String, Object>>[
    {'title': 'Users', 'icon': Icons.group_outlined, 'path': '/admin/users', 'color': Color(0xFF6366F1)},
    {'title': 'Services', 'icon': Icons.home_repair_service_outlined, 'path': '/admin/services', 'color': Color(0xFF10B981)},
    {'title': 'Bookings', 'icon': Icons.event_outlined, 'path': '/admin/bookings', 'color': Color(0xFFF59E0B)},
    {'title': 'Payments', 'icon': Icons.payments_outlined, 'path': '/admin/payments', 'color': Color(0xFF3B82F6)},
    {'title': 'Disputes', 'icon': Icons.gavel_outlined, 'path': '/admin/disputes', 'color': Color(0xFFEF4444)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Console'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Manage your marketplace from one place.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                for (final t in _tiles)
                  _AdminTile(
                    title: t['title']! as String,
                    icon: t['icon']! as IconData,
                    color: t['color']! as Color,
                    onTap: () => context.push(t['path']! as String),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AdminTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}
