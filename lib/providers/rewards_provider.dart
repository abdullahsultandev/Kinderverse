import 'package:flutter/foundation.dart';
import '../services/prefs_service.dart';

class RewardsProvider extends ChangeNotifier {
  int _stars = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;

  int get stars => _stars;
  int get correctAnswers => _correctAnswers;
  int get wrongAnswers => _wrongAnswers;

  Future<void> loadRewards() async {
    _stars = await PrefsService.loadStars('quiz');
    _correctAnswers = await PrefsService.loadInt('quiz_correct');
    _wrongAnswers = await PrefsService.loadInt('quiz_wrong');
    notifyListeners();
  }

  Future<void> saveRewards(int stars, int correct, int wrong) async {
    _stars = stars;
    _correctAnswers = correct;
    _wrongAnswers = wrong;

    await PrefsService.saveStars('quiz', stars);
    await PrefsService.saveInt('quiz_correct', correct);
    await PrefsService.saveInt('quiz_wrong', wrong);
    
    notifyListeners();
  }
}
