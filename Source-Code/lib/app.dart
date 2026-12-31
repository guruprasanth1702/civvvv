import 'package:flutter/material.dart';

import 'core/app_constants.dart';
import 'core/app_strings.dart';
import 'model/app_language.dart';
import 'model/user_account.dart';
import 'screens/auth_screen.dart';
import 'screens/civic_guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/quizzes_screen.dart';
import 'screens/splash_screen.dart';
import 'service/auth_service.dart';
import 'service/home_dashboard_service.dart';
import 'theme/app_theme.dart';

enum _AppStage { splash, onboarding, auth, home }

class CivQuizApp extends StatefulWidget {
  const CivQuizApp({
    super.key,
    this.authService,
    this.dashboardService,
    this.showSplash = true,
    this.showOnboarding = true,
    this.requireAuth = true,
  });

  final AuthService? authService;
  final HomeDashboardService? dashboardService;
  final bool showSplash;
  final bool showOnboarding;
  final bool requireAuth;

  @override
  State<CivQuizApp> createState() => _CivQuizAppState();
}

class _CivQuizAppState extends State<CivQuizApp> {
  late final AuthService _authService;
  late _AppStage _stage;
  UserAccount? _currentUser;
  ThemeMode _themeMode = ThemeMode.system;
  AppLanguage _language = AppLanguage.english;
  bool _onboardingDone = false;
  bool _splashComplete = false;
  bool _stateLoaded = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();

    if (widget.showSplash) {
      _stage = _AppStage.splash;
    } else if (widget.showOnboarding) {
      _stage = _AppStage.onboarding;
    } else if (widget.requireAuth) {
      _stage = _AppStage.auth;
    } else {
      _stage = _AppStage.home;
    }

    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final onboardingDone = widget.showOnboarding
        ? await _authService.isOnboardingComplete()
        : true;
    final restoredUser =
        widget.requireAuth ? await _authService.restoreSession() : null;
    final savedThemeMode = await _authService.getThemeMode();
    final savedLanguage = await _authService.getLanguage();

    if (!mounted) return;
    setState(() {
      _onboardingDone = onboardingDone;
      _currentUser = restoredUser;
      _themeMode = savedThemeMode;
      _language = savedLanguage;
      _stateLoaded = true;
      if (!widget.showSplash || _splashComplete) {
        _stage = _resolveNextStage();
      }
    });
  }

  Future<void> _onThemeModeChanged(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await _authService.setThemeMode(mode);
  }

  Future<void> _onLanguageChanged(AppLanguage language) async {
    setState(() => _language = language);
    await _authService.setLanguage(language);
  }

  void _onUserUpdated(UserAccount user) {
    setState(() => _currentUser = user);
  }

  _AppStage _resolveNextStage() {
    if (widget.showOnboarding && !_onboardingDone) {
      return _AppStage.onboarding;
    }
    if (widget.requireAuth && _currentUser == null) {
      return _AppStage.auth;
    }
    return _AppStage.home;
  }

  void _onSplashFinished() {
    if (!mounted) return;
    setState(() {
      _splashComplete = true;
      if (_stateLoaded) {
        _stage = _resolveNextStage();
      }
    });
  }

  Future<void> _onOnboardingFinished() async {
    await _authService.markOnboardingComplete();
    if (!mounted) return;
    setState(() {
      _onboardingDone = true;
      _stage = (widget.requireAuth && _currentUser == null)
          ? _AppStage.auth
          : _AppStage.home;
    });
  }

  void _onAuthenticated(UserAccount user) {
    setState(() {
      _currentUser = user;
      _stage = _AppStage.home;
    });
  }

  Future<void> _onSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _stage = _AppStage.auth;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget screen;
    switch (_stage) {
      case _AppStage.splash:
        screen = SplashScreen(
          key: const ValueKey('splash'),
          onFinished: _onSplashFinished,
        );
      case _AppStage.onboarding:
        screen = OnboardingScreen(
          key: const ValueKey('onboarding'),
          onFinished: _onOnboardingFinished,
        );
      case _AppStage.auth:
        screen = AuthScreen(
          key: const ValueKey('auth'),
          authService: _authService,
          onAuthenticated: _onAuthenticated,
        );
      case _AppStage.home:
        screen = MainShell(
          key: const ValueKey('home'),
          currentUser: _currentUser,
          onSignOut: widget.requireAuth ? _onSignOut : null,
          authService: _authService,
          onUserUpdated: _onUserUpdated,
          themeMode: _themeMode,
          onThemeModeChanged: _onThemeModeChanged,
          dashboardService: widget.dashboardService,
        );
    }

    return AppLanguageScope(
      language: _language,
      onLanguageChanged: _onLanguageChanged,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: screen,
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.currentUser,
    this.onSignOut,
    this.authService,
    this.onUserUpdated,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
    this.dashboardService,
  });

  final UserAccount? currentUser;
  final VoidCallback? onSignOut;
  final AuthService? authService;
  final ValueChanged<UserAccount>? onUserUpdated;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final HomeDashboardService? dashboardService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  int _progressRevision = 0;

  @override
  Widget build(BuildContext context) {
    final userId = widget.currentUser?.id ?? UserAccount.guestId;
    final destinations = <Widget>[
      HomeScreen(
        onExploreGuides: () => setState(() => _selectedIndex = 1),
        onExploreQuizzes: () => setState(() => _selectedIndex = 2),
        onViewProgress: () => setState(() => _selectedIndex = 3),
        onProgressUpdated: () => setState(() => _progressRevision++),
        currentUser: widget.currentUser,
        onSignOut: widget.onSignOut,
        dashboardService: widget.dashboardService,
        refreshKey: _progressRevision,
      ),
      CivicGuideScreen(userId: userId),
      QuizzesScreen(
        userId: userId,
        onProgressUpdated: () => setState(() => _progressRevision++),
      ),
      ProgressScreen(
        userId: userId,
        refreshKey: _progressRevision,
        onStartQuiz: () => setState(() => _selectedIndex = 2),
      ),
      ProfileScreen(
        currentUser: widget.currentUser,
        onSignOut: widget.onSignOut,
        authService: widget.authService,
        onUserUpdated: widget.onUserUpdated,
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        onProgressReset: () => setState(() => _progressRevision++),
        refreshKey: _progressRevision,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: destinations,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: AppLanguageScope.stringsOf(context).navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: AppLanguageScope.stringsOf(context).navGuide,
          ),
          NavigationDestination(
            icon: const Icon(Icons.quiz_outlined),
            selectedIcon: const Icon(Icons.quiz),
            label: AppLanguageScope.stringsOf(context).navQuiz,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: AppLanguageScope.stringsOf(context).navProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: AppLanguageScope.stringsOf(context).navProfile,
          ),
        ],
      ),
    );
  }
}
