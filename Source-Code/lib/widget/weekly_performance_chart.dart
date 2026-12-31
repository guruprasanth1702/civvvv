import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../model/progress_analytics.dart';
import '../theme/app_theme.dart';

class WeeklyPerformanceChart extends StatelessWidget {
  const WeeklyPerformanceChart({
    super.key,
    required this.points,
  });

  final List<DailyPerformancePoint> points;

  Color _barColor(BuildContext context, int accuracy) {
    final colors = Theme.of(context).colorScheme;
    if (accuracy >= 70) return colors.tertiary;
    if (accuracy >= 40) return AppColors.saffron;
    return colors.error;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 20,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppLanguageScope.stringsOf(context).weeklyPerformance,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                Text(
                  'Last 7 days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 182,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '100%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '50%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 36),
                        child: Text(
                          '0%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          bottom: 38,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Divider(
                                height: 1,
                                color: colors.outlineVariant
                                    .withValues(alpha: 0.7),
                              ),
                              Divider(
                                height: 1,
                                color: colors.outlineVariant
                                    .withValues(alpha: 0.7),
                              ),
                              Divider(
                                height: 1,
                                color: colors.outlineVariant,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final point in points)
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      height: 18,
                                      child: point.hasData
                                          ? Text(
                                              '${point.accuracyPercent}%',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: _barColor(
                                                  context,
                                                  point.accuracyPercent,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    SizedBox(
                                      height: 112,
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width: 18,
                                          height: point.hasData
                                              ? (point.accuracyRatio * 104)
                                                  .clamp(10.0, 104.0)
                                              : 6,
                                          decoration: BoxDecoration(
                                            color: point.hasData
                                                ? _barColor(
                                                    context,
                                                    point.accuracyPercent,
                                                  )
                                                : colors.surfaceContainerHigh,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                              top: Radius.circular(6),
                                              bottom: Radius.circular(3),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      point.isToday ? 'Today' : point.label,
                                      maxLines: 1,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 11,
                                        fontWeight: point.isToday
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: point.isToday
                                            ? saffronFg
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      point.attemptCount == 0
                                          ? '—'
                                          : '${point.attemptCount}x',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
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
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _LegendDot(color: colors.tertiary, label: '70%+ Strong'),
                const _LegendDot(color: AppColors.saffron, label: '40–69% Fair'),
                _LegendDot(color: colors.error, label: '<40% Practice'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
