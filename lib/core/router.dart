import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets/app_bottom_nav.dart';
import '../data/models/apartment_model.dart';
import '../data/models/request_model.dart';
import '../data/repositories/auth_repository.dart';
import '../logic/cubits/auth_cubit.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/booking/book_service_screen.dart';
import '../features/apartment_details_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/delivery/delivery_list_screen.dart';
import '../features/home/home_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/property_listing_screen.dart';
import '../features/splash_screen.dart';
import '../features/plumbing_help_screen.dart';
import '../features/electricity_help_screen.dart';
import '../features/carpentry_help_screen.dart';
import '../features/rating/service_rating_screen.dart';
import '../features/requests/my_requests_screen.dart';

const _tabs = ['/', '/apartments', '/messages', '/requests'];

/// المسارات المسموحة قبل تسجيل الدخول.
const _authRoutes = ['/login', '/signup', '/forgot-password'];

/// بيعمل الـrouter بحاجز دخول:
/// - اللي مش مسجّل يشوف شاشات المصادقة بس، وأي مسار تاني بيروح /login.
/// - اللي مسجّل مايشوفش شاشات المصادقة، ويروح على الرئيسية /.
/// - /splash برّه الحاجز، لأن شاشة البداية هي اللي بتقرر تروح فين.
GoRouter createRouter({
  required AuthRepository authRepository,
  required AuthCubit authCubit,
}) {
  return GoRouter(
    initialLocation: '/splash',
    // كل ما الحالة تتغير لدخول أو خروج، الـrouter بيعيد حساب الـredirect.
    refreshListenable: _AuthStateRefresh(authCubit.stream),
    redirect: (context, state) {
      final path = state.matchedLocation;

      // شاشة البداية بتستنى نتيجة authStateChanges بنفسها.
      if (path == '/splash') return null;

      final signedIn = authRepository.currentUser != null;
      final onAuthScreen = _authRoutes.contains(path);

      if (!signedIn) return onAuthScreen ? null : '/login';
      if (onAuthScreen) return '/';

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(path: '/book', builder: (_, __) => const BookServiceScreen()),
      GoRoute(
        path: '/apartment',
        // الشقة بتتبعت من القايمة في الـextra.
        builder: (_, state) => ApartmentDetailsScreen(
          apartment: state.extra is ApartmentModel
              ? state.extra as ApartmentModel
              : null,
        ),
      ),
      GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(
        path: '/rate',
        // التقييم محتاج الحجز المكتمل (bookingId) عشان يتحفظ صح.
        builder: (_, state) => ServiceRatingScreen(
          booking: state.extra is RequestModel
              ? state.extra as RequestModel
              : null,
        ),
      ),
      GoRoute(
        path: '/delivery',
        builder: (_, __) => const DeliveryListScreen(),
      ),
      GoRoute(
        path: '/help/plumbing',
        builder: (_, __) => const PlumbingHelpScreen(),
      ),
      GoRoute(
        path: '/help/electricity',
        builder: (_, __) => const ElectricityHelpScreen(),
      ),
      GoRoute(
        path: '/help/carpentry',
        builder: (_, __) => const CarpentryHelpScreen(),
      ),

      ShellRoute(
        builder: (context, state, child) {
          final index = _tabs.indexWhere((t) => t == state.uri.path);
          return Scaffold(
            extendBody: true,
            body: child,
            bottomNavigationBar: AppBottomNav(
              currentIndex: index < 0 ? 0 : index,
              onTap: (i) => context.go(_tabs[i]),
            ),
          );
        },
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(
            path: '/apartments',
            builder: (_, __) => const PropertyListingScreen(),
          ),
          GoRoute(
            path: '/messages',
            builder: (_, __) => const MessagesScreen(),
          ),
          GoRoute(
            path: '/requests',
            builder: (_, __) => const MyRequestsScreen(),
          ),
        ],
      ),
    ],
  );
}

/// بيحوّل أحداث الدخول والخروج لإشعارات للـrouter.
/// مش بناخد كل حالة (زي التحميل والأخطاء) عشان ما نتنقلش
/// من شاشة المصادقة قبل ما العملية تخلص.
class _AuthStateRefresh extends ChangeNotifier {
  _AuthStateRefresh(Stream<AuthState> stream) {
    _subscription = stream
        .where((state) => state is AuthSignedIn || state is AuthSignedOut)
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
