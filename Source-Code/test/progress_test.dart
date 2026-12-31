import 'package:civquiz/database/local_progress_database.dart';
import 'package:civquiz/model/progress_analytics.dart';
import 'package:civquiz/model/quiz_score.dart';
import 'package:civquiz/screens/progress_screen.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:civquiz/widget/weekly_performance_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProgressAnalytics computes overall accuracy, categories, and weekly points',
      () {
    final now = DateTime(2026, 12, 31);
    final scores = [
      QuizScore(
        id: '1',
        title: 'Constitution Essentials',
        category: 'Constitution',
        correctAnswers: 4,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 31),
      ),
      QuizScore(
        id: '2',
        title: 'Rights Quiz',
        category: 'Rights & Law',
        correctAnswers: 2,
        totalQuestions: 5,
        completedAt: DateTime(2026, 12, 29),
      ),
      QuizScore(
        id: '3',
        title: 'Daily Challenge: Constitution',
        category: 'Constitution',
        correctAnswers: 1,
        totalQuestions: 1,
        completedAt: DateTime(2026, 12, 31),
        isDailyChallenge: true,
      ),
    ];

    final analytics = ProgressAnalytics.fromScores(scores, now: now);
    expect(analytics.totalQuizzes, 3);
    expect(analytics.totalCorrect, 7);
    expect(analytics.totalQuestions, 11);
    expect(analytics.overallAccuracyPercent, 64);
    expect(analytics.bestPercentage, 100);
    expect(analytics.weeklyPoints, hasLength(7));
    expect(analytics.weeklyAttemptCount, 3);
    expect(analytics.weeklyPoints.last.isToday, isTrue);
    expect(analytics.weeklyPoints.last.attemptCount, 2);
    expect(analytics.weeklyPoints.last.accuracyPercent, 83);
    expect(analytics.categoryStats.first.category, 'Constitution');
    expect(analytics.categoryStats.first.accuracyPercent, 83);
  });

  testWidgets('ProgressScreen displays empty state when no history exists',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Weekly Performance'), findsOneWidget);
    expect(find.byType(WeeklyPerformanceChart), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No attempts recorded yet'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No attempts recorded yet'), findsOneWidget);
  });

  testWidgets('ProgressScreen renders accuracy, chart, and filterable history',
      (tester) async {
    final db = LocalProgressDatabase();
    final now = DateTime.now();
    await db.saveScore(
      'p_user',
      QuizScore(
        id: 'q1',
        title: 'Constitution Essentials',
        category: 'Constitution',
        correctAnswers: 4,
        totalQuestions: 5,
        completedAt: now,
      ),
    );
    await db.saveScore(
      'p_user',
      QuizScore(
        id: 'd1',
        title: 'Daily Challenge: Governance',
        category: 'Governance',
        correctAnswers: 1,
        totalQuestions: 1,
        completedAt: now,
        isDailyChallenge: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProgressScreen(userId: 'p_user', progressDatabase: db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('83%'), findsWidgets);
    expect(find.text('5/6 correct'), findsOneWidget);
    expect(find.byType(WeeklyPerformanceChart), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Accuracy by Category'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Accuracy by Category'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Daily (1)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Daily (1)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Daily Challenge: Governance'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily Challenge: Governance'), findsOneWidget);
    expect(find.text('Constitution Essentials'), findsNothing);
  });
}
