import 'package:flutter/foundation.dart';
import '../data/quiz_data.dart';
import '../models/quiz_question_model.dart';

class QuizProvider extends ChangeNotifier {
  List<QuizQuestion> _questions = quizQuestions;
  String _currentLabel = 'General';
  String _currentDifficulty = 'easy';
  int _currentIndex = 0;
  int _score = 0;

  int get currentIndex => _currentIndex;
  int get score => _score;
  QuizQuestion get currentQuestion => _questions[_currentIndex];
  int get totalQuestions => _questions.length;
  bool get isQuizComplete => _currentIndex >= _questions.length - 1;

  void setQuestions(
    List<QuizQuestion> newQuestions, {
    String label = 'General',
    String difficulty = 'easy',
  }) {
    final filteredQuestions =
        newQuestions
            .where(
              (question) =>
                  question.difficulty.toLowerCase() == difficulty.toLowerCase(),
            )
            .toList();

    final usableQuestions =
        filteredQuestions.isEmpty
            ? List<QuizQuestion>.from(newQuestions)
            : filteredQuestions;

    final shuffledQuestions = List<QuizQuestion>.from(usableQuestions)
      ..shuffle();
    final limitedQuestions = shuffledQuestions.take(10).toList();

    _questions = limitedQuestions;
    _currentLabel = label;
    _currentDifficulty = difficulty;
    resetQuiz();
  }

  String get currentLabel => _currentLabel;
  String get currentDifficulty => _currentDifficulty;

  void checkAnswer(int selectedIndex) {
    if (selectedIndex == currentQuestion.correctIndex) {
      _score++;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void resetQuiz() {
    _currentIndex = 0;
    _score = 0;
    notifyListeners();
  }

  double get scorePercentage =>
      (_score / (totalQuestions > 0 ? totalQuestions : 1)) * 100;

  int get stars {
    final percent = scorePercentage;
    if (percent >= 80) return 3;
    if (percent >= 50) return 2;
    return 1;
  }

  int get wrongAnswers => totalQuestions - _score;
}
