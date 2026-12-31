import 'package:civquiz/database/local_progress_database.dart';
import 'package:civquiz/model/quiz_score.dart';
import 'package:civquiz/screens/profile_screen.dart';
import 'package:civquiz/service/auth_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('updateDisplayName persists renamed local account', () async {
    final auth = AuthService(hashIterations: 200);
    final registered = await auth.register(
      displayName: 'Ravi Kumar',
      email: 'ravi@example.com',
      password: 'password123',
    );
    expect(registered.isSuccess, isTrue);

    final invalid = await auth.updateDisplayName(
      userId: registered.user!.id,
      displayName: 'R',
    );
    expect(invalid.isSuccess, isFalse);

    final updated = await auth.updateDisplayName(
      userId: registered.user!.id,
      displayName: 'Ravi Sharma',
    );
    expect(updated.isSuccess, isTrue);
    expect(updated.user?.displayName, 'Ravi Sharma');

    final restored = await auth.restoreSession();
    expect(restored?.displayName, 'Ravi Sharma');
  });

  test('AuthService persists theme mode preference', () async {
    final auth = AuthService(hashIterations: 200);
    expect(await auth.getThemeMode(), ThemeMode.system);

    await auth.setThemeMode(ThemeMode.dark);
    expect(await auth.getThemeMode(), ThemeMode.dark);

    await auth.setThemeMode(ThemeMode.light);
    expect(await auth.getThemeMode(), ThemeMode.light);
  });

  test('LocalProgressDatabase.resetUserData clears only target user', () async {
    final db = LocalProgressDatabase();
    await db.saveScore(
      'u1',
      QuizScore(
        id: 's1',
        title: 'Quiz 1',
        category: 'Constitution',
        correctAnswers: 4,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 31),
      ),
    );
    await db.saveDailySelection(
      userId: 'u1',
      dailyKey: '2026-12-31',
      selectedIndex: 1,
    );
    await db.saveScore(
      'u2',
      QuizScore(
        id: 's2',
        title: 'Quiz 2',
        category: 'Governance',
        correctAnswers: 3,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 31),
      ),
    );

    await db.resetUserData('u1');
    expect(await db.getScores('u1'), isEmpty);
    expect(await db.getDailySelections('u1'), isEmpty);
    expect(await db.getScores('u2'), hasLength(1));
  });

  testWidgets('ProfileScreen edits name, changes theme, and resets progress',
      (tester) async {
    final auth = AuthService(hashIterations: 200);
    final registered = await auth.register(
      displayName: 'Ananya Rao',
      email: 'ananya@example.com',
      password: 'password123',
    );
    final user = registered.user!;
    final db = LocalProgressDatabase();
    await db.saveScore(
      user.id,
      QuizScore(
        id: 's1',
        title: 'Constitution Essentials',
        category: 'Constitution',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: DateTime.now(),
      ),
    );

    String? updatedName;
    ThemeMode? selectedTheme;
    var resetCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProfileScreen(
            currentUser: user,
            authService: auth,
            progressDatabase: db,
            onUserUpdated: (u) => updatedName = u.displayName,
            onThemeModeChanged: (mode) => selectedTheme = mode,
            onProgressReset: () => resetCalled = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ananya Menon');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(updatedName, 'Ananya Menon');

    await tester.scrollUntilVisible(
      find.text('Dark'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(selectedTheme, ThemeMode.dark);

    await tester.scrollUntilVisible(
      find.text('Reset progress'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(resetCalled, isTrue);
    expect(await db.getScores(user.id), isEmpty);
  });
}
