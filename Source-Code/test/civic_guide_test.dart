import 'package:civquiz/database/local_guide_database.dart';
import 'package:civquiz/screens/civic_guide_detail_screen.dart';
import 'package:civquiz/screens/civic_guide_screen.dart';
import 'package:civquiz/service/civic_guide_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'every civic guide has eligibility, documents, steps, and official HTTPS references',
      () {
    const service = CivicGuideService();
    final guides = service.getGuides();

    expect(guides.length, greaterThanOrEqualTo(6));
    for (final guide in guides) {
      expect(guide.eligibility, isNotEmpty);
      expect(guide.documents, isNotEmpty);
      expect(guide.steps.length, greaterThanOrEqualTo(3));
      expect(guide.references, isNotEmpty);
      for (final ref in guide.references) {
        expect(ref.url.startsWith('https://'), isTrue);
      }
    }
  });

  test('CivicGuideService filters by category and search query', () {
    const service = CivicGuideService();
    final identity = service.getGuides(category: 'Identity');
    expect(identity, isNotEmpty);
    expect(identity.every((g) => g.category == 'Identity'), isTrue);

    final rti = service.getGuides(query: 'RTI');
    expect(rti.length, 1);
    expect(rti.first.id, 'rti_application');

    final uidai = service.getGuides(query: 'UIDAI');
    expect(uidai.length, 1);
    expect(uidai.first.id, 'aadhaar_update');

    final eci = service.getGuides(query: 'ECI');
    expect(eci.length, 1);
    expect(eci.first.id, 'voter_id_registration');

    final empty = service.getGuides(query: 'nonexistent-procedure-xyz');
    expect(empty, isEmpty);
  });

  test('LocalGuideDatabase toggles bookmarks independently per user', () async {
    final db = LocalGuideDatabase();
    expect(await db.getBookmarks('u1'), isEmpty);

    final added = await db.toggleBookmark(
      userId: 'u1',
      guideId: 'rti_application',
    );
    expect(added, isTrue);
    expect(await db.getBookmarks('u1'), {'rti_application'});
    expect(await db.getBookmarks('u2'), isEmpty);

    final removed = await db.toggleBookmark(
      userId: 'u1',
      guideId: 'rti_application',
    );
    expect(removed, isFalse);
    expect(await db.getBookmarks('u1'), isEmpty);
  });

  testWidgets('CivicGuideScreen saves bookmarks and filters saved guides',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: CivicGuideScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved (0)'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark guide').first);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);

    await tester.tap(find.text('Saved (1)'));
    await tester.pumpAndSettle();
    expect(
      find.text('File a Right to Information (RTI) Request'),
      findsOneWidget,
    );
    expect(
      find.text('Register or Update Your Voter ID (EPIC)'),
      findsNothing,
    );

    await tester.tap(find.text('File a Right to Information (RTI) Request'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Saved (0)'), findsOneWidget);
    expect(find.text('No bookmarked guides yet'), findsOneWidget);
  });

  test('LocalGuideDatabase persists and clears checklist state per user',
      () async {
    final db = LocalGuideDatabase();
    await db.saveChecklist(
      userId: 'u1',
      guideId: 'rti_application',
      state: const GuideChecklistState(
        checkedDocs: {0, 2},
        completedSteps: {1},
      ),
    );

    final loaded = await db.loadChecklist(
      userId: 'u1',
      guideId: 'rti_application',
    );
    expect(loaded.checkedDocs, {0, 2});
    expect(loaded.completedSteps, {1});

    final otherUser = await db.loadChecklist(
      userId: 'u2',
      guideId: 'rti_application',
    );
    expect(otherUser.checkedDocs, isEmpty);
    expect(otherUser.completedSteps, isEmpty);

    await db.clearChecklist(userId: 'u1', guideId: 'rti_application');
    final cleared = await db.loadChecklist(
      userId: 'u1',
      guideId: 'rti_application',
    );
    expect(cleared.checkedDocs, isEmpty);
    expect(cleared.completedSteps, isEmpty);
  });

  testWidgets(
      'CivicGuideScreen searches guides and shows eligibility, docs, and interactive checklist',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: CivicGuideScreen()),
      ),
    );

    expect(find.text('Civic Guide'), findsOneWidget);
    expect(
      find.text('File a Right to Information (RTI) Request'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'RTI');
    await tester.pumpAndSettle();

    expect(
      find.text('File a Right to Information (RTI) Request'),
      findsOneWidget,
    );
    expect(
      find.text('Register or Update Your Voter ID (EPIC)'),
      findsNothing,
    );

    await tester.tap(find.text('File a Right to Information (RTI) Request'));
    await tester.pumpAndSettle();

    expect(find.byType(CivicGuideDetailScreen), findsOneWidget);
    expect(find.text('Readiness Checklist'), findsOneWidget);
    expect(find.text('0/9 ready'), findsOneWidget);
    expect(find.text('Eligibility'), findsOneWidget);
    expect(find.text('Must be a citizen of India'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Required Documents'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Required Documents'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Active email address and mobile number for OTP alerts'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(
      find.text('Active email address and mobile number for OTP alerts'),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Open the official Central RTI portal'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open the official Central RTI portal'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('1/5 done'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1/5 done'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Readiness Checklist'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.text('2/9 ready'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('0/9 ready'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('https://www.rtionline.gov.in'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Verified Official References'), findsOneWidget);
    expect(find.text('https://www.rtionline.gov.in'), findsOneWidget);
  });
}
