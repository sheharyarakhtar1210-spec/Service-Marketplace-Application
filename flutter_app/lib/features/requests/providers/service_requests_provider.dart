import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/service_request_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';

final publicServiceRequestsProvider =
    FutureProvider.autoDispose<List<ServiceRequestModel>>((ref) async {
  final repo = ref.watch(serviceRequestsRepositoryProvider);
  final data = await repo.getPublicRequests();
  return data.map((e) => ServiceRequestModel.fromJson(e)).toList();
});

final myServiceRequestsProvider =
    FutureProvider.autoDispose.family<List<ServiceRequestModel>, String>(
  (ref, clientId) async {
    final repo = ref.watch(serviceRequestsRepositoryProvider);
    final data = await repo.getMyRequests(clientId);
    return data.map((e) => ServiceRequestModel.fromJson(e)).toList();
  },
);

final serviceRequestDetailProvider =
    FutureProvider.autoDispose.family<ServiceRequestModel, String>(
  (ref, id) async {
    final repo = ref.watch(serviceRequestsRepositoryProvider);
    final data = await repo.getRequest(id);
    if (data == null) throw Exception('Request not found');
    return ServiceRequestModel.fromJson(data);
  },
);
