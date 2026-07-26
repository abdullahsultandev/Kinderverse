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
import '../models/quiz_question_model.dart';

Widget buildVisualOption(String label) {
  switch (label.toLowerCase()) {
    case 'circle':
      return _shapeContainer(BoxShape.circle, Colors.orange);
    case 'square':
      return _shapeContainer(BoxShape.rectangle, Colors.purple);
    case 'rectangle':
      return _shapeContainer(BoxShape.rectangle, Colors.teal);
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
    case 'purple':
      return _colorBox(Colors.purple);
    case 'orange':
      return _colorBox(Colors.orange);
    case 'white':
      return _colorBox(Colors.white);
    case 'black':
      return _colorBox(Colors.black);
    case 'pink':
      return _colorBox(Colors.pink);
    case 'brown':
      return _colorBox(const Color(0xFFA52A2A));
    default:
      return Text(
        label,
        style: const TextStyle(fontSize: 20, color: Colors.deepPurple),
      );
  }
}

bool _isVisualOptionQuestion(String questionText, QuizQuestion question) {
  final lowerQuestion = questionText.toLowerCase();
  final isColorQuestion = lowerQuestion.contains('color');
  final isShapeQuestion = lowerQuestion.contains('shape');
  return isColorQuestion || isShapeQuestion || question.image != null;
}

Widget _shapeContainer(BoxShape shape, Color color) {
  return Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(color: color, shape: shape),
  );
}

