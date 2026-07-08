import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/services/models/service_model.dart';

final serviceListProvider = FutureProvider.autoDispose<List<ServiceModel>>((ref) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final list = await repo.getAllServices();
  return list.map((e) => ServiceModel.fromJson(e)).toList();
});

final serviceDetailProvider =
    FutureProvider.autoDispose.family<ServiceModel, String>((ref, id) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final data = await repo.getService(id);
  if (data == null) throw Exception('Service not found');
  return ServiceModel.fromJson(data);
});

final providerServicesProvider =
    FutureProvider.autoDispose.family<List<ServiceModel>, String>((ref, providerId) async {
  final repo = ref.watch(servicesRepositoryProvider);
  final list = await repo.getAllServices(providerId: providerId);
  return list.map((e) => ServiceModel.fromJson(e)).toList();
});
