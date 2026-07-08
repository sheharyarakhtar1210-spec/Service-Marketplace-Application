import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/features/requests/providers/bids_provider.dart';

class ProviderMyBidsScreen extends ConsumerWidget {
  const ProviderMyBidsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(providerBidsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bids'),
        centerTitle: true,
      ),
      body: async.when(
        data: (bids) {
          if (bids.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.gavel, size: 64, color: AppTheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    'No bids submitted yet',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Request #${b.serviceRequestId}',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AppTheme.outline,
                              ),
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
                      const SizedBox(height: 16),
                      Text(
                        b.description!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
