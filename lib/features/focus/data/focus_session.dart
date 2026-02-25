import 'package:cloud_firestore/cloud_firestore.dart';

class FocusSession {
  final String id;
  final int durationSeconds;
  final int breaksSeconds;
  final bool completed;
  final DateTime createdAt;

  FocusSession({
    required this.id,
    required this.durationSeconds,
    required this.breaksSeconds,
    required this.completed,
    required this.createdAt,
  });

  static FocusSession fromMap(String id, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    DateTime created;
    if (ts is Timestamp) {
      created = ts.toDate();
    } else {
      created = DateTime.now();
    }
    return FocusSession(
      id: id,
      durationSeconds: (map['durationSeconds'] ?? 0) as int,
      breaksSeconds: (map['breaksSeconds'] ?? 0) as int,
      completed: (map['completed'] ?? false) as bool,
      createdAt: created,
    );
  }
}
