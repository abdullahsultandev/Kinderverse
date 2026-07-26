import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final AnimationController? controller;

  /// If [controller] is null, this widget creates and manages its own controller.
  const AnimatedBackground({super.key, required this.child, this.controller});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _ownsController = false;
    } else {
      _controller = AnimationController(
        duration: const Duration(seconds: 20),
        vsync: this,
      )..repeat();
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Wrap animated background in RepaintBoundary to isolate repaints
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink.shade100, Colors.blue.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    _movingCircle(
                      100,
                      -50 + 30 * sin(2 * pi * t),
                      -30 + 20 * cos(2 * pi * t),
                      Colors.purpleAccent.withValues(alpha: 0.3),
                    ),
                    _movingCircle(
                      180,
                      100 + 40 * cos(2 * pi * t),
                      size.width - 180 + 20 * sin(2 * pi * t),
                      Colors.yellow.withValues(alpha: 0.3),
                    ),
                    _movingCircle(
                      200,
                      size.height - 120 + 20 * cos(2 * pi * t),
                      -20 + 20 * sin(2 * pi * t),
                      Colors.lightGreen.withValues(alpha: 0.3),
                    ),
                    _movingCircle(
                      100,
                      size.height - 180 + 30 * sin(2 * pi * t),
                      size.width - 120 + 15 * cos(2 * pi * t),
                      Colors.orangeAccent.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }

  Widget _movingCircle(double diameter, double top, double left, Color color) {
    return Positioned(
      top: top,
      left: left,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
