import 'quiz_pack.dart';

class QuizResultSummary {
  const QuizResultSummary({
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
  });

  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;

  int get answeredCount => correctCount + incorrectCount;

  int get percentage {
    if (totalQuestions <= 0) return 0;
    return ((correctCount / totalQuestions) * 100).round();
  }

  bool get passed => percentage >= 60;

  factory QuizResultSummary.fromAnswers(
    QuizPack pack,
    Map<int, int> answers,
  ) {
    var correct = 0;
    var incorrect = 0;
    var unanswered = 0;

    for (var i = 0; i < pack.questions.length; i++) {
      final selected = answers[i];
      if (selected == null) {
        unanswered++;
      } else if (selected == pack.questions[i].correctIndex) {
        correct++;
      } else {
        incorrect++;
      }
    }

    return QuizResultSummary(
      totalQuestions: pack.questions.length,
      correctCount: correct,
      incorrectCount: incorrect,
      unansweredCount: unanswered,
    );
  }
}
