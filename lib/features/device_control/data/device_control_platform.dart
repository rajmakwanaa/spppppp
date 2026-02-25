import 'dart:io';

import 'package:flutter/services.dart';

class DeviceControlPlatform {
  static const MethodChannel _ch = MethodChannel('studyspace/blocker');

  Future<bool> hasNotificationAccess() async {
    if (!Platform.isAndroid) return false;
    final v = await _ch.invokeMethod<bool>('hasNotificationAccess');
    return v ?? false;
  }

  Future<void> openNotificationAccessSettings() async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('openNotificationAccessSettings');
  }

  Future<bool> getNotificationBlockingEnabled() async {
    if (!Platform.isAndroid) return false;
    final v = await _ch.invokeMethod<bool>('getNotificationBlockingEnabled');
    return v ?? false;
  }

  Future<void> setNotificationBlockingEnabled(bool enabled) async {
    if (!Platform.isAndroid) return;
    await _ch.invokeMethod('setNotificationBlockingEnabled', {'enabled': enabled});
  }

  Future<int> getNotificationsBlockedToday() async {
    if (!Platform.isAndroid) return 0;
    final v = await _ch.invokeMethod<int>('getNotificationsBlockedToday');
    return v ?? 0;
  }
}
