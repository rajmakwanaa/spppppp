import 'package:shared_preferences/shared_preferences.dart';

class OnboardingRepo {
  static const _keyPrefix = 'onboarding_completed_';

  // Check if onboarding is completed for a specific user
  Future<bool> isCompleted(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyPrefix$userId') ?? false;
  }

  // Mark onboarding as completed for a specific user
  Future<void> markCompleted(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyPrefix$userId', true);
  }

  // Reset onboarding for a specific user
  Future<void> reset(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$userId');
  }

  // Legacy method for backward compatibility (uses device-level flag)
  Future<bool> isCompletedLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_completed') ?? false;
  }
}
