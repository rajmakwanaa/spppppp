import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/analytics_service.dart';
import 'blocked_app.dart';

class BlockerRepo {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final AnalyticsService _analytics;

  BlockerRepo(this._db, this._auth, this._analytics);

  CollectionReference<Map<String, dynamic>> _col() {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('blocked_apps');
  }

  Stream<List<BlockedApp>> watchBlockedApps() {
    return _col().orderBy('appName').snapshots().map(
          (s) => s.docs.map((d) => BlockedApp.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> addBlockedApp(
      {required String packageName, required String appName}) async {
    await _col().doc(packageName).set({
      'appName': appName,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 🔥 Log app blocked
    await _analytics.logAppBlocked(
      appName: appName,
      packageName: packageName,
    );
  }

  Future<void> removeBlockedApp(String packageName) async {
    await _col().doc(packageName).delete();
  }

  /// Enable blocker with count of apps
  Future<void> enableBlocker(int appsCount) async {
    // 🔥 Log blocker enabled
    await _analytics.logBlockerEnabled(appsCount: appsCount);
  }
}
