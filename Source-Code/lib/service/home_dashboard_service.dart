import 'dart:math';

import '../database/local_progress_database.dart';
import '../database/question_database.dart';
import '../model/daily_challenge.dart';
import '../model/daily_streak_summary.dart';
import '../model/quiz_pack.dart';
import '../model/quiz_score.dart';

class HomeDashboardData {
  const HomeDashboardData({
    required this.dailyKey,
    required this.challenge,
    required this.recentScores,
    required this.streak,
    this.selectedDailyOption,
  });

  final String dailyKey;
  final DailyChallenge challenge;
  final List<QuizScore> recentScores;
  final DailyStreakSummary streak;
  final int? selectedDailyOption;

  bool get isDailyCompleted => selectedDailyOption != null;

  bool get isDailyCorrect => selectedDailyOption == challenge.correctIndex;
}

class HomeDashboardService {
  HomeDashboardService({LocalProgressDatabase? database})
      : _database = database ?? LocalProgressDatabase();

  static const List<DailyChallenge> _challenges = [
    DailyChallenge(
      id: 'dc_preamble',
      topic: 'Constitution',
      question:
          'Which phrase in the Preamble reflects equality of status and opportunity for every citizen?',
      options: ['Justice', 'Equality', 'Fraternity', 'Sovereignty'],
      correctIndex: 1,
      explanation:
          'Equality guarantees equal status and opportunity without discrimination.',
    ),
    DailyChallenge(
      id: 'dc_rights',
      topic: 'Fundamental Rights',
      question:
          'Which Article protects the right to freedom of speech and expression?',
      options: ['Article 14', 'Article 19(1)(a)', 'Article 21A', 'Article 32'],
      correctIndex: 1,
      explanation:
          'Article 19(1)(a) guarantees freedom of speech and expression subject to reasonable restrictions.',
    ),
    DailyChallenge(
      id: 'dc_duties',
      topic: 'Fundamental Duties',
      question:
          'Which Constitutional Amendment introduced Fundamental Duties under Article 51A?',
      options: [
        '42nd Amendment',
        '44th Amendment',
        '73rd Amendment',
        '86th Amendment',
      ],
      correctIndex: 0,
      explanation:
          'The 42nd Amendment Act of 1976 added Part IV-A containing Fundamental Duties.',
    ),
    DailyChallenge(
      id: 'dc_local_gov',
      topic: 'Local Governance',
      question:
          'Which Amendment gave constitutional status to Panchayati Raj institutions?',
      options: [
        '52nd Amendment',
        '61st Amendment',
        '73rd Amendment',
        '74th Amendment',
      ],
      correctIndex: 2,
      explanation:
          'The 73rd Amendment Act established the three-tier Panchayati Raj system.',
    ),
    DailyChallenge(
      id: 'dc_parliament',
      topic: 'Parliament',
      question: 'Which house of Parliament is known as the Council of States?',
      options: ['Lok Sabha', 'Rajya Sabha', 'Vidhan Sabha', 'Gram Sabha'],
      correctIndex: 1,
      explanation:
          'Rajya Sabha represents the states and union territories in Parliament.',
    ),
    DailyChallenge(
      id: 'dc_elections',
      topic: 'Elections',
      question:
          'What is the minimum voting age in general elections in India?',
      options: ['16 years', '18 years', '21 years', '25 years'],
      correctIndex: 1,
      explanation:
          'The 61st Constitutional Amendment lowered the voting age from 21 to 18.',
    ),
    DailyChallenge(
      id: 'dc_judiciary',
      topic: 'Judiciary',
      question:
          'Which writ is issued by a court to protect a person from unlawful detention?',
      options: ['Mandamus', 'Habeas Corpus', 'Certiorari', 'Quo Warranto'],
      correctIndex: 1,
      explanation:
          'Habeas Corpus means "to have the body" and directs authorities to justify detention.',
    ),
  ];

  static const List<String> _weekdayLabels = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  final LocalProgressDatabase _database;

  LocalProgressDatabase get database => _database;

