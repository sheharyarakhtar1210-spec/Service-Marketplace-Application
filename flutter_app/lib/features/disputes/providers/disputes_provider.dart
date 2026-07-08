import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/dispute_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

final disputesProvider = FutureProvider.autoDispose<List<DisputeModel>>((ref) async {
  final repo = ref.watch(disputesRepositoryProvider);
  final authState = ref.watch(authProvider);

  if (authState is AuthAuthenticated) {
    final data = await repo.getDisputesForUser(authState.user.id);
    return data.map((e) => DisputeModel.fromJson(e)).toList();
  }
  return [];
});

final disputeDetailProvider =
    FutureProvider.autoDispose.family<DisputeModel, String>((ref, id) async {
  final repo = ref.watch(disputesRepositoryProvider);
  final data = await repo.getDispute(id);
  if (data == null) throw Exception('Dispute not found');
  return DisputeModel.fromJson(data);
});
