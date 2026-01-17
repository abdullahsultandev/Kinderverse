import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:learn_play_app/screens/splash_screen.dart';
import 'package:learn_play_app/providers/audio_provider.dart';
import 'package:learn_play_app/providers/quiz_provider.dart';
import 'package:learn_play_app/providers/rewards_provider.dart';
import 'package:learn_play_app/providers/speech_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => RewardsProvider()),
        ChangeNotifierProvider(create: (_) => SpeechProvider()),
      ],
      child: MaterialApp(
        title: 'Learn & Play',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Baloo',
          primarySwatch: Colors.blue,
          useMaterial3: false,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
