import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'achievement.dart';
import 'achievements_list.dart';

class AchievementsRepository {
  static const _key = 'achievements_data';
  final AnalyticsService _analytics;
  final NotificationService _notifications;

  AchievementsRepository(this._analytics, this._notifications);

  Future<List<Achievement>> getAchievements(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_key}_$userId';
    final jsonString = prefs.getString(key);

    if (jsonString == null) {
      return AchievementsList.all;
    }

    try {
      final Map<String, dynamic> data = json.decode(jsonString);
      return AchievementsList.all.map((template) {
        final savedData = data[template.id] as Map<String, dynamic>?;
        if (savedData != null) {
          return Achievement.fromJson(savedData, template);
        }
        return template;
      }).toList();
    } catch (e) {
      return AchievementsList.all;
    }
  }

  Future<void> saveAchievements(
      String userId, List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_key}_$userId';

    final Map<String, dynamic> data = {};
    for (final achievement in achievements) {
      data[achievement.id] = achievement.toJson();
    }

    await prefs.setString(key, json.encode(data));
  }

  Future<void> unlockAchievement(String userId, String achievementId) async {
    final achievements = await getAchievements(userId);
    final index = achievements.indexWhere((a) => a.id == achievementId);

    if (index != -1 && !achievements[index].unlocked) {
      final achievement = achievements[index];
      achievements[index] = achievement.copyWith(
        unlocked: true,
        unlockedAt: DateTime.now(),
        currentValue: achievement.targetValue,
      );
      await saveAchievements(userId, achievements);

      // 🔥 Log achievement unlock
      await _analytics.logAchievementUnlocked(
        achievementId: achievement.id,
        achievementName: achievement.title,
      );

      // 🔔 Show notification
      await _notifications.showAchievement(
        title: achievement.title,
        description: achievement.description,
      );
    }
  }

  Future<void> updateProgress(
      String userId, String achievementId, int value) async {
    final achievements = await getAchievements(userId);
    final index = achievements.indexWhere((a) => a.id == achievementId);

    if (index != -1) {
      final current = achievements[index];
      final newValue = value.clamp(0, current.targetValue);
      final shouldUnlock = newValue >= current.targetValue && !current.unlocked;

      achievements[index] = current.copyWith(
        currentValue: newValue,
        unlocked: shouldUnlock ? true : current.unlocked,
        unlockedAt: shouldUnlock ? DateTime.now() : current.unlockedAt,
      );
      await saveAchievements(userId, achievements);

      // If unlocked, trigger notification
      if (shouldUnlock) {
        await _analytics.logAchievementUnlocked(
          achievementId: current.id,
          achievementName: current.title,
        );
        await _notifications.showAchievement(
          title: current.title,
          description: current.description,
        );
      }
    }
  }

  Future<void> incrementProgress(
      String userId, String achievementId, int increment) async {
    final achievements = await getAchievements(userId);
    final index = achievements.indexWhere((a) => a.id == achievementId);

    if (index != -1) {
      final current = achievements[index];
      final newValue =
          (current.currentValue + increment).clamp(0, current.targetValue);
      final shouldUnlock = newValue >= current.targetValue && !current.unlocked;

      achievements[index] = current.copyWith(
        currentValue: newValue,
        unlocked: shouldUnlock ? true : current.unlocked,
        unlockedAt: shouldUnlock ? DateTime.now() : current.unlockedAt,
      );
      await saveAchievements(userId, achievements);

      // If unlocked, trigger notification
      if (shouldUnlock) {
        await _analytics.logAchievementUnlocked(
          achievementId: current.id,
          achievementName: current.title,
        );
        await _notifications.showAchievement(
          title: current.title,
          description: current.description,
        );
      }
    }
  }
}
