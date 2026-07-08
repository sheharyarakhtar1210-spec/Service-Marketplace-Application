import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:service_marketplace/core/models/booking_model.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/bookings/providers/bookings_provider.dart';
import 'package:service_marketplace/features/payments/providers/payment_provider.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingDetailProvider(bookingId));
    final auth = ref.watch(authProvider);
    final AuthAuthenticated? authedUser =
        auth is AuthAuthenticated ? auth as AuthAuthenticated : null;

    return async.when(
      data: (b) => Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Booking #${b.id}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.outline,
                        ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: b.status == 'CONFIRMED' || b.status == 'COMPLETED'
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : AppTheme.outlineVariant.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      b.status,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: b.status == 'CONFIRMED' || b.status == 'COMPLETED'
                                ? const Color(0xFF10B981)
                                : AppTheme.outline,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              Text(
                b.serviceTitle ?? 'Service #${b.serviceId}',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 24),
              
              // Info Card
              Container(
                padding: const EdgeInsets.all(20),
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
                  children: [
                    _InfoRow(
                      icon: Icons.calendar_today,
                      label: 'Date & Time',
                      value: b.scheduledStart != null 
                          ? DateFormat('MMM d, yyyy • h:mm a').format(b.scheduledStart!)
                          : 'TBD',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1),
                    ),
                    _InfoRow(
                      icon: Icons.attach_money,
                      label: 'Total Amount',
                      value: '${b.currency} ${b.amount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              // Payment Section
              _BookingPaymentSection(booking: b, auth: auth),
              const SizedBox(height: 32),
              
              // Actions
              Text(
                'Actions',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              
              VeyloButton(
                text: 'Open Chat',
                icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.onPrimary),
                onPressed: () => context.push('/app/chat/$bookingId'),
              ),
              const SizedBox(height: 16),
              
              if (authedUser != null &&
                  authedUser.user.role == 'provider' &&
                  authedUser.user.id == b.providerId.toString()) ...[
                VeyloButton(
                  text: 'Update Job Status',
                  type: VeyloButtonType.outlined,
                  onPressed: () => context.push('/app/booking/$bookingId/status'),
                ),
                const SizedBox(height: 16),
              ],
              
              VeyloButton(
                text: 'Open Dispute',
                type: VeyloButtonType.text,
                onPressed: () => context.push('/app/disputes/open?bookingId=$bookingId'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.secondaryContainer.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.secondary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingPaymentSection extends ConsumerWidget {
  const _BookingPaymentSection({required this.booking, required this.auth});

  final BookingModel booking;
  final AuthState auth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paymentForBookingProvider(booking.id));
    return async.when(
      data: (p) {
        final AuthAuthenticated? authed =
            auth is AuthAuthenticated ? auth as AuthAuthenticated : null;
        final canRelease = authed != null &&
            authed.user.role == 'provider' &&
            authed.user.id == booking.providerId.toString() &&
            p.escrowStatus == 'HELD';
            
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Status',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryContainer.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Escrow',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.escrowStatus == 'RELEASED'
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : AppTheme.outlineVariant.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.escrowStatus,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: p.escrowStatus == 'RELEASED'
                                    ? const Color(0xFF10B981)
                                    : AppTheme.outline,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Transaction',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                            ),
                      ),
                      Text(
                        p.status,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: p.status == 'COMPLETED' ? AppTheme.primary : AppTheme.onSurface,
                            ),
                      ),
                    ],
                  ),
                  
                  if (canRelease) ...[
                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 20),
                    VeyloButton(
                      text: 'Release Escrow',
                      onPressed: () async {
                        try {
                          final snap = await FirebaseFirestore.instance
                                .collection('payments')
                                .where('bookingId', isEqualTo: booking.id)
                                .limit(1)
                                .get();
                          if (snap.docs.isNotEmpty) {
                            await snap.docs.first.reference.update({'escrowStatus': 'RELEASED'});
                          }
                          ref.invalidate(paymentForBookingProvider(booking.id));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Escrow released successfully!')),
                            );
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
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('Payment Error: $e'),
    );
  }
}
