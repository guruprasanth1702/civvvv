import 'package:civquiz/app.dart';
import 'package:civquiz/screens/profile_screen.dart';
import 'package:civquiz/screens/progress_screen.dart';
import 'package:civquiz/service/auth_service.dart';
import 'package:civquiz/service/home_dashboard_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('End-to-end journey syncs Home, Guide, Progress, and Profile',
      (tester) async {
    final authService = AuthService(hashIterations: 200);
    final dashboardService = HomeDashboardService();
    final todayChallenge = dashboardService.challengeForDate(DateTime.now());

    await tester.pumpWidget(
      CivQuizApp(
        authService: authService,
        dashboardService: dashboardService,
        showSplash: false,
        showOnboarding: false,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Register local account
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Karthik Raj');
    await tester.enterText(fields.at(1), 'karthik@example.com');
    await tester.enterText(fields.at(2), 'civquiz2026');
    await tester.enterText(fields.at(3), 'civquiz2026');
    await tester.ensureVisible(find.text('Create account').last);
    await tester.tap(find.text('Create account').last);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Karthik'), findsOneWidget);

    // 2. Complete today's Daily Challenge on Home
    await tester.scrollUntilVisible(
      find.text(todayChallenge.options[todayChallenge.correctIndex]),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(
      find.text(todayChallenge.options[todayChallenge.correctIndex]),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(todayChallenge.options[todayChallenge.correctIndex]),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Check answer'));
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    expect(find.text('Solved'), findsOneWidget);

    // 3. Bookmark a civic guide on Guide tab
    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark guide').first);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);

    // 4. Verify Progress tab immediately reflects Daily Challenge + badges
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    final progressScroll = find
        .descendant(
          of: find.byType(ProgressScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(find.text('100%'), findsWidgets);
    expect(find.text('1/1 correct'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('2/9 unlocked'),
      250,
      scrollable: progressScroll,
    );
    expect(find.text('2/9 unlocked'), findsOneWidget);

    // 5. Verify Profile tab shows live achievements & switch to Dark theme
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    final profileScroll = find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(find.text('Karthik Raj'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dark'),
      250,
      scrollable: profileScroll,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.colorScheme.brightness, Brightness.dark);

    // 6. Reset progress and verify live sync back to Progress tab
    await tester.scrollUntilVisible(
      find.text('Reset progress'),
      250,
      scrollable: profileScroll,
    );
    await tester.drag(profileScroll, const Offset(0, -180));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('0/0 correct'),
      -300,
      scrollable: progressScroll,
    );
    expect(find.text('0/0 correct'), findsOneWidget);
  });

  testWidgets('Dark theme renders cleanly on MainShell without errors',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const MainShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CivQuiz'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
