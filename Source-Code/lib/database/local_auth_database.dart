import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/user_account.dart';

class LocalAuthDatabase {
  LocalAuthDatabase({this._preferences});

  static const String _accountsKey = 'civquiz_local_accounts_v1';
  static const String _activeSessionKey = 'civquiz_active_user_id_v1';
  static const String _onboardingDoneKey = 'civquiz_onboarding_done_v1';
  static const String _themeModeKey = 'civquiz_theme_mode_v1';
  static const String _languageCodeKey = 'civquiz_language_code_v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<List<UserAccount>> getAccounts() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => UserAccount.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<UserAccount?> findByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final accounts = await getAccounts();
    for (final account in accounts) {
      if (account.email == normalized) return account;
    }
    return null;
  }

  Future<UserAccount?> findById(String id) async {
    final accounts = await getAccounts();
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  Future<void> saveAccount(UserAccount account) async {
    final prefs = await _getPrefs();
    final existing = (await getAccounts())
        .where((item) => item.id != account.id && item.email != account.email)
        .toList();
    existing.add(account);

    final encoded = jsonEncode(
      existing.map((item) => item.toJson()).toList(growable: false),
    );
    await prefs.setString(_accountsKey, encoded);
  }

  Future<String?> getActiveSessionId() async {
    final prefs = await _getPrefs();
    return prefs.getString(_activeSessionKey);
  }

  Future<void> setActiveSessionId(String? userId) async {
    final prefs = await _getPrefs();
    if (userId == null) {
      await prefs.remove(_activeSessionKey);
    } else {
      await prefs.setString(_activeSessionKey, userId);
    }
  }

  Future<bool> isOnboardingComplete() async {
    final prefs = await _getPrefs();
    return prefs.getBool(_onboardingDoneKey) ?? false;
  }

  Future<void> setOnboardingComplete(bool completed) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_onboardingDoneKey, completed);
  }

  Future<String?> getThemeModeName() async {
    final prefs = await _getPrefs();
    return prefs.getString(_themeModeKey);
  }

  Future<void> setThemeModeName(String modeName) async {
    final prefs = await _getPrefs();
    await prefs.setString(_themeModeKey, modeName);
  }

  Future<String?> getLanguageCode() async {
    final prefs = await _getPrefs();
    return prefs.getString(_languageCodeKey);
  }

  Future<void> setLanguageCode(String code) async {
    final prefs = await _getPrefs();
    await prefs.setString(_languageCodeKey, code);
  }
}
