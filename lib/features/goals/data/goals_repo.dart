import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'study_goal.dart';

class GoalsRepo {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  GoalsRepo(
    this._db,
    this._auth,
    this._analytics,
    this._notifications,
  );

  DocumentReference<Map<String, dynamic>> _doc() {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('goals').doc('current');
  }

  Stream<StudyGoal> watchGoal() {
    return _doc().snapshots().map((snap) {
      if (!snap.exists) {
        return StudyGoal(
          id: 'current',
          dailyMinutes: 120,
          currentStreak: 0,
          longestStreak: 0,
          lastStudyDate: DateTime.now(),
          createdAt: DateTime.now(),
        );
      }
      return StudyGoal.fromMap('current', snap.data()!);
    });
  }

  Future<void> updateDailyGoal(int minutes) async {
    await _doc().set({'dailyMinutes': minutes}, SetOptions(merge: true));

    // 🔥 Log goal update
    await _analytics.logGoalSet(dailyMinutes: minutes);
  }

  Future<void> updateStreak(int todayMinutes) async {
    final snap = await _doc().get();
    final goal = snap.exists
        ? StudyGoal.fromMap('current', snap.data()!)
        : StudyGoal(
            id: 'current',
            dailyMinutes: 120,
            currentStreak: 0,
            longestStreak: 0,
            lastStudyDate: DateTime.now().subtract(const Duration(days: 2)),
            createdAt: DateTime.now(),
          );

    final now = DateTime.now();
    final lastDate = goal.lastStudyDate;
    final daysDiff = now.difference(lastDate).inDays;

    int newStreak = goal.currentStreak;
    bool goalCompleted = false;

    if (todayMinutes >= goal.dailyMinutes) {
      goalCompleted = true;
      if (daysDiff == 0) {
        // Same day, keep streak
        newStreak = goal.currentStreak;
      } else if (daysDiff == 1) {
        // Next day, increment
        newStreak = goal.currentStreak + 1;
      } else {
        // Streak broken
        newStreak = 1;
      }
    } else if (daysDiff > 1) {
      // Streak broken
      newStreak = 0;
    }

    final newLongest =
        newStreak > goal.longestStreak ? newStreak : goal.longestStreak;

    await _doc().set({
      'currentStreak': newStreak,
      'longestStreak': newLongest,
      'lastStudyDate': now,
    }, SetOptions(merge: true));

    // 🔥 Log goal completion
    if (goalCompleted) {
      await _analytics.logGoalCompleted(
        targetMinutes: goal.dailyMinutes,
        actualMinutes: todayMinutes,
      );

      // 🔔 Show notification
      await _notifications.showGoalCompleted(
        minutes: todayMinutes,
      );
    }

    // 🔥 Log streak milestones
    if (newStreak > 0 && newStreak % 7 == 0) {
      await _analytics.logStreakMilestone(streakDays: newStreak);

      // 🔔 Show streak notification
      await _notifications.showStudyReminder(
        message:
            '🔥 Amazing! You\'ve maintained a $newStreak day streak! Keep it up!',
      );
    }
  }
}
