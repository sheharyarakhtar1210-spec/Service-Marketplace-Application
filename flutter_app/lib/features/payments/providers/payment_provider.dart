import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/payment_model.dart';

final paymentForBookingProvider =
    FutureProvider.autoDispose.family<PaymentModel, String>((ref, bookingId) async {
  final snap = await FirebaseFirestore.instance
      .collection('payments')
      .where('bookingId', isEqualTo: bookingId)
      .limit(1)
      .get();
  if (snap.docs.isEmpty) throw Exception('Payment not found');
  return PaymentModel.fromJson({'id': snap.docs.first.id, ...snap.docs.first.data()});
});
