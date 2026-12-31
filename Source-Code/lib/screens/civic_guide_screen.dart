import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../database/local_guide_database.dart';
import '../model/civic_guide.dart';
import '../model/user_account.dart';
import '../service/civic_content_localizer.dart';
import '../service/civic_guide_service.dart';
import '../theme/app_theme.dart';
import '../widget/section_header.dart';
import '../widget/tricolor_accent_bar.dart';
import 'civic_guide_detail_screen.dart';

class CivicGuideScreen extends StatefulWidget {
  const CivicGuideScreen({
    super.key,
    this.guideService = const CivicGuideService(),
    this.userId = UserAccount.guestId,
    this.guideDatabase,
  });

  final CivicGuideService guideService;
  final String userId;
  final LocalGuideDatabase? guideDatabase;

  @override
  State<CivicGuideScreen> createState() => _CivicGuideScreenState();
}

class _CivicGuideScreenState extends State<CivicGuideScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final LocalGuideDatabase _guideDatabase;

  String _selectedCategory = CivicGuideService.allCategory;
  String _query = '';
  bool _savedOnly = false;
  Set<String> _bookmarks = {};

  @override
  void initState() {
    super.initState();
    _guideDatabase = widget.guideDatabase ?? LocalGuideDatabase();
    _loadBookmarks();
  }

  @override
  void didUpdateWidget(covariant CivicGuideScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _loadBookmarks();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    final saved = await _guideDatabase.getBookmarks(widget.userId);
    if (!mounted) return;
    setState(() => _bookmarks = saved);
  }

  Future<void> _toggleBookmark(String guideId) async {
    final isNowSaved = await _guideDatabase.toggleBookmark(
      userId: widget.userId,
      guideId: guideId,
    );
    if (!mounted) return;
    setState(() {
      if (isNowSaved) {
        _bookmarks = {..._bookmarks, guideId};
      } else {
        _bookmarks = Set<String>.from(_bookmarks)..remove(guideId);
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isNowSaved ? 'Saved to bookmarks' : 'Removed from bookmarks',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = CivicGuideService.allCategory;
      _query = '';
      _savedOnly = false;
    });
  }

  Future<void> _openGuide(CivicGuide guide) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CivicGuideDetailScreen(
          guide: guide,
          userId: widget.userId,
          guideDatabase: _guideDatabase,
        ),
      ),
    );
    await _loadBookmarks();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    final language = AppLanguageScope.languageOf(context);
    final s = AppStrings.of(language);

    final categories = widget.guideService.categories;
    final baseGuides = widget.guideService.getGuides(
      category: _selectedCategory,
      query: _query,
    );
    final guides = _savedOnly
        ? baseGuides
            .where((guide) => _bookmarks.contains(guide.id))
            .toList(growable: false)
        : baseGuides;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          SectionHeader(
            title: s.guideTitle,
            subtitle: s.guideSubtitle,
            trailing: Chip(
              avatar: Icon(
                Icons.verified_outlined,
                size: 16,
                color: colors.tertiary,
              ),
              label: Text('${guides.length}'),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: s.searchGuidesHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  avatar: Icon(
                    _savedOnly
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 16,
                    color: _savedOnly ? saffronFg : colors.onSurfaceVariant,
                  ),
                  label: Text(s.savedCount(_bookmarks.length)),
                  selected: _savedOnly,
                  onSelected: (selected) =>
                      setState(() => _savedOnly = selected),
                  selectedColor: colors.secondaryContainer,
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _savedOnly ? saffronFg : colors.onSurfaceVariant,
                  ),
                  side: BorderSide(
                    color: _savedOnly
                        ? AppColors.saffron
                        : colors.outlineVariant,
                  ),
                ),
                const SizedBox(width: 8),
                for (var i = 0; i < categories.length; i++) ...[
                  ChoiceChip(
                    label: Text(s.categoryName(categories[i])),
                    selected: categories[i] == _selectedCategory,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = categories[i]),
                    selectedColor: colors.secondaryContainer,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: categories[i] == _selectedCategory
                          ? (isDark ? AppColors.saffronLight : AppColors.navy)
                          : colors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: categories[i] == _selectedCategory
                          ? AppColors.saffron
                          : colors.outlineVariant,
                    ),
                  ),
                  if (i < categories.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (guides.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _savedOnly
                          ? Icons.bookmark_border_rounded
                          : Icons.search_off_rounded,
                      size: 32,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _savedOnly ? s.noSavedGuides : s.noMatchingGuides,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _savedOnly
                          ? 'Tap the bookmark icon on any civic guide to save it here for quick offline access.'
                          : 'Try a different search keyword or reset the category filter.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _clearFilters,
                      child: Text(s.clearFilters),
                    ),
                  ],
                ),
              ),
            )
          else
            for (var i = 0; i < guides.length; i++) ...[
              _GuideCard(
                guide: CivicContentLocalizer.localizeGuide(guides[i], language),
                isBookmarked: _bookmarks.contains(guides[i].id),
                onToggleBookmark: () => _toggleBookmark(guides[i].id),
                onTap: () => _openGuide(guides[i]),
              ),
              if (i < guides.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.guide,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final CivicGuide guide;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Rights & Law':
        return Icons.gavel_rounded;
      case 'Identity':
        return Icons.badge_outlined;
      case 'Travel':
        return Icons.flight_takeoff_rounded;
      case 'Civic Services':
        return Icons.support_agent_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TricolorAccentBar(
              height: 3,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          _iconForCategory(guide.category),
                          size: 20,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLanguageScope.stringsOf(context)
                                  .categoryName(guide.category)
                                  .toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                                color: saffronFg,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              guide.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onToggleBookmark,
                        tooltip: isBookmarked
                            ? 'Remove bookmark'
                            : 'Bookmark guide',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked
                              ? AppColors.saffron
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    guide.summary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            _MetaBadge(
                              icon: Icons.format_list_numbered_rounded,
                              label: '${guide.steps.length} steps',
                              color: colors.primary,
                            ),
                            _MetaBadge(
                              icon: Icons.verified_rounded,
                              label:
                                  '${guide.references.length} official ${guide.references.length == 1 ? 'source' : 'sources'}',
                              color: colors.tertiary,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
        ),
      ],
    );
  }
}
