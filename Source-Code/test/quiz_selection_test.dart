import 'dart:math';

import 'package:civquiz/model/quiz_pack.dart';
import 'package:civquiz/screens/quizzes_screen.dart';
import 'package:civquiz/screens/timed_quiz_screen.dart';
import 'package:civquiz/service/quiz_service.dart';
import 'package:civquiz/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('buildCustomQuiz filters by category, difficulty, and count', () {
    const service = QuizService();

    final constitutionMedium = service.buildCustomQuiz(
      category: 'Constitution',
      difficulty: QuizDifficulty.medium,
      questionCount: 5,
      random: Random(7),
    );
    expect(constitutionMedium.questions.length, 5);
    expect(
      constitutionMedium.questions.every(
        (q) =>
            q.category == 'Constitution' &&
            q.difficulty == QuizDifficulty.medium,
      ),
      isTrue,
    );
    expect(
      constitutionMedium.durationSeconds,
      5 * QuizDifficulty.medium.secondsPerQuestion,
    );

    final mixed15 = service.buildCustomQuiz(
      category: QuizService.allCategory,
      questionCount: 15,
      random: Random(11),
    );
    expect(mixed15.questions.length, 15);
    expect(mixed15.questions.map((q) => q.id).toSet().length, 15);
    expect(mixed15.durationSeconds, 15 * 18);
  });

  testWidgets('QuizzesScreen lets user customize and launch a timed quiz',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: QuizzesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Build Your Quiz'), findsOneWidget);

    await tester.tap(find.text('Rights & Law'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();

    expect(
      find.text('9 questions · 2m 15s · Hard (capped to available)'),
      findsOneWidget,
    );

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start custom quiz'));
    await tester.pumpAndSettle();

    expect(find.byType(TimedQuizScreen), findsOneWidget);
    expect(find.text('Rights & Law (Hard)'), findsOneWidget);
    expect(find.text('Question 1 of 9'), findsOneWidget);
    expect(find.text('02:15'), findsOneWidget);
  });
}
