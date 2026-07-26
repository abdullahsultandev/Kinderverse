import 'dart:math';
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
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.5);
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

    await _speech.listen(
      onResult: (result) async {
        lastRecognized = result.recognizedWords;
        notifyListeners();
        if (result.finalResult) {
          listening = false;
          notifyListeners();
          await _evaluateResult(target, lastRecognized);
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
      ),
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    listening = false;
    notifyListeners();
  }

  Future<void> _evaluateResult(String target, String recognized) async {
    final r = _normalize(recognized);
    final t = _normalize(target);
    final targetFirst = t.split(' ').first;
    if (_matchesTarget(r, targetFirst)) {
      lastResultCorrect = true;
      await _speakText("Great job! That's correct.");
      notifyListeners();
    } else {
      lastResultCorrect = false;
      final recognizedFirst = r.isEmpty ? '' : r.split(' ').first;
      final correctionMessage = recognizedFirst.isNotEmpty
          ? "You said $recognizedFirst. The correct pronunciation is $target."
          : "That's not quite right. The correct pronunciation is $target.";
      // Friendly correction: announce, then speak slowly, then spell the word
      await _speakText(correctionMessage);
      await Future.delayed(const Duration(milliseconds: 400));
      try {
        await _tts.setSpeechRate(0.45);
      } catch (_) {}
      await _speakText(target);
      await Future.delayed(const Duration(milliseconds: 300));
      // Spell the word letter-by-letter for clarity (skip non-letters)
      final letters = target.replaceAll(RegExp(r'[^A-Za-z]'), '').split('');
      for (final ch in letters) {
        await _speakText(ch);
        await Future.delayed(const Duration(milliseconds: 220));
      }
      // restore a comfortable rate
      try {
        await _tts.setSpeechRate(0.5);
      } catch (_) {}
      notifyListeners();
    }
  }

  bool _matchesTarget(String recognized, String target) {
    if (recognized.isEmpty || target.isEmpty) return false;
    if (recognized.contains(target)) return true;
    return _isFuzzyMatch(recognized, target);
  }

  bool _isFuzzyMatch(String recognized, String target) {
    final tokens = recognized.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    for (final tok in tokens) {
      if (_tokenMatchesTarget(tok, target)) return true;
    }
    return false;
  }

  bool _tokenMatchesTarget(String token, String target) {
    final dist = _levenshtein(token, target);
    final maxLen = max(token.length, target.length);
    final ratio = maxLen == 0 ? 1.0 : dist / maxLen;
    if (dist <= 1 || ratio <= 0.34) return true;

    final phoneticToken = _toPhoneticForm(token);
    final phoneticTarget = _toPhoneticForm(target);
    if (phoneticToken == phoneticTarget) return true;

    final phoneticDist = _levenshtein(phoneticToken, phoneticTarget);
    final phoneticMaxLen = max(phoneticToken.length, phoneticTarget.length);
    final phoneticRatio = phoneticMaxLen == 0 ? 1.0 : phoneticDist / phoneticMaxLen;
    return phoneticDist <= 1 || phoneticRatio <= 0.25;
  }

  String _toPhoneticForm(String input) {
    var value = _normalize(input);
    if (value.isEmpty) return value;

    value = value
        .replaceAll('ph', 'f')
        .replaceAll('ck', 'k')
        .replaceAll('qu', 'kw')
        .replaceAll('x', 'ks')
        .replaceAll('z', 's');

    value = value
        .replaceAll(RegExp(r'c(?=[aou])'), 'k')
        .replaceAll(RegExp(r'c(?=[eiy])'), 's')
        .replaceAll('q', 'k')
        .replaceAll('v', 'f');

    value = value.replaceAllMapped(
      RegExp(r'(.)\1+'),
      (match) => match.group(1)!,
    );

    value = value.replaceAll(RegExp(r'[aeiou]+'), 'a');
    return value;
  }

  int _levenshtein(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    final v0 = List<int>.filled(t.length + 1, 0);
    final v1 = List<int>.filled(t.length + 1, 0);

    for (var i = 0; i <= t.length; i++) {
      v0[i] = i;
    }

    for (var i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (var j = 0; j < t.length; j++) {
        final cost = s[i] == t[j] ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce(min);
      }
      for (var j = 0; j <= t.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v1[t.length];
  }

  String _normalize(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '').trim();

  Future<void> _speakText(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> speak(String text) async {
    await _speakText(text);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}
