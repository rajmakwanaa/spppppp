import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_settings.dart';

class NotificationsRepository {
  static const _settingsKey = 'notification_settings';

  Future<NotificationSettings> getSettings(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_settingsKey}_$userId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) {
      return const NotificationSettings();
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return NotificationSettings.fromJson(json);
    } catch (e) {
      return const NotificationSettings();
    }
  }

  Future<void> saveSettings(
      String userId, NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_settingsKey}_$userId';
    await prefs.setString(key, jsonEncode(settings.toJson()));
  }

  Future<void> updateSetting(
    String userId,
    NotificationSettings Function(NotificationSettings) update,
  ) async {
    final current = await getSettings(userId);
    final updated = update(current);
    await saveSettings(userId, updated);
  }

  // Helper methods for specific settings
  Future<void> setDailyReminders(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(dailyReminders: enabled));
  }

  Future<void> setDailyReminderTime(String userId, String time) async {
    await updateSetting(userId, (s) => s.copyWith(dailyReminderTime: time));
  }

  Future<void> setStreakProtection(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(streakProtection: enabled));
  }

  Future<void> setGoalReminders(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(goalReminders: enabled));
  }

  Future<void> setGoalCompleted(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(goalCompleted: enabled));
  }

  Future<void> setBreakReminders(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(breakReminders: enabled));
  }

  Future<void> setMotivational(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(motivational: enabled));
  }

  Future<void> setAchievementUnlocked(String userId, bool enabled) async {
    await updateSetting(
        userId, (s) => s.copyWith(achievementUnlocked: enabled));
  }

  Future<void> setWeeklyReport(String userId, bool enabled) async {
    await updateSetting(userId, (s) => s.copyWith(weeklyReport: enabled));
  }

  Future<void> setWeeklyReportDay(String userId, String day) async {
    await updateSetting(userId, (s) => s.copyWith(weeklyReportDay: day));
  }
}
