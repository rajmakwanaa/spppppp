import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'focus_session.dart';

class FocusRepo {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  FocusRepo(
    this._db,
    this._auth,
    this._analytics,
    this._notifications,
  );

  CollectionReference<Map<String, dynamic>> _col() {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('focus_sessions');
  }

  Stream<List<FocusSession>> latestSessions({int limit = 30}) {
    return _col()
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (s) =>
              s.docs.map((d) => FocusSession.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> addSession(FocusSession session) async {
    await _col().add({
      'durationSeconds': session.durationSeconds,
      'breaksSeconds': session.breaksSeconds,
      'completed': session.completed,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 🔥 Log analytics
    final minutes = (session.durationSeconds / 60).round();
    if (session.completed) {
      await _analytics.logFocusSessionCompleted(
        durationMinutes: minutes,
        actualMinutes: minutes,
        completed: true,
      );

      // 🔔 Show completion notification
      await _notifications.showStudyReminder(
        message: 'Great job! You completed a $minutes minute focus session! 🎉',
      );
    } else {
      await _analytics.logFocusSessionCancelled(
        plannedMinutes: minutes,
        completedMinutes: (session.durationSeconds / 60).round(),
      );
    }
  }

  /// Start a focus session
  Future<void> startSession({
    required int durationMinutes,
    String? templateName,
  }) async {
    // 🔥 Log session start
    await _analytics.logFocusSessionStarted(
      durationMinutes: durationMinutes,
      templateName: templateName,
    );

    // 🔔 Schedule completion reminder
    await _notifications.scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: '⏰ Session Complete!',
      body: 'Great work! You focused for $durationMinutes minutes.',
      scheduledTime: DateTime.now().add(Duration(minutes: durationMinutes)),
    );
  }
}
