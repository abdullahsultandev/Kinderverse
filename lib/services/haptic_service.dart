import 'package:flutter/services.dart';

/// Centralized haptic feedback service for premium feel
class HapticService {
  /// Light haptic feedback for subtle interactions like button taps
  static Future<void> light() async {
    await HapticFeedback.lightImpact();
  }

  /// Medium haptic feedback for standard interactions like tile selection
  static Future<void> medium() async {
    await HapticFeedback.mediumImpact();
  }

  /// Heavy haptic feedback for important actions
  static Future<void> heavy() async {
    await HapticFeedback.heavyImpact();
  }

  /// Success pattern - double pulse for positive feedback
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.mediumImpact();
  }

  /// Error pattern - triple short pulses for negative feedback
  static Future<void> error() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 50));
    await HapticFeedback.lightImpact();
  }

  /// Selection changed feedback
  static Future<void> selection() async {
    await HapticFeedback.selectionClick();
  }

  /// Vibrate for celebrations
  static Future<void> celebration() async {
    await heavy();
    await Future.delayed(const Duration(milliseconds: 150));
    await medium();
    await Future.delayed(const Duration(milliseconds: 100));
    await light();
  }
}
