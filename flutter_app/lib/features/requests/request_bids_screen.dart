import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_button.dart';
import 'package:service_marketplace/features/requests/providers/bids_provider.dart';

class RequestBidsScreen extends ConsumerWidget {
  const RequestBidsScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bidsForRequestProvider(requestId));
    
    return Scaffold(
      appBar: AppBar(title: const Text('Review Bids')),
      body: async.when(
        data: (bids) {
          if (bids.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: AppTheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No bids yet',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppTheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: bids.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, i) {
              final b = bids[i];
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: b.status == 'ACCEPTED'
                        ? const Color(0xFF10B981)
                        : AppTheme.outlineVariant.withOpacity(0.5),
                    width: b.status == 'ACCEPTED' ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppTheme.secondaryContainer.withOpacity(0.2),
                              child: const Icon(Icons.person, color: AppTheme.secondary),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.providerName ?? 'Provider ${b.providerId}',
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '4.8', // Mock rating
                                      style: Theme.of(context).textTheme.labelLarge,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: b.status == 'PENDING'
                                ? AppTheme.outlineVariant.withOpacity(0.2)
                                : b.status == 'ACCEPTED'
                                    ? const Color(0xFF10B981).withOpacity(0.1)
                                    : AppTheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            b.status,
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: b.status == 'PENDING'
                                      ? AppTheme.outline
                                      : b.status == 'ACCEPTED'
                                          ? const Color(0xFF10B981)
                                          : AppTheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${b.currency} ${b.proposedPrice.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: AppTheme.primary,
                              ),
                        ),
                        Text(
                          ' / total',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                    if (b.description != null && b.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '"${b.description}"',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: AppTheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                    if (b.status == 'PENDING') ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: VeyloButton(
                              text: 'Reject',
                              type: VeyloButtonType.outlined,
                              onPressed: () async {
                                try {
                                  await ref.read(serviceRequestsRepositoryProvider).rejectBid(requestId, b.id);
                                  ref.invalidate(bidsForRequestProvider(requestId));
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: VeyloButton(
                              text: 'Accept Bid',
                              onPressed: () async {
                                try {
                                  await ref.read(serviceRequestsRepositoryProvider).acceptBid(requestId, b.id);
                                  ref.invalidate(bidsForRequestProvider(requestId));
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}
