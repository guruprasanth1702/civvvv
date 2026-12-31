import 'package:flutter/material.dart';

import '../model/achievement_badge.dart';
import '../model/daily_streak_summary.dart';
import '../model/quiz_score.dart';

class AchievementService {
  const AchievementService();

  List<AchievementBadge> evaluate({
    required List<QuizScore> scores,
    required DailyStreakSummary streak,
  }) {
    final totalQuizzes = scores.length;
    final perfectCount = scores.where((s) => s.percentage == 100).length;
    final strongCategories = scores
        .where((s) => s.percentage >= 70)
        .map((s) => s.category)
        .toSet()
        .length;
    final bestStreak = streak.longestStreak;

    return [
      AchievementBadge(
        id: 'first_step',
        title: 'First Step',
        description: 'Complete your first quiz or daily challenge.',
        category: AchievementCategory.milestone,
        icon: Icons.flag_rounded,
        currentProgress: totalQuizzes,
        targetProgress: 1,
      ),
      AchievementBadge(
        id: 'quiz_regular',
        title: 'Civic Learner',
        description: 'Complete 5 quizzes or daily challenges.',
        category: AchievementCategory.milestone,
        icon: Icons.school_rounded,
        currentProgress: totalQuizzes,
        targetProgress: 5,
      ),
      AchievementBadge(
        id: 'quiz_veteran',
        title: 'Civic Scholar',
        description: 'Complete 10 quizzes or daily challenges.',
        category: AchievementCategory.milestone,
        icon: Icons.workspace_premium_rounded,
        currentProgress: totalQuizzes,
        targetProgress: 10,
      ),
      AchievementBadge(
        id: 'first_perfect',
        title: 'Bullseye',
        description: 'Score 100% on any quiz attempt.',
        category: AchievementCategory.perfectScore,
        icon: Icons.stars_rounded,
        currentProgress: perfectCount,
        targetProgress: 1,
      ),
      AchievementBadge(
        id: 'perfect_hat_trick',
        title: 'Precision Pro',
        description: 'Score 100% on 3 different quiz attempts.',
        category: AchievementCategory.perfectScore,
        icon: Icons.emoji_events_rounded,
        currentProgress: perfectCount,
        targetProgress: 3,
      ),
      AchievementBadge(
        id: 'multi_topic_master',
        title: 'All-Rounder',
        description: 'Score 70% or higher in 3 different categories.',
        category: AchievementCategory.perfectScore,
        icon: Icons.public_rounded,
        currentProgress: strongCategories,
        targetProgress: 3,
      ),
      AchievementBadge(
        id: 'streak_3',
        title: 'Getting Started',
        description: 'Reach a 3-day daily challenge streak.',
        category: AchievementCategory.streak,
        icon: Icons.local_fire_department_rounded,
        currentProgress: bestStreak,
        targetProgress: 3,
      ),
      AchievementBadge(
        id: 'streak_7',
        title: 'Weekly Champion',
        description: 'Reach a 7-day daily challenge streak.',
        category: AchievementCategory.streak,
        icon: Icons.bolt_rounded,
        currentProgress: bestStreak,
        targetProgress: 7,
      ),
      AchievementBadge(
        id: 'streak_14',
        title: 'Dedicated Citizen',
        description: 'Reach a 14-day daily challenge streak.',
        category: AchievementCategory.streak,
        icon: Icons.shield_rounded,
        currentProgress: bestStreak,
        targetProgress: 14,
      ),
    ];
  }

  int unlockedCount(List<AchievementBadge> badges) =>
      badges.where((badge) => badge.isUnlocked).length;
}
