import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_info_repo.dart';
import 'usage_history_models.dart';
import 'usage_history_repo.dart';
import 'usage_models.dart';
import 'usage_platform.dart';

final usagePlatformProvider = Provider<UsagePlatform>((ref) => UsagePlatform());

final appInfoRepoProvider = Provider<AppInfoRepo>((ref) => AppInfoRepo());

final appInfoProvider = FutureProvider.family<AppInfo, String>((ref, pkg) async {
  return ref.watch(appInfoRepoProvider).get(pkg);
});

final usageHistoryRepoProvider = Provider<UsageHistoryRepo>((ref) => UsageHistoryRepo());

final usageHistoryEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(usageHistoryRepoProvider).isHistoryEnabled();
});

final usageCloudSyncEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(usageHistoryRepoProvider).isCloudSyncEnabled();
});

final hasUsageAccessProvider = FutureProvider<bool>((ref) async {
  if (!Platform.isAndroid) return false;
  return ref.watch(usagePlatformProvider).hasUsageAccess();
});

/// Returns null if not Android or usage access not granted.
final todayUsageProvider = FutureProvider<TodayUsage?>((ref) async {
  if (!Platform.isAndroid) return null;
  final has = await ref.watch(hasUsageAccessProvider.future);
  if (!has) return null;
  final usage = await ref.watch(usagePlatformProvider).getTodayUsage();
  if (usage != null) {
    // Save a lightweight daily summary for weekly/monthly insights.
    // (Block counts & notification counts are stored separately; best-effort here.)
    await ref
        .watch(usageHistoryRepoProvider)
        .upsertFromUsage(usage, blocksTotal: 0, notificationsBlocked: 0);
  }
  return usage;
});

/// Usage for a specific day (00:00 local time) in millis.
final usageForDayProvider = FutureProvider.family<TodayUsage?, int>((ref, dayStartMs) async {
  if (!Platform.isAndroid) return null;
  final has = await ref.watch(hasUsageAccessProvider.future);
  if (!has) return null;
  final u = await ref.watch(usagePlatformProvider).getUsageForDay(dayStartMs);
  if (u != null) {
    await ref.watch(usageHistoryRepoProvider).upsertFromUsage(u, blocksTotal: 0, notificationsBlocked: 0);
  }
  return u;
});

/// Loads local summaries for last [days] and backfills missing days (Android) using UsageStats.
final usageHistoryProvider = FutureProvider.family<List<DailyUsageSummary>, int>((ref, days) async {
  final repo = ref.watch(usageHistoryRepoProvider);

  if (!Platform.isAndroid) {
    return repo.getLastDays(days);
  }

  final enabled = await repo.isHistoryEnabled();
  if (!enabled) return const [];

  final has = await ref.watch(hasUsageAccessProvider.future);
  if (has) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);

    // Best-effort backfill for missing days.
    for (int i = 0; i < days; i++) {
      final d = base.subtract(Duration(days: i));
      final startMs = d.millisecondsSinceEpoch;
      final dayKey = UsageHistoryRepo.dayKeyFromMs(startMs);
      final existing = await repo.getSummary(dayKey);
      if (existing != null) continue;

      final u = await ref.watch(usagePlatformProvider).getUsageForDay(startMs);
      if (u != null) {
        await repo.upsertFromUsage(u, blocksTotal: 0, notificationsBlocked: 0);
      }
    }
  }

  return repo.getLastDays(days);
});

