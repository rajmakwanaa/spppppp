import 'package:flutter/services.dart';

/// Utility class for haptic feedback
/// Provides consistent haptic feedback across the app
class HapticUtils {
  /// Light impact - for navigation and subtle interactions
  static void light() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact - for standard button taps
  static void medium() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact - for important actions and celebrations
  static void heavy() {
    HapticFeedback.heavyImpact();
  }

  /// Selection click - for toggles and selections
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Vibrate - for errors or warnings
  static void vibrate() {
    HapticFeedback.vibrate();
  }
}
