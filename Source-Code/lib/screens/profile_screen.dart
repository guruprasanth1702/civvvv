import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../database/local_guide_database.dart';
import '../database/local_progress_database.dart';
import '../model/app_language.dart';
import '../model/user_account.dart';
import '../service/achievement_service.dart';
import '../service/auth_service.dart';
import '../service/home_dashboard_service.dart';
import '../theme/app_theme.dart';
import '../widget/section_header.dart';
import '../widget/tricolor_accent_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.currentUser,
    this.onSignOut,
    this.authService,
    this.onUserUpdated,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
    this.progressDatabase,
    this.guideDatabase,
    this.onProgressReset,
    this.achievementService = const AchievementService(),
    this.refreshKey = 0,
  });

  final UserAccount? currentUser;
  final VoidCallback? onSignOut;
  final AuthService? authService;
  final ValueChanged<UserAccount>? onUserUpdated;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final LocalProgressDatabase? progressDatabase;
  final LocalGuideDatabase? guideDatabase;
  final VoidCallback? onProgressReset;
  final AchievementService achievementService;
  final int refreshKey;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final LocalProgressDatabase _database;
  late final LocalGuideDatabase _guideDatabase;
  late final AuthService _authService;
  late final HomeDashboardService _dashboardService;
  int _unlockedBadges = 0;
  int _totalBadges = 9;
  int _savedGuidesCount = 0;

  String get _userId => widget.currentUser?.id ?? UserAccount.guestId;

  @override
  void initState() {
    super.initState();
    _database = widget.progressDatabase ?? LocalProgressDatabase();
    _guideDatabase = widget.guideDatabase ?? LocalGuideDatabase();
    _authService = widget.authService ?? AuthService();
    _dashboardService = HomeDashboardService(database: _database);
    _loadStats();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentUser?.id != widget.currentUser?.id ||
        oldWidget.refreshKey != widget.refreshKey) {
      _loadStats();
    }
  }

  Future<void> _loadStats() async {
    final scores = await _database.getScores(_userId);
    final dailySelections = await _database.getDailySelections(_userId);
    final bookmarks = await _guideDatabase.getBookmarks(_userId);
    final completedKeys = <String>{
      ...dailySelections.keys,
      for (final score in scores)
        if (score.isDailyChallenge)
          _dashboardService.dateKeyFor(score.completedAt),
    };
    final streak = _dashboardService.computeStreak(completedKeys);
    final badges = widget.achievementService.evaluate(
      scores: scores,
      streak: streak,
    );
    if (!mounted) return;
    setState(() {
      _unlockedBadges = widget.achievementService.unlockedCount(badges);
      _totalBadges = badges.length;
      _savedGuidesCount = bookmarks.length;
    });
  }

  Future<void> _showEditProfileDialog() async {
    final user = widget.currentUser;
    if (user == null || user.isGuest) return;

    final updatedName = await showDialog<String>(
      context: context,
      builder: (_) => _EditProfileDialog(initialName: user.displayName),
    );

    if (updatedName == null || !mounted) return;
    final result = await _authService.updateDisplayName(
      userId: user.id,
      displayName: updatedName,
    );
    if (!mounted) return;

    if (result.isSuccess && result.user != null) {
      widget.onUserUpdated?.call(result.user!);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Profile updated'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } else if (result.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(result.errorMessage!),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _confirmResetProgress() async {
    var includeChecklists = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Reset progress?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This permanently clears your saved quiz scores, daily challenge history, streaks, and badge progress on this device.',
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: includeChecklists,
                    onChanged: (value) => setDialogState(
                      () => includeChecklists = value ?? false,
                    ),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Also clear guide checklists'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Reset'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await _database.resetUserData(_userId);
    if (includeChecklists) {
      await _guideDatabase.resetUserChecklists(_userId);
    }
    await _loadStats();
    widget.onProgressReset?.call();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Progress reset successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _initials(UserAccount? user) {
    if (user == null || user.isGuest) return 'G';
    final parts = user.displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final user = widget.currentUser;
    final isGuest = user?.isGuest ?? true;
    final saffronFg = isDark ? AppColors.saffronLight : AppColors.saffronDark;
    final scope = AppLanguageScope.maybeOf(context);
    final s = AppLanguageScope.stringsOf(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          SectionHeader(
            title: s.profileTitle,
            subtitle: s.profileSubtitle,
          ),
          const SizedBox(height: 22),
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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: isGuest
                                ? colors.secondaryContainer
                                : colors.primaryContainer,
                            child: Text(
                              _initials(user),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isGuest ? saffronFg : colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.displayName ?? 'Guest',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isGuest ? 'Local guest session' : user!.email,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isGuest
                                  ? colors.secondaryContainer
                                  : colors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isGuest ? 'Guest' : 'Local',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isGuest ? saffronFg : colors.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!isGuest) ...[
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: _showEditProfileDialog,
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit profile'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            s.appearanceTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.appThemeTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.appThemeSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.brightness_auto_outlined),
                        label: Text(s.themeSystem),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_outlined),
                        label: Text(s.themeLight),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_outlined),
                        label: Text(s.themeDark),
                      ),
                    ],
                    selected: {widget.themeMode},
                    onSelectionChanged: widget.onThemeModeChanged == null
                        ? null
                        : (selection) =>
                            widget.onThemeModeChanged!(selection.first),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Text(
                    s.languageTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.languageSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment<AppLanguage>(
                        value: AppLanguage.english,
                        icon: Icon(Icons.translate_rounded),
                        label: Text('English'),
                      ),
                      ButtonSegment<AppLanguage>(
                        value: AppLanguage.tamil,
                        icon: Icon(Icons.language_rounded),
                        label: Text('தமிழ்'),
                      ),
                    ],
                    selected: {scope?.language ?? AppLanguage.english},
                    onSelectionChanged: scope == null
                        ? null
                        : (selection) =>
                            scope.onLanguageChanged(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            s.overviewAndData,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.workspace_premium_outlined,
                    color: saffronFg,
                  ),
                  title: Text(s.achievementsTitle),
                  subtitle: Text(
                    '$_unlockedBadges of $_totalBadges badges unlocked',
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.bookmark_outline_rounded,
                    color: colors.primary,
                  ),
                  title: Text(s.savedGuidesTitle),
                  subtitle: Text(
                    '$_savedGuidesCount bookmarked offline',
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.offline_pin_outlined,
                    color: colors.tertiary,
                  ),
                  title: Text(s.offlineModeTitle),
                  subtitle: Text(s.offlineModeSubtitle),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.shield_outlined,
                    color: colors.primary,
                  ),
                  title: Text(s.localSecurityTitle),
                  subtitle: Text(
                    isGuest
                        ? 'Create a local account to keep a personal profile'
                        : 'Protected with salted PBKDF2-SHA256 hashing',
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.restart_alt_rounded,
                    color: colors.error,
                  ),
                  title: Text(s.resetProgressTitle),
                  subtitle: Text(s.resetProgressSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _confirmResetProgress,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: saffronFg,
                  ),
                  title: Text(s.appVersionTitle),
                  subtitle: const Text(
                    '${AppConstants.appName} v${AppConstants.version}',
                  ),
                ),
              ],
            ),
          ),
          if (widget.onSignOut != null) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: widget.onSignOut,
              icon: Icon(
                isGuest ? Icons.login_rounded : Icons.logout_rounded,
              ),
              label: Text(
                isGuest ? s.signInOrRegisterLabel : s.signOutLabel,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final cleaned = _controller.text.trim();
    if (cleaned.length < 2) {
      setState(() => _errorText = 'Enter at least 2 characters.');
      return;
    }
    Navigator.of(context).pop(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: 'Display name',
          prefixIcon: const Icon(Icons.badge_outlined),
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
