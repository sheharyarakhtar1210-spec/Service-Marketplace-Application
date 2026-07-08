import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/core/widgets/veylo_input.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/services/providers/service_provider.dart';

class ProviderServiceFormScreen extends ConsumerStatefulWidget {
  const ProviderServiceFormScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  ConsumerState<ProviderServiceFormScreen> createState() =>
      _ProviderServiceFormScreenState();
}

class _ProviderServiceFormScreenState extends ConsumerState<ProviderServiceFormScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _cat = TextEditingController();
  final _price = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final id = widget.serviceId;
    if (id != null && id != 'new') {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          final s = await ref.read(serviceDetailProvider(id).future);
          if (!mounted) return;
          setState(() {
            _title.text = s.title;
            _desc.text = s.description;
            _cat.text = s.category;
            _price.text = s.price.toString();
          });
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _cat.dispose();
    _price.dispose();
    super.dispose();
  }

  bool get _isCreate => widget.serviceId == null || widget.serviceId == 'new';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final body = {
      'title': _title.text.trim(),
      'description': _desc.text.trim(),
      'category': _cat.text.trim(),
      'pricingType': 'FIXED',
      'price': double.parse(_price.text.trim()),
    };
    try {
      final auth = ref.read(authProvider);
      if (auth is! AuthAuthenticated) return;
      
      final repo = ref.read(servicesRepositoryProvider);

      if (_isCreate) {
        body['providerId'] = auth.user.id;
        body['providerName'] = auth.user.name;
        await repo.createService(body);
      } else {
        await repo.updateService(widget.serviceId!, body);
      }
      ref.invalidate(serviceListProvider);
      ref.invalidate(providerServicesProvider(auth.user.id));
      if (!_isCreate) {
        ref.invalidate(serviceDetailProvider(widget.serviceId!));
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isCreate ? 'Service created!' : 'Service updated!')),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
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
        title: Text(_isCreate ? 'New Service' : 'Edit Service'),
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
                _isCreate ? 'Create a Service' : 'Update Your Service',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _isCreate
                    ? 'List a new service for clients to discover and book.'
                    : 'Make changes to your service listing.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 32),
              
              VeyloInput(
                label: 'Title',
                hintText: 'e.g. Professional Plumbing',
                controller: _title,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Title is required';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              VeyloInput(
                label: 'Description',
                hintText: 'Describe what you offer...',
                controller: _desc,
                maxLines: 4,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Description is required';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              VeyloInput(
                label: 'Category',
                hintText: 'e.g. Home Services',
                controller: _cat,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Category is required';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              VeyloInput(
                label: 'Price',
                hintText: '0.00',
                controller: _price,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Price is required';
                  if (double.tryParse(val.trim()) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 40),
              
              VeyloButton(
                text: _isCreate ? 'Create Service' : 'Save Changes',
                isLoading: _isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
