import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';

/// Notifies [GoRouter] when [authProvider] changes so redirects re-run.
class GoRouterAuthRefresh extends ChangeNotifier {
  GoRouterAuthRefresh(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}
