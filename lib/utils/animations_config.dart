import 'package:flutter/animation.dart';

/// Premium animation configurations for consistent app-wide animations
class AnimationsConfig {
  // Animation Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration celebration = Duration(milliseconds: 800);

  // Premium Curves
  static const Curve bounceIn = Curves.easeOutBack;
  static const Curve elastic = Curves.elasticOut;
  static const Curve spring = Curves.easeOutCubic;
  static const Curve smooth = Curves.easeInOutCubic;
  static const Curve decelerate = Curves.decelerate;

  // Scale values
  static const double buttonPressScale = 0.95;
  static const double bubbleHoverScale = 1.15;
  static const double tileHoverScale = 1.05;

  // Delays for staggered animations
  static const Duration staggerDelay = Duration(milliseconds: 50);
  static const Duration entranceDelay = Duration(milliseconds: 100);

  // Page transition durations
  static const Duration pageTransition = Duration(milliseconds: 350);
}

/// Premium color configurations for consistent design
class PremiumColors {
  // Gradient definitions
  static const List<double> gradientStops = [0.0, 1.0];

  // Shadow opacity levels
  static const double shadowLight = 0.1;
  static const double shadowMedium = 0.2;
  static const double shadowHeavy = 0.3;

  // Overlay opacity levels
  static const double overlayLight = 0.05;
  static const double overlayMedium = 0.15;
  static const double overlayHeavy = 0.25;
}
