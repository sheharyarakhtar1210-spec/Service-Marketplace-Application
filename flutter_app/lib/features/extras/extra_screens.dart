import 'package:flutter/material.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';

// ─────────────────── Agreements ───────────────────
class AgreementsScreen extends StatelessWidget {
  const AgreementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agreements'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionCard(
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              body:
                  'By using Veylo, you agree to our Terms of Service. We provide a platform to connect service providers '
                  'and clients. All transactions are subject to our escrow and dispute resolution policies.',
            ),
            const SizedBox(height: 24),
            _SectionCard(
              icon: Icons.shield_outlined,
              title: 'Privacy Policy',
              body:
                  'Your privacy matters. We collect minimal personal information necessary to operate the marketplace. '
                  'Your data is encrypted and never shared with third parties without your consent.',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Client Saved ───────────────────
class ClientSavedScreen extends StatelessWidget {
  const ClientSavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved'), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 64, color: AppTheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'No saved providers yet',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookmark providers you like for quick access.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Help Center ───────────────────
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How can we help?', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Find answers to common questions below.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            _HelpTile(icon: Icons.event_outlined, title: 'Managing Bookings', subtitle: 'View, update, or cancel your bookings from the Bookings tab.'),
            _HelpTile(icon: Icons.chat_bubble_outline, title: 'Chat with Provider', subtitle: 'Open any booking detail to start a conversation.'),
            _HelpTile(icon: Icons.gavel_outlined, title: 'Opening a Dispute', subtitle: 'Navigate to Booking Details and tap "Open Dispute".'),
            _HelpTile(icon: Icons.payment_outlined, title: 'Payments & Escrow', subtitle: 'Payments are held securely until the job is completed.'),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Support Contact ───────────────────
class SupportContactScreen extends StatelessWidget {
  const SupportContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Get in Touch', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Our support team is here to help you.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            _SectionCard(
              icon: Icons.email_outlined,
              title: 'Email Support',
              body: 'support@veylo.app\nWe typically respond within 24 hours.',
            ),
            const SizedBox(height: 16),
            _SectionCard(
              icon: Icons.phone_outlined,
              title: 'Phone Support',
              body: 'Contact your marketplace operator for urgent account issues.',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Onboarding Welcome ───────────────────
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick Tips', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 24),
            _HelpTile(
              icon: Icons.post_add_outlined,
              title: 'Post a Job',
              subtitle: 'Describe what you need and collect bids from verified providers.',
            ),
            _HelpTile(
              icon: Icons.search,
              title: 'Browse Services',
              subtitle: 'Explore listed services and book instantly.',
            ),
            _HelpTile(
              icon: Icons.star_border,
              title: 'Rate & Review',
              subtitle: 'Leave feedback after each completed job to help the community.',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Search Filters ───────────────────
class SearchFiltersScreen extends StatelessWidget {
  const SearchFiltersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filters'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Refine Results', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Use filters to narrow down services by category or price.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Icon(Icons.filter_list, size: 64, color: AppTheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'Coming soon',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────── Shared Widgets ───────────────────
class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _SectionCard({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryContainer.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppTheme.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _HelpTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _HelpTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
