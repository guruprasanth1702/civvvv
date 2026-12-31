import 'package:civquiz/database/local_progress_database.dart';
import 'package:civquiz/model/daily_streak_summary.dart';
import 'package:civquiz/model/quiz_score.dart';
import 'package:civquiz/screens/progress_screen.dart';
import 'package:civquiz/service/achievement_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  DailyStreakSummary makeStreak({int longest = 0}) {
    return DailyStreakSummary(
      currentStreak: longest,
      longestStreak: longest,
      totalCompletedDays: longest,
      completedToday: longest > 0,
      recentDays: const [],
    );
  }

  test('new user starts with zero unlocked badges', () {
    const service = AchievementService();
    final badges = service.evaluate(scores: const [], streak: makeStreak());

    expect(badges.length, 9);
    expect(service.unlockedCount(badges), 0);
  });

  test('milestones, perfect scores, and streaks unlock expected badges', () {
    const service = AchievementService();
    final now = DateTime(2026, 12, 31);
    final scores = [
      QuizScore(
        id: '1',
        title: 'Constitution',
        category: 'Constitution',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: now,
      ),
      QuizScore(
        id: '2',
        title: 'Rights',
        category: 'Rights & Law',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: now,
      ),
      QuizScore(
        id: '3',
        title: 'Governance',
        category: 'Governance',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: now,
      ),
      QuizScore(
        id: '4',
        title: 'Civic Services',
        category: 'Civic Services',
        correctAnswers: 4,
        totalQuestions: 5,
        completedAt: now,
      ),
      QuizScore(
        id: '5',
        title: 'Daily',
        category: 'Constitution',
        correctAnswers: 1,
        totalQuestions: 1,
        completedAt: now,
        isDailyChallenge: true,
      ),
    ];

    final badges = service.evaluate(scores: scores, streak: makeStreak(longest: 7));
    final unlockedIds =
        badges.where((b) => b.isUnlocked).map((b) => b.id).toSet();

    expect(unlockedIds, containsAll([
      'first_step',
      'quiz_regular',
      'first_perfect',
      'perfect_hat_trick',
      'multi_topic_master',
      'streak_3',
      'streak_7',
    ]));
    expect(unlockedIds, isNot(contains('quiz_veteran')));
    expect(unlockedIds, isNot(contains('streak_14')));
    expect(service.unlockedCount(badges), 7);
  });

  testWidgets('ProgressScreen displays Achievements section and filters unlocked',
      (tester) async {
    final db = LocalProgressDatabase();
    await db.saveScore(
      'a_user',
      QuizScore(
        id: 'p1',
        title: 'Constitution Essentials',
        category: 'Constitution',
        correctAnswers: 5,
        totalQuestions: 5,
        completedAt: DateTime.now(),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ProgressScreen(userId: 'a_user', progressDatabase: db),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Achievements'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('2/9 unlocked'), findsOneWidget);

    await tester.tap(find.text('Unlocked (2)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('First Step'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Bullseye'), findsOneWidget);
    expect(find.text('Civic Scholar'), findsNothing);
  });
}
