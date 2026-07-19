import 'package:go_router/go_router.dart';

import '../../features/auth/screens/account_check_screen.dart';
import '../../features/auth/screens/login_credential_screen.dart';
import '../../features/auth/screens/register_flow_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/booking/screens/booking_calendar_step_screen.dart';
import '../../features/booking/screens/booking_info_step_screen.dart';
import '../../features/booking/screens/booking_detail_screen.dart';
import '../../features/booking/screens/booking_qr_screen.dart';
import '../../features/booking/screens/booking_service_step_screen.dart';
import '../../features/booking/screens/booking_staff_step_screen.dart';
import '../../features/booking/screens/booking_success_screen.dart';
import '../../features/branch/screens/shop_detail_screen.dart';
import '../../features/branch/screens/shop_list_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/post/screens/post_detail_screen.dart';
import '../../features/provider/screens/provider_register_screen.dart';
import '../../features/profile/screens/xnice_appointments_screen.dart';
import '../../features/profile/screens/xnice_my_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/service/screens/product_detail_screen.dart';
import '../../features/service/screens/service_list_screen.dart';
import '../../features/system/screens/legal_webview_screens.dart';
import '../logging/app_nav_observer.dart';
import '../shell/app_shell.dart';
import '../widgets/log_screen.dart';

class AppRouter {
  static final _navObserver = AppNavObserver();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    observers: [_navObserver],
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder:
                (context, state) => const NoTransitionPage(
                  child: LogScreen(name: 'Home', child: HomeScreen()),
                ),
          ),
          GoRoute(
            path: '/service',
            pageBuilder:
                (context, state) => NoTransitionPage(
                  child: LogScreen(
                    name: 'ServiceList',
                    child: ServiceListScreen(
                      initialGroupSlug: state.pathParameters['slug'],
                    ),
                  ),
                ),
            routes: [
              GoRoute(
                path: ':slug',
                pageBuilder:
                    (context, state) => NoTransitionPage(
                      child: LogScreen(
                        name: 'ServiceListGroup',
                        extra: state.pathParameters['slug'],
                        child: ServiceListScreen(
                          initialGroupSlug: state.pathParameters['slug'],
                        ),
                      ),
                    ),
              ),
            ],
          ),
          GoRoute(
            path: '/shop',
            builder:
                (context, state) =>
                    const LogScreen(name: 'ShopList', child: ShopListScreen()),
            routes: [
              GoRoute(
                path: ':slug',
                builder:
                    (context, state) => LogScreen(
                      name: 'ShopDetail',
                      extra: state.pathParameters['slug'],
                      child: ShopDetailScreen(
                        slug: state.pathParameters['slug']!,
                      ),
                    ),
              ),
            ],
          ),
          GoRoute(
            path: '/blog',
            builder:
                (context, state) => const LogScreen(
                  name: 'BlogWebView',
                  child: BlogWebViewScreen(),
                ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder:
                (context, state) => const NoTransitionPage(
                  child: LogScreen(name: 'Profile', child: XNiceMyScreen()),
                ),
          ),
          GoRoute(
            path: '/appointments',
            pageBuilder:
                (context, state) => const NoTransitionPage(
                  child: LogScreen(
                    name: 'ProfileAppointments',
                    child: XNiceAppointmentsScreen(),
                  ),
                ),
          ),
          GoRoute(
            path: '/search',
            builder:
                (context, state) =>
                    const LogScreen(name: 'Search', child: SearchScreen()),
          ),
          GoRoute(
            path: '/booking',
            redirect: (context, state) {
              if (state.uri.path == '/booking') {
                return '/booking/service';
              }
              return null;
            },
            routes: [
              GoRoute(
                path: 'service',
                builder:
                    (context, state) => const LogScreen(
                      name: 'BookingServiceStep',
                      child: BookingServiceStepScreen(),
                    ),
              ),
              GoRoute(
                path: 'staff',
                builder:
                    (context, state) => const LogScreen(
                      name: 'BookingStaffStep',
                      child: BookingStaffStepScreen(),
                    ),
              ),
              GoRoute(
                path: 'calendar',
                builder:
                    (context, state) => const LogScreen(
                      name: 'BookingCalendarStep',
                      child: BookingCalendarStepScreen(),
                    ),
              ),
              GoRoute(
                path: 'info',
                builder:
                    (context, state) => const LogScreen(
                      name: 'BookingInfoStep',
                      child: BookingInfoStepScreen(),
                    ),
              ),
              GoRoute(
                path: 'success',
                builder:
                    (context, state) => const LogScreen(
                      name: 'BookingSuccess',
                      child: BookingSuccessScreen(),
                    ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/auth',
        redirect: (context, state) =>
            state.uri.path == '/auth' ? '/auth/check' : null,
        routes: [
          GoRoute(
            path: 'check',
            builder: (context, state) => const LogScreen(
              name: 'AuthCheck',
              child: AccountCheckScreen(),
            ),
          ),
          GoRoute(
            path: 'credential',
            builder: (context, state) => const LogScreen(
              name: 'AuthCredential',
              child: LoginCredentialScreen(),
            ),
          ),
          GoRoute(
            path: 'register',
            builder: (context, state) => const LogScreen(
              name: 'AuthRegister',
              child: RegisterFlowScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/register',
        builder:
            (context, state) =>
                const LogScreen(name: 'Register', child: RegisterScreen()),
      ),
      GoRoute(
        path: '/provider-register',
        builder:
            (context, state) => const LogScreen(
              name: 'ProviderRegister',
              child: ProviderRegisterScreen(),
            ),
      ),
      GoRoute(
        path: '/product/:slug',
        builder:
            (context, state) => AppShell(
              child: LogScreen(
                name: 'ProductDetail',
                extra: state.pathParameters['slug'],
                child: ProductDetailScreen(slug: state.pathParameters['slug']!),
              ),
            ),
      ),
      GoRoute(
        path: '/posts/:slug',
        builder:
            (context, state) => LogScreen(
              name: 'PostDetail',
              extra: state.pathParameters['slug'],
              child: PostDetailScreen(slug: state.pathParameters['slug']!),
            ),
      ),
      GoRoute(
        path: '/booking/detail/:bookingId',
        builder:
            (context, state) => LogScreen(
              name: 'BookingDetail',
              extra: state.pathParameters['bookingId'],
              child: BookingDetailScreen(
                bookingId: state.pathParameters['bookingId']!,
              ),
            ),
      ),
      GoRoute(
        path: '/booking/qr/:code',
        builder:
            (context, state) => LogScreen(
              name: 'BookingQr',
              extra: state.pathParameters['code'],
              child: BookingQrScreen(code: state.pathParameters['code']!),
            ),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder:
            (context, state) => const LogScreen(
              name: 'PrivacyPolicy',
              child: PrivacyPolicyScreen(),
            ),
      ),
      GoRoute(
        path: '/terms-service',
        builder:
            (context, state) =>
                const LogScreen(name: 'Terms', child: TermsScreen()),
      ),
    ],
  );
}
