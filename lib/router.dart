import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:train_schedule/features/home/view/home_screen.dart';
import 'package:train_schedule/features/splash/view/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  observers: [_AnalyticsObserver()],
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      pageBuilder: (context, state) => const NoTransitionPage(
        child: SplashScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: (context, animation, _, child) => FadeTransition(
          opacity: CurveTween(curve: Curves.easeIn).animate(animation),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    ),
  ],
);

class _AnalyticsObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('nav → ${route.settings.name}');
  }
}
