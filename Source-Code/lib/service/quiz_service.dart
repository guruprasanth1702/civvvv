import 'dart:math';

import '../database/question_database.dart';
import '../model/quiz_pack.dart';

class QuizService {
  const QuizService();

  static const String allCategory = 'All';

  static const List<int> questionCountOptions = [5, 10, 15];

  List<QuizQuestion> get allQuestions => QuestionDatabase.questions;

  List<String> get categories {
    final set = <String>{allCategory};
    for (final q in QuestionDatabase.questions) {
      set.add(q.category);
    }
    return set.toList(growable: false);
  }

  List<QuizQuestion> filterQuestions({
    String category = allCategory,
    QuizDifficulty? difficulty,
  }) {
    return QuestionDatabase.questions.where((q) {
      final matchesCategory =
          category == allCategory || q.category == category;
      final matchesDifficulty = difficulty == null || q.difficulty == difficulty;
      return matchesCategory && matchesDifficulty;
    }).toList(growable: false);
  }

  QuizPack buildCustomQuiz({
    required String category,
    QuizDifficulty? difficulty,
    required int questionCount,
    Random? random,
  }) {
    final pool = List<QuizQuestion>.from(
      filterQuestions(category: category, difficulty: difficulty),
    );
    if (pool.isNotEmpty) {
      pool.shuffle(random ?? Random());
    }

    final count = min(questionCount, pool.length);
    final selected = pool.take(count).toList(growable: false);
    final secondsPerQuestion = difficulty?.secondsPerQuestion ?? 18;
    final difficultyLabel = difficulty?.label ?? 'Mixed';

    return QuizPack(
      id: 'custom_${category.toLowerCase().replaceAll(' ', '_')}_${difficultyLabel.toLowerCase()}_$count',
      title: category == allCategory
          ? 'Custom Civic Quiz ($difficultyLabel)'
          : '$category ($difficultyLabel)',
      category: category == allCategory ? 'Mixed' : category,
      description:
          '$count $difficultyLabel questions drawn from ${category == allCategory ? 'all civic topics' : category}.',
      durationSeconds: count * secondsPerQuestion,
      questions: selected,
    );
  }

  List<QuizPack> getQuizPacks() {
    List<QuizQuestion> pick(String category) => QuestionDatabase.questions
        .where((q) => q.category == category)
        .take(5)
        .toList(growable: false);

    return [
      QuizPack(
        id: 'pack_constitution',
        title: 'Constitution Essentials',
        category: 'Constitution',
        description:
            'Test your grounding in the Preamble, Constitutional Amendments, and federal structure.',
        durationSeconds: 90,
        questions: pick('Constitution'),
      ),
      QuizPack(
        id: 'pack_rights_duties',
        title: 'Fundamental Rights & Duties',
        category: 'Rights & Law',
        description:
            'Revise Articles 12–35, constitutional remedies, and citizens\' Fundamental Duties.',
        durationSeconds: 90,
        questions: pick('Rights & Law'),
      ),
      QuizPack(
        id: 'pack_parliament_elections',
        title: 'Parliament & Elections',
        category: 'Governance',
        description:
            'Practice key facts about Lok Sabha, Rajya Sabha, voting age, and the Election Commission.',
        durationSeconds: 90,
        questions: pick('Governance'),
      ),
      QuizPack(
        id: 'pack_public_services',
        title: 'Public Services & RTI',
        category: 'Civic Services',
        description:
            'Check your knowledge of RTI timelines, Voter ID forms, CPGRAMS, and citizen portals.',
        durationSeconds: 90,
        questions: pick('Civic Services'),
      ),
    ];
  }

  int countCorrectAnswers(QuizPack pack, Map<int, int> answers) {
    var correct = 0;
    for (var i = 0; i < pack.questions.length; i++) {
      if (answers[i] == pack.questions[i].correctIndex) {
        correct++;
      }
    }
    return correct;
  }
}
