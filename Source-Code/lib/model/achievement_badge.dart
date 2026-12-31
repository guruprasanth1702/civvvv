import 'package:flutter/material.dart';

enum AchievementCategory {
  milestone('Milestones'),
  perfectScore('Perfect Scores'),
  streak('Streaks');

  const AchievementCategory(this.label);

  final String label;
}

class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.icon,
    required this.currentProgress,
    required this.targetProgress,
  });

  final String id;
  final String title;
  final String description;
  final AchievementCategory category;
  final IconData icon;
  final int currentProgress;
  final int targetProgress;

  bool get isUnlocked => currentProgress >= targetProgress;

  int get clampedProgress =>
      currentProgress.clamp(0, targetProgress);

  double get progressRatio {
    if (targetProgress <= 0) return 0;
    return (currentProgress / targetProgress).clamp(0.0, 1.0);
  }
}
