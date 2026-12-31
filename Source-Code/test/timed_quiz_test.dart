import 'package:civquiz/database/local_progress_database.dart';
import 'package:civquiz/model/quiz_result_summary.dart';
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

  test('all quiz packs contain valid questions and explanations', () {
    const service = QuizService();
    final packs = service.getQuizPacks();

    expect(packs.length, greaterThanOrEqualTo(4));
    for (final pack in packs) {
      expect(pack.durationSeconds, greaterThan(0));
      expect(pack.questions.length, greaterThanOrEqualTo(5));
      for (final q in pack.questions) {
        expect(q.options.length, greaterThanOrEqualTo(2));
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        expect(q.explanation, isNotEmpty);
      }
    }
  });

  test('countCorrectAnswers handles correct, wrong, and unanswered entries', () {
    const service = QuizService();
    final pack = service.getQuizPacks().first;

    final answers = <int, int>{
      0: pack.questions[0].correctIndex,
      1: (pack.questions[1].correctIndex + 1) % pack.questions[1].options.length,
      2: pack.questions[2].correctIndex,
    };

    expect(service.countCorrectAnswers(pack, answers), 2);
  });

  testWidgets('TimedQuizScreen auto-submits when countdown reaches 00:00',
      (tester) async {
    const service = QuizService();
    final pack = service.getQuizPacks().first;
    final db = LocalProgressDatabase();
    var completedCallbackCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TimedQuizScreen(
          pack: pack,
          userId: 'quiz_user',
          progressDatabase: db,
          durationOverrideSeconds: 3,
          onQuizCompleted: () => completedCallbackCount++,
        ),
      ),
    );

    expect(find.text('00:03'), findsOneWidget);

    await tester.tap(
      find.text(pack.questions[0].options[pack.questions[0].correctIndex]),
    );
    await tester.pump();

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:02'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      find.text("Time's up! Quiz submitted automatically."),
      findsOneWidget,
    );
    expect(find.text('1 / ${pack.questions.length} Correct'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Incorrect'), findsOneWidget);
    expect(find.text('Unanswered'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Correct (1)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Correct (1)'), findsOneWidget);
    expect(find.text('Incorrect (0)'), findsOneWidget);
    expect(
      find.text('Unanswered (${pack.questions.length - 1})'),
      findsOneWidget,
    );
    expect(completedCallbackCount, 1);

    final scores = await db.getScores('quiz_user');
    expect(scores, hasLength(1));
    expect(scores.first.title, pack.title);
    expect(scores.first.correctAnswers, 1);
    expect(scores.first.totalQuestions, pack.questions.length);
  });

  testWidgets('QuizzesScreen lists offline packs and opens TimedQuizScreen',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: QuizzesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Constitution Essentials'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Constitution Essentials'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Fundamental Rights & Duties'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Fundamental Rights & Duties'), findsOneWidget);

    await tester.ensureVisible(find.text('Start').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start').first);
    await tester.pumpAndSettle();

    expect(find.byType(TimedQuizScreen), findsOneWidget);
    expect(find.text('01:30'), findsOneWidget);
  });

  testWidgets('TimedQuizScreen shows immediate locked feedback per question',
      (tester) async {
    const service = QuizService();
    final pack = service.getQuizPacks().first;
    final first = pack.questions[0];
    final wrongIndex = (first.correctIndex + 1) % first.options.length;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TimedQuizScreen(
          pack: pack,
          durationOverrideSeconds: 60,
        ),
      ),
    );

    expect(find.text('Question 1 of ${pack.questions.length}'), findsOneWidget);
    expect(find.text(first.explanation), findsNothing);

    await tester.tap(find.text(first.options[wrongIndex]));
    await tester.pumpAndSettle();

    expect(
      find.text('Incorrect — answer: ${first.options[first.correctIndex]}'),
      findsOneWidget,
    );
    expect(find.text(first.explanation), findsOneWidget);
    expect(find.text('Score: 0/1'), findsOneWidget);

    await tester.tap(find.text(first.options[first.correctIndex]));
    await tester.pumpAndSettle();
    expect(find.text('Score: 0/1'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    final second = pack.questions[1];
    expect(find.text('Question 2 of ${pack.questions.length}'), findsOneWidget);

    await tester.tap(find.text(second.options[second.correctIndex]));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text(second.explanation), findsOneWidget);
    expect(find.text('Score: 1/2'), findsOneWidget);
  });

  test('QuizResultSummary counts correct, incorrect, and unanswered accurately',
      () {
    const service = QuizService();
    final pack = service.getQuizPacks().first;

    final answers = <int, int>{
      0: pack.questions[0].correctIndex,
      1: (pack.questions[1].correctIndex + 1) % pack.questions[1].options.length,
      2: pack.questions[2].correctIndex,
    };

    final summary = QuizResultSummary.fromAnswers(pack, answers);
    expect(summary.totalQuestions, 5);
    expect(summary.correctCount, 2);
    expect(summary.incorrectCount, 1);
    expect(summary.unansweredCount, 2);
    expect(summary.percentage, 40);
    expect(summary.passed, isFalse);
  });

  testWidgets('Answer review displays explanations and retries incorrect items',
      (tester) async {
    const service = QuizService();
    final pack = service.getQuizPacks().first;
    final first = pack.questions[0];
    final wrongIndex = (first.correctIndex + 1) % first.options.length;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TimedQuizScreen(
          pack: pack,
          durationOverrideSeconds: 2,
        ),
      ),
    );

    await tester.tap(find.text(first.options[wrongIndex]));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Retry incorrect (1)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(first.explanation),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(first.explanation), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Retry incorrect (1)'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Retry incorrect (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry incorrect (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Retry: ${pack.title}'), findsOneWidget);
    expect(find.text('Question 1 of 1'), findsOneWidget);
    expect(find.text(first.question), findsOneWidget);
  });
}
