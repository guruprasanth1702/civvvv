import 'package:civquiz/database/local_progress_database.dart';
import 'package:civquiz/model/quiz_score.dart';
import 'package:civquiz/screens/home_screen.dart';
import 'package:civquiz/service/home_dashboard_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('HomeDashboardService returns deterministic daily challenge by date', () {
    final service = HomeDashboardService();
    final day1 = service.challengeForDate(DateTime(2026, 12, 31));
    final day1Again = service.challengeForDate(DateTime(2026, 12, 31));
    final day2 = service.challengeForDate(DateTime(2027, 1, 1));

    expect(day1.id, day1Again.id);
    expect(day1.id, isNot(day2.id));
  });

  test('submitDailyAnswer persists completion and updates recent scores per user',
      () async {
    final service = HomeDashboardService();
    final now = DateTime(2026, 12, 31, 12, 0);
    final challenge = service.challengeForDate(now);

    final result = await service.submitDailyAnswer(
      userId: 'user_a',
      selectedIndex: challenge.correctIndex,
      now: now,
    );

    expect(result.isDailyCompleted, isTrue);
    expect(result.isDailyCorrect, isTrue);
    expect(result.recentScores, hasLength(1));
    expect(result.recentScores.first.percentage, 100);
    expect(result.recentScores.first.isDailyChallenge, isTrue);

    final otherUser = await service.loadDashboard(userId: 'user_b', now: now);
    expect(otherUser.isDailyCompleted, isFalse);
    expect(otherUser.recentScores, isEmpty);
  });

  test('LocalProgressDatabase sorts scores newest first', () async {
    final db = LocalProgressDatabase();
    await db.saveScore(
      'u1',
      QuizScore(
        id: 'old',
        title: 'Constitution Basics',
        category: 'Constitution',
        correctAnswers: 3,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 20),
      ),
    );
    await db.saveScore(
      'u1',
      QuizScore(
        id: 'new',
        title: 'Fundamental Rights',
        category: 'Rights',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 30),
      ),
    );

    final scores = await db.getScores('u1');
    expect(scores.map((s) => s.id).toList(), ['new', 'old']);
  });

  testWidgets('HomeScreen displays banner, daily challenge, and updates scores',
      (tester) async {
    final service = HomeDashboardService();
    final challenge = service.challengeForDate(DateTime.now());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            onExploreQuizzes: () {},
            dashboardService: service,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Guest'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Daily Challenge'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily Challenge'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('No quiz scores yet'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent Quiz Scores'), findsOneWidget);
    expect(find.text('No quiz scores yet'), findsOneWidget);

    await tester.ensureVisible(
      find.text(challenge.options[challenge.correctIndex]),
    );
    await tester.tap(find.text(challenge.options[challenge.correctIndex]));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Check answer'));
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(find.text('Solved'), findsOneWidget);
    expect(
      find.text('Correct! Score saved to your history.'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Daily Challenge: ${challenge.topic}'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily Challenge: ${challenge.topic}'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1 day streak'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1 day streak'), findsOneWidget);
    expect(find.text('Best: 1d · 1 total'), findsOneWidget);
  });

  test('computeStreak calculates current, longest, and broken streaks', () {
    final service = HomeDashboardService();
    final now = DateTime(2026, 12, 31);

    final empty = service.computeStreak(const [], now: now);
    expect(empty.currentStreak, 0);
    expect(empty.longestStreak, 0);
    expect(empty.completedToday, isFalse);
    expect(empty.recentDays, hasLength(7));

    final activeToday = service.computeStreak(
      ['2026-12-28', '2026-12-29', '2026-12-30', '2026-12-31'],
      now: now,
    );
    expect(activeToday.currentStreak, 4);
    expect(activeToday.longestStreak, 4);
    expect(activeToday.completedToday, isTrue);

    final pendingToday = service.computeStreak(
      ['2026-12-28', '2026-12-29', '2026-12-30'],
      now: now,
    );
    expect(pendingToday.currentStreak, 3);
    expect(pendingToday.longestStreak, 3);
    expect(pendingToday.completedToday, isFalse);

    final brokenWithOlderBest = service.computeStreak(
      [
        '2026-12-01',
        '2026-12-02',
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
        '2026-12-30',
        '2026-12-31',
      ],
      now: now,
    );
    expect(brokenWithOlderBest.currentStreak, 2);
    expect(brokenWithOlderBest.longestStreak, 5);
    expect(brokenWithOlderBest.totalCompletedDays, 7);
  });

  test('buildDailyQuiz creates 5 unique deterministic questions per date', () {
    final service = HomeDashboardService();
    final dayA = service.buildDailyQuiz(DateTime(2026, 12, 31));
    final dayAAgain = service.buildDailyQuiz(DateTime(2026, 12, 31));
    final dayB = service.buildDailyQuiz(DateTime(2027, 1, 1));

    expect(dayA.questions, hasLength(5));
    expect(dayA.questions.map((q) => q.id).toSet(), hasLength(5));
    expect(
      dayA.questions.map((q) => q.id).toList(),
      dayAAgain.questions.map((q) => q.id).toList(),
    );
    expect(
      dayA.questions.map((q) => q.id).toList(),
      isNot(dayB.questions.map((q) => q.id).toList()),
    );
  });
}
