import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/features/bookings/providers/bookings_provider.dart';

class BookingStatusScreen extends ConsumerStatefulWidget {
  const BookingStatusScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingStatusScreen> createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends ConsumerState<BookingStatusScreen> {
  String? _next;
  bool _isLoading = false;

  Future<void> _save() async {
    if (_next == null) return;
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(bookingsRepositoryProvider);
      await repo.updateBookingStatus(widget.bookingId, _next!);
      ref.invalidate(bookingsProvider);
      ref.invalidate(bookingDetailProvider(widget.bookingId));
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
        title: const Text('Update Status'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Job Progress',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Update the status of this job to keep the client informed about your progress.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.outlineVariant),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _next,
                  hint: Text(
                    'Select new status',
                    style: TextStyle(color: AppTheme.onSurfaceVariant),
                  ),
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.outline),
                  items: const [
                    DropdownMenuItem(value: 'ACCEPTED', child: Text('ACCEPTED')),
                    DropdownMenuItem(value: 'IN_PROGRESS', child: Text('IN_PROGRESS')),
                    DropdownMenuItem(value: 'COMPLETED', child: Text('COMPLETED')),
                    DropdownMenuItem(value: 'CLOSED', child: Text('CLOSED')),
                  ],
                  onChanged: (v) => setState(() => _next = v),
                ),
              ),
            ),
            const SizedBox(height: 40),
            
            VeyloButton(
              text: 'Save Status',
              isLoading: _isLoading,
              onPressed: _next == null ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
