import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../model/daily_challenge.dart';
import '../model/daily_streak_summary.dart';
import '../service/civic_content_localizer.dart';
import '../theme/app_theme.dart';

class DailyChallengeCard extends StatefulWidget {
  const DailyChallengeCard({
    super.key,
    required this.challenge,
    required this.onSubmit,
    this.streak,
    this.onStartDailyQuiz,
    this.selectedOption,
    this.isSubmitting = false,
  });

  final DailyChallenge challenge;
  final ValueChanged<int> onSubmit;
  final DailyStreakSummary? streak;
  final VoidCallback? onStartDailyQuiz;
  final int? selectedOption;
  final bool isSubmitting;

  @override
  State<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<DailyChallengeCard> {
  int? _pendingSelection;

  @override
  void didUpdateWidget(covariant DailyChallengeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.id != widget.challenge.id ||
        widget.selectedOption != null) {
      _pendingSelection = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final language = AppLanguageScope.languageOf(context);
    final s = AppStrings.of(language);
    final challenge = CivicContentLocalizer.localizeDailyChallenge(
      widget.challenge,
      language,
    );
    final isCompleted = widget.selectedOption != null;
    final isCorrect = widget.selectedOption == challenge.correctIndex;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 4,
            color: isCompleted ? colors.tertiary : AppColors.saffron,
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
                      backgroundColor: isCompleted
                          ? colors.tertiaryContainer
                          : colors.secondaryContainer,
                      child: Icon(
                        isCompleted
                            ? Icons.task_alt_rounded
                            : Icons.bolt_rounded,
                        size: 20,
                        color: isCompleted ? colors.tertiary : saffronFg,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.dailyChallengeTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            challenge.topic,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? colors.tertiaryContainer
                            : colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isCompleted
                            ? (isCorrect ? s.solvedLabel : s.reviewedLabel)
                            : s.todayLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isCompleted ? colors.tertiary : saffronFg,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.streak != null) ...[
                  const SizedBox(height: 14),
                  _StreakTrackerBar(streak: widget.streak!),
                ],
                const SizedBox(height: 14),
                Text(
                  challenge.question,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < challenge.options.length; i++) ...[
                  _OptionTile(
                    label: challenge.options[i],
                    isSelected: isCompleted
                        ? widget.selectedOption == i
                        : _pendingSelection == i,
                    isCompleted: isCompleted,
                    isCorrectOption: i == challenge.correctIndex,
                    onTap: (isCompleted || widget.isSubmitting)
                        ? null
                        : () => setState(() => _pendingSelection = i),
                  ),
                  if (i < challenge.options.length - 1)
                    const SizedBox(height: 8),
                ],
                const SizedBox(height: 14),
                if (isCompleted)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCorrect
                          ? colors.tertiaryContainer
                          : colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 20,
                          color: isCorrect
                              ? colors.tertiary
                              : colors.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCorrect
                                    ? s.dailyCorrectMsg
                                    : s.dailyWrongMsg,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isCorrect
                                      ? colors.onTertiaryContainer
                                      : colors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                challenge.explanation,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isCorrect
                                      ? colors.onTertiaryContainer
                                      : colors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed:
                          (_pendingSelection == null || widget.isSubmitting)
                              ? null
                              : () => widget.onSubmit(_pendingSelection!),
                      child: widget.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.navy,
                              ),
                            )
                          : Text(s.checkAnswer),
                    ),
                  ),
                if (widget.onStartDailyQuiz != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.onStartDailyQuiz,
                      icon: const Icon(Icons.quiz_outlined, size: 18),
                      label: Text(s.startDailyQuiz),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakTrackerBar extends StatelessWidget {
  const _StreakTrackerBar({required this.streak});

  final DailyStreakSummary streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 20,
                color: streak.currentStreak > 0
                    ? AppColors.saffron
                    : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                '${streak.currentStreak} ${AppLanguageScope.stringsOf(context).dayStreakLabel}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                'Best: ${streak.longestStreak}d · ${streak.totalCompletedDays} total',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final day in streak.recentDays)
                Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: day.isCompleted
                            ? colors.tertiary
                            : (day.isToday
                                ? colors.secondaryContainer
                                : colors.surface),
                        border: Border.all(
                          color: day.isCompleted
                              ? colors.tertiary
                              : (day.isToday
                                  ? AppColors.saffron
                                  : colors.outlineVariant),
                          width: day.isToday ? 1.6 : 1,
                        ),
                      ),
                      child: day.isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.white,
                            )
                          : Text(
                              day.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: day.isToday
                                    ? saffronFg
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      day.isToday ? 'Today' : day.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight:
                            day.isToday ? FontWeight.w800 : FontWeight.w500,
                        color: day.isToday
                            ? saffronFg
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.isSelected,
    required this.isCompleted,
    required this.isCorrectOption,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCompleted;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    Color bgColor = colors.surfaceContainerLow;
    Color borderColor = colors.outlineVariant;
    IconData icon = Icons.radio_button_unchecked_rounded;
    Color iconColor = colors.onSurfaceVariant;

    if (isCompleted) {
      if (isCorrectOption) {
        bgColor = colors.tertiaryContainer;
        borderColor = colors.tertiary;
        icon = Icons.check_circle_rounded;
        iconColor = colors.tertiary;
      } else if (isSelected) {
        bgColor = colors.errorContainer;
        borderColor = colors.error;
        icon = Icons.cancel_rounded;
        iconColor = colors.onErrorContainer;
      }
    } else if (isSelected) {
      bgColor = colors.secondaryContainer;
      borderColor = isDark ? AppColors.saffronLight : AppColors.saffron;
      icon = Icons.radio_button_checked_rounded;
      iconColor = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: (isSelected || (isCompleted && isCorrectOption)) ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: (isSelected || (isCompleted && isCorrectOption))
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
