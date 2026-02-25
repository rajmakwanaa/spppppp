import 'package:flutter/services.dart';

class FocusLockManager {
  static const _channel = MethodChannel('studyspace/blocker');

  static Future<bool> canDrawOverlays() async {
    try {
      final result = await _channel.invokeMethod<bool>('canDrawOverlays');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod('openOverlaySettings');
    } catch (e) {
      // Silently fail
    }
  }

  static Future<void> startFocusLock(String timeRemaining) async {
    try {
      await _channel.invokeMethod('startFocusLock', {'time': timeRemaining});
    } catch (e) {
      // Silently fail
    }
  }

  static Future<void> updateFocusLockTime(String timeRemaining) async {
    try {
      await _channel
          .invokeMethod('updateFocusLockTime', {'time': timeRemaining});
    } catch (e) {
      // Silently fail
    }
  }

  static Future<void> stopFocusLock() async {
    try {
      await _channel.invokeMethod('stopFocusLock');
    } catch (e) {
      // Silently fail
    }
  }

  static Future<bool> isFocusLockRunning() async {
    try {
      final result = await _channel.invokeMethod<bool>('isFocusLockRunning');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }
}
