import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/dispute_model.dart';
import 'package:service_marketplace/core/models/user_model.dart';
import 'package:service_marketplace/features/services/models/service_model.dart';

final adminUsersProvider =
    FutureProvider.autoDispose<List<User>>((ref) async {
  final snap = await FirebaseFirestore.instance.collection('users').get();
  return snap.docs
      .map((e) => User.fromJson({'id': e.id, ...e.data()}))
      .toList();
});

final adminBookingsProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final snap = await FirebaseFirestore.instance.collection('bookings').get();
  return snap.docs.map((e) => {'id': e.id, ...e.data()}).toList();
});

final adminServicesProvider =
    FutureProvider.autoDispose<List<ServiceModel>>((ref) async {
  final snap = await FirebaseFirestore.instance.collection('services').get();
  return snap.docs
      .map((e) => ServiceModel.fromJson({'id': e.id, ...e.data()}))
      .toList();
});

final adminPaymentsProvider =
    FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final snap = await FirebaseFirestore.instance.collection('payments').get();
  return snap.docs.map((e) => {'id': e.id, ...e.data()}).toList();
});

final adminDisputesProvider =
    FutureProvider.autoDispose<List<DisputeModel>>((ref) async {
  final snap = await FirebaseFirestore.instance.collection('disputes').get();
  return snap.docs
      .map((e) => DisputeModel.fromJson({'id': e.id, ...e.data()}))
      .toList();
});

final adminUserProvider =
    FutureProvider.autoDispose.family<User, String>((ref, id) async {
  final snap = await FirebaseFirestore.instance.collection('users').doc(id).get();
  if (!snap.exists) throw Exception('User not found');
  return User.fromJson({'id': snap.id, ...snap.data()!});
});
