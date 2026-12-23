import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'widgets/app_bottom_nav.dart';
import '../data/models/apartment_model.dart';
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

final router = GoRouter(
  initialLocation: '/splash',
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
      // لو اتفتحت من غير شقة مختارة نرجع للقايمة
      redirect: (_, state) =>
          state.extra is ApartmentModel ? null : '/apartments',
      builder: (_, state) =>
          ApartmentDetailsScreen(apartment: state.extra! as ApartmentModel),
    ),
    GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
    GoRoute(path: '/rate', builder: (_, __) => const ServiceRatingScreen()),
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
