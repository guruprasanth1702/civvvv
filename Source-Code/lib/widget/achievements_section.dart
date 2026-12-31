import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../model/achievement_badge.dart';
import '../theme/app_theme.dart';

enum _BadgeFilter { all, unlocked, milestone, perfectScore, streak }

class AchievementsSection extends StatefulWidget {
  const AchievementsSection({
    super.key,
    required this.badges,
  });

  final List<AchievementBadge> badges;

  @override
  State<AchievementsSection> createState() => _AchievementsSectionState();
}

class _AchievementsSectionState extends State<AchievementsSection> {
  _BadgeFilter _filter = _BadgeFilter.all;

  List<AchievementBadge> get _filteredBadges {
    switch (_filter) {
      case _BadgeFilter.all:
        return widget.badges;
      case _BadgeFilter.unlocked:
        return widget.badges.where((b) => b.isUnlocked).toList(growable: false);
      case _BadgeFilter.milestone:
        return widget.badges
            .where((b) => b.category == AchievementCategory.milestone)
            .toList(growable: false);
      case _BadgeFilter.perfectScore:
        return widget.badges
            .where((b) => b.category == AchievementCategory.perfectScore)
            .toList(growable: false);
      case _BadgeFilter.streak:
        return widget.badges
            .where((b) => b.category == AchievementCategory.streak)
            .toList(growable: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unlocked = widget.badges.where((b) => b.isUnlocked).length;
    final total = widget.badges.length;
    final ratio = total == 0 ? 0.0 : unlocked / total;
    final filtered = _filteredBadges;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppLanguageScope.stringsOf(context).achievementsTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$unlocked/$total unlocked',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.saffronLight
                      : AppColors.saffronDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: colors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(colors.tertiary),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _filterChip('All', _BadgeFilter.all),
              const SizedBox(width: 8),
              _filterChip('Unlocked ($unlocked)', _BadgeFilter.unlocked),
              const SizedBox(width: 8),
              _filterChip('Milestones', _BadgeFilter.milestone),
              const SizedBox(width: 8),
              _filterChip('Perfect', _BadgeFilter.perfectScore),
              const SizedBox(width: 8),
              _filterChip('Streaks', _BadgeFilter.streak),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No unlocked badges yet — complete a quiz or daily challenge to earn your first badge!',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  _BadgeTile(badge: filtered[i]),
                  if (i < filtered.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _filterChip(String label, _BadgeFilter value) {
    final isSelected = _filter == value;
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: colors.primaryContainer,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: isSelected ? colors.primary : colors.onSurfaceVariant,
      ),
      side: BorderSide(
        color: isSelected ? colors.primary : colors.outlineVariant,
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final AchievementBadge badge;

  (Color bg, Color fg) _colorsForBadge(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    if (!badge.isUnlocked) {
      return (colors.surfaceContainerHigh, colors.onSurfaceVariant);
    }

    switch (badge.category) {
      case AchievementCategory.milestone:
        return (colors.primaryContainer, colors.primary);
      case AchievementCategory.perfectScore:
        return (
          colors.secondaryContainer,
          isDark ? AppColors.saffronLight : AppColors.saffronDark,
        );
      case AchievementCategory.streak:
        return (colors.tertiaryContainer, colors.tertiary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (bg, fg) = _colorsForBadge(context);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: bg,
            child: Icon(badge.icon, size: 22, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        badge.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: badge.isUnlocked
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (badge.isUnlocked)
                      Icon(
                        Icons.verified_rounded,
                        size: 18,
                        color: colors.tertiary,
                      )
                    else
                      Text(
                        '${badge.clampedProgress}/${badge.targetProgress}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  badge.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (!badge.isUnlocked) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: badge.progressRatio,
                      minHeight: 5,
                      backgroundColor: colors.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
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
