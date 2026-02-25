# 🔌 Service Integration Examples

## How to Integrate New Services in Existing Features

---

## 1. Focus Session with Analytics & Notifications

### Update: `lib/features/focus/data/focus_repo.dart`

```dart
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';

class FocusRepo {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  FocusRepo(this._firestore, this._analytics, this._notifications);

  Future<void> startSession({
    required String userId,
    required int durationMinutes,
    String? templateName,
  }) async {
    // Start session in Firestore
    final session = FocusSession(/* ... */);
    await _firestore.collection('focus_sessions').add(session.toJson());

    // 🔥 Log analytics event
    await _analytics.logFocusSessionStarted(
      durationMinutes: durationMinutes,
      templateName: templateName,
    );

    // 🔔 Schedule completion notification
    await _notifications.scheduleNotification(
      id: session.id.hashCode,
      title: '⏰ Session Complete!',
      body: 'Great job! You focused for $durationMinutes minutes.',
      scheduledTime: DateTime.now().add(Duration(minutes: durationMinutes)),
    );
  }

  Future<void> completeSession({
    required String sessionId,
    required int actualMinutes,
    required int plannedMinutes,
  }) async {
    // Update Firestore
    await _firestore.collection('focus_sessions').doc(sessionId).update({
      'completed': true,
      'actualMinutes': actualMinutes,
    });

    // 🔥 Log completion
    await _analytics.logFocusSessionCompleted(
      durationMinutes: plannedMinutes,
      actualMinutes: actualMinutes,
      completed: true,
    );

    // 🔔 Show completion notification
    await _notifications.showStudyReminder(
      message: 'Session complete! Take a break 🎉',
    );
  }
}

// Update provider
final focusRepoProvider = Provider<FocusRepo>((ref) {
  final firestore = FirebaseFirestore.instance;
  final analytics = ref.read(analyticsServiceProvider);
  final notifications = ref.read(notificationServiceProvider);
  return FocusRepo(firestore, analytics, notifications);
});
```

---

## 2. Achievement Unlocked with Notifications

### Update: `lib/features/achievements/data/achievements_repo.dart`

```dart
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';

class AchievementsRepo {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  AchievementsRepo(this._firestore, this._analytics, this._notifications);

  Future<void> unlockAchievement({
    required String userId,
    required Achievement achievement,
  }) async {
    // Save to Firestore
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('achievements')
        .doc(achievement.id)
        .set({
      'unlockedAt': FieldValue.serverTimestamp(),
      'achievementId': achievement.id,
    });

    // 🔥 Log analytics
    await _analytics.logAchievementUnlocked(
      achievementId: achievement.id,
      achievementName: achievement.title,
    );

    // 🔔 Show notification
    await _notifications.showAchievement(
      title: achievement.title,
      description: achievement.description,
    );
  }
}
```

---

## 3. Error Handling in Auth

### Update: `lib/features/auth/data/auth_repo.dart`

```dart
import '../../../core/error/error_handler.dart';
import '../../../core/services/analytics_service.dart';

class AuthRepo {
  final FirebaseAuth _auth;
  final AnalyticsService _analytics;

  AuthRepo(this._auth, this._analytics);

  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 🔥 Log successful login
      await _analytics.setUserId(credential.user!.uid);
      await _analytics.logEvent(name: 'login', parameters: {
        'method': 'email',
      });

      return credential.user;
    } on FirebaseAuthException catch (e, stack) {
      // 🔥 Log error
      await _analytics.logError(
        error: e,
        stackTrace: stack,
        reason: 'Sign in failed',
      );

      // ❌ Throw user-friendly error
      throw Exception(ErrorHandler.getErrorMessage(e));
    }
  }
}
```

---

## 4. Network-Aware Data Fetching

### Update: `lib/features/stats/data/stats_repo.dart`

```dart
import '../../../core/network/connectivity_service.dart';
import '../../../core/services/storage_service.dart';

class StatsRepo {
  final FirebaseFirestore _firestore;
  final ConnectivityService _connectivity;
  final StorageService _storage;

  StatsRepo(this._firestore, this._connectivity, this._storage);

  Future<List<AppUsage>> getAppUsage(String userId) async {
    // Check connectivity
    if (!_connectivity.isConnected) {
      // Load from cache
      final cached = _storage.getJson('cached_app_usage');
      if (cached != null) {
        return (cached['data'] as List)
            .map((e) => AppUsage.fromJson(e))
            .toList();
      }
      throw Exception('No internet connection and no cached data');
    }

    // Fetch from Firestore
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('app_usage')
        .get();

    final data = snapshot.docs.map((doc) => AppUsage.fromJson(doc.data())).toList();

    // Cache the data
    await _storage.saveJson('cached_app_usage', {
      'data': data.map((e) => e.toJson()).toList(),
      'timestamp': DateTime.now().toIso8601String(),
    });

    return data;
  }
}
```

---

## 5. Study Room with Notifications

### Update: `lib/features/study_together/data/study_together_repo.dart`

