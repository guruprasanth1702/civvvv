import 'package:civquiz/database/question_database.dart';
import 'package:civquiz/model/quiz_pack.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('QuestionDatabase stores at least 100 unique valid questions', () {
    const questions = QuestionDatabase.questions;

    expect(questions.length, greaterThanOrEqualTo(100));

    final seenIds = <String>{};
    final seenPrompts = <String>{};

    for (final q in questions) {
      expect(seenIds.add(q.id), isTrue, reason: 'Duplicate id: ${q.id}');
      final normalizedPrompt = q.question.trim().toLowerCase();
      expect(
        seenPrompts.add(normalizedPrompt),
        isTrue,
        reason: 'Duplicate prompt: ${q.question}',
      );
      expect(q.options.length, 4, reason: 'Expected 4 options for ${q.id}');
      expect(
        q.options.map((o) => o.trim().toLowerCase()).toSet().length,
        4,
        reason: 'Options must be distinct for ${q.id}',
      );
      for (final opt in q.options) {
        expect(opt.trim(), isNotEmpty, reason: 'Empty option in ${q.id}');
      }
      expect(
        q.correctIndex,
        inInclusiveRange(0, 3),
        reason: 'Invalid correctIndex in ${q.id}',
      );
      expect(
        q.explanation.trim(),
        isNotEmpty,
        reason: 'Missing explanation in ${q.id}',
      );
    }
  });

  test('every category contains questions for all difficulty levels', () {
    const questions = QuestionDatabase.questions;
    final categories = questions.map((q) => q.category).toSet();

    expect(categories.length, greaterThanOrEqualTo(4));
    for (final category in categories) {
      for (final difficulty in QuizDifficulty.values) {
        final count = questions
            .where((q) => q.category == category && q.difficulty == difficulty)
            .length;
        expect(
          count,
          greaterThanOrEqualTo(5),
          reason: '$category / ${difficulty.label} should have >= 5 questions',
        );
      }
    }
  });
}
