import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/logger.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  bool _initialized = false;

  /// Initialize analytics and crashlytics
  Future<void> initialize() async {
    if (_initialized) return;

    // Setup Crashlytics
    FlutterError.onError = _crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    // Enable analytics collection
    await _analytics.setAnalyticsCollectionEnabled(true);

    _initialized = true;
    Logger.success('Analytics & Crashlytics initialized');
  }

  /// Set user properties
  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
    await _crashlytics.setUserIdentifier(userId);
  }

  /// Set user property
  Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics.setUserProperty(name: name, value: value);
  }

  /// Log custom event
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  // ==================== SCREEN TRACKING ====================

  /// Log screen view
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }

  // ==================== FOCUS SESSION EVENTS ====================

  /// Log focus session started
  Future<void> logFocusSessionStarted({
    required int durationMinutes,
    String? templateName,
    bool? withSound,
  }) async {
    await logEvent(
      name: 'focus_session_started',
      parameters: {
        'duration_minutes': durationMinutes,
        if (templateName != null) 'template': templateName,
        if (withSound != null) 'with_sound': withSound,
      },
    );
  }

  /// Log focus session completed
  Future<void> logFocusSessionCompleted({
    required int durationMinutes,
    required int actualMinutes,
    bool completed = true,
  }) async {
    await logEvent(
      name: 'focus_session_completed',
      parameters: {
        'duration_minutes': durationMinutes,
        'actual_minutes': actualMinutes,
        'completed': completed,
        'completion_rate': (actualMinutes / durationMinutes * 100).round(),
      },
    );
  }

  /// Log focus session cancelled
  Future<void> logFocusSessionCancelled({
    required int plannedMinutes,
    required int completedMinutes,
  }) async {
    await logEvent(
      name: 'focus_session_cancelled',
      parameters: {
        'planned_minutes': plannedMinutes,
        'completed_minutes': completedMinutes,
      },
    );
  }

  // ==================== BLOCKER EVENTS ====================

  /// Log app blocked
  Future<void> logAppBlocked({
    required String appName,
    required String packageName,
  }) async {
    await logEvent(
      name: 'app_blocked',
      parameters: {
        'app_name': appName,
        'package_name': packageName,
      },
    );
  }

  /// Log blocker enabled
  Future<void> logBlockerEnabled({
    required int appsCount,
  }) async {
    await logEvent(
      name: 'blocker_enabled',
      parameters: {
        'apps_count': appsCount,
      },
    );
  }

  // ==================== STUDY TOGETHER EVENTS ====================

  /// Log study room created
  Future<void> logStudyRoomCreated({
    required String roomId,
    required int maxParticipants,
    required bool hasPassword,
  }) async {
    await logEvent(
      name: 'study_room_created',
      parameters: {
        'room_id': roomId,
        'max_participants': maxParticipants,
        'has_password': hasPassword,
      },
    );
  }

  /// Log study room joined
  Future<void> logStudyRoomJoined({
    required String roomId,
    required bool isHost,
  }) async {
    await logEvent(
      name: 'study_room_joined',
      parameters: {
        'room_id': roomId,
        'is_host': isHost,
      },
    );
  }

  /// Log study session duration
  Future<void> logStudySessionDuration({
    required String roomId,
    required int durationMinutes,
  }) async {
    await logEvent(
      name: 'study_session_duration',
      parameters: {
        'room_id': roomId,
        'duration_minutes': durationMinutes,
      },
    );
  }

  // ==================== ACHIEVEMENT EVENTS ====================

  /// Log achievement unlocked
  Future<void> logAchievementUnlocked({
    required String achievementId,
    required String achievementName,
  }) async {
    await logEvent(
      name: 'achievement_unlocked',
      parameters: {
        'achievement_id': achievementId,
        'achievement_name': achievementName,
      },
    );
  }

  // ==================== GOAL EVENTS ====================

  /// Log goal set
  Future<void> logGoalSet({
    required int dailyMinutes,
  }) async {
    await logEvent(
      name: 'goal_set',
      parameters: {
        'daily_minutes': dailyMinutes,
      },
    );
  }

  /// Log goal completed
  Future<void> logGoalCompleted({
    required int targetMinutes,
    required int actualMinutes,
  }) async {
    await logEvent(
      name: 'goal_completed',
      parameters: {
        'target_minutes': targetMinutes,
        'actual_minutes': actualMinutes,
      },
    );
  }

  /// Log streak milestone
  Future<void> logStreakMilestone({
    required int streakDays,
  }) async {
    await logEvent(
      name: 'streak_milestone',
      parameters: {
        'streak_days': streakDays,
      },
    );
  }

  // ==================== TEMPLATE EVENTS ====================

  /// Log template used
  Future<void> logTemplateUsed({
    required String templateId,
    required String templateName,
  }) async {
    await logEvent(
      name: 'template_used',
      parameters: {
        'template_id': templateId,
        'template_name': templateName,
      },
    );
  }

  // ==================== SOUND EVENTS ====================

  /// Log sound played
  Future<void> logSoundPlayed({
    required String soundId,
    required String soundName,
  }) async {
    await logEvent(
      name: 'sound_played',
      parameters: {
        'sound_id': soundId,
        'sound_name': soundName,
      },
    );
  }

  // ==================== USER ENGAGEMENT ====================

  /// Log app opened
  Future<void> logAppOpened() async {
    await logEvent(name: 'app_opened');
  }

  /// Log feature discovered
  Future<void> logFeatureDiscovered({
    required String featureName,
  }) async {
    await logEvent(
      name: 'feature_discovered',
      parameters: {
        'feature_name': featureName,
      },
    );
  }

  /// Log onboarding completed
  Future<void> logOnboardingCompleted() async {
    await logEvent(name: 'onboarding_completed');
  }

  // ==================== ERROR TRACKING ====================

  /// Log non-fatal error
  Future<void> logError({
    required dynamic error,
    StackTrace? stackTrace,
    String? reason,
    Map<String, dynamic>? context,
  }) async {
    await _crashlytics.recordError(
      error,
      stackTrace,
      reason: reason,
      information:
          context?.entries.map((e) => '${e.key}: ${e.value}').toList() ?? [],
      fatal: false,
    );
  }

  /// Log custom key-value for crash reports
  Future<void> setCustomKey({
    required String key,
    required dynamic value,
  }) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Log breadcrumb for debugging
  Future<void> log(String message) async {
    await _crashlytics.log(message);
  }
}

/// Provider for analytics service
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});
