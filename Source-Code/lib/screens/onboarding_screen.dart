import 'package:flutter/material.dart';

import '../model/onboarding_page_data.dart';
import '../theme/app_theme.dart';
import '../widget/civquiz_logo.dart';
import '../widget/tricolor_accent_bar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.nextScreen,
    this.onFinished,
  }) : assert(nextScreen != null || onFinished != null);

  final Widget? nextScreen;
  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<OnboardingPageData> _pages = [
    OnboardingPageData(
      badge: 'LEARN',
      title: 'Civic Guides',
      description:
          'Explore clear, bite-sized guides on rights, duties, the constitution, and public institutions—available completely offline.',
      icon: Icons.menu_book_rounded,
      highlights: [
        'Structured reading by topic',
        'Plain-language civic summaries',
        'Always accessible without internet',
      ],
      accentLight: AppColors.navy,
      accentDark: AppColors.white,
      containerLight: AppColors.navyContainer,
      containerDark: AppColors.navyLight,
    ),
    OnboardingPageData(
      badge: 'PRACTICE',
      title: 'Interactive Quizzes',
      description:
          'Reinforce what you learn with focused multiple-choice quizzes designed for quick daily revision and instant feedback.',
      icon: Icons.quiz_rounded,
      highlights: [
        'Topic-wise question packs',
        'Immediate answer review',
        'Fast sessions built for mobile',
      ],
      accentLight: AppColors.saffronDark,
      accentDark: AppColors.saffronLight,
      containerLight: AppColors.saffronContainer,
      containerDark: AppColors.saffronDarkContainer,
    ),
    OnboardingPageData(
      badge: 'GROW',
      title: 'Progress Tracking',
      description:
          'Monitor your scores, review past attempts, and build steady learning habits—stored privately right on your device.',
      icon: Icons.insights_rounded,
      highlights: [
        'Score history and streaks',
        'Spot topics to revisit',
        '100% private local storage',
      ],
      accentLight: AppColors.green,
      accentDark: AppColors.greenLight,
      containerLight: AppColors.greenContainer,
      containerDark: AppColors.greenDarkContainer,
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _pages.length - 1;

  void _finishOnboarding() {
    final onFinished = widget.onFinished;
    if (onFinished != null) {
      onFinished();
      return;
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreen!,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _onNextPressed() {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final activePage = _pages[_currentPage];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TricolorAccentBar(
              height: 4,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  CivQuizLogo(size: 34, onDarkBackground: isDark),
                  const SizedBox(width: 10),
                  Text(
                    'CivQuiz',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: _isLastPage ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: _isLastPage ? null : _finishOnboarding,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return _OnboardingSlide(data: _pages[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isActive = index == _currentPage;
                      final indicatorColor = isActive
                          ? (isDark
                              ? activePage.accentDark
                              : activePage.accentLight)
                          : colors.outlineVariant;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: indicatorColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _onNextPressed,
                      icon: Icon(
                        _isLastPage
                            ? Icons.check_circle_outline_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(_isLastPage ? 'Get started' : 'Next'),
                    ),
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

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? data.accentDark : data.accentLight;
    final container = isDark ? data.containerDark : data.containerLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.35 : 0.16),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? AppColors.navySurface : AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navy.withValues(
                          alpha: isDark ? 0.35 : 0.1,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 46,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.navyDark : AppColors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    data.badge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (var i = 0; i < data.highlights.length; i++) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            data.highlights[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (i < data.highlights.length - 1)
                      const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
