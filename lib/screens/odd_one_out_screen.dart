import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../widgets/animated_background.dart';
import '../services/haptic_service.dart';
import '../providers/audio_provider.dart';

class OddOneOutScreen extends StatefulWidget {
  const OddOneOutScreen({super.key});

  @override
  State<OddOneOutScreen> createState() => _OddOneOutScreenState();
}

class _OddOneOutScreenState extends State<OddOneOutScreen> {
  late ConfettiController _confettiController;
  int _score = 0;
  late int _oddIndex;
  late List<String> _currentItems;
  final Random _random = Random();
  bool _showTryAgain = false;

  final List<Map<String, dynamic>> _itemSets = [
    {'common': '🍎', 'odd': '🍐'},
    {'common': '🐶', 'odd': '🐱'},
    {'common': '🚗', 'odd': '🚲'},
    {'common': '🦁', 'odd': '🐯'},
    {'common': '🍉', 'odd': '🍓'},
    {'common': '✈️', 'odd': '🚁'},
    {'common': '🥛', 'odd': '🧃'},
    {'common': '⚽', 'odd': '🏀'},
    {'common': '🐘', 'odd': '🦒'},
    {'common': '🥕', 'odd': '🌽'},
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _generateLevel();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _generateLevel() {
    setState(() {
      final set = _itemSets[_random.nextInt(_itemSets.length)];
      int count = _random.nextBool() ? 4 : 6;
      _currentItems = List.filled(count, set['common'] as String);
      _oddIndex = _random.nextInt(count);
      _currentItems[_oddIndex] = set['odd'] as String;
    });
  }

  void _handleTap(int index) {
    if (_showTryAgain) return;
    if (index == _oddIndex) {
      // Correct!
      HapticService.success();
      context.read<AudioProvider>().playSound('audio/congrats.mp3');
      _confettiController.play();
      setState(() {
        _score += 10;
      });
      
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _confettiController.stop();
          _generateLevel();
        }
      });
    } else {
      // Wrong - Show Try Again Overlay
      HapticService.medium();
      setState(() {
        _score = 0; // Reset score
        _showTryAgain = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.deepPurple, size: 28),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const Align(
                          alignment: Alignment.center,
                          child: Text(
                            '🔍 Odd One Out',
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
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.deepPurple.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      'Score: $_score',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Find the one that is different!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          childAspectRatio: 1,
                        ),
                        itemCount: _currentItems.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _handleTap(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.deepPurple.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  _currentItems[index],
                                  style: const TextStyle(fontSize: 80),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple
                ],
              ),
            ),
            if (_showTryAgain)
              Container(
                color: Colors.black.withValues(alpha: 0.5),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/tryagain.png',
                        height: 400,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _showTryAgain = false;
                            _generateLevel();
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text(
                          'Try Again',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
