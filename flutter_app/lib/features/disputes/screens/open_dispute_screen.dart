import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/core/widgets/veylo_input.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/disputes/providers/disputes_provider.dart';

class OpenDisputeScreen extends ConsumerStatefulWidget {
  const OpenDisputeScreen({super.key});

  @override
  ConsumerState<OpenDisputeScreen> createState() => _OpenDisputeScreenState();
}

class _OpenDisputeScreenState extends ConsumerState<OpenDisputeScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit(String bookingId) async {
    if (!_formKey.currentState!.validate()) return;
    
    final authState = ref.read(authProvider);
    if (authState is! AuthAuthenticated) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(disputesRepositoryProvider);
      
      // We need to pass clientId and providerId to openDispute
      // Assuming for now it's opened by the client. Ideally we fetch booking first.
      await repo.openDispute({
        'bookingId': bookingId,
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
        'openedBy': authState.user.id,
      });
      ref.invalidate(disputesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dispute opened successfully.')),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingId =
        GoRouterState.of(context).uri.queryParameters['bookingId'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Open Dispute'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Report an Issue',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Please provide details about the problem with Booking #$bookingId. Our team will review the dispute and get back to you.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 32),
              
              VeyloInput(
                label: 'Title',
                hintText: 'Brief summary of the issue',
                controller: _title,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              VeyloInput(
                label: 'Description',
                hintText: 'Provide detailed information about what happened...',
                controller: _desc,
                maxLines: 5,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Description is required';
                  }
                  if (val.trim().length < 20) {
                    return 'Please provide more details (at least 20 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),
              
              VeyloButton(
                text: 'Submit Dispute',
                isLoading: _isLoading,
                onPressed: bookingId.isEmpty ? null : () => _submit(bookingId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
