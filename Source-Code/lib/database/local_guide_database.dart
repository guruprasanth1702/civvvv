import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class GuideChecklistState {
  const GuideChecklistState({
    this.checkedDocs = const {},
    this.completedSteps = const {},
  });

  final Set<int> checkedDocs;
  final Set<int> completedSteps;

  Map<String, dynamic> toJson() {
    return {
      'checkedDocs': checkedDocs.toList()..sort(),
      'completedSteps': completedSteps.toList()..sort(),
    };
  }

  factory GuideChecklistState.fromJson(Map<String, dynamic> json) {
    return GuideChecklistState(
      checkedDocs: ((json['checkedDocs'] as List<dynamic>?) ?? const [])
          .cast<int>()
          .toSet(),
      completedSteps: ((json['completedSteps'] as List<dynamic>?) ?? const [])
          .cast<int>()
          .toSet(),
    );
  }
}

class LocalGuideDatabase {
  LocalGuideDatabase({this._preferences});

  static const String _keyPrefix = 'civquiz_guide_checklist_v1_';
  static const String _bookmarksKeyPrefix = 'civquiz_guide_bookmarks_v1_';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  String _key(String userId, String guideId) => '$_keyPrefix${userId}_$guideId';

  Future<GuideChecklistState> loadChecklist({
    required String userId,
    required String guideId,
  }) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_key(userId, guideId));
    if (raw == null || raw.isEmpty) return const GuideChecklistState();

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return GuideChecklistState.fromJson(decoded);
    } on FormatException {
      return const GuideChecklistState();
    }
  }

  Future<void> saveChecklist({
    required String userId,
    required String guideId,
    required GuideChecklistState state,
  }) async {
    final prefs = await _getPrefs();
    await prefs.setString(_key(userId, guideId), jsonEncode(state.toJson()));
  }

  Future<void> clearChecklist({
    required String userId,
    required String guideId,
  }) async {
    final prefs = await _getPrefs();
    await prefs.remove(_key(userId, guideId));
  }

  Future<Set<String>> getBookmarks(String userId) async {
    final prefs = await _getPrefs();
    final raw = prefs.getStringList('$_bookmarksKeyPrefix$userId');
    return raw?.toSet() ?? <String>{};
  }

  Future<bool> toggleBookmark({
    required String userId,
    required String guideId,
  }) async {
    final prefs = await _getPrefs();
    final bookmarks = await getBookmarks(userId);
    final isNowSaved = bookmarks.add(guideId);
    if (!isNowSaved) {
      bookmarks.remove(guideId);
    }
    final sorted = bookmarks.toList()..sort();
    await prefs.setStringList('$_bookmarksKeyPrefix$userId', sorted);
    return isNowSaved;
  }

  Future<void> resetUserChecklists(String userId) async {
    final prefs = await _getPrefs();
    final prefix = '$_keyPrefix${userId}_';
    final keysToRemove =
        prefs.getKeys().where((key) => key.startsWith(prefix)).toList();
    for (final key in keysToRemove) {
      await prefs.remove(key);
    }
  }
}
