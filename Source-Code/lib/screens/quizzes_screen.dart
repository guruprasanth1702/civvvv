import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../database/local_progress_database.dart';
import '../model/quiz_pack.dart';
import '../model/user_account.dart';
import '../service/quiz_service.dart';
import '../theme/app_theme.dart';
import '../widget/section_header.dart';
import '../widget/tricolor_accent_bar.dart';
import 'timed_quiz_screen.dart';

class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({
    super.key,
    this.userId = UserAccount.guestId,
    this.quizService = const QuizService(),
    this.progressDatabase,
    this.onProgressUpdated,
  });

  final String userId;
  final QuizService quizService;
  final LocalProgressDatabase? progressDatabase;
  final VoidCallback? onProgressUpdated;

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen> {
  late final LocalProgressDatabase _progressDatabase;
  Map<String, int> _bestScores = {};

  String _selectedCategory = QuizService.allCategory;
  QuizDifficulty? _selectedDifficulty;
  int _selectedCount = 5;

  @override
  void initState() {
    super.initState();
    _progressDatabase = widget.progressDatabase ?? LocalProgressDatabase();
    _loadBestScores();
  }

  @override
  void didUpdateWidget(covariant QuizzesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _loadBestScores();
    }
  }

  Future<void> _loadBestScores() async {
    final scores = await _progressDatabase.getScores(widget.userId);
    final bestByTitle = <String, int>{};
    for (final score in scores) {
      final current = bestByTitle[score.title];
      if (current == null || score.percentage > current) {
        bestByTitle[score.title] = score.percentage;
      }
    }
    if (!mounted) return;
    setState(() => _bestScores = bestByTitle);
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    if (secs == 0) return '${mins}m';
    if (mins == 0) return '${secs}s';
    return '${mins}m ${secs}s';
  }

  Future<void> _startQuiz(QuizPack pack) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimedQuizScreen(
          pack: pack,
          userId: widget.userId,
          quizService: widget.quizService,
          progressDatabase: _progressDatabase,
          onQuizCompleted: widget.onProgressUpdated,
        ),
      ),
    );
    await _loadBestScores();
  }

  void _startCustomQuiz() {
    final pack = widget.quizService.buildCustomQuiz(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      questionCount: _selectedCount,
    );
    if (pack.questions.isEmpty) return;
    _startQuiz(pack);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    final s = AppLanguageScope.stringsOf(context);

    final categories = widget.quizService.categories;
    final availablePool = widget.quizService.filterQuestions(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
    );
    final effectiveCount = min(_selectedCount, availablePool.length);
    final secondsPerQuestion = _selectedDifficulty?.secondsPerQuestion ?? 18;
    final estimatedSeconds = effectiveCount * secondsPerQuestion;
    final packs = widget.quizService.getQuizPacks();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          SectionHeader(
            title: s.quizTitle,
            subtitle: s.quizSubtitle,
            trailing: Chip(
              avatar: Icon(
                Icons.timer_outlined,
                size: 16,
                color: colors.tertiary,
              ),
              label: Text(s.timedBadge),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TricolorAccentBar(
                  height: 4,
                  borderRadius: BorderRadius.zero,
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: colors.primaryContainer,
                            child: Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.buildYourQuiz,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.onSurface,
                                  ),
                                ),
                                Text(
                                  '${availablePool.length} questions available offline',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.categoryLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final category in categories)
                            ChoiceChip(
                              label: Text(s.categoryName(category)),
                              selected: _selectedCategory == category,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = category),
                              selectedColor: colors.primaryContainer,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _selectedCategory == category
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              side: BorderSide(
                                color: _selectedCategory == category
                                    ? colors.primary
                                    : colors.outlineVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.difficultyLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DifficultyChip(
                            label: s.anyLabel,
                            selected: _selectedDifficulty == null,
                            onSelected: () =>
                                setState(() => _selectedDifficulty = null),
                          ),
                          for (final difficulty in QuizDifficulty.values)
                            _DifficultyChip(
                              label: switch (difficulty) {
                                QuizDifficulty.easy => s.easyLabel,
                                QuizDifficulty.medium => s.mediumLabel,
                                QuizDifficulty.hard => s.hardLabel,
                              },
                              selected: _selectedDifficulty == difficulty,
                              onSelected: () => setState(
                                () => _selectedDifficulty = difficulty,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.questionCountLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final count in QuizService.questionCountOptions)
                            ChoiceChip(
                              label: Text('$count'),
                              selected: _selectedCount == count,
                              onSelected: (_) =>
                                  setState(() => _selectedCount = count),
                              selectedColor: colors.tertiaryContainer,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _selectedCount == count
                                    ? colors.tertiary
                                    : colors.onSurfaceVariant,
                              ),
                              side: BorderSide(
                                color: _selectedCount == count
                                    ? colors.tertiary
                                    : colors.outlineVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                effectiveCount < _selectedCount
                                    ? '$effectiveCount questions · ${_formatDuration(estimatedSeconds)} · ${_selectedDifficulty?.label ?? 'Mixed'} (capped to available)'
                                    : '$effectiveCount questions · ${_formatDuration(estimatedSeconds)} · ${_selectedDifficulty?.label ?? 'Mixed'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed:
                              effectiveCount == 0 ? null : _startCustomQuiz,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(s.startCustomQuiz),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            s.quickStartPacks,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < packs.length; i++) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TricolorAccentBar(
                    height: 3,
                    borderRadius: BorderRadius.zero,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                packs[i].category.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                  color: saffronFg,
                                ),
                              ),
                            ),
                            if (_bestScores.containsKey(packs[i].title))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.tertiaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Best ${_bestScores[packs[i].title]}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.tertiary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          packs[i].title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          packs[i].description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.quiz_outlined,
                              size: 16,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${packs[i].questions.length} questions',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Icon(
                              Icons.timer_outlined,
                              size: 16,
                              color: saffronFg,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDuration(packs[i].durationSeconds),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: saffronFg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            FilledButton.icon(
                              onPressed: () => _startQuiz(packs[i]),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                              ),
                              label: Text(s.startLabel),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (i < packs.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final fg = selected
        ? (isDark ? AppColors.saffronLight : AppColors.navy)
        : colors.onSurfaceVariant;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: colors.secondaryContainer,
      labelStyle: TextStyle(fontWeight: FontWeight.w700, color: fg),
      side: BorderSide(
        color: selected ? AppColors.saffron : colors.outlineVariant,
      ),
    );
  }
}