```dart
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';

class StudyTogetherRepo {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  StudyTogetherRepo(this._firestore, this._analytics, this._notifications);

  Future<StudyRoom> createRoom({
    required String hostId,
    required String hostName,
    required String title,
    String? password,
    int maxParticipants = 10,
  }) async {
    final room = StudyRoom(/* ... */);

    await _firestore.collection('studyRooms').doc(room.id).set(room.toJson());

    // 🔥 Log analytics
    await _analytics.logStudyRoomCreated(
      roomId: room.id,
      maxParticipants: maxParticipants,
      hasPassword: password != null,
    );

    return room;
  }

  Future<void> inviteToRoom({
    required String roomId,
    required String roomTitle,
    required String hostName,
    required String inviteeId,
  }) async {
    // Send FCM notification to invitee
    // (This would typically be done via Cloud Functions)

    // Show local notification for demo
    await _notifications.showStudyRoomInvite(
      roomTitle: roomTitle,
      hostName: hostName,
      roomId: roomId,
    );
  }

  Future<void> joinRoom({
    required String roomId,
    required String userId,
    required String userName,
  }) async {
    await _firestore.collection('studyRooms').doc(roomId).update({
      'participants': FieldValue.arrayUnion([userId]),
    });

    // 🔥 Log analytics
    await _analytics.logStudyRoomJoined(
      roomId: roomId,
      isHost: false,
    );
  }
}
```

---

## 6. Goal Completion with Notifications

### Update: `lib/features/goals/data/goals_repo.dart`

```dart
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';

class GoalsRepo {
  final FirebaseFirestore _firestore;
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  GoalsRepo(this._firestore, this._analytics, this._notifications);

  Future<void> checkGoalCompletion({
    required String userId,
    required int todayMinutes,
    required int goalMinutes,
  }) async {
    if (todayMinutes >= goalMinutes) {
      // 🔥 Log goal completion
      await _analytics.logGoalCompleted(
        targetMinutes: goalMinutes,
        actualMinutes: todayMinutes,
      );

      // 🔔 Show notification
      await _notifications.showGoalCompleted(
        minutes: todayMinutes,
      );

      // Update streak
      await _updateStreak(userId);
    }
  }

  Future<void> _updateStreak(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    final currentStreak = doc.data()?['currentStreak'] ?? 0;
    final newStreak = currentStreak + 1;

    await _firestore.collection('users').doc(userId).update({
      'currentStreak': newStreak,
    });

    // Log streak milestones
    if (newStreak % 7 == 0) {
      await _analytics.logStreakMilestone(streakDays: newStreak);
    }
  }
}
```

---

## 7. Screen Tracking in Router

### Update: `lib/app/router/app_router.dart`

```dart
import '../../core/services/analytics_service.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final analytics = ref.read(analyticsServiceProvider);

  return GoRouter(
    initialLocation: '/splash',
    observers: [
      // Add analytics observer
      _AnalyticsObserver(analytics),
    ],
    routes: [/* ... */],
  );
});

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
}
```

---

## 8. Error Handling in UI

### Example: Profile Page

```dart
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _updateProfile(BuildContext context, WidgetRef ref) async {
    try {
      final repo = ref.read(profileRepoProvider);
      await repo.updateProfile(/* ... */);

      // ✅ Show success
      context.showSuccess('Profile updated successfully!');
    } catch (e, stack) {
      // ❌ Show error
      context.showError(e);

      // 🔥 Log error
      final analytics = ref.read(analyticsServiceProvider);
      await analytics.logError(
        error: e,
        stackTrace: stack,
        reason: 'Profile update failed',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () => _updateProfile(context, ref),
            child: const Text('Update Profile'),
          ),
        ],
      ),
    );
  }
}
```

---

## 9. Connectivity-Aware Widget

### Example: Stats Tab

```dart
class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConnected = ref.watch(isConnectedProvider);

    return Scaffold(
      body: Column(
        children: [
          // Show offline banner
          if (!isConnected)
            Container(
              color: Colors.orange,
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'Offline - Showing cached data',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

          // Rest of the UI
          Expanded(
            child: _buildStatsContent(context, ref),
          ),
        ],
      ),
    );
  }
}
```

---

## 10. Secure Token Storage

### Update: `lib/features/auth/data/auth_repo.dart`

```dart
import '../../../core/services/storage_service.dart';

class AuthRepo {
  final FirebaseAuth _auth;
  final StorageService _storage;

  AuthRepo(this._auth, this._storage);

  Future<void> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Get ID token
    final token = await credential.user?.getIdToken();
    if (token != null) {
      // 🔐 Save securely
      await _storage.saveAuthToken(token);
    }

    // Save user info (non-sensitive)
    await _storage.saveString('user_id', credential.user!.uid);
    await _storage.saveString('user_email', credential.user!.email!);
  }

  Future<void> signOut() async {
    await _auth.signOut();

    // 🔐 Clear secure data
    await _storage.clearAuthData();
  }

  Future<String?> getAuthToken() async {
    return await _storage.getAuthToken();
  }
}
```

---

## 🎯 Quick Integration Checklist

For each feature, add:

- [ ] Analytics tracking (start, complete, error events)
- [ ] Notifications (success, reminders, achievements)
- [ ] Error handling (user-friendly messages)
- [ ] Connectivity checks (offline support)
- [ ] Secure storage (tokens, sensitive data)
- [ ] Screen tracking (navigation events)

---

## 📝 Notes

1. **Always inject services via providers** - Don't create instances directly
2. **Log errors to analytics** - Helps with debugging
3. **Show user-friendly errors** - Use ErrorHandler
4. **Check connectivity** - Before network operations
5. **Cache data** - For offline support
6. **Track user actions** - For analytics insights

---

**Next:** Integrate these patterns into your existing features!
