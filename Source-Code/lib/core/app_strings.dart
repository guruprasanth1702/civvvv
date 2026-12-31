import 'package:flutter/material.dart';

import '../model/app_language.dart';

class AppLanguageScope extends InheritedWidget {
  const AppLanguageScope({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required super.child,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  static AppLanguageScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();
  }

  static AppLanguage languageOf(BuildContext context) {
    return maybeOf(context)?.language ?? AppLanguage.english;
  }

  static AppStrings stringsOf(BuildContext context) {
    return AppStrings.of(languageOf(context));
  }

  @override
  bool updateShouldNotify(covariant AppLanguageScope oldWidget) {
    return oldWidget.language != language;
  }
}

class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  bool get isTamil => language == AppLanguage.tamil;

  static const AppStrings english = AppStrings._(AppLanguage.english);
  static const AppStrings tamil = AppStrings._(AppLanguage.tamil);

  static AppStrings of(AppLanguage language) {
    return language == AppLanguage.tamil ? tamil : english;
  }

  String get appTagline => isTamil
      ? 'இணையமின்றி குடிமையியல் & வினாடி வினா கற்றல்'
      : 'Offline civic & quiz learning';

  String get offlineBadge => isTamil ? 'ஆஃப்லைன்' : 'Offline';

  // Bottom navigation
  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navGuide => isTamil ? 'வழிகாட்டி' : 'Guide';
  String get navQuiz => isTamil ? 'வினாடி வினா' : 'Quiz';
  String get navProgress => isTamil ? 'முன்னேற்றம்' : 'Progress';
  String get navProfile => isTamil ? 'சுயவிவரம்' : 'Profile';

  // Home / Welcome banner
  String get guestSession => isTamil ? 'விருந்தினர் அமர்வு' : 'GUEST SESSION';
  String get personalAccount => isTamil ? 'தனிப்பட்ட கணக்கு' : 'PERSONAL ACCOUNT';
  String get welcomeGuest => isTamil ? 'வரவேற்கிறோம், விருந்தினர்' : 'Welcome, Guest';
  String welcomeBack(String firstName) =>
      isTamil ? 'மீண்டும் வருக, $firstName' : 'Welcome back, $firstName';
  String get welcomeSubtitle => isTamil
      ? 'குடிமை உரிமைகள், கடமைகள் மற்றும் ஆட்சியை இணையமின்றி எப்போதும் கற்றுக்கொள்ளுங்கள்.'
      : 'Stay sharp on civic rights, duties, and governance—anytime, completely offline.';
  String get browseQuizzes => isTamil ? 'வினாடி வினாக்கள்' : 'Browse quizzes';
  String get civicGuidesCta => isTamil ? 'குடிமை வழிகாட்டிகள்' : 'Civic guides';

  // Daily challenge
  String get dailyChallengeTitle => isTamil ? 'தினசரி சவால்' : 'Daily Challenge';
  String get dayStreakLabel => isTamil ? 'நாள் தொடர்' : 'day streak';
  String get todayLabel => isTamil ? 'இன்று' : 'Today';
  String get solvedLabel => isTamil ? 'தீர்க்கப்பட்டது' : 'Solved';
  String get reviewedLabel => isTamil ? 'பார்க்கப்பட்டது' : 'Reviewed';
  String get checkAnswer => isTamil ? 'விடையைச் சரிபார்' : 'Check answer';
  String get startDailyQuiz =>
      isTamil ? '5 கேள்வி தினசரி வினாடி வினாவைத் தொடங்கு' : 'Start 5-question daily quiz';
  String get dailyCorrectMsg => isTamil
      ? 'சரி! மதிப்பெண் உங்கள் வரலாற்றில் சேமிக்கப்பட்டது.'
      : 'Correct! Score saved to your history.';
  String get dailyWrongMsg => isTamil
      ? 'தவறு — விடை உங்கள் வரலாற்றில் சேமிக்கப்பட்டது.'
      : 'Not quite — answer saved to your history.';

