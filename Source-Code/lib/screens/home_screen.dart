import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../model/user_account.dart';
import '../service/home_dashboard_service.dart';
import '../widget/daily_challenge_card.dart';
import '../widget/recent_scores_section.dart';
import '../widget/section_header.dart';
import '../widget/welcome_banner.dart';
import 'timed_quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onExploreQuizzes,
    this.onExploreGuides,
    this.onViewProgress,
    this.onProgressUpdated,
    this.currentUser,
    this.onSignOut,
    this.dashboardService,
    this.refreshKey = 0,
  });

  final VoidCallback onExploreQuizzes;
  final VoidCallback? onExploreGuides;
  final VoidCallback? onViewProgress;
  final VoidCallback? onProgressUpdated;
  final UserAccount? currentUser;
  final VoidCallback? onSignOut;
  final HomeDashboardService? dashboardService;
  final int refreshKey;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeDashboardService _service;
  HomeDashboardData? _data;
  bool _isLoading = true;
  bool _isSubmitting = false;

  String get _userId => widget.currentUser?.id ?? UserAccount.guestId;

  @override
  void initState() {
    super.initState();
    _service = widget.dashboardService ?? HomeDashboardService();
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentUser?.id != widget.currentUser?.id ||
        oldWidget.refreshKey != widget.refreshKey) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
    final data = await _service.loadDashboard(userId: _userId);
    if (!mounted) return;
    setState(() {
      _data = data;
      _isLoading = false;
    });
  }

  Future<void> _submitDailyAnswer(int selectedIndex) async {
    setState(() => _isSubmitting = true);
    final updated = await _service.submitDailyAnswer(
      userId: _userId,
      selectedIndex: selectedIndex,
    );
    if (!mounted) return;
    setState(() {
      _data = updated;
      _isSubmitting = false;
    });
    widget.onProgressUpdated?.call();
  }

  Future<void> _startDailyQuiz() async {
    final now = DateTime.now();
    final pack = _service.buildDailyQuiz(now);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimedQuizScreen(
          pack: pack,
          userId: _userId,
          progressDatabase: _service.database,
          onQuizCompleted: () {
            _service.markDailyQuizCompleted(userId: _userId, now: now);
            widget.onProgressUpdated?.call();
          },
        ),
      ),
    );
    await _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final s = AppLanguageScope.stringsOf(context);
    final data = _data;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            SectionHeader(
              title: AppConstants.appName,
              subtitle: s.appTagline,
              trailing: Chip(
                avatar: Icon(
                  Icons.offline_pin_outlined,
                  size: 18,
                  color: colors.tertiary,
                ),
                label: Text(s.offlineBadge),
              ),
            ),
            const SizedBox(height: 20),
            WelcomeBanner(
              currentUser: widget.currentUser,
              onExploreQuizzes: widget.onExploreQuizzes,
              onExploreGuides: widget.onExploreGuides,
            ),
            const SizedBox(height: 22),
            if (_isLoading || data == null)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else ...[
              DailyChallengeCard(
                challenge: data.challenge,
                streak: data.streak,
                selectedOption: data.selectedDailyOption,
                isSubmitting: _isSubmitting,
                onSubmit: _submitDailyAnswer,
                onStartDailyQuiz: _startDailyQuiz,
              ),
              const SizedBox(height: 24),
              RecentScoresSection(
                scores: data.recentScores,
                onExploreQuizzes: widget.onExploreQuizzes,
                onViewProgress: widget.onViewProgress,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
