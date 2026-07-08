import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/core/widgets/veylo_input.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/requests/providers/bids_provider.dart';

class ProviderPlaceBidScreen extends ConsumerStatefulWidget {
  const ProviderPlaceBidScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<ProviderPlaceBidScreen> createState() => _ProviderPlaceBidScreenState();
}

class _ProviderPlaceBidScreenState extends ConsumerState<ProviderPlaceBidScreen> {
  final _formKey = GlobalKey<FormState>();
  final _price = TextEditingController();
  final _note = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authState = ref.read(authProvider);
    if (authState is! AuthAuthenticated) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(serviceRequestsRepositoryProvider);
      await repo.placeBid(
        widget.requestId,
        {
          'providerId': authState.user.id,
          'providerName': authState.user.name,
          'proposedPrice': double.parse(_price.text.trim()),
          'currency': 'USD', // defaulting for now
          'description': _note.text.trim().isEmpty
              ? null
              : _note.text.trim(),
        },
      );
      ref.invalidate(bidsForRequestProvider(widget.requestId));
      ref.invalidate(providerBidsProvider);
      if (context.mounted) context.pop();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit a Bid'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pitch your service',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Offer a competitive price and explain why you are the best fit for this job.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 32),
              
              VeyloInput(
                label: 'Proposed Price (USD)',
                hint: 'e.g. 150',
                controller: _price,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.attach_money),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (double.tryParse(val) == null) return 'Must be a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              VeyloInput(
                label: 'Pitch / Note (Optional)',
                hint: 'Tell the client why they should hire you...',
                controller: _note,
                maxLines: 4,
              ),
              const SizedBox(height: 48),
              
              VeyloButton(
                text: 'Submit Bid',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
