class StreakDayStatus {
  const StreakDayStatus({
    required this.dateKey,
    required this.label,
    required this.isCompleted,
    required this.isToday,
  });

  final String dateKey;
  final String label;
  final bool isCompleted;
  final bool isToday;
}

class DailyStreakSummary {
  const DailyStreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCompletedDays,
    required this.completedToday,
    required this.recentDays,
  });

  final int currentStreak;
  final int longestStreak;
  final int totalCompletedDays;
  final bool completedToday;
  final List<StreakDayStatus> recentDays;
}
