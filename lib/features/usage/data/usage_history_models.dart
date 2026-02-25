class DailyUsageSummary {
  final String dayKey; // yyyyMMdd
  final int dayStartMs;
  final int screenTimeMs;
  final int browsingTimeMs;
  final int unlockCount;
  final int totalLaunches;
  final int blocksTotal;
  final int notificationsBlocked;

  const DailyUsageSummary({
    required this.dayKey,
    required this.dayStartMs,
    required this.screenTimeMs,
    required this.browsingTimeMs,
    required this.unlockCount,
    required this.totalLaunches,
    required this.blocksTotal,
    required this.notificationsBlocked,
  });

  DateTime get date {
    final d = DateTime.fromMillisecondsSinceEpoch(dayStartMs);
    return DateTime(d.year, d.month, d.day);
  }

  Map<String, dynamic> toMap() => {
        'dayKey': dayKey,
        'dayStartMs': dayStartMs,
        'screenTimeMs': screenTimeMs,
        'browsingTimeMs': browsingTimeMs,
        'unlockCount': unlockCount,
        'totalLaunches': totalLaunches,
        'blocksTotal': blocksTotal,
        'notificationsBlocked': notificationsBlocked,
      };

  static DailyUsageSummary fromMap(Map<dynamic, dynamic> m) {
    return DailyUsageSummary(
      dayKey: (m['dayKey'] ?? '') as String,
      dayStartMs: (m['dayStartMs'] ?? 0) as int,
      screenTimeMs: (m['screenTimeMs'] ?? 0) as int,
      browsingTimeMs: (m['browsingTimeMs'] ?? 0) as int,
      unlockCount: (m['unlockCount'] ?? 0) as int,
      totalLaunches: (m['totalLaunches'] ?? 0) as int,
      blocksTotal: (m['blocksTotal'] ?? 0) as int,
      notificationsBlocked: (m['notificationsBlocked'] ?? 0) as int,
    );
  }
}
