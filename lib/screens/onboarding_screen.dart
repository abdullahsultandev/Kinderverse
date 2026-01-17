import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _onIntroEnd(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }


  Widget _buildIconCircle(IconData icon, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor.withAlpha((0.2 * 255).round()),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: bgColor.withAlpha((0.3 * 255).round()),
            blurRadius: 12,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 90, color: bgColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageDecoration = PageDecoration(
      titleTextStyle: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        fontFamily: 'Baloo',
        color: Color(0xFF6A1B9A),
      ),
      bodyTextStyle: const TextStyle(
        fontSize: 20,
        fontFamily: 'Baloo',
        color: Color(0xFF512DA8),
      ),
      imagePadding: const EdgeInsets.only(top: 40),
      contentMargin: const EdgeInsets.symmetric(horizontal: 20),
      pageColor: Colors.white,
    );

    return IntroductionScreen(
      pages: [
        PageViewModel(
          title: '🎨 Learn Alphabets',
          body: 'Discover the ABCs with fun animations and sounds!',
          image: _buildIconCircle(Icons.abc, Colors.orangeAccent),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: '🔢 Master Numbers',
          body: 'Learn numbers in a fun and interactive way!',
          image: _buildIconCircle(Icons.tag_faces, Colors.lightBlue),
          decoration: pageDecoration,
        ),
        PageViewModel(
          title: '🎮 Quizzes & Rewards',
          body: 'Solve cute puzzles and win surprises!',
          image: _buildIconCircle(Icons.emoji_events, Colors.pinkAccent),
          decoration: pageDecoration,
        ),
      ],
      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),
      showSkipButton: true,
      skip: const Text('Skip', style: TextStyle(fontSize: 18, fontFamily: 'Baloo', color: Colors.pink)),
      next: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF6A1B9A), size: 30),
      done: const Text('Start!', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Baloo', fontSize: 20, color: Color(0xFF6A1B9A))),
      dotsDecorator: const DotsDecorator(
        size: Size(10.0, 10.0),
        color: Color(0xFFD1C4E9),
        activeSize: Size(22.0, 10.0),
        activeColor: Color(0xFF7E57C2),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
      ),
      curve: Curves.easeInOut,
    );
  }
}

