import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace/core/router/go_router_refresh.dart';
import 'package:service_marketplace/core/router/nav_keys.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/features/admin/admin_screens.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/auth/screens/login_screen.dart';
import 'package:service_marketplace/features/auth/screens/signup_screen_v2.dart';
import 'package:service_marketplace/features/profile/edit_profile_screen.dart';
import 'package:service_marketplace/features/bookings/screens/booking_detail_screen.dart';
import 'package:service_marketplace/features/bookings/screens/booking_status_screen.dart';
import 'package:service_marketplace/features/bookings/screens/bookings_list_screen.dart';
import 'package:service_marketplace/features/browse/role_browse_screen.dart';
import 'package:service_marketplace/features/chat/screens/chat_thread_screen.dart';
import 'package:service_marketplace/features/disputes/screens/dispute_detail_screen.dart';
import 'package:service_marketplace/features/disputes/screens/disputes_list_screen.dart';
import 'package:service_marketplace/features/disputes/screens/open_dispute_screen.dart';
import 'package:service_marketplace/features/extras/extra_screens.dart';
import 'package:service_marketplace/features/home/role_home_screen.dart';
import 'package:service_marketplace/features/notifications/screens/notifications_screen.dart';
import 'package:service_marketplace/features/profile/profile_screen.dart';
import 'package:service_marketplace/features/profile/settings_screen.dart';
import 'package:service_marketplace/features/provider/screens/provider_my_services_screen.dart';
import 'package:service_marketplace/features/provider/screens/provider_service_form_screen.dart';
import 'package:service_marketplace/features/requests/create_service_request_screen.dart';
import 'package:service_marketplace/features/requests/my_requests_screen.dart';
import 'package:service_marketplace/features/requests/provider_my_bids_screen.dart';
import 'package:service_marketplace/features/requests/provider_place_bid_screen.dart';
import 'package:service_marketplace/features/requests/public_requests_screen.dart';
import 'package:service_marketplace/features/requests/request_bids_screen.dart';
import 'package:service_marketplace/features/requests/service_request_detail_screen.dart';
import 'package:service_marketplace/features/services/screens/service_detail_screen.dart';
import 'package:service_marketplace/features/services/screens/service_list_screen.dart';
import 'package:service_marketplace/features/shell/app_shell_screen.dart';
import 'package:service_marketplace/features/splash/splash_screen.dart';
import 'package:service_marketplace/features/splash/onboarding_screen.dart';

