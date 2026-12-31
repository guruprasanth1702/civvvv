import 'quiz_score.dart';

class DailyPerformancePoint {
  const DailyPerformancePoint({
    required this.date,
    required this.label,
    required this.attemptCount,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.isToday,
  });

  final DateTime date;
  final String label;
  final int attemptCount;
  final int correctAnswers;
  final int totalQuestions;
  final bool isToday;

  bool get hasData => totalQuestions > 0;

  double get accuracyRatio {
    if (totalQuestions <= 0) return 0;
    return (correctAnswers / totalQuestions).clamp(0.0, 1.0);
  }

  int get accuracyPercent => (accuracyRatio * 100).round();
}

class CategoryAccuracy {
  const CategoryAccuracy({
    required this.category,
    required this.attempts,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  final String category;
  final int attempts;
  final int correctAnswers;
  final int totalQuestions;

  double get accuracyRatio {
    if (totalQuestions <= 0) return 0;
    return (correctAnswers / totalQuestions).clamp(0.0, 1.0);
  }

  int get accuracyPercent => (accuracyRatio * 100).round();
}

class ProgressAnalytics {
  const ProgressAnalytics({
    required this.totalQuizzes,
    required this.totalCorrect,
    required this.totalQuestions,
    required this.bestPercentage,
    required this.weeklyPoints,
    required this.categoryStats,
    required this.history,
  });

  final int totalQuizzes;
  final int totalCorrect;
  final int totalQuestions;
  final int bestPercentage;
  final List<DailyPerformancePoint> weeklyPoints;
  final List<CategoryAccuracy> categoryStats;
  final List<QuizScore> history;

  int get overallAccuracyPercent {
    if (totalQuestions <= 0) return 0;
    return ((totalCorrect / totalQuestions) * 100).round();
  }

  int get weeklyAttemptCount =>
      weeklyPoints.fold(0, (sum, point) => sum + point.attemptCount);

  static const List<String> _weekdayShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  factory ProgressAnalytics.fromScores(
    List<QuizScore> scores, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);

    final sorted = List<QuizScore>.from(scores)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    var totalCorrect = 0;
    var totalQuestions = 0;
    var best = 0;

    final byCategory = <String, _MutableBucket>{};
    final byDay = <DateTime, _MutableBucket>{};

    for (final score in sorted) {
      totalCorrect += score.correctAnswers;
      totalQuestions += score.totalQuestions;
      if (score.percentage > best) best = score.percentage;

      final catBucket = byCategory.putIfAbsent(
        score.category,
        _MutableBucket.new,
      );
      catBucket.attempts++;
      catBucket.correct += score.correctAnswers;
      catBucket.total += score.totalQuestions;

      final dayKey = DateTime(
        score.completedAt.year,
        score.completedAt.month,
        score.completedAt.day,
      );
      final dayBucket = byDay.putIfAbsent(dayKey, _MutableBucket.new);
      dayBucket.attempts++;
      dayBucket.correct += score.correctAnswers;
      dayBucket.total += score.totalQuestions;
    }

    final weeklyPoints = <DailyPerformancePoint>[];
    for (var offset = 6; offset >= 0; offset--) {
      final date = today.subtract(Duration(days: offset));
      final bucket = byDay[date];
      weeklyPoints.add(
        DailyPerformancePoint(
          date: date,
          label: _weekdayShort[date.weekday - 1],
          attemptCount: bucket?.attempts ?? 0,
          correctAnswers: bucket?.correct ?? 0,
          totalQuestions: bucket?.total ?? 0,
          isToday: offset == 0,
        ),
      );
    }

    final categoryStats = byCategory.entries
        .map(
          (entry) => CategoryAccuracy(
            category: entry.key,
            attempts: entry.value.attempts,
            correctAnswers: entry.value.correct,
            totalQuestions: entry.value.total,
          ),
        )
        .toList()
      ..sort((a, b) => b.attempts.compareTo(a.attempts));

    return ProgressAnalytics(
      totalQuizzes: sorted.length,
      totalCorrect: totalCorrect,
      totalQuestions: totalQuestions,
      bestPercentage: best,
      weeklyPoints: weeklyPoints,
      categoryStats: categoryStats,
      history: sorted,
    );
  }
}

class _MutableBucket {
  int attempts = 0;
  int correct = 0;
  int total = 0;
}
