import 'package:civquiz/app.dart';
import 'package:civquiz/screens/auth_screen.dart';
import 'package:civquiz/screens/onboarding_screen.dart';
import 'package:civquiz/service/auth_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:civquiz/widget/civquiz_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash screen shows logo animation and navigates to onboarding',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(authService: AuthService(hashIterations: 200)),
    );

    expect(find.byType(CivQuizLogo), findsOneWidget);
    expect(find.text('CivQuiz'), findsOneWidget);
    expect(find.text('Offline ready'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Civic Guides'), findsOneWidget);
  });

  testWidgets('Onboarding swipes through three screens and reaches auth screen',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(
        authService: AuthService(hashIterations: 200),
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Civic Guides'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Quizzes'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Progress Tracking'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });

  testWidgets('Auth screen supports guest login and returning to sign in',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(
        authService: AuthService(hashIterations: 200),
        showSplash: false,
        showOnboarding: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text('Welcome, Guest'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sign in or register'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Sign in or register'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('Auth screen registers a local account and signs in',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(
        authService: AuthService(hashIterations: 200),
        showSplash: false,
        showOnboarding: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Priya Sharma');
    await tester.enterText(fields.at(1), 'priya@example.com');
    await tester.enterText(fields.at(2), 'civquiz123');
    await tester.enterText(fields.at(3), 'civquiz123');

    await tester.ensureVisible(find.text('Create account').last);
    await tester.tap(find.text('Create account').last);
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text('Welcome back, Priya'), findsOneWidget);
  });

  testWidgets('CivQuiz app shell renders five navigation tabs and switches views',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(
        authService: AuthService(hashIterations: 200),
        showSplash: false,
        showOnboarding: false,
        requireAuth: false,
      ),
    );

    expect(find.text('CivQuiz'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(
      find.text('Step-by-step procedures & verified portals'),
      findsOneWidget,
    );

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Offline question packs'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Local scores & history'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Account & offline settings'), findsOneWidget);
  });

  test('AppTheme uses navy blue, white, saffron, and green palette', () {
    final lightScheme = AppTheme.light.colorScheme;
    expect(lightScheme.primary, AppColors.navy);
    expect(lightScheme.onPrimary, AppColors.white);
    expect(lightScheme.secondary, AppColors.saffron);
    expect(lightScheme.tertiary, AppColors.green);
    expect(lightScheme.surface, AppColors.white);

    final darkScheme = AppTheme.dark.colorScheme;
    expect(darkScheme.brightness, Brightness.dark);
    expect(darkScheme.secondary, AppColors.saffron);
    expect(darkScheme.tertiary, AppColors.greenLight);
    expect(darkScheme.onSurface, AppColors.white);
  });
}
