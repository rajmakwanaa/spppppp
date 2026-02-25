import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_control_platform.dart';

final deviceControlPlatformProvider = Provider<DeviceControlPlatform>(
  (ref) => DeviceControlPlatform(),
);

final notificationAccessProvider = FutureProvider<bool>((ref) async {
  if (!Platform.isAndroid) return false;
  return ref.watch(deviceControlPlatformProvider).hasNotificationAccess();
});

final notificationBlockingEnabledProvider = FutureProvider<bool>((ref) async {
  if (!Platform.isAndroid) return false;
  return ref.watch(deviceControlPlatformProvider).getNotificationBlockingEnabled();
});

final notificationsBlockedTodayProvider = FutureProvider<int>((ref) async {
  if (!Platform.isAndroid) return 0;
  return ref.watch(deviceControlPlatformProvider).getNotificationsBlockedToday();
});
