import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../model/user_account.dart';
import '../theme/app_theme.dart';
import 'tricolor_accent_bar.dart';

class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({
    super.key,
    required this.onExploreQuizzes,
    this.onExploreGuides,
    this.currentUser,
  });

  final VoidCallback onExploreQuizzes;
  final VoidCallback? onExploreGuides;
  final UserAccount? currentUser;

  String _greetingTitle(AppStrings s) {
    final user = currentUser;
    if (user == null || user.isGuest) return s.welcomeGuest;
    final firstName = user.displayName.trim().split(RegExp(r'\s+')).first;
    return s.welcomeBack(firstName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGuest = currentUser?.isGuest ?? true;
    final s = AppLanguageScope.stringsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navy, AppColors.navyLight],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TricolorAccentBar(
              height: 5,
              borderRadius: BorderRadius.zero,
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isGuest ? s.guestSession : s.personalAccount,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.saffronLight,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _greetingTitle(s),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.welcomeSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.84),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: onExploreQuizzes,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(s.browseQuizzes),
                      ),
                      if (onExploreGuides != null)
                        OutlinedButton.icon(
                          onPressed: onExploreGuides,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: const BorderSide(
                              color: AppColors.white,
                              width: 1.2,
                            ),
                          ),
                          icon: const Icon(Icons.menu_book_rounded),
                          label: Text(s.civicGuidesCta),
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
