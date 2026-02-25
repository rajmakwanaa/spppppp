import 'dart:io';

import 'package:flutter/services.dart';

class BlockerPlatform {
  static const MethodChannel _ch = MethodChannel('studyspace/blocker');

  static bool get isAndroid => Platform.isAndroid;

  Future<void> setBlockedApps(List<String> packages) async {
    if (!isAndroid) return;
    await _ch.invokeMethod('setBlockedApps', {'packages': packages});
  }

  Future<void> setBlockerEnabled(bool enabled) async {
    if (!isAndroid) return;
    await _ch.invokeMethod('setBlockerEnabled', {'enabled': enabled});
  }

  Future<bool> isAccessibilityEnabled() async {
    if (!isAndroid) return false;
    final ok = await _ch.invokeMethod<bool>('isAccessibilityEnabled');
    return ok ?? false;
  }

  Future<void> openAccessibilitySettings() async {
    if (!isAndroid) return;
    await _ch.invokeMethod('openAccessibilitySettings');
  }

  // -------- Advanced blocking (Android) --------

  Future<List<String>> getBlockedKeywords() async {
    if (!isAndroid) return const [];
    final v = await _ch.invokeMethod<List<dynamic>>('getBlockedKeywords');
    return (v ?? const []).whereType<String>().toList(growable: false);
  }

  Future<void> setBlockedKeywords(List<String> keywords) async {
    if (!isAndroid) return;
    await _ch.invokeMethod('setBlockedKeywords', {'keywords': keywords});
  }

  Future<List<String>> getBlockedDomains() async {
    if (!isAndroid) return const [];
    final v = await _ch.invokeMethod<List<dynamic>>('getBlockedDomains');
    return (v ?? const []).whereType<String>().toList(growable: false);
  }

  Future<void> setBlockedDomains(List<String> domains) async {
    if (!isAndroid) return;
    await _ch.invokeMethod('setBlockedDomains', {'domains': domains});
  }

  Future<bool> getShortsReelsEnabled() async {
    if (!isAndroid) return false;
    final v = await _ch.invokeMethod<bool>('getShortsReelsEnabled');
    return v ?? false;
  }

  Future<void> setShortsReelsEnabled(bool enabled) async {
    if (!isAndroid) return;
    await _ch.invokeMethod('setShortsReelsEnabled', {'enabled': enabled});
  }

  Future<Map<String, int>> getBlockCountsToday() async {
    if (!isAndroid) return const {};
    final v = await _ch.invokeMethod<Map<dynamic, dynamic>>('getBlockCountsToday');
    if (v == null) return const {};
    return v.map((k, val) => MapEntry(k.toString(), (val as int?) ?? 0));
  }
}
