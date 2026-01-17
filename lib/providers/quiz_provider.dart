import 'package:flutter/foundation.dart';
import '../data/quiz_data.dart';
import '../models/quiz_question_model.dart';

class QuizProvider extends ChangeNotifier {
  List<QuizQuestion> _questions = quizQuestions;
  String _currentLabel = 'General';
  int _currentIndex = 0;
  int _score = 0;

  int get currentIndex => _currentIndex;
  int get score => _score;
  QuizQuestion get currentQuestion => _questions[_currentIndex];
  int get totalQuestions => _questions.length;
  bool get isQuizComplete => _currentIndex >= _questions.length - 1;

  void setQuestions(List<QuizQuestion> newQuestions, {String label = 'General'}) {
    _questions = newQuestions;
    _currentLabel = label;
    resetQuiz();
  }

  String get currentLabel => _currentLabel;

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

  double get scorePercentage => (_score / (totalQuestions > 0 ? totalQuestions : 1)) * 100;

  int get stars {
    final percent = scorePercentage;
    if (percent >= 80) return 3;
    if (percent >= 50) return 2;
    return 1;
  }

  int get wrongAnswers => totalQuestions - _score;
}
