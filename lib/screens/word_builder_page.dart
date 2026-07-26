import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../widgets/animated_background.dart';
import '../widgets/bubble_letter.dart';
import '../providers/audio_provider.dart';
import '../data/word_builder_data.dart';

class WordGameScreen extends StatefulWidget {
  const WordGameScreen({super.key});

  @override
  State<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends State<WordGameScreen>
    with TickerProviderStateMixin {
  late final ConfettiController _confettiController;
  late final Ticker _ticker;

  final List<Map<String, String>> words = wordBuilderWords;

  late List<Map<String, String>> selectedWords;
  int currentIndex = 0;
  late List<String?> currentAnswer;
  late List<String> choices;
  List<int> usedLetterIndices = [];
  List<GlobalKey<_ShakeableTileState>> _tileKeys = [];
  List<Offset> floatingPositions = [];
  List<Offset> floatingVelocities = [];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
    _ticker = createTicker(_updateFloatingTiles)..start();
    _selectRandomWords();
    _setupWord();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _selectRandomWords() {
    final random = Random();
    final validWords =
        words.where((word) => word['word']!.length <= 5).toList();
    final shuffled = List<Map<String, String>>.from(validWords)
      ..shuffle(random);
    selectedWords = shuffled.take(10).toList();
    currentIndex = 0;
  }

  void _setupWord() {
    final word = selectedWords[currentIndex]['word'] as String;
    currentAnswer = List<String?>.filled(word.length, null);
    choices = List.from(word.split(''))..shuffle();
    usedLetterIndices.clear();
    _tileKeys = List.generate(choices.length, (_) => GlobalKey());

    final random = Random();
    floatingPositions = List.generate(choices.length, (_) {
      return Offset(
        random.nextDouble() * 300 + 20,
        random.nextDouble() * 500 + 200,
      );
    });
    floatingVelocities = List.generate(choices.length, (_) {
      return Offset(
        (random.nextDouble() * 2 - 1) * 0.5,
        (random.nextDouble() * 2 - 1) * 0.5,
      );
    });

    setState(() {});
  }

  void _updateFloatingTiles(Duration _) {
    final size = MediaQuery.of(context).size;
    const tileSize = 69.0;

    setState(() {
      for (var i = 0; i < floatingPositions.length; i++) {
        var pos = floatingPositions[i];
        var vel = floatingVelocities[i];
        pos += vel;

        if (pos.dx < 0 || pos.dx > size.width - tileSize) {
          vel = Offset(-vel.dx, vel.dy);
        }
        if (pos.dy < 100 || pos.dy > size.height - tileSize) {
          vel = Offset(vel.dx, -vel.dy);
        }

        floatingPositions[i] = Offset(
          pos.dx.clamp(0.0, size.width - tileSize),
          pos.dy.clamp(100.0, size.height - tileSize),
        );
        floatingVelocities[i] = vel;
      }

      for (var i = 0; i < floatingPositions.length; i++) {
        for (var j = i + 1; j < floatingPositions.length; j++) {
          final a = floatingPositions[i], b = floatingPositions[j];
          final dx = a.dx - b.dx, dy = a.dy - b.dy;
          final dist = sqrt(dx * dx + dy * dy);
          if (dist < tileSize && dist > 0) {
            final overlap = tileSize - dist;
            final dir = Offset(dx / dist, dy / dist);
            floatingPositions[i] = a + dir * (overlap / 2);
            floatingPositions[j] = b - dir * (overlap / 2);
            final temp = floatingVelocities[i];
            floatingVelocities[i] = floatingVelocities[j];
            floatingVelocities[j] = temp;
          }
        }
      }
    });
  }

  void _onLetterTap(int idx) {
    if (usedLetterIndices.contains(idx)) return;
    final tapped = choices[idx];
    final slot = currentAnswer.indexWhere((c) => c == null);
    if (slot == -1) return;

    final needed = (selectedWords[currentIndex]['word'] as String)[slot];
    if (tapped == needed) {
      setState(() {
        usedLetterIndices.add(idx);
        currentAnswer[slot] = tapped;
      });
      if (!currentAnswer.contains(null)) {
        _confettiController.play();
        Future.delayed(const Duration(seconds: 1), _nextOrFinish);
      }
    } else {
      _tileKeys[idx].currentState?.shake();
    }
  }

  void _nextOrFinish() {
    if (currentIndex < selectedWords.length - 1) {
      currentIndex++;
      _setupWord();
    } else {
      _showFinalDialog();
    }
  }

  void _showFinalDialog() async {
    final audioProvider = context.read<AudioProvider>();
    await audioProvider.playSound('audio/congrats.mp3');

    if (!mounted) return;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('🎊 Great Job!'),
            content: const Text('You completed all the words!'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  currentIndex = 0;
                  _selectRandomWords();
                  _setupWord();
                },
                child: const Text('Play Again'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final word = selectedWords[currentIndex]['word'] as String;
    final emoji = selectedWords[currentIndex]['emoji'] as String;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                            '🧩 Word Builder',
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
                  SizedBox(height: 24),
                  Text(
                    '$emoji $word',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tileMargin = 8.0;
                      final maxTiles = word.length;
                      final totalMargin = tileMargin * 2 * maxTiles;
                      final availableWidth = constraints.maxWidth - totalMargin;
                      final tileSize =
                          availableWidth > 0
                              ? (availableWidth / maxTiles).clamp(48.0, 60.0)
                              : 48.0;

                      return Wrap(
                        alignment: WrapAlignment.center,
                        spacing: tileMargin,
                        runSpacing: 8,
                        children: List.generate(word.length, (i) {
                          return Container(
                            width: tileSize,
                            height: tileSize,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.deepPurple),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              currentAnswer[i] ?? '',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ],
              ),
            ),
            ...List.generate(choices.length, (i) {
              return Positioned(
                left: floatingPositions[i].dx,
                top: floatingPositions[i].dy,
                child: IgnorePointer(
                  ignoring: usedLetterIndices.contains(i),
                  child: ShakeableTile(
                    key: _tileKeys[i],
                    used: usedLetterIndices.contains(i),
                    child: BubbleLetter(
                      onTap: () => _onLetterTap(i),
                      child: Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurpleAccent.withAlpha(
                                (0.3 * 255).round(),
                              ),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Text(
                          choices[i],
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class ShakeableTile extends StatefulWidget {
  final Widget child;
  final bool used;
  const ShakeableTile({super.key, required this.child, required this.used});

  @override
  State<ShakeableTile> createState() => _ShakeableTileState();
}

class _ShakeableTileState extends State<ShakeableTile> {
  bool _shaking = false;
  bool _showCross = false;

  void shake() {
    setState(() {
      _shaking = true;
      _showCross = true;
    });
    Future.delayed(Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _shaking = false;
        _showCross = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.used ? 0.0 : 1.0,
      duration: Duration(milliseconds: 300),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              border:
                  (_shaking && !_showCross)
                      ? Border.all(color: Colors.red, width: 3)
                      : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: widget.child,
          ),
          if (_showCross)
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 0.9),
                duration: Duration(milliseconds: 300),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Opacity(
                      opacity: value,
                      child: CustomPaint(painter: _CrossPainter()),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 4.0;
    final paint =
        Paint()
          ..color = Colors.red
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    final margin = strokeWidth / 2;

    canvas.drawLine(
      Offset(margin, margin),
      Offset(size.width - margin, size.height - margin),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
