import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  // Basic integer helpers
  static Future<void> saveStars(String key, int stars) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, stars);
  }

  static Future<int> loadStars(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? 0;
  }

  static Future<void> saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  static Future<int> loadInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? 0;
  }

  // Quiz history helpers. Stores a list of JSON-encoded entries under 'quiz_history'.
  // Each entry is a map with keys: 'date' (ISO string), 'score', 'total', 'stars'.
  static const String _quizHistoryKey = 'quiz_history';
  static const String _quizInitKey = 'quiz_history_initialized';

  static Future<void> saveQuizResult(Map<String, dynamic> entry) async {
    // Defensive: ignore entries with no questions
    try {
      final int total = (entry['total'] is int) ? entry['total'] as int : int.tryParse('${entry['total']}') ?? 0;
      if (total <= 0) return;
    } catch (_) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    // mark that quiz history has been initialized by a real save
    await prefs.setBool(_quizInitKey, true);
    final List<String> existing = prefs.getStringList(_quizHistoryKey) ?? <String>[];
    existing.add(json.encode(entry));
    await prefs.setStringList(_quizHistoryKey, existing);
  }

  static Future<List<Map<String, dynamic>>> loadQuizHistory() async {
    final prefs = await SharedPreferences.getInstance();
    // If no real quiz save has occurred yet (first run), clear any existing stored history
    final bool initialized = prefs.getBool(_quizInitKey) ?? false;
    if (!initialized) {
      // remove any pre-populated or leftover history so UI stays empty until user actually completes a quiz
      await prefs.remove(_quizHistoryKey);
      await prefs.setBool(_quizInitKey, true);
      return <Map<String, dynamic>>[];
    }

    final List<String>? raw = prefs.getStringList(_quizHistoryKey);
    // Debug: show raw stored quiz history for inspection
    try {
      // ignore: avoid_print
      print('PrefsService: raw quiz_history=${raw ?? []}');
    } catch (_) {}
    if (raw == null) return <Map<String, dynamic>>[];
    final List<Map<String, dynamic>> parsed = [];
    for (final s in raw) {
      try {
        final Map<String, dynamic> m = Map<String, dynamic>.from(json.decode(s) as Map);
        final int total = (m['total'] is int) ? m['total'] as int : int.tryParse('${m['total']}') ?? 0;
        final int score = (m['score'] is int) ? m['score'] as int : int.tryParse('${m['score']}') ?? 0;
        // Only keep entries with a positive total and sensible score
        if (total > 0 && score >= 0 && score <= total) {
          parsed.add(m);
        }
      } catch (_) {
        // skip malformed entry
      }
    }

    // Debug: show parsed entries
    try {
      // ignore: avoid_print
      print('PrefsService: parsed quiz_history=$parsed');
    } catch (_) {}

    // If we removed invalid entries, persist the cleaned list back to prefs
    if (parsed.length != (raw.length)) {
      final List<String> cleaned = parsed.map((m) => json.encode(m)).toList();
      await prefs.setStringList(_quizHistoryKey, cleaned);
    }

    return parsed;
  }

  static Future<void> clearQuizHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_quizHistoryKey);
    // keep initialized flag true so we don't auto-clear again on next load
    await prefs.setBool(_quizInitKey, true);
  }
}
