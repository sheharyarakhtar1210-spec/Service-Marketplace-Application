import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/bid_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

final bidsForRequestProvider =
    FutureProvider.autoDispose.family<List<BidModel>, String>((ref, requestId) async {
  final repo = ref.watch(serviceRequestsRepositoryProvider);
  final data = await repo.getBidsForRequest(requestId);
  return data.map((e) => BidModel.fromJson(e)).toList();
});

final providerBidsProvider =
    FutureProvider.autoDispose<List<BidModel>>((ref) async {
  final repo = ref.watch(serviceRequestsRepositoryProvider);
  final authState = ref.watch(authProvider);
  if (authState is AuthAuthenticated) {
    final data = await repo.getMyBids(authState.user.id);
    return data.map((e) => BidModel.fromJson(e)).toList();
  }
  return [];
});
