import 'package:flutter/material.dart';
import '../services/haptic_service.dart';

class BubbleLetter extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const BubbleLetter({super.key, required this.child, required this.onTap});

  @override
  State<BubbleLetter> createState() => _BubbleLetterState();
}

class _BubbleLetterState extends State<BubbleLetter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _offsetY;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200), // Smooth and quick animation
    );
    _offsetY = Tween(begin: 0.0, end: -10.0)
      .chain(
        CurveTween(curve: Curves.easeInOut),
      ) // Smooth easeInOut curve for natural motion
      .animate(_controller)..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Smoothly return to original position
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _controller.forward();
        HapticService.light(); // Add haptic feedback
        widget.onTap();
      },
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _offsetY,
          builder:
              (_, child) => Transform.translate(
                offset: Offset(0, _offsetY.value),
                child: child,
              ),
          child: widget.child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
