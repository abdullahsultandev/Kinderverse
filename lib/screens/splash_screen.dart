import 'package:flutter/material.dart';
import 'package:learn_play_app/screens/onboarding_screen.dart';
import '../utils/performance_utils.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _didStartInitialization = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didStartInitialization) return;
    _didStartInitialization = true;
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await PerformanceUtils.precacheHomeImages(context);
    } catch (e) {
      debugPrint('Error precaching images: $e');
    }

    // Ensure minimum splash duration
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/images/app_icon.png",
          height: 170,
          width: 170,
        ),
      ),
    );
  }
}
