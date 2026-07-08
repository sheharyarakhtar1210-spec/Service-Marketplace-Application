import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/services/models/service_model.dart';
import 'package:service_marketplace/core/repositories/bookings_repository.dart';

final serviceBookingProvider =
    StateNotifierProvider<ServiceBookingNotifier, AsyncValue<void>>(
  (ref) {
    final authState = ref.watch(authProvider);
    final clientId = authState is AuthAuthenticated ? authState.user.id : null;
    return ServiceBookingNotifier(
      ref.watch(bookingsRepositoryProvider),
      clientId,
    );
  },
);

class ServiceBookingNotifier extends StateNotifier<AsyncValue<void>> {
  ServiceBookingNotifier(this._repo, this._clientId) : super(const AsyncData(null));

  final BookingsRepository _repo;
  final String? _clientId;

  Future<void> bookService({
    required ServiceModel service,
    required DateTime scheduledStart,
    String? details,
  }) async {
    if (_clientId == null) {
      state = AsyncError(Exception('User not authenticated'), StackTrace.current);
      return;
    }
    
    state = const AsyncLoading();
    try {
      final end = scheduledStart.add(const Duration(hours: 2));
      await _repo.createBooking({
        'serviceId': service.id,
        'clientId': _clientId,
        'providerId': service.providerId,
        'amount': service.price,
        'currency': service.currency,
        'scheduledStart': scheduledStart.toIso8601String(),
        'scheduledEnd': end.toIso8601String(),
        'details': details ?? 'Booked from mobile app',
        'serviceTitle': service.title,
      });
      state = const AsyncData(null);
    } catch (e, stackTrace) {
      state = AsyncError(e, stackTrace);
      rethrow;
    }
  }
}
