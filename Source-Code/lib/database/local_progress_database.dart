import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/quiz_score.dart';

class LocalProgressDatabase {
  LocalProgressDatabase({this._preferences});

  static const String _scoresKeyPrefix = 'civquiz_quiz_scores_v1_';
  static const String _dailyKeyPrefix = 'civquiz_daily_completed_v1_';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<List<QuizScore>> getScores(String userId) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString('$_scoresKeyPrefix$userId');
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final scores = decoded
          .map((item) => QuizScore.fromJson(item as Map<String, dynamic>))
          .toList();
      scores.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      return scores;
    } on FormatException {
      return const [];
    }
  }

  Future<void> saveScore(String userId, QuizScore score) async {
    final prefs = await _getPrefs();
    final existing = await getScores(userId);
    final updated = [score, ...existing.where((item) => item.id != score.id)];
    final encoded = jsonEncode(
      updated.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString('$_scoresKeyPrefix$userId', encoded);
  }

  Future<Map<String, int>> getDailySelections(String userId) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString('$_dailyKeyPrefix$userId');
    if (raw == null || raw.isEmpty) return const {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as int));
    } on FormatException {
      return const {};
    }
  }

  Future<void> saveDailySelection({
    required String userId,
    required String dailyKey,
    required int selectedIndex,
  }) async {
    final prefs = await _getPrefs();
    final existing = Map<String, int>.from(await getDailySelections(userId));
    existing[dailyKey] = selectedIndex;
    await prefs.setString('$_dailyKeyPrefix$userId', jsonEncode(existing));
  }

  Future<void> resetUserData(String userId) async {
    final prefs = await _getPrefs();
    await prefs.remove('$_scoresKeyPrefix$userId');
    await prefs.remove('$_dailyKeyPrefix$userId');
  }
}
