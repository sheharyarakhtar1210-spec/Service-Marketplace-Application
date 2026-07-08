import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/repositories/bookings_repository.dart';
import 'package:service_marketplace/core/repositories/chat_repository.dart';
import 'package:service_marketplace/core/repositories/disputes_repository.dart';
import 'package:service_marketplace/core/repositories/notifications_repository.dart';
import 'package:service_marketplace/core/repositories/service_requests_repository.dart';
import 'package:service_marketplace/core/repositories/services_repository.dart';
import 'package:service_marketplace/core/repositories/user_repository.dart';
import 'package:service_marketplace/core/services/firebase_auth_service.dart';
import 'package:service_marketplace/core/services/firebase_storage_service.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

// ── Core services ──────────────────────────────────────────────────────────────

final firestoreServiceProvider = Provider<FirestoreService>(
  (_) => FirestoreService(),
);

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>(
  (_) => FirebaseAuthService(),
);

final firebaseStorageServiceProvider = Provider<FirebaseStorageService>(
  (_) => FirebaseStorageService(),
);

// ── Repositories ───────────────────────────────────────────────────────────────

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(firestoreServiceProvider));
});

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository(ref.watch(firestoreServiceProvider));
});

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.watch(firestoreServiceProvider));
});

final serviceRequestsRepositoryProvider =
    Provider<ServiceRequestsRepository>((ref) {
  return ServiceRequestsRepository(ref.watch(firestoreServiceProvider));
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(firestoreServiceProvider));
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(firestoreServiceProvider)),
);

final disputesRepositoryProvider = Provider<DisputesRepository>((ref) {
  return DisputesRepository(ref.watch(firestoreServiceProvider));
});
