import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';

/// Secure storage service for sensitive data
class StorageService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  SharedPreferences? _prefs;

  /// Initialize storage
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    Logger.success('Storage service initialized');
  }

  // ==================== SECURE STORAGE (for sensitive data) ====================

  /// Save secure string
  Future<void> saveSecure(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  /// Get secure string
  Future<String?> getSecure(String key) async {
    return await _secureStorage.read(key: key);
  }

  /// Delete secure value
  Future<void> deleteSecure(String key) async {
    await _secureStorage.delete(key: key);
  }

  /// Clear all secure storage
  Future<void> clearSecure() async {
    await _secureStorage.deleteAll();
  }

  // ==================== REGULAR STORAGE (for non-sensitive data) ====================

  /// Save string
  Future<bool> saveString(String key, String value) async {
    return await _prefs!.setString(key, value);
  }

  /// Get string
  String? getString(String key) {
    return _prefs!.getString(key);
  }

  /// Save int
  Future<bool> saveInt(String key, int value) async {
    return await _prefs!.setInt(key, value);
  }

  /// Get int
  int? getInt(String key) {
    return _prefs!.getInt(key);
  }

  /// Save bool
  Future<bool> saveBool(String key, bool value) async {
    return await _prefs!.setBool(key, value);
  }

  /// Get bool
  bool? getBool(String key) {
    return _prefs!.getBool(key);
  }

  /// Save double
  Future<bool> saveDouble(String key, double value) async {
    return await _prefs!.setDouble(key, value);
  }

  /// Get double
  double? getDouble(String key) {
    return _prefs!.getDouble(key);
  }

  /// Save list of strings
  Future<bool> saveStringList(String key, List<String> value) async {
    return await _prefs!.setStringList(key, value);
  }

  /// Get list of strings
  List<String>? getStringList(String key) {
    return _prefs!.getStringList(key);
  }

  /// Save JSON object
  Future<bool> saveJson(String key, Map<String, dynamic> value) async {
    final jsonString = jsonEncode(value);
    return await _prefs!.setString(key, jsonString);
  }

  /// Get JSON object
  Map<String, dynamic>? getJson(String key) {
    final jsonString = _prefs!.getString(key);
    if (jsonString == null) return null;
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  /// Delete key
  Future<bool> delete(String key) async {
    return await _prefs!.remove(key);
  }

  /// Clear all storage
  Future<bool> clear() async {
    return await _prefs!.clear();
  }

  /// Check if key exists
  bool containsKey(String key) {
    return _prefs!.containsKey(key);
  }

  /// Get all keys
  Set<String> getAllKeys() {
    return _prefs!.getKeys();
  }

  // ==================== COMMON KEYS ====================

  // Auth
  static const String keyAuthToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';

  // Onboarding
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyFirstLaunch = 'first_launch';

  // Settings
  static const String keyThemeMode = 'theme_mode';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keySoundsEnabled = 'sounds_enabled';
  static const String keyHapticsEnabled = 'haptics_enabled';

  // Focus
  static const String keyDefaultFocusDuration = 'default_focus_duration';
  static const String keyLastFocusTemplate = 'last_focus_template';

  // Goals
  static const String keyDailyGoalMinutes = 'daily_goal_minutes';
  static const String keyCurrentStreak = 'current_streak';
  static const String keyLongestStreak = 'longest_streak';

  // Stats
  static const String keyTotalFocusMinutes = 'total_focus_minutes';
  static const String keyTotalSessions = 'total_sessions';

  // FCM
  static const String keyFcmToken = 'fcm_token';

  // ==================== HELPER METHODS ====================

  /// Save auth token securely
  Future<void> saveAuthToken(String token) async {
    await saveSecure(keyAuthToken, token);
  }

  /// Get auth token
  Future<String?> getAuthToken() async {
    return await getSecure(keyAuthToken);
  }

  /// Clear auth data
  Future<void> clearAuthData() async {
    await deleteSecure(keyAuthToken);
    await deleteSecure(keyRefreshToken);
    await delete(keyUserId);
    await delete(keyUserEmail);
  }

  /// Check if user is onboarded
  bool isOnboarded() {
    return getBool(keyOnboardingCompleted) ?? false;
  }

  /// Mark onboarding as completed
  Future<void> completeOnboarding() async {
    await saveBool(keyOnboardingCompleted, true);
  }

  /// Check if first launch
  bool isFirstLaunch() {
    final isFirst = getBool(keyFirstLaunch) ?? true;
    if (isFirst) {
      saveBool(keyFirstLaunch, false);
    }
    return isFirst;
  }
}

/// Provider for storage service
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// Provider for initialized storage service
final initializedStorageProvider = FutureProvider<StorageService>((ref) async {
  final storage = ref.read(storageServiceProvider);
  await storage.initialize();
  return storage;
});
