// Basic widget test for Learn & Play App

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:learn_play_app/main.dart';
import 'package:learn_play_app/models/quiz_question_model.dart';
import 'package:learn_play_app/providers/audio_provider.dart';
import 'package:learn_play_app/providers/quiz_provider.dart';
import 'package:learn_play_app/providers/rewards_provider.dart';

void main() {
  testWidgets('App initializes with providers', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('Providers are accessible', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AudioProvider()),
          ChangeNotifierProvider(create: (_) => QuizProvider()),
          ChangeNotifierProvider(create: (_) => RewardsProvider()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              // Verify providers are accessible
              context.read<AudioProvider>();
              context.read<QuizProvider>();
              context.read<RewardsProvider>();

              return const Scaffold(body: Center(child: Text('Providers: OK')));
            },
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Providers: OK'), findsOneWidget);
  });

  test(
    'QuizProvider uses 10 shuffled questions from the selected difficulty',
    () {
      final provider = QuizProvider();
      final questions = List.generate(
        40,
        (index) => QuizQuestion(
          id: 'easy-$index',
          question: 'Easy question $index',
          options: ['A', 'B', 'C'],
          correctIndex: 0,
          difficulty: 'easy',
        ),
      );

      provider.setQuestions(questions, label: 'General', difficulty: 'easy');

      expect(provider.totalQuestions, 10);
      expect(provider.currentQuestion.difficulty, 'easy');
      expect(provider.currentLabel, 'General');
    },
  );

  test('QuizProvider filters questions by selected difficulty', () {
    final provider = QuizProvider();
    final questions = [
      const QuizQuestion(
        id: 'easy-1',
        question: 'Easy question',
        options: ['A', 'B', 'C'],
        correctIndex: 0,
        difficulty: 'easy',
      ),
      const QuizQuestion(
        id: 'medium-1',
        question: 'Medium question',
        options: ['A', 'B', 'C'],
        correctIndex: 0,
        difficulty: 'medium',
      ),
      const QuizQuestion(
        id: 'hard-1',
        question: 'Hard question',
        options: ['A', 'B', 'C'],
        correctIndex: 0,
        difficulty: 'hard',
      ),
    ];

    provider.setQuestions(questions, label: 'General', difficulty: 'medium');

    expect(provider.totalQuestions, 1);
    expect(provider.currentQuestion.id, 'medium-1');
    expect(provider.currentLabel, 'General');
  });
}
