import 'package:flutter/services.dart';

/// Tiny facade over [HapticFeedback] so the UI can trigger feedback without
/// scattering platform calls everywhere, and so it can be muted/disabled in
/// one place if needed.
class Haptics {
  Haptics._();

  /// Light tap feedback for generic button presses.
  static Future<void> tap() => HapticFeedback.lightImpact();

  /// Selection-changed feedback (segmented controls, sliders, swipes).
  static Future<void> select() => HapticFeedback.selectionClick();

  /// Slightly heavier feedback for confirmations / purchases.
  static Future<void> confirm() => HapticFeedback.mediumImpact();

  /// Negative feedback for destructive / error actions.
  static Future<void> deny() => HapticFeedback.heavyImpact();
}
