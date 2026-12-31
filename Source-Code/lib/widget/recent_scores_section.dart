import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../model/quiz_score.dart';
import '../theme/app_theme.dart';

class RecentScoresSection extends StatelessWidget {
  const RecentScoresSection({
    super.key,
    required this.scores,
    required this.onExploreQuizzes,
    this.onViewProgress,
  });

  final List<QuizScore> scores;
  final VoidCallback onExploreQuizzes;
  final VoidCallback? onViewProgress;

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = AppLanguageScope.stringsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.recentQuizScores,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ),
            if (onViewProgress != null && scores.isNotEmpty)
              TextButton(
                onPressed: onViewProgress,
                child: Text(s.seeAll),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (scores.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.assessment_outlined,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.noQuizScoresYet,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.noQuizScoresBody,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: onExploreQuizzes,
                    icon: const Icon(Icons.quiz_outlined, size: 18),
                    label: Text(s.exploreQuizzes),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < scores.length; i++) ...[
                  _ScoreRow(
                    score: scores[i],
                    dateLabel: _formatDate(scores[i].completedAt),
                  ),
                  if (i < scores.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.score,
    required this.dateLabel,
  });

  final QuizScore score;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final pct = score.percentage;

    final Color badgeBg;
    final Color badgeFg;
    if (pct >= 70) {
      badgeBg = colors.tertiaryContainer;
      badgeFg = colors.tertiary;
    } else if (pct >= 40) {
      badgeBg = colors.secondaryContainer;
      badgeFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    } else {
      badgeBg = colors.errorContainer;
      badgeFg = colors.onErrorContainer;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: badgeBg,
                child: Icon(
                  score.isDailyChallenge
                      ? Icons.bolt_rounded
                      : Icons.quiz_outlined,
                  size: 19,
                  color: badgeFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      score.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${score.category} · $dateLabel · ${score.correctAnswers}/${score.totalQuestions} correct',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$pct%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: score.ratio,
              minHeight: 5,
              backgroundColor: colors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(badgeFg),
            ),
          ),
        ],
      ),
    );
  }
}
