enum QuizDifficulty {
  easy('Easy', 20),
  medium('Medium', 18),
  hard('Hard', 15);

  const QuizDifficulty(this.label, this.secondsPerQuestion);

  final String label;
  final int secondsPerQuestion;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final QuizDifficulty difficulty;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class QuizPack {
  const QuizPack({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.durationSeconds,
    required this.questions,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final int durationSeconds;
  final List<QuizQuestion> questions;
}