/// UI routes aligned to a ~47-frame marketplace + admin catalog (Stitch ref: 18260966771170696018).
final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = GoRouterAuthRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loc = state.matchedLocation;
      final public = loc.startsWith('/services') ||
          loc.startsWith('/requests') ||
          loc == '/splash' ||
          loc == '/onboarding' ||
          loc == '/login' ||
          loc == '/signup';

      if (auth is! AuthAuthenticated) {
        if (loc.startsWith('/app') || loc.startsWith('/admin')) {
          return '/login';
        }
        return null;
      }

      if (!public && (loc == '/login' || loc == '/signup' || loc == '/splash' || loc == '/onboarding')) {
        return '/app/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/splash'),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupScreenV2()),
      GoRoute(
        path: '/services',
        builder: (_, __) => const ServiceListScreen(),
        routes: [
          GoRoute(
            path: ':sid',
            builder: (_, st) =>
                ServiceDetailScreen(serviceId: st.pathParameters['sid']!),
          ),
        ],
      ),
      GoRoute(
        path: '/requests',
        builder: (_, __) => const PublicRequestsScreen(),
        routes: [
          GoRoute(
            path: ':rid',
            builder: (_, st) =>
                ServiceRequestDetailScreen(requestId: st.pathParameters['rid']!),
            routes: [
              GoRoute(
                path: 'bids',
                builder: (_, st) =>
                    RequestBidsScreen(requestId: st.pathParameters['rid']!),
              ),
              GoRoute(
                path: 'bid',
                builder: (_, st) =>
                    ProviderPlaceBidScreen(requestId: st.pathParameters['rid']!),
              ),
            ],
          ),
        ],
      ),
      ShellRoute(
        builder: (ctx, st, child) => AppShellScreen(child: child),
        routes: [
          GoRoute(path: '/app/home', builder: (_, __) => const RoleHomeScreen()),
          GoRoute(path: '/app/browse', builder: (_, __) => const RoleBrowseScreen()),
          GoRoute(
            path: '/app/bookings',
            builder: (_, __) => const BookingsListScreen(),
          ),
          GoRoute(
            path: '/app/alerts',
            builder: (_, __) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/app/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/app/profile/edit',
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/app/booking/:bid/status',
            builder: (_, st) =>
                BookingStatusScreen(bookingId: st.pathParameters['bid']!),
          ),
          GoRoute(
            path: '/app/booking/:bid',
            builder: (_, st) =>
                BookingDetailScreen(bookingId: st.pathParameters['bid']!),
          ),
          GoRoute(
            path: '/app/chat/:bid',
            builder: (_, st) =>
                ChatThreadScreen(bookingId: st.pathParameters['bid']!),
          ),
          GoRoute(
            path: '/app/disputes/open',
            builder: (_, __) => const OpenDisputeScreen(),
          ),
          GoRoute(
            path: '/app/disputes/list',
            builder: (_, __) => const DisputesListScreen(),
          ),
          GoRoute(
            path: '/app/disputes/:did',
            builder: (_, st) =>
                DisputeDetailScreen(disputeId: st.pathParameters['did']!),
          ),
          GoRoute(
            path: '/app/requests/new',
            builder: (_, __) => const CreateServiceRequestScreen(),
          ),
          GoRoute(
            path: '/app/my-requests',
            builder: (_, __) => const MyRequestsScreen(),
          ),
          GoRoute(
            path: '/app/provider/services',
            builder: (_, __) => const ProviderMyServicesScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, __) =>
                    const ProviderServiceFormScreen(serviceId: 'new'),
              ),
              GoRoute(
                path: ':sid',
                builder: (_, st) => ProviderServiceFormScreen(
                  serviceId: st.pathParameters['sid']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/app/provider/bids',
            builder: (_, __) => const ProviderMyBidsScreen(),
          ),
          GoRoute(
            path: '/app/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/app/extras/agreements',
            builder: (_, __) => const AgreementsScreen(),
          ),
          GoRoute(
            path: '/app/extras/saved',
            builder: (_, __) => const ClientSavedScreen(),
          ),
          GoRoute(
            path: '/app/extras/help',
            builder: (_, __) => const HelpCenterScreen(),
          ),
          GoRoute(
            path: '/app/extras/support',
            builder: (_, __) => const SupportContactScreen(),
          ),
          GoRoute(
            path: '/app/extras/onboarding',
            builder: (_, __) => const OnboardingWelcomeScreen(),
          ),
          GoRoute(
            path: '/app/extras/filters',
            builder: (_, __) => const SearchFiltersScreen(),
          ),
      GoRoute(
        path: '/admin/users',
        builder: (_, __) => const AdminUsersScreen(),
        routes: [
          GoRoute(
            path: ':uid',
            builder: (_, st) =>
                AdminUserDetailScreen(userId: st.pathParameters['uid']!),
          ),
        ],
      ),
      GoRoute(
        path: '/admin/services',
        builder: (_, __) => const AdminServicesScreen(),
      ),
      GoRoute(
        path: '/admin/bookings',
        builder: (_, __) => const AdminBookingsScreen(),
      ),
      GoRoute(
        path: '/admin/payments',
        builder: (_, __) => const AdminPaymentsScreen(),
      ),
      GoRoute(
        path: '/admin/disputes',
        builder: (_, __) => const AdminDisputesScreen(),
        routes: [
          GoRoute(
            path: ':did/resolve',
            builder: (_, st) => AdminResolveDisputeScreen(
              disputeId: st.pathParameters['did']!,
            ),
          ),
        ],
      ),
    ],
  );
});

class AppRoot extends ConsumerWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'Service Marketplace',
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