  // Recent scores
  String get recentQuizScores =>
      isTamil ? 'சமீபத்திய மதிப்பெண்கள்' : 'Recent Quiz Scores';
  String get seeAll => isTamil ? 'அனைத்தையும் பார்' : 'See all';
  String get noQuizScoresYet =>
      isTamil ? 'இன்னும் மதிப்பெண்கள் இல்லை' : 'No quiz scores yet';
  String get noQuizScoresBody => isTamil
      ? 'தினசரி சவாலுக்குப் பதிலளித்தாலோ வினாடி வினா எடுத்தாலோ முடிவுகள் இங்கே தோன்றும்.'
      : 'Answer today\'s daily challenge or start a quiz to see your results here.';
  String get exploreQuizzes => isTamil ? 'வினாடி வினாக்களைப் பார்' : 'Explore quizzes';

  // Civic guides
  String get guideTitle => isTamil ? 'குடிமை வழிகாட்டி' : 'Civic Guide';
  String get guideSubtitle => isTamil
      ? 'படிப்படியான நடைமுறைகள் & அதிகாரப்பூர்வ இணையதளங்கள்'
      : 'Step-by-step procedures & verified portals';
  String get searchGuidesHint => isTamil
      ? 'RTI, வாக்காளர் அட்டை, UIDAI, பாஸ்போர்ட், PAN தேடுக...'
      : 'Search RTI, Voter ID, UIDAI, Passport, PAN...';
  String savedCount(int count) =>
      isTamil ? 'சேமித்தவை ($count)' : 'Saved ($count)';
  String get readinessChecklist =>
      isTamil ? 'தயார்நிலை சரிபார்ப்புப் பட்டியல்' : 'Readiness Checklist';
  String get eligibilityTitle => isTamil ? 'தகுதி' : 'Eligibility';
  String get requiredDocumentsTitle =>
      isTamil ? 'தேவையான ஆவணங்கள்' : 'Required Documents';
  String get stepChecklistTitle =>
      isTamil ? 'படிப்படியான செயல்முறை' : 'Interactive Step Checklist';
  String get safetyAdvisoryTitle =>
      isTamil ? 'பாதுகாப்பு அறிவுறுத்தல்' : 'Safety Advisory';
  String get officialReferencesTitle =>
      isTamil ? 'சரிபார்க்கப்பட்ட அதிகாரப்பூர்வ ஆதாரங்கள்' : 'Verified Official References';
  String get verifiedLabel => isTamil ? 'சரிபார்க்கப்பட்டது' : 'Verified';
  String get resetLabel => isTamil ? 'மீட்டமை' : 'Reset';
  String get clearFilters => isTamil ? 'வடிகட்டிகளை நீக்கு' : 'Clear filters';
  String get noSavedGuides =>
      isTamil ? 'இன்னும் சேமித்த வழிகாட்டிகள் இல்லை' : 'No bookmarked guides yet';
  String get noMatchingGuides =>
      isTamil ? 'பொருந்தும் வழிகாட்டிகள் இல்லை' : 'No matching guides';

  // Quiz tab
  String get quizTitle => isTamil ? 'வினாடி வினா' : 'Quiz';
  String get quizSubtitle =>
      isTamil ? 'இணையமில்லா கேள்வித் தொகுப்புகள்' : 'Offline question packs';
  String get timedBadge => isTamil ? 'நேர வரம்பு' : 'Timed';
  String get buildYourQuiz =>
      isTamil ? 'உங்கள் வினாடி வினாவை உருவாக்குங்கள்' : 'Build Your Quiz';
  String get categoryLabel => isTamil ? 'வகை' : 'Category';
  String get difficultyLabel => isTamil ? 'கடினத்தன்மை' : 'Difficulty';
  String get questionCountLabel => isTamil ? 'கேள்விகள் எண்ணிக்கை' : 'Question count';
  String get anyLabel => isTamil ? 'ஏதேனும்' : 'Any';
  String get easyLabel => isTamil ? 'எளிமை' : 'Easy';
  String get mediumLabel => isTamil ? 'நடுத்தரம்' : 'Medium';
  String get hardLabel => isTamil ? 'கடினம்' : 'Hard';
  String get startCustomQuiz =>
      isTamil ? 'தனிப்பயன் வினாடி வினாவைத் தொடங்கு' : 'Start custom quiz';
  String get quickStartPacks =>
      isTamil ? 'விரைவு தொடக்கத் தொகுப்புகள்' : 'Quick-Start Packs';
  String get startLabel => isTamil ? 'தொடங்கு' : 'Start';

