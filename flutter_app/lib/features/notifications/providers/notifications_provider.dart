import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/notification_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

final notificationsProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final repo = ref.watch(notificationsRepositoryProvider);
  final authState = ref.watch(authProvider);

  if (authState is AuthAuthenticated) {
    return repo.streamNotifications(authState.user.id).map(
          (data) => data.map((e) => NotificationModel.fromJson(e)).toList(),
        );
  }
  return Stream.value([]);
});
