import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class SpeechProvider extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool available = false;
  bool listening = false;
  String lastRecognized = '';
  bool lastResultCorrect = false;

  Future<void> init() async {
    try {
      available = await _speech.initialize();
    } catch (_) {
      available = false;
    }
    notifyListeners();
  }

  Future<void> startListening(String target) async {
    lastRecognized = '';
    lastResultCorrect = false;
    if (!_speech.isAvailable) {
      available = await _speech.initialize();
    }
    if (!available) return;

    listening = true;
    notifyListeners();

    await _speech.listen(onResult: (result) async {
      lastRecognized = result.recognizedWords;
      notifyListeners();
      if (result.finalResult) {
        listening = false;
        notifyListeners();
        await _evaluateResult(target, lastRecognized);
      }
    }, listenMode: stt.ListenMode.confirmation);
  }

  Future<void> stopListening() async {
    await _speech.stop();
    listening = false;
    notifyListeners();
  }

  Future<void> _evaluateResult(String target, String recognized) async {
    final r = _normalize(recognized);
    final t = _normalize(target);

    // Simple check: accept if recognized contains the target first word
    final targetFirst = t.split(' ').first;
    if (r.contains(targetFirst)) {
      lastResultCorrect = true;
      await _tts.speak("Great job! That's correct.");
      notifyListeners();
    } else {
      lastResultCorrect = false;
      // Friendly correction: announce, then speak slowly, then spell the word
      await _tts.speak("That's not quite right. The correct pronunciation is $target.");
      await Future.delayed(const Duration(milliseconds: 400));
      try {
        await _tts.setSpeechRate(0.45);
      } catch (_) {}
      await _tts.speak(target);
      await Future.delayed(const Duration(milliseconds: 300));
      // Spell the word letter-by-letter for clarity (skip non-letters)
      final letters = target.replaceAll(RegExp(r'[^A-Za-z]'), '').split('');
      for (final ch in letters) {
        await _tts.speak(ch);
        await Future.delayed(const Duration(milliseconds: 220));
      }
      // restore a comfortable rate
      try {
        await _tts.setSpeechRate(0.5);
      } catch (_) {}
      notifyListeners();
    }
  }

  String _normalize(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '').trim();

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}
