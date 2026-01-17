import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../services/prefs_service.dart';
import '../widgets/animated_background.dart';
import 'dart:async';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int stars = 0, correct = 0, wrong = 0;
  List<Map<String, dynamic>> quizHistory = [];
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: Duration(seconds: 2));
    _loadData();
  }

  Future<void> _loadData() async {
    final s = await PrefsService.loadStars('quiz');
    final c = await PrefsService.loadInt('quiz_correct');
    final w = await PrefsService.loadInt('quiz_wrong');
    final history = await PrefsService.loadQuizHistory();

    setState(() {
      stars = s;
      correct = c;
      wrong = w;
      quizHistory = history.reversed.toList();
    });

    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Widget _buildStar(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1.0),
      duration: Duration(milliseconds: 600 + index * 200),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: child,
      ),
      child: Icon(
        Icons.star_rounded,
        size: 48,
        color: index < stars ? Colors.amber : Colors.grey.shade300,
        shadows: index < stars
            ? [Shadow(color: Colors.amber, blurRadius: 8)]
            : [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.deepPurple, size: 28),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        Center(
                          child: Text(
                            '🏅 Your Rewards',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.deepPurple.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),

                  // Reward Card
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white, Colors.purple.shade50],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_rounded, color: Colors.deepOrange, size: 32),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'You earned $stars star${stars != 1 ? 's' : ''}!',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (i) => Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: _buildStar(i),
                          )),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Correct: $correct   Wrong: $wrong',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.deepPurple.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18),

                  // Quiz History
                  Expanded(
                    child: quizHistory.isEmpty
                        ? Center(
                      child: Text(
                        'No quiz history yet.',
                        style: TextStyle(fontSize: 18, color: Colors.deepPurple),
                      ),
                    )
                        : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📜 Quiz History',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          SizedBox(height: 8),
                          Expanded(
                            child: ListView.builder(
                              itemCount: quizHistory.length,
                              itemBuilder: (context, index) {
                                final entry = quizHistory[index];
                                final date = DateTime.parse(entry['date']).toLocal();
                                final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
                                final ampm = date.hour >= 12 ? 'PM' : 'AM';
                                final timeStr = '${date.day}/${date.month}/${date.year} ${hour12}:${date.minute.toString().padLeft(2, '0')} $ampm';

                                return Container(
                                  margin: EdgeInsets.symmetric(vertical: 6),
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.deepPurple.withAlpha((0.06 * 255).round()),
                                        blurRadius: 6,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            timeStr,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.deepPurple.shade400,
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            "${(entry['tab'] ?? 'General')} — Score: ${entry['score']}/${entry['total']}",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.deepPurple.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: List.generate(
                                          entry['stars'],
                                              (_) => Icon(Icons.star, size: 20, color: Colors.amber),
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade100,
                                foregroundColor: Colors.red.shade800,
                                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () async {
                                await PrefsService.clearQuizHistory();
                                setState(() => quizHistory.clear());
                              },
                              icon: Icon(Icons.delete_forever),
                              label: Text('Clear History'),
                            ),
                          ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.08,
                numberOfParticles: 25,
                maxBlastForce: 20,
                minBlastForce: 5,
                gravity: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
