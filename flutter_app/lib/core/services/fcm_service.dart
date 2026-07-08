import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Top-level background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] Background message: ${message.notification?.title}');
}

class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ── Initialization ─────────────────────────────────────────────────────────

  /// Call once at app startup (after Firebase.initializeApp).
  Future<void> initialize() async {
    // Register background handler.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permission (iOS / web).
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Handle foreground messages.
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Handle notification tap when app is in background.
    FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationTap);

    // Check if app was launched from a notification.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _onNotificationTap(initial);
  }

  // ── Token ──────────────────────────────────────────────────────────────────

  /// Returns the FCM registration token for this device.
  Future<String?> getToken() async {
    return _messaging.getToken();
  }

  /// Listens for token refreshes — call [onRefresh] to re-save the token.
  void onTokenRefresh(void Function(String token) onRefresh) {
    _messaging.onTokenRefresh.listen(onRefresh);
  }

  // ── Foreground / tap handlers ──────────────────────────────────────────────

  void _onForegroundMessage(RemoteMessage message) {
    debugPrint(
        '[FCM] Foreground: ${message.notification?.title} — ${message.notification?.body}');
    // TODO: show an in-app notification banner (e.g. using overlay_support or
    // FlushBar) here if you want visible foreground alerts.
  }

  void _onNotificationTap(RemoteMessage message) {
    debugPrint('[FCM] Notification tapped: ${message.data}');
    // TODO: Parse message.data['type'] and navigate to the appropriate screen
    // using your GoRouter navigatorKey.
    // Example:
    //   if (message.data['type'] == 'booking') {
    //     rootNavigatorKey.currentState?.pushNamed('/app/booking/${message.data['bookingId']}');
    //   }
  }
}
