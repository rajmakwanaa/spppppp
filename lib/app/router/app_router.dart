import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/analytics_service.dart';
import '../../features/auth/ui/login_page.dart';
import '../../features/auth/ui/register_page.dart';
import '../../features/auth/ui/forgot_password_page.dart';
import '../../features/auth/ui/splash_gate.dart';
import '../../features/onboarding/ui/onboarding_page.dart';
import '../../features/home/ui/home_shell_page.dart';
import '../../features/focus/ui/focus_session_page.dart';
import '../../features/blocker/ui/app_picker_page.dart';
import '../../features/profile/ui/profile_page.dart';
import '../../features/settings/ui/pin_setup_page.dart';
import '../../features/study_together/ui/study_room_page.dart';
import '../../features/usage/ui/usage_timeline_page.dart';
import '../../features/achievements/ui/achievements_page.dart';
import '../../features/focus_sounds/ui/focus_sounds_page.dart';
import '../../features/session_templates/ui/templates_page.dart';
import '../../features/smart_notifications/ui/notifications_settings_page.dart';

/// Analytics observer for screen tracking
class _AnalyticsObserver extends NavigatorObserver {
  final AnalyticsService _analytics;

  _AnalyticsObserver(this._analytics);

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    if (route.settings.name != null) {
      _analytics.logScreenView(screenName: route.settings.name!);
    }
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute?.settings.name != null) {
      _analytics.logScreenView(screenName: previousRoute!.settings.name!);
    }
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final analytics = ref.read(analyticsServiceProvider);

  return GoRouter(
    initialLocation: '/',
    observers: [
      _AnalyticsObserver(analytics),
    ],
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (c, s) => const SplashGate(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (c, s) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (c, s) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot',
        name: 'forgot_password',
        builder: (c, s) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (c, s) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (c, s) => const HomeShellPage(),
        routes: [
          GoRoute(
            path: 'focus',
            name: 'focus_session',
            builder: (c, s) => const FocusSessionPage(),
          ),
          GoRoute(
            path: 'profile',
            name: 'profile',
            builder: (c, s) => const ProfilePage(),
          ),
          GoRoute(
            path: 'achievements',
            name: 'achievements',
            builder: (c, s) => const AchievementsPage(),
          ),
          GoRoute(
            path: 'focus-sounds',
            name: 'focus_sounds',
            builder: (c, s) => const FocusSoundsPage(),
          ),
          GoRoute(
            path: 'templates',
            name: 'templates',
            builder: (c, s) => const TemplatesPage(),
          ),
          GoRoute(
            path: 'notifications',
            name: 'notifications_settings',
            builder: (c, s) => const NotificationsSettingsPage(),
          ),
          GoRoute(
            path: 'blocker/apps',
            name: 'app_picker',
            builder: (c, s) => const AppPickerPage(),
          ),
          GoRoute(
            path: 'settings/pin',
            name: 'pin_setup',
            builder: (c, s) => const PinSetupPage(),
          ),
          GoRoute(
            path: 'usage/timeline',
            builder: (c, s) {
              final start =
                  int.tryParse(s.uri.queryParameters['start'] ?? '') ??
                      DateTime(DateTime.now().year, DateTime.now().month,
                              DateTime.now().day)
                          .millisecondsSinceEpoch;
              return UsageTimelinePage(dayStartMs: start);
            },
          ),
          GoRoute(
            path: 'study-room/:roomId',
            builder: (c, s) {
              final roomId = s.pathParameters['roomId']!;
              return StudyRoomPage(roomId: roomId);
            },
          ),
        ],
      ),
    ],
  );
});
