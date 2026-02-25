import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_settings.dart';

class SettingsRepo {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  SettingsRepo(this._db, this._auth);

  DocumentReference<Map<String, dynamic>> _doc() {
    final uid = _auth.currentUser!.uid;
    return _db.collection('users').doc(uid);
  }

  Stream<UserSettings> watch() {
    return _doc().snapshots().map((s) => UserSettings.fromMap(s.data()));
  }

  Future<UserSettings> getOnce() async {
    final s = await _doc().get();
    return UserSettings.fromMap(s.data());
  }

  Future<void> setStrictMode(bool enabled) async {
    await _doc().set({'strictMode': enabled}, SetOptions(merge: true));
  }

  Future<void> setPinHash(String? pinHash) async {
    await _doc().set({'pinHash': pinHash}, SetOptions(merge: true));
  }
}