Widget _colorBox(Color color) {
  final isWhite = color == Colors.white;
  return Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(
      color: color,
      border:
          isWhite ? Border.all(color: Colors.grey.shade400, width: 2) : null,
      borderRadius: BorderRadius.circular(8),
    ),
    alignment: Alignment.center,
    child:
        isWhite
            ? const Text(
              '',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            )
            : null,
  );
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
  const QuizScreen({Key? key}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late ConfettiController _confettiController;
  bool _acceptingAnswers = true;
  bool _categorySelected = false;
  bool _showLevelSelection = false;
  String _selectedLabel = '';

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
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
      HapticService.success();
    } else {
      HapticService.error();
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

    if (total > 0) {
      await PrefsService.saveQuizResult({
        'date': DateTime.now().toIso8601String(),
        'score': safeScore,
        'total': total,
        'stars': safeStars,
        'tab': quizProvider.currentLabel,
      });
    }

    HapticService.celebration();
    await audioProvider.playSound('audio/congrats.mp3');
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RewardsScreen()),
      );
    }
  }

  void _startLevelQuiz({
    required QuizProvider quizProvider,
    required List<QuizQuestion> questions,
    required String label,
    required String difficulty,
  }) {
    final levelQuestions =
        questions
            .where(
              (question) =>
                  question.difficulty.toLowerCase() == difficulty.toLowerCase(),
            )
            .toList();
    final usableQuestions =
        levelQuestions.isEmpty
            ? List<QuizQuestion>.from(questions)
            : levelQuestions;
    final shuffledQuestions = List<QuizQuestion>.from(usableQuestions)
      ..shuffle();

    quizProvider.setQuestions(
      shuffledQuestions,
      label: label,
      difficulty: difficulty,
    );
    setState(() {
      _categorySelected = true;
      _showLevelSelection = false;
      _selectedLabel = label;
    });
  }

  void _selectCategory({required String label}) {
    setState(() {
      _selectedLabel = label;
      _showLevelSelection = true;
      _categorySelected = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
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
                        child: _QuizAppBar(
                          onBack: () => Navigator.pop(context),
                        ),
                      ),
                      if (!_categorySelected && !_showLevelSelection)
                        Expanded(
                          child: _CategoryChooser(
                            onGeneralSelected:
                                () => _selectCategory(label: 'General'),
                            onAnimalsSelected:
                                () => _selectCategory(label: 'Animals'),
                          ),
                        )
                      else if (_showLevelSelection) ...[
                        Expanded(
                          child: _LevelChooser(
                            categoryLabel: _selectedLabel,
                            onLevelSelected: (difficulty) {
                              final questions =
                                  _selectedLabel == 'Animals'
                                      ? animalQuestions
                                      : quizQuestions;
                              _startLevelQuiz(
                                quizProvider: quizProvider,
                                questions: questions,
                                label: _selectedLabel,
                                difficulty: difficulty,
                              );
                            },
                          ),
                        ),
                      ] else ...[
                        _SelectedCategoryPill(
                          label:
                              _selectedLabel.isNotEmpty
                                  ? _selectedLabel
                                  : quizProvider.currentLabel,
                          onChange: () {
                            setState(() {
                              _categorySelected = false;
                              _showLevelSelection = false;
                              _selectedLabel = '';
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value:
                                  (quizProvider.currentIndex + 1) /
                                  (total == 0 ? 1 : total),
                              backgroundColor: Colors.white54,
                              color: Colors.deepPurple,
                              minHeight: 10,
                            ),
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
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 8,
                                  ),
                                  child: Image.asset(
                                    question.image!,
                                    width: 220,
                                    height: 220,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Text(
                                question.image != null
                                    ? 'Which animal is this?'
                                    : question.question,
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
                            child:
                                question.image != null
                                    ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: GridView.count(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 14,
                                        crossAxisSpacing: 14,
                                        childAspectRatio: 1.6,
                                        children: List.generate(
                                          question.options.length,
                                          (i) => _AnswerButton(
                                            enabled: _acceptingAnswers,
                                            onPressed: () => _checkAnswer(i),
                                            child: buildVisualOption(
                                              question.options[i],
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    : Column(
                                      children: List.generate(
                                        question.options.length,
                                        (i) {
                                          final optionText =
                                              question.options[i];
                                          final showVisualOption =
                                              _isVisualOptionQuestion(
                                                question.question,
                                                question,
                                              );
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                              horizontal: 16,
                                            ),
                                            child: _AnswerButton(
                                              enabled: _acceptingAnswers,
                                              onPressed: () => _checkAnswer(i),
                                              height: 80,
                                              child:
                                                  showVisualOption
                                                      ? buildVisualOption(
                                                        optionText,
                                                      )
                                                      : Text(
                                                        optionText,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: const TextStyle(
                                                          fontSize: 20,
                                                          color:
                                                              Colors.deepPurple,
                                                        ),
                                                      ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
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
    );
  }
}

class _QuizAppBar extends StatelessWidget {
  const _QuizAppBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: Colors.deepPurple,
              size: 28,
            ),
            onPressed: onBack,
          ),
        ),
        const Align(
          alignment: Alignment.center,
          child: Text(
            'Quiz',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChooser extends StatelessWidget {
  const _CategoryChooser({
    required this.onGeneralSelected,
    required this.onAnimalsSelected,
  });

  final VoidCallback onGeneralSelected;
  final VoidCallback onAnimalsSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/quiz.png',
            height: 120,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          Text(
            'Choose a quiz to begin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.deepPurple.shade700,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _CategoryChoiceCard(
                  title: 'General',
                  subtitle: 'Colors & shapes',
                  imagePath: 'assets/images/quiz.png',
                  color: Colors.purple,
                  onTap: onGeneralSelected,
                  imageHeight: 55,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _CategoryChoiceCard(
                  title: 'Animals',
                  subtitle: 'Guess the animal',
                  imagePath: 'assets/images/lion.png',
                  color: Colors.orange,
                  onTap: onAnimalsSelected,
                  imageHeight: 78,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChoiceCard extends StatelessWidget {
  const _CategoryChoiceCard({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.color,
    required this.onTap,
    this.imageHeight = 42,
  }) : super(key: key);

  final String title;
  final String subtitle;
  final String imagePath;
  final Color color;
  final VoidCallback onTap;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 153,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.32),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.16),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: Center(
                  child: Image.asset(
                    imagePath,
                    height: imageHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.deepPurple.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelChooser extends StatelessWidget {
  const _LevelChooser({
    required this.categoryLabel,
    required this.onLevelSelected,
  });

  final String categoryLabel;
  final ValueChanged<String> onLevelSelected;

  @override
  Widget build(BuildContext context) {
    final levels = [
      _LevelOption(
        title: 'Easy',
        subtitle: 'Simple and fun',
        color: Colors.green,
        icon: Icons.star_border,
        onTap: () => onLevelSelected('easy'),
      ),
      _LevelOption(
        title: 'Medium',
        subtitle: 'A little harder',
        color: Colors.orange,
        icon: Icons.trending_up,
        onTap: () => onLevelSelected('medium'),
      ),
      _LevelOption(
        title: 'Hard',
        subtitle: 'Big kid challenge',
        color: Colors.deepPurple,
        icon: Icons.emoji_events,
        onTap: () => onLevelSelected('hard'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            categoryLabel == 'Animals'
                ? 'assets/images/lion.png'
                : 'assets/images/quiz.png',
            height: 110,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          Text(
            'Choose your level',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.deepPurple.shade700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Let\'s play $categoryLabel questions!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.deepPurple.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          ...levels.map(
            (level) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: level,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: color.withValues(alpha: 0.18),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.deepPurple.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.deepPurple,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedCategoryPill extends StatelessWidget {
  const _SelectedCategoryPill({required this.label, required this.onChange});

  final String label;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.48),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onChange,
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Change',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.enabled,
    required this.onPressed,
    required this.child,
    this.height,
  });

  final bool enabled;
  final VoidCallback onPressed;
  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        shadowColor: Colors.deepPurpleAccent.withAlpha((0.4 * 255).round()),
      ),
      onPressed: enabled ? onPressed : null,
      child: SizedBox(height: height, child: Center(child: child)),
    );
  }
}