  // Progress & Achievements
  String get progressTitle => isTamil ? 'முன்னேற்றம்' : 'Progress';
  String get progressSubtitle =>
      isTamil ? 'உள்ளூர் மதிப்பெண்கள் & வரலாறு' : 'Local scores & history';
  String get accuracyLabel => isTamil ? 'துல்லியம்' : 'Accuracy';
  String get quizzesLabel => isTamil ? 'வினாடி வினாக்கள்' : 'Quizzes';
  String get bestScoreLabel => isTamil ? 'சிறந்த மதிப்பெண்' : 'Best Score';
  String get weeklyPerformance =>
      isTamil ? 'வாராந்திர செயல்திறன்' : 'Weekly Performance';
  String get accuracyByCategory =>
      isTamil ? 'வகை வாரியான துல்லியம்' : 'Accuracy by Category';
  String get achievementsTitle => isTamil ? 'சாதனைகள்' : 'Achievements';
  String get quizHistoryTitle =>
      isTamil ? 'வினாடி வினா வரலாறு' : 'Quiz History';
  String get startAQuiz => isTamil ? 'வினாடி வினா தொடங்கு' : 'Start a quiz';

  // Profile & Settings
  String get profileTitle => isTamil ? 'சுயவிவரம்' : 'Profile';
  String get profileSubtitle =>
      isTamil ? 'கணக்கு & ஆஃப்லைன் அமைப்புகள்' : 'Account & offline settings';
  String get editProfile => isTamil ? 'சுயவிவரத்தைத் திருத்து' : 'Edit profile';
  String get appearanceTitle => isTamil ? 'தோற்றம் & மொழி' : 'Appearance';
  String get appThemeTitle => isTamil ? 'செயலி தீம்' : 'App theme';
  String get appThemeSubtitle => isTamil
      ? 'கணினி, வெளிச்சம் அல்லது இருள் பயன்முறையைத் தேர்வுசெய்யவும்.'
      : 'Switch between system default, light, or dark navy mode.';
  String get languageTitle => isTamil ? 'மொழி' : 'Language';
  String get languageSubtitle => isTamil
      ? 'இடைமுகம் மற்றும் குடிமை உள்ளடக்கத்திற்கான மொழியைத் தேர்ந்தெடுக்கவும்.'
      : 'Choose English or Tamil for interface and civic content.';
  String get themeSystem => isTamil ? 'கணினி' : 'System';
  String get themeLight => isTamil ? 'வெளிச்சம்' : 'Light';
  String get themeDark => isTamil ? 'இருள்' : 'Dark';
  String get overviewAndData =>
      isTamil ? 'சுருக்கம் & தரவு' : 'Overview & Data';
  String get savedGuidesTitle =>
      isTamil ? 'சேமித்த வழிகாட்டிகள்' : 'Saved guides';
  String get offlineModeTitle => isTamil ? 'ஆஃப்லைன் பயன்முறை' : 'Offline mode';
  String get offlineModeSubtitle => isTamil
      ? 'அனைத்து தரவும் இந்த சாதனத்திலேயே பாதுகாப்பாக உள்ளது'
      : 'All data stays on this device';
  String get localSecurityTitle =>
      isTamil ? 'உள்ளூர் கணக்கு பாதுகாப்பு' : 'Local account security';
  String get resetProgressTitle =>
      isTamil ? 'முன்னேற்றத்தை மீட்டமை' : 'Reset progress';
  String get resetProgressSubtitle => isTamil
      ? 'மதிப்பெண் வரலாறு, தொடர்கள் மற்றும் பேட்ஜ்களை அழிக்கவும்'
      : 'Clear quiz history, streaks, and badge progress';
  String get appVersionTitle => isTamil ? 'செயலி பதிப்பு' : 'App version';
  String get signOutLabel => isTamil ? 'வெளியேறு' : 'Sign out';
  String get signInOrRegisterLabel =>
      isTamil ? 'உள்நுழை அல்லது பதிவுசெய்' : 'Sign in or register';

  String categoryName(String category) {
    if (!isTamil) return category;
    switch (category) {
      case 'All':
        return 'அனைத்தும்';
      case 'Constitution':
        return 'அரசியலமைப்பு';
      case 'Rights & Law':
        return 'உரிமைகள் & சட்டம்';
      case 'Governance':
        return 'ஆட்சி';
      case 'Civic Services':
        return 'குடிமை சேவைகள்';
      case 'Identity':
        return 'அடையாளம்';
      case 'Travel':
        return 'பயணம்';
      case 'Daily Challenge':
        return 'தினசரி சவால்';
      default:
        return category;
    }
  }
}
