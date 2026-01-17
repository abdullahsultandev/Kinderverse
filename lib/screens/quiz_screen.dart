import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';

import '../widgets/animated_background.dart';
import '../providers/quiz_provider.dart';
import '../data/animal_quiz_data.dart';
import '../data/quiz_data.dart';
import '../providers/audio_provider.dart';
import '../providers/rewards_provider.dart';
import 'rewards_screen.dart';
import '../services/prefs_service.dart';
import '../services/haptic_service.dart';

Widget buildVisualOption(String label) {
  switch (label.toLowerCase()) {
    case 'circle':
      return _shapeContainer(BoxShape.circle, Colors.orange);
    case 'square':
      return _shapeContainer(BoxShape.rectangle, Colors.purple);
    case 'triangle':
      return CustomPaint(size: const Size(60, 60), painter: TrianglePainter());
    case 'red':
      return _colorBox(Colors.red);
    case 'blue':
      return _colorBox(Colors.blue);
    case 'green':
      return _colorBox(Colors.green);
    case 'yellow':
      return _colorBox(Colors.yellow);
    default:
      return Text(
        label,
        style: const TextStyle(fontSize: 20, color: Colors.deepPurple),
      );
  }
}

Widget _shapeContainer(BoxShape shape, Color color) {
  return Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(color: color, shape: shape),
  );
}

Widget _colorBox(Color color) {
  return Container(width: 60, height: 60, color: color);
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.green;
    final path =
        Path()
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late ConfettiController _confettiController;
  bool _acceptingAnswers = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ensure default tab (General) questions are loaded when screen appears
      context.read<QuizProvider>().setQuestions(quizQuestions);
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _checkAnswer(int selected) {
    if (!_acceptingAnswers) return;
    setState(() {
      _acceptingAnswers = false;
    });

    final quizProvider = context.read<QuizProvider>();
    final audioProvider = context.read<AudioProvider>();

    if (selected == quizProvider.currentQuestion.correctIndex) {
      quizProvider.checkAnswer(selected);
      _confettiController.play();
      HapticService.success(); // Success haptic pattern
    } else {
      HapticService.error(); // Error haptic pattern
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'wrong',
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation1, animation2) {
          return Center(
            child: Material(
              color: Colors.transparent,
              child: Image.asset(
                'assets/images/wrong.png',
                width: 350,
                height: 350,
              ),
            ),
          );
        },
      );

      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          try {
            Navigator.of(context, rootNavigator: true).pop();
          } catch (_) {}
        }
      });
    }

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!quizProvider.isQuizComplete) {
        quizProvider.nextQuestion();
        if (mounted) {
          setState(() {
            _acceptingAnswers = true;
          });
        }
      } else {
        _finishQuiz(quizProvider, audioProvider);
      }
    });
  }

  Future<void> _finishQuiz(
    QuizProvider quizProvider,
    AudioProvider audioProvider,
  ) async {
    final rewardsProvider = context.read<RewardsProvider>();
    // Defensive: ensure saved score does not exceed total (prevents double-tap overcounting)
    int safeScore = quizProvider.score;
    final int total = quizProvider.totalQuestions;
    if (safeScore > total) safeScore = total;
    int safeWrong = total - safeScore;
    final double percent = total > 0 ? (safeScore / total) * 100 : 0;
    final int safeStars =
        (percent >= 80)
            ? 3
            : (percent >= 50)
            ? 2
            : 1;

    await rewardsProvider.saveRewards(safeStars, safeScore, safeWrong);

    // Save quiz result to history (use safe values)
    if (total > 0) {
      await PrefsService.saveQuizResult({
        'date': DateTime.now().toIso8601String(),
        'score': safeScore,
        'total': total,
        'stars': safeStars,
        'tab': quizProvider.currentLabel,
      });
    }

    HapticService.celebration(); // Celebration haptic
    await audioProvider.playSound('audio/congrats.mp3');
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RewardsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
        child: DefaultTabController(
          length: 2,
          child: Consumer<QuizProvider>(
            builder: (context, quizProvider, _) {
              final question = quizProvider.currentQuestion;
              final total = quizProvider.totalQuestions;

              return Stack(
                children: [
                  SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            children: [
                              Stack(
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
                                      '📝 Quiz',
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: TabBar(
                                  onTap: (index) {
                                        if (index == 1) {
                                          quizProvider.setQuestions(animalQuestions, label: 'Animals');
                                        } else {
                                          quizProvider.setQuestions(quizQuestions, label: 'General');
                                        }
                                  },
                                  labelColor: Colors.deepPurple,
                                  unselectedLabelColor: Colors.deepPurple.shade200,
                                  indicatorColor: Colors.deepPurple,
                                  tabs: const [
                                    Tab(text: 'General'),
                                    Tab(text: 'Animals'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: LinearProgressIndicator(
                            value: (quizProvider.currentIndex + 1) / (total == 0 ? 1 : total),
                            backgroundColor: Colors.white54,
                            color: Colors.deepPurple,
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(height: 20),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              Text(
                                'Q${quizProvider.currentIndex + 1} Of $total',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.deepPurple.shade700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (question.image != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                                  child: Image.asset(
                                    question.image!,
                                    width: 220,
                                    height: 220,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                question.image != null ? 'Which animal is this?' : question.question,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        Expanded(
                          child: SingleChildScrollView(
                            child: question.image != null
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                    child: GridView.count(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 14,
                                      crossAxisSpacing: 14,
                                      // lower aspect ratio -> taller items
                                      childAspectRatio: 1.6,
                                      children: List.generate(
                                        question.options.length,
                                        (i) => ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            elevation: 4,
                                            shadowColor: Colors.deepPurpleAccent.withAlpha((0.4 * 255).round()),
                                          ),
                                          onPressed: _acceptingAnswers ? () => _checkAnswer(i) : null,
                                          child: Center(
                                            child: buildVisualOption(question.options[i]),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: List.generate(
                                      question.options.length,
                                      (i) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 16,
                                        ),
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            padding: const EdgeInsets.all(12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            elevation: 4,
                                            shadowColor: Colors.deepPurpleAccent
                                                .withAlpha((0.4 * 255).round()),
                                          ),
                                          onPressed: _acceptingAnswers ? () => _checkAnswer(i) : null,
                                          child: SizedBox(
                                            height: 80,
                                            child: Center(
                                              child: buildVisualOption(
                                                question.options[i],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      emissionFrequency: 0.05,
                      numberOfParticles: 25,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
