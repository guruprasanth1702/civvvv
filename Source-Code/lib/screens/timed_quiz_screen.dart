import 'dart:async';

import 'package:flutter/material.dart';

import '../database/local_progress_database.dart';
import '../model/quiz_pack.dart';
import '../model/quiz_result_summary.dart';
import '../model/quiz_score.dart';
import '../model/user_account.dart';
import '../service/quiz_service.dart';
import '../theme/app_theme.dart';
import '../widget/tricolor_accent_bar.dart';

class TimedQuizScreen extends StatefulWidget {
  const TimedQuizScreen({
    super.key,
    required this.pack,
    this.userId = UserAccount.guestId,
    this.quizService = const QuizService(),
    this.progressDatabase,
    this.onQuizCompleted,
    this.durationOverrideSeconds,
  });

  final QuizPack pack;
  final String userId;
  final QuizService quizService;
  final LocalProgressDatabase? progressDatabase;
  final VoidCallback? onQuizCompleted;
  final int? durationOverrideSeconds;

  @override
  State<TimedQuizScreen> createState() => _TimedQuizScreenState();
}

enum _ReviewFilter { all, correct, incorrect, unanswered }

class _TimedQuizScreenState extends State<TimedQuizScreen> {
  late final LocalProgressDatabase _progressDatabase;
  late int _totalSeconds;
  late int _remainingSeconds;
  final Map<int, int> _answers = {};

  Timer? _timer;
  int _currentIndex = 0;
  bool _isSubmitted = false;
  bool _autoSubmitted = false;
  QuizResultSummary? _summary;
  int _elapsedSeconds = 0;
  _ReviewFilter _reviewFilter = _ReviewFilter.all;

  @override
  void initState() {
    super.initState();
    _progressDatabase = widget.progressDatabase ?? LocalProgressDatabase();
    _startSession();
  }

