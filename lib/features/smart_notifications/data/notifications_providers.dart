import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/providers.dart';
import 'notification_settings.dart';
import 'notifications_repo.dart';

final notificationsRepoProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository();
});

final notificationSettingsProvider =
    FutureProvider<NotificationSettings>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const NotificationSettings();

  final repo = ref.watch(notificationsRepoProvider);
  return await repo.getSettings(user.uid);
});

// Individual setting providers for easier access
final dailyRemindersEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.dailyReminders ?? true;
});

final streakProtectionEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.streakProtection ??
      true;
});

final goalRemindersEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.goalReminders ?? true;
});

final goalCompletedEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.goalCompleted ?? true;
});

final breakRemindersEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.breakReminders ?? true;
});

final motivationalEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.motivational ?? false;
});

final achievementUnlockedEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.achievementUnlocked ??
      true;
});

final weeklyReportEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationSettingsProvider).value?.weeklyReport ?? true;
});
