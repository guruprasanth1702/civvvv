import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

import '../database/local_auth_database.dart';
import '../model/app_language.dart';
import '../model/user_account.dart';

class AuthResult {
  const AuthResult._({
    this.user,
    this.errorMessage,
  });

  const AuthResult.success(UserAccount user) : this._(user: user);

  const AuthResult.failure(String message) : this._(errorMessage: message);

  final UserAccount? user;
  final String? errorMessage;

  bool get isSuccess => user != null;
}

class AuthService {
  AuthService({
    LocalAuthDatabase? database,
    this.hashIterations = 10000,
  }) : _database = database ?? LocalAuthDatabase();

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  final LocalAuthDatabase _database;
  final int hashIterations;

  Future<AuthResult> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final cleanName = displayName.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) {
      return const AuthResult.failure('Please enter at least 2 characters for your name.');
    }
    if (!_emailPattern.hasMatch(cleanEmail)) {
      return const AuthResult.failure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult.failure('Password must be at least 6 characters.');
    }

    final existing = await _database.findByEmail(cleanEmail);
    if (existing != null) {
      return const AuthResult.failure('An account with this email already exists on this device.');
    }

    final saltBytes = _generateSalt(16);
    final hashBytes = _pbkdf2HmacSha256(
      password: utf8.encode(password),
      salt: saltBytes,
      iterations: hashIterations,
      keyLength: 32,
    );

    final account = UserAccount(
      id: _generateId(),
      displayName: cleanName,
      email: cleanEmail,
      passwordHash: base64Encode(hashBytes),
      passwordSalt: base64Encode(saltBytes),
      createdAt: DateTime.now(),
    );

    await _database.saveAccount(account);
    await _database.setActiveSessionId(account.id);
    return AuthResult.success(account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!_emailPattern.hasMatch(cleanEmail) || password.isEmpty) {
      return const AuthResult.failure('Invalid email or password.');
    }

    final account = await _database.findByEmail(cleanEmail);
    if (account == null) {
      return const AuthResult.failure('Invalid email or password.');
    }

    final saltBytes = base64Decode(account.passwordSalt);
    final expectedHash = base64Decode(account.passwordHash);
    final actualHash = _pbkdf2HmacSha256(
      password: utf8.encode(password),
      salt: saltBytes,
      iterations: hashIterations,
      keyLength: expectedHash.length,
    );

    if (!_constantTimeEquals(expectedHash, actualHash)) {
      return const AuthResult.failure('Invalid email or password.');
    }

    await _database.setActiveSessionId(account.id);
    return AuthResult.success(account);
  }

  Future<UserAccount> continueAsGuest() async {
    final guest = UserAccount.guest();
    await _database.setActiveSessionId(guest.id);
    return guest;
  }

  Future<UserAccount?> restoreSession() async {
    final activeId = await _database.getActiveSessionId();
    if (activeId == null) return null;
    if (activeId == UserAccount.guestId) return UserAccount.guest();
    return _database.findById(activeId);
  }

  Future<void> signOut() async {
    await _database.setActiveSessionId(null);
  }

  Future<bool> isOnboardingComplete() {
    return _database.isOnboardingComplete();
  }

  Future<void> markOnboardingComplete() {
    return _database.setOnboardingComplete(true);
  }

  Future<AuthResult> updateDisplayName({
    required String userId,
    required String displayName,
  }) async {
    final cleanName = displayName.trim();
    if (cleanName.length < 2) {
      return const AuthResult.failure(
        'Please enter at least 2 characters for your name.',
      );
    }

    final existing = await _database.findById(userId);
    if (existing == null) {
      return const AuthResult.failure('Account not found on this device.');
    }

    final updated = UserAccount(
      id: existing.id,
      displayName: cleanName,
      email: existing.email,
      passwordHash: existing.passwordHash,
      passwordSalt: existing.passwordSalt,
      createdAt: existing.createdAt,
    );
    await _database.saveAccount(updated);
    return AuthResult.success(updated);
  }

  Future<ThemeMode> getThemeMode() async {
    final raw = await _database.getThemeModeName();
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _database.setThemeModeName(mode.name);
  }

  Future<AppLanguage> getLanguage() async {
    final raw = await _database.getLanguageCode();
    return AppLanguage.fromCode(raw);
  }

  Future<void> setLanguage(AppLanguage language) {
    return _database.setLanguageCode(language.code);
  }

  static Uint8List _generateSalt(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  static String _generateId() {
    final random = Random.secure();
    final bytes = List<int>.generate(12, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static Uint8List _pbkdf2HmacSha256({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int keyLength,
  }) {
    final hmac = Hmac(sha256, password);
    const hashLength = 32;
    final blocks = (keyLength + hashLength - 1) ~/ hashLength;
    final derived = BytesBuilder(copy: false);

    for (var blockIndex = 1; blockIndex <= blocks; blockIndex++) {
      final blockInput = BytesBuilder(copy: false)
        ..add(salt)
        ..addByte((blockIndex >> 24) & 0xFF)
        ..addByte((blockIndex >> 16) & 0xFF)
        ..addByte((blockIndex >> 8) & 0xFF)
        ..addByte(blockIndex & 0xFF);

      var u = hmac.convert(blockInput.toBytes()).bytes;
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      derived.add(t);
    }

    return Uint8List.fromList(derived.toBytes().sublist(0, keyLength));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