  void _startSession() {
    _timer?.cancel();
    _totalSeconds =
        widget.durationOverrideSeconds ?? widget.pack.durationSeconds;
    _remainingSeconds = _totalSeconds;
    _answers.clear();
    _currentIndex = 0;
    _isSubmitted = false;
    _autoSubmitted = false;
    _summary = null;
    _elapsedSeconds = 0;
    _reviewFilter = _ReviewFilter.all;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isSubmitted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        _submitQuiz(autoSubmitted: true);
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  Future<void> _submitQuiz({required bool autoSubmitted}) async {
    if (_isSubmitted) return;
    _timer?.cancel();

    final summary = QuizResultSummary.fromAnswers(widget.pack, _answers);
    final elapsed = (_totalSeconds - _remainingSeconds).clamp(0, _totalSeconds);

    setState(() {
      _isSubmitted = true;
      _autoSubmitted = autoSubmitted;
      _summary = summary;
      _elapsedSeconds = elapsed;
    });

    final now = DateTime.now();
    await _progressDatabase.saveScore(
      widget.userId,
      QuizScore(
        id: '${widget.pack.id}_${now.microsecondsSinceEpoch}',
        title: widget.pack.title,
        category: widget.pack.category,
        correctAnswers: summary.correctCount,
        totalQuestions: summary.totalQuestions,
        completedAt: now,
      ),
    );
    widget.onQuizCompleted?.call();
  }

  Future<void> _confirmManualSubmit() async {
    final unanswered = widget.pack.questions.length - _answers.length;
    if (unanswered == 0) {
      await _submitQuiz(autoSubmitted: false);
      return;
    }

    final shouldSubmit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit quiz early?'),
        content: Text(
          'You still have $unanswered unanswered ${unanswered == 1 ? 'question' : 'questions'}. Submit anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (shouldSubmit == true && mounted) {
      await _submitQuiz(autoSubmitted: false);
    }
  }

  Future<bool> _confirmExit() async {
    if (_isSubmitted) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave timed quiz?'),
        content: const Text(
          'Your current attempt will be lost if you exit before submitting.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    return leave == true;
  }

  String _formatClock(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeRatio =
        _totalSeconds <= 0 ? 0.0 : (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);
    final isWarning = _remainingSeconds <= 15 && _remainingSeconds > 5;
    final isUrgent = _remainingSeconds <= 5;
    final timerColor = isUrgent
        ? const Color(0xFFFF6B6B)
        : (isWarning ? AppColors.saffron : AppColors.white);

    return PopScope(
      canPop: _isSubmitted,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmExit()) {
          _timer?.cancel();
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.pack.title,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (!_isSubmitted)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? const Color(0xFF8C1D18)
                        : AppColors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: timerColor.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined, size: 16, color: timerColor),
                      const SizedBox(width: 6),
                      Text(
                        _formatClock(_remainingSeconds),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: timerColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            const TricolorAccentBar(
              height: 4,
              borderRadius: BorderRadius.zero,
            ),
            if (!_isSubmitted)
              LinearProgressIndicator(
                value: timeRatio,
                minHeight: 5,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isUrgent
                      ? Theme.of(context).colorScheme.error
                      : (isWarning
                          ? AppColors.saffron
                          : Theme.of(context).colorScheme.tertiary),
                ),
              ),
            Expanded(
              child: _isSubmitted ? _buildResultsView(context) : _buildQuizView(context),
            ),
          ],
        ),
      ),
    );
  }

  int _currentCorrectSoFar() {
    var count = 0;
    _answers.forEach((index, selected) {
      if (selected == widget.pack.questions[index].correctIndex) {
        count++;
      }
    });
    return count;
  }

  Widget _buildQuizView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final questions = widget.pack.questions;
    final question = questions[_currentIndex];
    final selectedOption = _answers[_currentIndex];
    final hasAnswered = selectedOption != null;
    final isSelectedCorrect =
        hasAnswered && selectedOption == question.correctIndex;
    final isLast = _currentIndex == questions.length - 1;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${questions.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (_answers.isNotEmpty)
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
                        'Score: ${_currentCorrectSoFar()}/${_answers.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.tertiary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  else
                    Text(
                      '0/${questions.length} answered',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(questions.length, (index) {
                  final active = index == _currentIndex;
                  final answered = _answers.containsKey(index);
                  final correct = answered &&
                      _answers[index] == questions[index].correctIndex;

                  final Color bg;
                  final Color border;
                  final Color fg;
                  if (active) {
                    bg = colors.primary;
                    border = colors.primary;
                    fg = colors.onPrimary;
                  } else if (answered) {
                    bg = correct
                        ? colors.tertiaryContainer
                        : colors.errorContainer;
                    border = correct ? colors.tertiary : colors.error;
                    fg = correct ? colors.tertiary : colors.onErrorContainer;
                  } else {
                    bg = colors.surfaceContainerHigh;
                    border = colors.outlineVariant;
                    fg = colors.onSurfaceVariant;
                  }

                  return InkWell(
                    onTap: () => setState(() => _currentIndex = index),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: bg,
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.question,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                          height: 1.32,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (var i = 0; i < question.options.length; i++) ...[
                        _InteractiveOptionTile(
                          label: question.options[i],
                          isAnswered: hasAnswered,
                          isSelected: selectedOption == i,
                          isCorrectOption: i == question.correctIndex,
                          onTap: hasAnswered
                              ? null
                              : () =>
                                  setState(() => _answers[_currentIndex] = i),
                        ),
                        if (i < question.options.length - 1)
                          const SizedBox(height: 10),
                      ],
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: hasAnswered
                            ? Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isSelectedCorrect
                                        ? colors.tertiaryContainer
                                        : colors.errorContainer,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelectedCorrect
                                          ? colors.tertiary
                                          : colors.error,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        isSelectedCorrect
                                            ? Icons.check_circle_rounded
                                            : Icons.cancel_rounded,
                                        size: 20,
                                        color: isSelectedCorrect
                                            ? colors.tertiary
                                            : colors.onErrorContainer,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isSelectedCorrect
                                                  ? 'Correct!'
                                                  : 'Incorrect — answer: ${question.options[question.correctIndex]}',
                                              style: theme
                                                  .textTheme.labelLarge
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: isSelectedCorrect
                                                    ? colors
                                                        .onTertiaryContainer
                                                    : colors.onErrorContainer,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              question.explanation,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: isSelectedCorrect
                                                    ? colors
                                                        .onTertiaryContainer
                                                    : colors.onErrorContainer,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _currentIndex == 0
                      ? null
                      : () => setState(() => _currentIndex--),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Previous'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isLast
                        ? _confirmManualSubmit
                        : () => setState(() => _currentIndex++),
                    icon: Icon(
                      isLast
                          ? Icons.check_circle_outline_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(isLast ? 'Submit quiz' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _retryQuestions(List<QuizQuestion> subset, String label) {
    if (subset.isEmpty) return;
    final reviewPack = QuizPack(
      id: '${widget.pack.id}_retry_${DateTime.now().microsecondsSinceEpoch}',
      title: '$label: ${widget.pack.title}',
      category: widget.pack.category,
      description: 'Focused retry of missed questions.',
      durationSeconds: subset.length * 18,
      questions: subset,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TimedQuizScreen(
          pack: reviewPack,
          userId: widget.userId,
          quizService: widget.quizService,
          progressDatabase: _progressDatabase,
          onQuizCompleted: widget.onQuizCompleted,
        ),
      ),
    );
  }

  Widget _buildResultsView(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final summary =
        _summary ?? QuizResultSummary.fromAnswers(widget.pack, _answers);
    final total = summary.totalQuestions;
    final pct = summary.percentage;
    final passed = summary.passed;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    final incorrectQuestions = <QuizQuestion>[];
    final missedQuestions = <QuizQuestion>[];
    final filteredIndices = <int>[];
    for (var i = 0; i < total; i++) {
      final selected = _answers[i];
      final question = widget.pack.questions[i];
      final isUnanswered = selected == null;
      final isCorrect = !isUnanswered && selected == question.correctIndex;
      if (!isUnanswered && !isCorrect) {
        incorrectQuestions.add(question);
      }
      if (!isCorrect) {
        missedQuestions.add(question);
      }
      switch (_reviewFilter) {
        case _ReviewFilter.all:
          filteredIndices.add(i);
        case _ReviewFilter.correct:
          if (isCorrect) filteredIndices.add(i);
        case _ReviewFilter.incorrect:
          if (!isUnanswered && !isCorrect) filteredIndices.add(i);
        case _ReviewFilter.unanswered:
          if (isUnanswered) filteredIndices.add(i);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _autoSubmitted
                ? colors.secondaryContainer
                : colors.tertiaryContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _autoSubmitted ? AppColors.saffron : colors.tertiary,
            ),
          ),
          child: Row(
            children: [
              Icon(
                _autoSubmitted
                    ? Icons.timer_off_rounded
                    : Icons.check_circle_rounded,
                color: _autoSubmitted ? saffronFg : colors.tertiary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _autoSubmitted
                      ? "Time's up! Quiz submitted automatically."
                      : 'Quiz submitted! Score saved offline.',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: _autoSubmitted
                        ? colors.onSecondaryContainer
                        : colors.onTertiaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const TricolorAccentBar(
                height: 4,
                borderRadius: BorderRadius.zero,
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: passed
                          ? colors.tertiaryContainer
                          : colors.secondaryContainer,
                      child: Text(
                        '$pct%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: passed ? colors.tertiary : saffronFg,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${summary.correctCount} / $total Correct',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _autoSubmitted
                          ? 'Time expired (${_formatClock(_totalSeconds)}) · Score $pct%'
                          : 'Completed in ${_formatClock(_elapsedSeconds)} · Score $pct%',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (total > 0)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: SizedBox(
                          height: 10,
                          child: Row(
                            children: [
                              if (summary.correctCount > 0)
                                Expanded(
                                  flex: summary.correctCount,
                                  child: ColoredBox(color: colors.tertiary),
                                ),
                              if (summary.incorrectCount > 0)
                                Expanded(
                                  flex: summary.incorrectCount,
                                  child: ColoredBox(color: colors.error),
                                ),
                              if (summary.unansweredCount > 0)
                                Expanded(
                                  flex: summary.unansweredCount,
                                  child: const ColoredBox(
                                    color: AppColors.saffron,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStatTile(
                            label: 'Correct',
                            value: '${summary.correctCount}',
                            icon: Icons.check_circle_rounded,
                            bgColor: colors.tertiaryContainer,
                            fgColor: colors.tertiary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ResultStatTile(
                            label: 'Incorrect',
                            value: '${summary.incorrectCount}',
                            icon: Icons.cancel_rounded,
                            bgColor: colors.errorContainer,
                            fgColor: colors.onErrorContainer,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ResultStatTile(
                            label: 'Unanswered',
                            value: '${summary.unansweredCount}',
                            icon: Icons.help_outline_rounded,
                            bgColor: colors.secondaryContainer,
                            fgColor: saffronFg,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (incorrectQuestions.isNotEmpty) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () =>
                              _retryQuestions(incorrectQuestions, 'Retry'),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(
                            'Retry incorrect (${incorrectQuestions.length})',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ] else if (missedQuestions.isNotEmpty) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () =>
                              _retryQuestions(missedQuestions, 'Retry'),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(
                            'Retry unanswered (${missedQuestions.length})',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => setState(_startSession),
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Retry quiz'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: incorrectQuestions.isEmpty &&
                                  missedQuestions.isEmpty
                              ? FilledButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Done'),
                                )
                              : OutlinedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Done'),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Answer Review',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text('All ($total)'),
              selected: _reviewFilter == _ReviewFilter.all,
              onSelected: (_) =>
                  setState(() => _reviewFilter = _ReviewFilter.all),
            ),
            ChoiceChip(
              label: Text('Correct (${summary.correctCount})'),
              selected: _reviewFilter == _ReviewFilter.correct,
              onSelected: (_) =>
                  setState(() => _reviewFilter = _ReviewFilter.correct),
            ),
            ChoiceChip(
              label: Text('Incorrect (${summary.incorrectCount})'),
              selected: _reviewFilter == _ReviewFilter.incorrect,
              onSelected: (_) =>
                  setState(() => _reviewFilter = _ReviewFilter.incorrect),
            ),
            ChoiceChip(
              label: Text('Unanswered (${summary.unansweredCount})'),
              selected: _reviewFilter == _ReviewFilter.unanswered,
              onSelected: (_) =>
                  setState(() => _reviewFilter = _ReviewFilter.unanswered),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredIndices.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No questions in this filter.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (var idx = 0; idx < filteredIndices.length; idx++) ...[
            _ReviewCard(
              index: filteredIndices[idx],
              question: widget.pack.questions[filteredIndices[idx]],
              selectedOption: _answers[filteredIndices[idx]],
              onRetryQuestion: () => _retryQuestions(
                [widget.pack.questions[filteredIndices[idx]]],
                'Practice',
              ),
            ),
            if (idx < filteredIndices.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _ResultStatTile extends StatelessWidget {
  const _ResultStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: fgColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractiveOptionTile extends StatelessWidget {
  const _InteractiveOptionTile({
    required this.label,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrectOption,
    this.onTap,
  });

  final String label;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Color bgColor = colors.surfaceContainerLow;
    Color borderColor = colors.outlineVariant;
    IconData icon = Icons.radio_button_unchecked_rounded;
    Color iconColor = colors.onSurfaceVariant;
    double borderWidth = 1;

    if (isAnswered) {
      if (isCorrectOption) {
        bgColor = colors.tertiaryContainer;
        borderColor = colors.tertiary;
        icon = Icons.check_circle_rounded;
        iconColor = colors.tertiary;
        borderWidth = 1.6;
      } else if (isSelected) {
        bgColor = colors.errorContainer;
        borderColor = colors.error;
        icon = Icons.cancel_rounded;
        iconColor = colors.onErrorContainer;
        borderWidth = 1.6;
      }
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: (isAnswered && (isCorrectOption || isSelected))
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.question,
    required this.selectedOption,
    this.onRetryQuestion,
  });

  final int index;
  final QuizQuestion question;
  final int? selectedOption;
  final VoidCallback? onRetryQuestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isCorrect = selectedOption == question.correctIndex;
    final isUnanswered = selectedOption == null;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect
                      ? Icons.check_circle_rounded
                      : (isUnanswered
                          ? Icons.help_outline_rounded
                          : Icons.cancel_rounded),
                  size: 20,
                  color: isCorrect
                      ? colors.tertiary
                      : (isUnanswered ? saffronFg : colors.error),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Q${index + 1}. ${question.question}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isUnanswered
                  ? 'Your answer: Unanswered'
                  : 'Your answer: ${question.options[selectedOption!]}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isCorrect
                    ? colors.tertiary
                    : (isUnanswered ? saffronFg : colors.error),
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 2),
              Text(
                'Correct answer: ${question.options[question.correctIndex]}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.tertiary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      question.explanation,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!isCorrect && onRetryQuestion != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onRetryQuestion,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry question'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
