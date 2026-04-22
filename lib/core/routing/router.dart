import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../../screens/auth/sign_in_screen.dart';
import '../../screens/auth/onboarding_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/main_scaffold.dart';
import '../../screens/planner/planner_screen.dart';
import '../../screens/revisions/revisions_screen.dart';
import '../../screens/analytics/analytics_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(userProfileProvider);
  
  return GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final isAuthLoading = authState.isLoading;
      final session = authState.value?.session;
      final isGoingToAuth = state.matchedLocation == '/signin';

      if (isAuthLoading) return null;

      if (session == null) {
        return isGoingToAuth ? null : '/signin';
      }

      if (profileState.isLoading) return null;
      
      final profile = profileState.value;
      if (profile != null) {
        final needsOnboarding = profile.fullName == null || profile.fullName!.isEmpty;
        final isGoingToOnboarding = state.matchedLocation == '/onboarding';
        
        if (needsOnboarding && !isGoingToOnboarding) return '/onboarding';
        if (!needsOnboarding && (isGoingToAuth || isGoingToOnboarding)) return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/planner',
            builder: (context, state) => const PlannerScreen(),
          ),
          GoRoute(
            path: '/revisions',
            builder: (context, state) => const RevisionsScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
        ]
      )
    ],
  );
});
