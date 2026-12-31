import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../database/local_progress_database.dart';
import '../model/achievement_badge.dart';
import '../model/progress_analytics.dart';
import '../model/quiz_score.dart';
import '../model/user_account.dart';
import '../service/achievement_service.dart';
import '../service/home_dashboard_service.dart';
import '../theme/app_theme.dart';
import '../widget/achievements_section.dart';
import '../widget/section_header.dart';
import '../widget/tricolor_accent_bar.dart';
import '../widget/weekly_performance_chart.dart';

enum _HistoryFilter { all, daily, quizzes }

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({
    super.key,
    this.userId = UserAccount.guestId,
    this.progressDatabase,
    this.achievementService = const AchievementService(),
    this.refreshKey = 0,
    this.onStartQuiz,
  });

  final String userId;
  final LocalProgressDatabase? progressDatabase;
  final AchievementService achievementService;
  final int refreshKey;
  final VoidCallback? onStartQuiz;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late final LocalProgressDatabase _database;
  late final HomeDashboardService _dashboardService;
  ProgressAnalytics? _analytics;
  List<AchievementBadge> _badges = const [];
  bool _isLoading = true;
  _HistoryFilter _historyFilter = _HistoryFilter.all;

  @override
  void initState() {
    super.initState();
    _database = widget.progressDatabase ?? LocalProgressDatabase();
    _dashboardService = HomeDashboardService(database: _database);
    _loadAnalytics();
  }

  @override
  void didUpdateWidget(covariant ProgressScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.refreshKey != widget.refreshKey) {
      _loadAnalytics();
    }
  }

  Future<void> _loadAnalytics() async {
    final scores = await _database.getScores(widget.userId);
    final dailySelections = await _database.getDailySelections(widget.userId);
    final completedKeys = <String>{
      ...dailySelections.keys,
      for (final score in scores)
        if (score.isDailyChallenge) _dashboardService.dateKeyFor(score.completedAt),
    };
    final streak = _dashboardService.computeStreak(completedKeys);
    final analytics = ProgressAnalytics.fromScores(scores);
    final badges = widget.achievementService.evaluate(
      scores: scores,
      streak: streak,
    );
    if (!mounted) return;
    setState(() {
      _analytics = analytics;
      _badges = badges;
      _isLoading = false;
    });
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  List<QuizScore> _filteredHistory(List<QuizScore> history) {
    switch (_historyFilter) {
      case _HistoryFilter.all:
        return history;
      case _HistoryFilter.daily:
        return history
            .where((score) => score.isDailyChallenge)
            .toList(growable: false);
      case _HistoryFilter.quizzes:
        return history
            .where((score) => !score.isDailyChallenge)
            .toList(growable: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    final s = AppLanguageScope.stringsOf(context);
    final analytics = _analytics;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadAnalytics,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            SectionHeader(
              title: s.progressTitle,
              subtitle: s.progressSubtitle,
              trailing: Chip(
                avatar: Icon(
                  Icons.insights_outlined,
                  size: 16,
                  color: colors.tertiary,
                ),
                label: Text('${analytics?.totalQuizzes ?? 0}'),
              ),
            ),
            const SizedBox(height: 20),
            if (_isLoading || analytics == null)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: s.accuracyLabel,
                      value: '${analytics.overallAccuracyPercent}%',
                      caption:
                          '${analytics.totalCorrect}/${analytics.totalQuestions} correct',
                      bgColor: colors.tertiaryContainer,
                      fgColor: colors.tertiary,
                      icon: Icons.track_changes_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiCard(
                      label: s.quizzesLabel,
                      value: '${analytics.totalQuizzes}',
                      caption: '${analytics.weeklyAttemptCount} this week',
                      bgColor: colors.primaryContainer,
                      fgColor: colors.primary,
                      icon: Icons.quiz_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KpiCard(
                      label: s.bestScoreLabel,
                      value: '${analytics.bestPercentage}%',
                      caption: 'Personal best',
                      bgColor: colors.secondaryContainer,
                      fgColor: saffronFg,
                      icon: Icons.emoji_events_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              WeeklyPerformanceChart(points: analytics.weeklyPoints),
              if (analytics.categoryStats.isNotEmpty) ...[
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.donut_large_rounded,
                              size: 20,
                              color: colors.tertiary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s.accuracyByCategory,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0;
                            i < analytics.categoryStats.length;
                            i++) ...[
                          _CategoryAccuracyRow(
                            stat: analytics.categoryStats[i],
                          ),
                          if (i < analytics.categoryStats.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (_badges.isNotEmpty) ...[
                const SizedBox(height: 22),
                AchievementsSection(badges: _badges),
              ],
              const SizedBox(height: 22),
              Text(
                s.quizHistoryTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              if (analytics.history.isEmpty)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TricolorAccentBar(
                        height: 4,
                        borderRadius: BorderRadius.zero,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.tertiaryContainer,
                              child: Icon(
                                Icons.insights_outlined,
                                color: colors.tertiary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'No attempts recorded yet',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Complete a timed quiz or daily challenge to track your accuracy and weekly charts locally.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (widget.onStartQuiz != null) ...[
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                onPressed: widget.onStartQuiz,
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(s.startAQuiz),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('All (${analytics.history.length})'),
                      selected: _historyFilter == _HistoryFilter.all,
                      onSelected: (_) =>
                          setState(() => _historyFilter = _HistoryFilter.all),
                    ),
                    ChoiceChip(
                      label: Text(
                        'Quizzes (${analytics.history.where((s) => !s.isDailyChallenge).length})',
                      ),
                      selected: _historyFilter == _HistoryFilter.quizzes,
                      onSelected: (_) => setState(
                        () => _historyFilter = _HistoryFilter.quizzes,
                      ),
                    ),
                    ChoiceChip(
                      label: Text(
                        'Daily (${analytics.history.where((s) => s.isDailyChallenge).length})',
                      ),
                      selected: _historyFilter == _HistoryFilter.daily,
                      onSelected: (_) =>
                          setState(() => _historyFilter = _HistoryFilter.daily),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final filtered = _filteredHistory(analytics.history);
                    if (filtered.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'No attempts match this filter yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    return Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < filtered.length; i++) ...[
                            _HistoryRow(
                              score: filtered[i],
                              dateLabel: _formatDate(filtered[i].completedAt),
                            ),
                            if (i < filtered.length - 1)
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.bgColor,
    required this.fgColor,
    required this.icon,
  });

  final String label;
  final String value;
  final String caption;
  final Color bgColor;
  final Color fgColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: bgColor,
              child: Icon(icon, size: 16, color: fgColor),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryAccuracyRow extends StatelessWidget {
  const _CategoryAccuracyRow({required this.stat});

  final CategoryAccuracy stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pct = stat.accuracyPercent;
    final barColor = pct >= 70
        ? colors.tertiary
        : (pct >= 40 ? AppColors.saffron : colors.error);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                stat.category,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ),
            Text(
              '${stat.correctAnswers}/${stat.totalQuestions} · $pct%',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: barColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: stat.accuracyRatio,
            minHeight: 7,
            backgroundColor: colors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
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
    final badgeBg = pct >= 70
        ? colors.tertiaryContainer
        : (pct >= 40 ? colors.secondaryContainer : colors.errorContainer);
    final badgeFg = pct >= 70
        ? colors.tertiary
        : (pct >= 40
            ? (isDark ? AppColors.saffronLight : AppColors.saffronDark)
            : colors.onErrorContainer);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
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
                  '${score.category} · $dateLabel · ${score.correctAnswers}/${score.totalQuestions}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
    );
  }
}
