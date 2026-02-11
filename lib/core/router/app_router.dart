import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/verify_otp_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/workout/presentation/pages/generate_workout_page.dart';
import '../../features/workout/presentation/pages/active_workout_page.dart';
import '../../features/auth/data/auth_provider.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return VerifyOtpPage(
            email: extra['email'] as String,
            profileData: extra['profileData'] as Map<String, dynamic>,
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeShell(),
      ),
      GoRoute(
        path: '/workout/generate',
        builder: (context, state) => const GenerateWorkoutPage(),
      ),
      GoRoute(
        path: '/workout/active',
        builder: (context, state) {
          final workoutData = state.extra as Map<String, dynamic>;
          return ActiveWorkoutPage(workoutData: workoutData);
        },
      ),
    ],
    redirect: (context, state) {
      final authProvider = context.read<AuthProvider>();
      final isAuthenticated = authProvider.isAuthenticated;
      final isLoggingIn = state.uri.toString() == '/login';
      final isSigningUp = state.uri.toString() == '/signup';
      final isVerifying = state.uri.toString() == '/verify-otp';

      if (!isAuthenticated && !isLoggingIn && !isSigningUp && !isVerifying) {
        return '/login';
      }

      if (isAuthenticated && (isLoggingIn || isSigningUp || isVerifying)) {
        return '/';
      }

      return null;
    },
  );
}