  String dateKeyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  DateTime? _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime.utc(year, month, day);
  }

  DailyChallenge challengeForDate(DateTime date) {
    final dayNumber = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(2026, 1, 1))
        .inDays;
    final index = dayNumber.abs() % _challenges.length;
    return _challenges[index];
  }

  QuizPack buildDailyQuiz(DateTime date) {
    final key = dateKeyFor(date);
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final pool = List<QuizQuestion>.from(QuestionDatabase.questions);
    pool.shuffle(Random(seed));
    final selected = pool.take(5).toList(growable: false);

    return QuizPack(
      id: 'daily_quiz_$key',
      title: 'Daily Quiz ($key)',
      category: 'Daily Challenge',
      description: '5 fresh civic questions selected for today.',
      durationSeconds: 90,
      questions: selected,
    );
  }

  DailyStreakSummary computeStreak(
    Iterable<String> completedDateKeys, {
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    final today = DateTime.utc(date.year, date.month, date.day);
    final uniqueDays = <DateTime>{};
    for (final key in completedDateKeys) {
      final parsed = _parseDateKey(key);
      if (parsed != null) uniqueDays.add(parsed);
    }

    final completedToday = uniqueDays.contains(today);
    final yesterday = today.subtract(const Duration(days: 1));

    var currentStreak = 0;
    DateTime? cursor;
    if (completedToday) {
      cursor = today;
    } else if (uniqueDays.contains(yesterday)) {
      cursor = yesterday;
    }
    while (cursor != null && uniqueDays.contains(cursor)) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final sortedDays = uniqueDays.toList()..sort();
    var longestStreak = 0;
    var run = 0;
    DateTime? previous;
    for (final day in sortedDays) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > longestStreak) longestStreak = run;
      previous = day;
    }

    final recentDays = <StreakDayStatus>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      recentDays.add(
        StreakDayStatus(
          dateKey: dateKeyFor(day),
          label: _weekdayLabels[day.weekday - 1],
          isCompleted: uniqueDays.contains(day),
          isToday: offset == 0,
        ),
      );
    }

    return DailyStreakSummary(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalCompletedDays: uniqueDays.length,
      completedToday: completedToday,
      recentDays: recentDays,
    );
  }

  Future<void> markDailyQuizCompleted({
    required String userId,
    DateTime? now,
  }) async {
    final date = now ?? DateTime.now();
    final dailyKey = dateKeyFor(date);
    final existing = await _database.getDailySelections(userId);
    if (!existing.containsKey(dailyKey)) {
      await _database.saveDailySelection(
        userId: userId,
        dailyKey: dailyKey,
        selectedIndex: challengeForDate(date).correctIndex,
      );
    }
  }

  Future<HomeDashboardData> loadDashboard({
    required String userId,
    DateTime? now,
    int maxRecentScores = 5,
  }) async {
    final date = now ?? DateTime.now();
    final dailyKey = dateKeyFor(date);
    final challenge = challengeForDate(date);
    final scores = await _database.getScores(userId);
    final dailySelections = await _database.getDailySelections(userId);

    final completedKeys = <String>{
      ...dailySelections.keys,
      for (final score in scores)
        if (score.isDailyChallenge) dateKeyFor(score.completedAt),
    };

    return HomeDashboardData(
      dailyKey: dailyKey,
      challenge: challenge,
      recentScores: scores.take(maxRecentScores).toList(growable: false),
      streak: computeStreak(completedKeys, now: date),
      selectedDailyOption: dailySelections[dailyKey],
    );
  }

  Future<HomeDashboardData> submitDailyAnswer({
    required String userId,
    required int selectedIndex,
    DateTime? now,
    int maxRecentScores = 5,
  }) async {
    final date = now ?? DateTime.now();
    final dailyKey = dateKeyFor(date);
    final challenge = challengeForDate(date);
    final isCorrect = selectedIndex == challenge.correctIndex;

    await _database.saveDailySelection(
      userId: userId,
      dailyKey: dailyKey,
      selectedIndex: selectedIndex,
    );
    await _database.saveScore(
      userId,
      QuizScore(
        id: 'daily_$dailyKey',
        title: 'Daily Challenge: ${challenge.topic}',
        category: challenge.topic,
        correctAnswers: isCorrect ? 1 : 0,
        totalQuestions: 1,
        completedAt: date,
        isDailyChallenge: true,
      ),
    );

    return loadDashboard(
      userId: userId,
      now: date,
      maxRecentScores: maxRecentScores,
    );
  }
}
