import 'dart:io';

import 'package:flutter/services.dart';

import 'usage_models.dart';

class UsagePlatform {
  static const MethodChannel _ch = MethodChannel('studyspace/blocker');

  Future<bool> hasUsageAccess() async {
    if (!Platform.isAndroid) return false;
    final v = await _ch.invokeMethod<bool>('hasUsageAccess');
    return v ?? false;
  }

  Future<void> openUsageAccessSettings() async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('openUsageAccessSettings');
  }

  Future<TodayUsage?> getTodayUsage() async {
    if (!Platform.isAndroid) return null;

    final raw = await _ch.invokeMethod<dynamic>('getTodayUsage');
    if (raw is Map) {
      return TodayUsage.fromMap(raw);
    }
    return null;
  }

  /// Returns usage stats for a day start (00:00) in local time.
  Future<TodayUsage?> getUsageForDay(int dayStartMs) async {
    if (!Platform.isAndroid) return null;
    final raw = await _ch.invokeMethod<dynamic>('getUsageForDay', {
      'dayStartMs': dayStartMs,
    });
    if (raw is Map) {
      return TodayUsage.fromMap(raw);
    }
    return null;
  }
}
