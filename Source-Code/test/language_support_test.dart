import 'package:civquiz/app.dart';
import 'package:civquiz/core/app_strings.dart';
import 'package:civquiz/model/app_language.dart';
import 'package:civquiz/service/auth_service.dart';
import 'package:civquiz/service/civic_content_localizer.dart';
import 'package:civquiz/service/civic_guide_service.dart';
import 'package:civquiz/service/home_dashboard_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AuthService persists selected language preference', () async {
    final auth = AuthService(hashIterations: 200);
    expect(await auth.getLanguage(), AppLanguage.english);

    await auth.setLanguage(AppLanguage.tamil);
    expect(await auth.getLanguage(), AppLanguage.tamil);

    await auth.setLanguage(AppLanguage.english);
    expect(await auth.getLanguage(), AppLanguage.english);
  });

  test('all civic guides have complete Tamil translations keeping official URLs',
      () {
    const service = CivicGuideService();
    final guides = service.getGuides();

    for (final guide in guides) {
      final ta = CivicContentLocalizer.localizeGuide(guide, AppLanguage.tamil);
      expect(ta.title, isNot(guide.title));
      expect(ta.summary, isNot(guide.summary));
      expect(ta.eligibility.length, guide.eligibility.length);
      expect(ta.documents.length, guide.documents.length);
      expect(ta.steps.length, guide.steps.length);
      expect(
        ta.references.map((r) => r.url).toList(),
        guide.references.map((r) => r.url).toList(),
      );
    }
  });

  test('all daily challenges have complete Tamil translations', () {
    final service = HomeDashboardService();
    final seen = <String>{};

    for (var day = 0; day < 7; day++) {
      final challenge = service.challengeForDate(
        DateTime(2026, 12, 25).add(Duration(days: day)),
      );
      if (!seen.add(challenge.id)) continue;

      final ta = CivicContentLocalizer.localizeDailyChallenge(
        challenge,
        AppLanguage.tamil,
      );
      expect(ta.question, isNot(challenge.question));
      expect(ta.options.length, challenge.options.length);
      expect(ta.correctIndex, challenge.correctIndex);
      expect(ta.explanation, isNot(challenge.explanation));
    }

    expect(seen.length, 7);
    expect(AppStrings.tamil.navHome, 'முகப்பு');
    expect(AppStrings.tamil.navGuide, 'வழிகாட்டி');
  });

  testWidgets('switching language to Tamil updates UI navigation and content',
      (tester) async {
    await tester.pumpWidget(
      CivQuizApp(
        authService: AuthService(hashIterations: 200),
        showSplash: false,
        showOnboarding: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('தமிழ்'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('வழிகாட்டி'), findsOneWidget);
    expect(find.text('வினாடி வினா'), findsOneWidget);
    expect(find.text('முன்னேற்றம்'), findsOneWidget);
    expect(find.text('சுயவிவரம்'), findsWidgets);

    await tester.tap(find.text('வழிகாட்டி'));
    await tester.pumpAndSettle();
    expect(
      find.text('தகவல் அறியும் உரிமை (RTI) விண்ணப்பம் தாக்கல்'),
      findsOneWidget,
    );
  });
}
