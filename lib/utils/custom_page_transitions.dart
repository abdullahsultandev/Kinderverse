import 'package:flutter/material.dart';

/// Custom page route with smooth slide and fade transition
class SlidePageRoute extends PageRouteBuilder {
  final Widget page;

  SlidePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOut;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          var fadeTween = Tween<double>(begin: 0.0, end: 1.0);
          var fadeAnimation = animation.drive(fadeTween);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      );
}

/// Custom page route with scale and fade transition
class ScalePageRoute extends PageRouteBuilder {
  final Widget page;

  ScalePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const curve = Curves.easeOut;

          var scaleTween = Tween<double>(
            begin: 0.92,
            end: 1.0,
          ).chain(CurveTween(curve: curve));
          var scaleAnimation = animation.drive(scaleTween);

          var fadeTween = Tween<double>(begin: 0.0, end: 1.0);
          var fadeAnimation = animation.drive(fadeTween);

          return ScaleTransition(
            scale: scaleAnimation,
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
      );
}

/// Fade page route for subtle transitions
class FadePageRoute extends PageRouteBuilder {
  final Widget page;

  FadePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );
          return FadeTransition(opacity: fadeAnimation, child: child);
        },
      );
}

/// Helper methods for navigation with custom transitions
class NavigationHelper {
  /// Navigate with slide transition
  static Future<T?> slideToPage<T>(BuildContext context, Widget page) {
    return Navigator.push(context, SlidePageRoute(page: page) as Route<T>);
  }

  /// Navigate with scale transition
  static Future<T?> scaleToPage<T>(BuildContext context, Widget page) {
    return Navigator.push(context, ScalePageRoute(page: page) as Route<T>);
  }

  /// Navigate with fade transition
  static Future<T?> fadeToPage<T>(BuildContext context, Widget page) {
    return Navigator.push(context, FadePageRoute(page: page) as Route<T>);
  }

  /// Replace with slide transition
  static Future<T?> slideReplacePage<T>(BuildContext context, Widget page) {
    return Navigator.pushReplacement(
      context,
      SlidePageRoute(page: page) as Route<T>,
    );
  }
}
