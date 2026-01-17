import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:learn_play_app/screens/fruit_screen.dart';
import 'package:learn_play_app/widgets/animated_background.dart';
import 'abc_tracing_screen.dart';
import 'alphabet_screen.dart';
import 'number_screen.dart';
import 'quiz_screen.dart';
import 'rewards_screen.dart';
import 'word_builder_page.dart';
import 'poem_list_page.dart';
import 'speech_practice_screen.dart';
import '../data/speech_practice_data.dart';
import '../services/haptic_service.dart';
import '../utils/custom_page_transitions.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Column(
          children: [
            const SizedBox(height: 60),
            Image.asset(
              'assets/images/learn_and_play.png',
              height: MediaQuery.of(context).size.height * 0.14,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 140,
                      child: Row(
                        children: [
                          Expanded(
                            child: _tile(
                                  context,
                                  'Alphabets',
                                  const AlphabetScreen(),
                                  'assets/images/alphabets.png',
                                  Colors.orange,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 0.ms)
                                .slideX(begin: -0.2, end: 0),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _tile(
                                  context,
                                  'Numbers',
                                  const NumberScreen(),
                                  'assets/images/numbers.png',
                                  Colors.green,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 100.ms)
                                .slideX(begin: 0.2, end: 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: Row(
                        children: [
                          Expanded(
                            child: _tile(
                                  context,
                                  'Fruits',
                                  const FruitScreen(),
                                  'assets/images/fruits.png',
                                  Colors.red,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 200.ms)
                                .slideX(begin: -0.2, end: 0),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _tile(
                                  context,
                                  'ABC Tracing',
                                  const ABCTracingScreen(),
                                  'assets/images/tracing.png',
                                  const Color(0xFF5FA2A0),
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 300.ms)
                                .slideX(begin: 0.2, end: 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: Row(
                        children: [
                          Expanded(
                            child: _tile(
                                  context,
                                  'Quiz',
                                  const QuizScreen(),
                                  'assets/images/quiz.png',
                                  Colors.purple,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 400.ms)
                                .slideX(begin: -0.2, end: 0),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _tile(
                                  context,
                                  'Rewards',
                                  const RewardsScreen(),
                                  'assets/images/rewards.png',
                                  Colors.red,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 500.ms)
                                .slideX(begin: 0.2, end: 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 140,
                      child: Row(
                        children: [
                          Expanded(
                            child: _tile(
                                  context,
                                  'Build Words',
                                  const WordGameScreen(),
                                  'assets/images/build_words.png',
                                  Colors.blue,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 600.ms)
                                .slideX(begin: -0.2, end: 0),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _tile(
                                  context,
                                  'Poems',
                                  const PoemListPage(),
                                  'assets/images/poems.png',
                                  Colors.pink,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 700.ms)
                                .slideX(begin: 0.2, end: 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Speech Practice row
                    SizedBox(
                      height: 140,
                      child: Row(
                        children: [
                          Expanded(
                            child: _tile(
                                  context,
                                  'Speech Practice',
                                  SpeechPracticeScreen(
                                    label: speechItems.first.label,
                                    imageAsset: speechItems.first.imageAsset,
                                  ),
                                  'assets/images/mic.png',
                                  Colors.teal,
                                )
                                .animate()
                                .fadeIn(duration: 400.ms, delay: 800.ms)
                                .slideX(begin: -0.2, end: 0),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(child: SizedBox()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    String title,
    Widget screen,
    String imagePath,
    Color color, {
    Widget? leading,
  }) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          HapticService.medium(); // Add haptic feedback
          NavigationHelper.scaleToPage(
            context,
            screen,
          ); // Smooth scale transition
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.25),
                    Colors.white.withOpacity(0.15),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null)
                    SizedBox(
                      height: 64,
                      width: 64,
                      child: Center(child: leading),
                    )
                  else
                    Image.asset(
                      imagePath,
                      height: 64,
                      width: 64,
                      fit: BoxFit.contain,
                    ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color,
                      shadows: [
                        Shadow(
                          color: Colors.white.withOpacity(0.5),
                          offset: const Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
