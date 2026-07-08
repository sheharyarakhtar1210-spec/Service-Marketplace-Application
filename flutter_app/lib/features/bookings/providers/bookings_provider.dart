import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/booking_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

final bookingsProvider = FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final repo = ref.watch(bookingsRepositoryProvider);
  final authState = ref.watch(authProvider);
  if (authState is AuthAuthenticated) {
    if (authState.user.role == 'provider') {
      return repo.getBookingsForProvider(authState.user.id);
    }
    return repo.getBookingsForClient(authState.user.id);
  }
  return [];
});

final bookingDetailProvider =
    FutureProvider.autoDispose.family<BookingModel, String>((ref, id) async {
  final repo = ref.watch(bookingsRepositoryProvider);
  final data = await repo.getBooking(id);
  if (data == null) throw Exception('Booking not found');
  return data;
});
