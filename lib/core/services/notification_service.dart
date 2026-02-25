import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/logger.dart';

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background messages
  Logger.debug('Background message: ${message.messageId}');
}

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Request permissions
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      Logger.success('Notification permissions granted');
    } else {
      Logger.warning('Notification permissions denied');
      return;
    }

    // Initialize local notifications
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels (Android)
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    // Setup FCM handlers
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Get FCM token
    final token = await _fcm.getToken();
    Logger.info('FCM Token: $token');

    _initialized = true;
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    const channels = [
      AndroidNotificationChannel(
        'study_reminders',
        'Study Reminders',
        description: 'Notifications for study session reminders',
        importance: Importance.high,
        playSound: true,
      ),
      AndroidNotificationChannel(
        'achievements',
        'Achievements',
        description: 'Achievement unlock notifications',
        importance: Importance.defaultImportance,
        playSound: true,
      ),
      AndroidNotificationChannel(
        'study_rooms',
        'Study Rooms',
        description: 'Study room invitations and updates',
        importance: Importance.high,
        playSound: true,
      ),
      AndroidNotificationChannel(
        'goals',
        'Goals',
        description: 'Daily goal reminders and progress',
        importance: Importance.defaultImportance,
      ),
    ];

    for (final channel in channels) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    Logger.debug('Foreground message: ${message.notification?.title}');

    // Show local notification
    if (message.notification != null) {
      _showLocalNotification(
        title: message.notification!.title ?? 'Study Space',
        body: message.notification!.body ?? '',
        channelId: message.data['channel'] ?? 'study_reminders',
        payload: message.data['route'],
      );
    }
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    Logger.debug('Notification tapped: ${message.data}');
    // Navigate to specific screen based on message.data['route']
  }

  /// Handle local notification tap
  void _onNotificationTapped(NotificationResponse response) {
    Logger.debug('Local notification tapped: ${response.payload}');
    // Navigate based on payload
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    required String channelId,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Schedule a notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String channelId = 'study_reminders',
  }) async {
    // Note: For actual scheduling, integrate flutter_local_notifications scheduling
    // or workmanager for more complex scheduling
    // For now, just logging the scheduled notification
    Logger.info('Scheduled notification: $title at $scheduledTime');

    // TODO: Implement actual notification scheduling
    // final androidDetails = AndroidNotificationDetails(...);
    // final iosDetails = DarwinNotificationDetails();
    // await _localNotifications.zonedSchedule(...);
  }

  /// Show study reminder
  Future<void> showStudyReminder({
    required String message,
    int? sessionMinutes,
  }) async {
    await _showLocalNotification(
      title: '⏰ Study Time!',
      body: message,
      channelId: 'study_reminders',
    );
  }

  /// Show achievement notification
  Future<void> showAchievement({
    required String title,
    required String description,
  }) async {
    await _showLocalNotification(
      title: '🏆 $title',
      body: description,
      channelId: 'achievements',
    );
  }

  /// Show study room invitation
  Future<void> showStudyRoomInvite({
    required String roomTitle,
    required String hostName,
    required String roomId,
  }) async {
    await _showLocalNotification(
      title: '👥 Study Room Invitation',
      body: '$hostName invited you to "$roomTitle"',
      channelId: 'study_rooms',
      payload: '/home/study-room/$roomId',
    );
  }

  /// Show goal completion
  Future<void> showGoalCompleted({
    required int minutes,
  }) async {
    await _showLocalNotification(
      title: '🎉 Goal Completed!',
      body: 'You studied for $minutes minutes today. Great job!',
      channelId: 'goals',
    );
  }

  /// Get FCM token
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
    Logger.success('Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
    Logger.info('Unsubscribed from topic: $topic');
  }
}

/// Provider for notification service
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
