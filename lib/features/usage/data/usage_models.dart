class AppUsage {
  final String packageName;
  final int timeMs;
  final int launches;
  final int firstTimeStamp;
  final int lastTimeUsed;

  const AppUsage({
    required this.packageName,
    required this.timeMs,
    required this.launches,
    this.firstTimeStamp = 0,
    this.lastTimeUsed = 0,
  });

  static AppUsage fromMap(Map<dynamic, dynamic> m) {
    return AppUsage(
      packageName: (m['package'] ?? '') as String,
      timeMs: (m['timeMs'] ?? 0) as int,
      launches: (m['launches'] ?? 0) as int,
      firstTimeStamp: (m['firstTimeStamp'] ?? 0) as int,
      lastTimeUsed: (m['lastTimeUsed'] ?? 0) as int,
    );
  }
}

class UsageSegment {
  final String packageName;
  final int startMs;
  final int endMs;

  const UsageSegment({
    required this.packageName,
    required this.startMs,
    required this.endMs,
  });

  int get durationMs => (endMs - startMs).clamp(0, 1 << 31);

  static UsageSegment fromMap(Map<dynamic, dynamic> m) {
    return UsageSegment(
      packageName: (m['package'] ?? '') as String,
      startMs: (m['startMs'] ?? 0) as int,
      endMs: (m['endMs'] ?? 0) as int,
    );
  }
}

class DomainUsage {
  final String domain;
  final int timeMs;

  const DomainUsage({required this.domain, required this.timeMs});

  static DomainUsage fromMap(Map<dynamic, dynamic> m) {
    return DomainUsage(
      domain: (m['domain'] ?? '') as String,
      timeMs: (m['timeMs'] ?? 0) as int,
    );
  }
}

class DomainSegment {
  final String domain;
  final int startMs;
  final int endMs;

  const DomainSegment({
    required this.domain,
    required this.startMs,
    required this.endMs,
  });

  int get durationMs => (endMs - startMs).clamp(0, 1 << 31);

  static DomainSegment fromMap(Map<dynamic, dynamic> m) {
    return DomainSegment(
      domain: (m['domain'] ?? '') as String,
      startMs: (m['startMs'] ?? 0) as int,
      endMs: (m['endMs'] ?? 0) as int,
    );
  }
}

class TodayUsage {
  final int dayStartMs;
  final int dayEndMs;
  final int screenTimeMs;
  final int browsingTimeMs;
  final int unlockCount;
  final int totalLaunches;
  final List<AppUsage> apps;
  final List<UsageSegment> timeline;
  final List<DomainUsage> domains;
  final List<DomainSegment> domainTimeline;

  const TodayUsage({
    required this.dayStartMs,
    required this.dayEndMs,
    required this.screenTimeMs,
    required this.browsingTimeMs,
    required this.unlockCount,
    required this.totalLaunches,
    required this.apps,
    required this.timeline,
    required this.domains,
    required this.domainTimeline,
  });

  static TodayUsage fromMap(Map<dynamic, dynamic> m) {
    final appsRaw = (m['apps'] as List?) ?? const [];
    final timelineRaw = (m['timeline'] as List?) ?? const [];
    final domainsRaw = (m['domains'] as List?) ?? const [];
    final domainTimelineRaw = (m['domainTimeline'] as List?) ?? const [];

    return TodayUsage(
      dayStartMs: (m['dayStartMs'] ?? 0) as int,
      dayEndMs: (m['dayEndMs'] ?? 0) as int,
      screenTimeMs: (m['screenTimeMs'] ?? 0) as int,
      browsingTimeMs: (m['browsingTimeMs'] ?? 0) as int,
      unlockCount: (m['unlockCount'] ?? 0) as int,
      totalLaunches: (m['totalLaunches'] ?? 0) as int,
      apps: appsRaw
          .whereType<Map>()
          .map((e) => AppUsage.fromMap(e))
          .toList(growable: false),
      timeline: timelineRaw
          .whereType<Map>()
          .map((e) => UsageSegment.fromMap(e))
          .toList(growable: false),
      domains: domainsRaw
          .whereType<Map>()
          .map((e) => DomainUsage.fromMap(e))
          .toList(growable: false),
      domainTimeline: domainTimelineRaw
          .whereType<Map>()
          .map((e) => DomainSegment.fromMap(e))
          .toList(growable: false),
    );
  }
}
