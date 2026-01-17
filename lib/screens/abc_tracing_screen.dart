import 'package:flutter/material.dart';
import '../widgets/animated_background.dart';

class ABCTracingScreen extends StatefulWidget {
  const ABCTracingScreen({super.key});

  @override
  State<ABCTracingScreen> createState() => _ABCTracingScreenState();
}

class _ABCTracingScreenState extends State<ABCTracingScreen> {
  List<Offset?> points = [];
  int currentIndex = 0;
  final List<String> letters = List.generate(
    26,
    (i) => String.fromCharCode(65 + i),
  );

  void nextLetter() {
    setState(() {
      points.clear();
      currentIndex = (currentIndex + 1) % letters.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final currentLetter = letters[currentIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.deepPurple,
                          size: 28,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        '✏️ Trace Letters',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // tracing card
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha((0.9 * 255).round()),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurpleAccent.withAlpha(
                              (0.2 * 255).round(),
                            ),
                            blurRadius: 12,
                            offset: const Offset(4, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // faded letter
                          Center(
                            child: Text(
                              currentLetter,
                              style: TextStyle(
                                fontSize: size.width * 0.7,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.withAlpha(
                                  (0.3 * 255).round(),
                                ),
                              ),
                            ),
                          ),
                          // drawing layer
                          GestureDetector(
                            onPanUpdate:
                                (details) => setState(
                                  () => points.add(details.localPosition),
                                ),
                            onPanEnd: (_) => points.add(null),
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: TracingPainter(points),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // erase + next buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    // Erase button (left)
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          label: const Text(
                            'Erase',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () => setState(() => points.clear()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.deepPurple,
                            elevation: 4,
                            shadowColor: Colors.deepPurple.withAlpha(
                              (0.2 * 255).round(),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(
                                color: Colors.deepPurple,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Next button (right)
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.arrow_forward, size: 20),
                          label: const Text(
                            'Next',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: nextLetter,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.deepPurple,
                            elevation: 4,
                            shadowColor: Colors.deepPurple.withAlpha(
                              (0.2 * 255).round(),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: const BorderSide(
                                color: Colors.deepPurple,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TracingPainter extends CustomPainter {
  final List<Offset?> points;
  TracingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.deepPurple
          ..strokeWidth = 8.0
          ..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter old) => true;
}
