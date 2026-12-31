class QuizScore {
  const QuizScore({
    required this.id,
    required this.title,
    required this.category,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.completedAt,
    this.isDailyChallenge = false,
  });

  final String id;
  final String title;
  final String category;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime completedAt;
  final bool isDailyChallenge;

  int get percentage {
    if (totalQuestions <= 0) return 0;
    return ((correctAnswers / totalQuestions) * 100).round();
  }

  double get ratio {
    if (totalQuestions <= 0) return 0;
    return (correctAnswers / totalQuestions).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
      'completedAt': completedAt.toIso8601String(),
      'isDailyChallenge': isDailyChallenge,
    };
  }

  factory QuizScore.fromJson(Map<String, dynamic> json) {
    return QuizScore(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      correctAnswers: json['correctAnswers'] as int,
      totalQuestions: json['totalQuestions'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
      isDailyChallenge: json['isDailyChallenge'] as bool? ?? false,
    );
  }
}
