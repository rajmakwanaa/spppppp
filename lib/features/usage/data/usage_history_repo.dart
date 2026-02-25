import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'usage_history_models.dart';
import 'usage_models.dart';

class UsageHistoryRepo {
  static const _kPrefix = 'usage_day_';
  static const _kHistoryEnabled = 'usage_history_enabled';
  static const _kCloudSyncEnabled = 'usage_cloud_sync_enabled';

  Future<bool> isHistoryEnabled() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kHistoryEnabled) ?? true;
  }

  Future<void> setHistoryEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kHistoryEnabled, enabled);
  }

  Future<bool> isCloudSyncEnabled() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kCloudSyncEnabled) ?? false;
  }

  Future<void> setCloudSyncEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kCloudSyncEnabled, enabled);
  }

  static String dayKeyFromMs(int dayStartMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(dayStartMs);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y$m$dd';
  }

  String _key(String dayKey) => '$_kPrefix$dayKey';

  Future<DailyUsageSummary?> getSummary(String dayKey) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key(dayKey));
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return DailyUsageSummary.fromMap(m);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSummary(DailyUsageSummary s) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key(s.dayKey), jsonEncode(s.toMap()));

    // Optional cloud sync
    final cloud = await isCloudSyncEnabled();
    if (!cloud) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('usageDaily')
        .doc(s.dayKey)
        .set(s.toMap(), SetOptions(merge: true));
  }

  /// Convert platform usage response into a daily summary and save it.
  Future<void> upsertFromUsage(
    TodayUsage u, {
    int? blocksTotal,
    int? notificationsBlocked,
  }) async {
    if (!await isHistoryEnabled()) return;
    final dayKey = dayKeyFromMs(u.dayStartMs);
    final summary = DailyUsageSummary(
      dayKey: dayKey,
      dayStartMs: u.dayStartMs,
      screenTimeMs: u.screenTimeMs,
      browsingTimeMs: u.browsingTimeMs,
      unlockCount: u.unlockCount,
      totalLaunches: u.totalLaunches,
      blocksTotal: blocksTotal ?? 0,
      notificationsBlocked: notificationsBlocked ?? 0,
    );
    await saveSummary(summary);
  }

  /// Get summaries for last [days] (including today). Missing days are skipped.
  Future<List<DailyUsageSummary>> getLastDays(int days) async {
    final out = <DailyUsageSummary>[];
    final now = DateTime.now();
    for (int i = 0; i < days; i++) {
      final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayKey = dayKeyFromMs(d.millisecondsSinceEpoch);
      final s = await getSummary(dayKey);
      if (s != null) out.add(s);
    }
    out.sort((a, b) => a.dayStartMs.compareTo(b.dayStartMs));
    return out;
  }

  Future<void> clearLocalHistory() async {
    final sp = await SharedPreferences.getInstance();
    final keys = sp.getKeys().where((k) => k.startsWith(_kPrefix)).toList();
    for (final k in keys) {
      await sp.remove(k);
    }
  }
}
