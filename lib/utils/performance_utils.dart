import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Utility class for performance optimizations
class PerformanceUtils {
  /// Precache all app images to prevent loading delays
  static Future<void> precacheAppImages(BuildContext context) async {
    final imagePaths = [
      // Home screen tiles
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

      // Alphabets (a-z)
      ...List.generate(
        26,
        (i) => 'assets/images/${String.fromCharCode(97 + i)}.png',
      ),

      // Numbers (0-10)
      ...List.generate(11, (i) => 'assets/images/$i.png'),
    ];

    // Precache all images in parallel for faster loading
    await Future.wait(
      imagePaths.map((path) => precacheImage(AssetImage(path), context)),
    );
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
