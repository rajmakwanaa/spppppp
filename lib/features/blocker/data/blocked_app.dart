import 'package:cloud_firestore/cloud_firestore.dart';

class BlockedApp {
  final String packageName;
  final String appName;
  final DateTime createdAt;

  const BlockedApp({
    required this.packageName,
    required this.appName,
    required this.createdAt,
  });

  static BlockedApp fromMap(String id, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    DateTime created;
    if (ts is Timestamp) {
      created = ts.toDate();
    } else {
      created = DateTime.now();
    }
    return BlockedApp(
      packageName: id,
      appName: (map['appName'] ?? id) as String,
      createdAt: created,
    );
  }

  Map<String, dynamic> toMap() => {
        'appName': appName,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
