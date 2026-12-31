import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_strings.dart';
import '../database/local_guide_database.dart';
import '../model/civic_guide.dart';
import '../model/user_account.dart';
import '../service/civic_content_localizer.dart';
import '../theme/app_theme.dart';
import '../widget/tricolor_accent_bar.dart';

class CivicGuideDetailScreen extends StatefulWidget {
  const CivicGuideDetailScreen({
    super.key,
    required this.guide,
    this.userId = UserAccount.guestId,
    this.guideDatabase,
  });

  final CivicGuide guide;
  final String userId;
  final LocalGuideDatabase? guideDatabase;

  @override
  State<CivicGuideDetailScreen> createState() => _CivicGuideDetailScreenState();
}

class _CivicGuideDetailScreenState extends State<CivicGuideDetailScreen> {
  late final LocalGuideDatabase _database;
  Set<int> _checkedDocs = {};
  Set<int> _completedSteps = {};
  bool _isBookmarked = false;

  int get _totalChecklistItems =>
      widget.guide.documents.length + widget.guide.steps.length;

  int get _completedChecklistItems =>
      _checkedDocs.length + _completedSteps.length;

  @override
  void initState() {
    super.initState();
    _database = widget.guideDatabase ?? LocalGuideDatabase();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    final saved = await _database.loadChecklist(
      userId: widget.userId,
      guideId: widget.guide.id,
    );
    final bookmarks = await _database.getBookmarks(widget.userId);
    if (!mounted) return;
    setState(() {
      _checkedDocs = saved.checkedDocs
          .where((i) => i >= 0 && i < widget.guide.documents.length)
          .toSet();
      _completedSteps = saved.completedSteps
          .where((i) => i >= 0 && i < widget.guide.steps.length)
          .toSet();
      _isBookmarked = bookmarks.contains(widget.guide.id);
    });
  }

  Future<void> _toggleBookmark() async {
    final saved = await _database.toggleBookmark(
      userId: widget.userId,
      guideId: widget.guide.id,
    );
    if (!mounted) return;
    setState(() => _isBookmarked = saved);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved ? 'Saved to bookmarks' : 'Removed from bookmarks',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _persistChecklist() {
    return _database.saveChecklist(
      userId: widget.userId,
      guideId: widget.guide.id,
      state: GuideChecklistState(
        checkedDocs: _checkedDocs,
        completedSteps: _completedSteps,
      ),
    );
  }

  void _toggleDoc(int index) {
    setState(() {
      if (!_checkedDocs.remove(index)) {
        _checkedDocs.add(index);
      }
    });
    _persistChecklist();
  }

  void _toggleStep(int index) {
    setState(() {
      if (!_completedSteps.remove(index)) {
        _completedSteps.add(index);
      }
    });
    _persistChecklist();
  }

  Future<void> _resetChecklist() async {
    setState(() {
      _checkedDocs.clear();
      _completedSteps.clear();
    });
    await _database.clearChecklist(
      userId: widget.userId,
      guideId: widget.guide.id,
    );
  }

  Future<void> _copyReferenceUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied official URL: $url'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final language = AppLanguageScope.languageOf(context);
    final s = AppStrings.of(language);
    final guide = CivicContentLocalizer.localizeGuide(widget.guide, language);
    final totalSteps = guide.steps.length;
    final stepProgress =
        totalSteps == 0 ? 0.0 : _completedSteps.length / totalSteps;
    final overallProgress = _totalChecklistItems == 0
        ? 0.0
        : _completedChecklistItems / _totalChecklistItems;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.categoryName(guide.category),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: _toggleBookmark,
            tooltip: _isBookmarked ? 'Remove bookmark' : 'Bookmark guide',
            icon: Icon(
              _isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _isBookmarked ? AppColors.saffron : AppColors.white,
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          guide.summary,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InfoPill(
                              icon: Icons.schedule_rounded,
                              label: guide.estimatedTime,
                              bgColor: colors.primaryContainer,
                              fgColor: colors.primary,
                            ),
                            _InfoPill(
                              icon: Icons.payments_outlined,
                              label: guide.feeNote,
                              bgColor: colors.secondaryContainer,
                              fgColor: saffronFg,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 20,
                              color: colors.tertiary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.readinessChecklist,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              '$_completedChecklistItems/$_totalChecklistItems ready',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.tertiary,
                              ),
                            ),
                            if (_completedChecklistItems > 0) ...[
                              const SizedBox(width: 4),
                              TextButton(
                                onPressed: _resetChecklist,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                child: Text(s.resetLabel),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: overallProgress,
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerHigh,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(colors.tertiary),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Progress is saved offline on this device.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitle(
                  title: s.eligibilityTitle,
                  trailing: '${guide.eligibility.length} criteria',
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (var i = 0; i < guide.eligibility.length; i++) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 11,
                                backgroundColor: colors.primaryContainer,
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  guide.eligibility[i],
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (i < guide.eligibility.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitle(
                  title: s.requiredDocumentsTitle,
                  trailing:
                      '${_checkedDocs.length}/${guide.documents.length} ready',
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < guide.documents.length; i++) ...[
                        CheckboxListTile(
                          value: _checkedDocs.contains(i),
                          onChanged: (_) => _toggleDoc(i),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: colors.tertiary,
                          title: Text(
                            guide.documents[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              decoration: _checkedDocs.contains(i)
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: _checkedDocs.contains(i)
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                        if (i < guide.documents.length - 1)
                          const Divider(height: 1, indent: 16, endIndent: 16),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitle(
                  title: s.stepChecklistTitle,
                  trailing: '${_completedSteps.length}/$totalSteps done',
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: stepProgress,
                    minHeight: 6,
                    backgroundColor: colors.surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.tertiary),
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < guide.steps.length; i++) ...[
                  _StepCard(
                    stepNumber: i + 1,
                    step: guide.steps[i],
                    isDone: _completedSteps.contains(i),
                    onTap: () => _toggleStep(i),
                  ),
                  if (i < guide.steps.length - 1) const SizedBox(height: 10),
                ],
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.saffron.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.security_rounded,
                        size: 20,
                        color: saffronFg,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.safetyAdvisoryTitle,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: saffronFg,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              guide.safetyTip,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSecondaryContainer,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitle(
                  title: s.officialReferencesTitle,
                  trailing: s.verifiedLabel,
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < guide.references.length; i++) ...[
                  _ReferenceCard(
                    reference: guide.references[i],
                    onCopy: () => _copyReferenceUrl(guide.references[i].url),
                  ),
                  if (i < guide.references.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.trailing,
  });

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
        ),
        Text(
          trailing,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fgColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fgColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.stepNumber,
    required this.step,
    required this.isDone,
    required this.onTap,
  });

  final int stepNumber;
  final ProcedureStep step;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor:
                    isDone ? colors.tertiaryContainer : colors.primaryContainer,
                child: isDone
                    ? Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: colors.tertiary,
                      )
                    : Text(
                        '$stepNumber',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.reference,
    required this.onCopy,
  });

  final OfficialReference reference;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: 3, color: colors.tertiary),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: colors.tertiary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        reference.label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Verified',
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
                  reference.authority,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  reference.note,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded, size: 16, color: colors.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          reference.url,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onCopy,
                        tooltip: 'Copy link',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
