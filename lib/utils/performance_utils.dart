import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/alphabet_data.dart';
import '../data/fruit_data.dart';

/// Utility class for performance optimizations
class PerformanceUtils {
  static const List<String> homeImagePaths = [
    'assets/images/app_icon.png',
    'assets/images/learn_and_play.png',
    'assets/images/alphabets.png',
    'assets/images/numbers.png',
    'assets/images/fruits.png',
    'assets/images/tracing.png',
    'assets/images/quiz.png',
    'assets/images/rewards.png',
    'assets/images/build_words.png',
    'assets/images/poems.png',
    'assets/images/mic.png',
    'assets/images/tictac.png',
    'assets/images/oddoneout.png',
    'assets/images/privacy_policy.png',
  ];

  static List<String> get lessonImagePaths => [
    ...alphabets.map((letter) => letter.imagePath),
    ...fruits.map((fruit) => fruit.imagePath),
    ...List.generate(50, (i) => 'assets/images/${i + 1}.png'),
  ];

  /// Precache home images first so the first navigations feel responsive.
  static Future<void> precacheHomeImages(BuildContext context) {
    return precacheImages(context, homeImagePaths);
  }

  /// Warm lesson images in the background after the app has opened.
  static Future<void> precacheLessonImages(BuildContext context) {
    return precacheImages(context, lessonImagePaths);
  }

  static Future<void> precacheImages(
    BuildContext context,
    Iterable<String> imagePaths,
  ) async {
    for (final path in imagePaths.toSet()) {
      if (!context.mounted) return;
      try {
        await precacheImage(AssetImage(path), context);
      } catch (e) {
        debugPrint('Could not precache $path: $e');
      }
    }
  }

  /// Kept for existing callers.
  static Future<void> precacheAppImages(BuildContext context) async {
    await precacheImages(context, [
      'assets/images/alphabets.png',
      'assets/images/numbers.png',
      'assets/images/fruits.png',
      'assets/images/tracing.png',
      'assets/images/quiz.png',
      'assets/images/rewards.png',
      'assets/images/build_words.png',
      'assets/images/poems.png',
      'assets/images/mic.png',
      'assets/images/learn_and_play.png',
      ...lessonImagePaths,
    ]);
  }

  /// Check if asset exists (optional validation)
  static Future<bool> assetExists(String path) async {
    try {
      await rootBundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Optimized RepaintBoundary wrapper widget
class OptimizedRepaintBoundary extends StatelessWidget {
  final Widget child;

  const OptimizedRepaintBoundary({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: child);
  }
}
