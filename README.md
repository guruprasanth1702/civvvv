# CivQuiz

> **Platform:** Android & Web (Flutter / Dart)  
> **Application ID:** `com.example.civquiz`  
> **Version:** `1.0.0+1`  
> **Repository:** [github.com/guruprasanth1702/civvvv](https://github.com/guruprasanth1702/civvvv)  
> **Offline Posture:** 100% offline — no `INTERNET` permission declared in `AndroidManifest.xml`

---

## 1. Project Name and Description

**CivQuiz** is an offline-first Android civic education and quiz learning application built with Flutter and Dart (with Web enabled for browser previews).

It brings together clear, step-by-step **Indian government procedure guides** backed by verified official `.gov.in` portal references and an interactive **108-question civic quiz engine** with timed assessments, immediate feedback, daily streaks, progress charts, achievement badges, and English/Tamil (`தமிழ்`) language support. All accounts, quiz history, streaks, checklists, bookmarks, theme preferences, and language choices are stored locally on the device using `SharedPreferences`, with local account passwords secured using per-user random salts and PBKDF2-HMAC-SHA256 hashing.

---

## 2. APK File Name and Download Link

| Field | Details |
|---|---|
| **APK File Name** | `app-release.apk` |
| **Release Build Size** | `51,810,736` bytes (`49.4 MB`) |
| **Local Build Output** | `D:\civvvv\civquiz\build\app\outputs\flutter-apk\app-release.apk` |
| **Build Command** | `flutter build apk --release` (run inside `Source-Code/`) |
| **Hosted Download Link** | Not yet published in this repository (`apk/` currently holds only `apk/README.md`, and large binaries are excluded from Git). Publish `app-release.apk` via [GitHub Releases](https://github.com/guruprasanth1702/civvvv/releases) to share a direct download link. |

> **Note for Windows builds across drives:** If your Pub cache (`C:\`) and project directory (`D:\`) are on different drives, `Source-Code/android/gradle.properties` includes `kotlin.incremental=false` to avoid cross-drive Kotlin incremental compilation errors.

---

## 3. Technical Flow

The application boots through a state-driven lifecycle (`Splash` → `Onboarding` → `Auth` → `MainShell`) managed in `Source-Code/lib/app.dart`, wrapped in `AppLanguageScope` for live English/Tamil switching and `MaterialApp` for persisted light/dark/system theming.

```mermaid
flowchart TD
    A["App Start (main.dart)"] --> B["CivQuizApp Init"]
    B --> C["Load LocalAuthDatabase<br/>(onboarding flag, session, theme, language)"]
    C --> D["SplashScreen<br/>(1.3s logo animation, tap-to-skip)"]
    D --> E{"Onboarding completed?"}
    E -- No --> F["OnboardingScreen<br/>(3 swipeable slides)"]
    F --> G["Save onboarding complete"]
    G --> H{"Active session?"}
    E -- Yes --> H
    H -- No --> I["AuthScreen<br/>(Sign in / Register / Guest)"]
    I --> J["AuthService<br/>(Salted PBKDF2-SHA256 or Guest)"]
    J --> K["MainShell (5-Tab IndexedStack)"]
    H -- Yes --> K

    K --> T1["Home<br/>WelcomeBanner, Daily Challenge, Streak & Recent Scores"]
    K --> T2["Guide<br/>Search, Category & Saved Filters, 6 Official Guides"]
    K --> T3["Quiz<br/>Custom Builder & 4 Quick-Start Packs"]
    K --> T4["Progress<br/>KPIs, Weekly Chart, Category Accuracy, Badges & History"]
    K --> T5["Profile<br/>Edit Name, Theme, Language, Reset & Sign Out"]

    T2 --> GD["CivicGuideDetailScreen<br/>Eligibility, Docs, Checklists, References"]
    T3 --> TQ["TimedQuizScreen<br/>Countdown, Instant Feedback, Auto-Submit & Review"]
    T1 --> TQ

    TQ --> DB1[("LocalProgressDatabase<br/>Scores & Daily Keys")]
    T1 --> DB1
    GD --> DB2[("LocalGuideDatabase<br/>Checklists & Bookmarks")]
    T2 --> DB2
    T5 --> DB3[("LocalAuthDatabase<br/>Accounts, Session, Theme, Language")]

    DB1 --> T4
    DB1 --> T1
    DB1 --> T5
    DB2 --> T5
```

### Source Architecture (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart                          # Application entry point
├── app.dart                           # Root state machine, theme, language scope & 5-tab MainShell
├── core/
│   ├── app_constants.dart             # App name, tagline, version
│   └── app_strings.dart               # AppLanguageScope & English/Tamil UI strings
├── database/
│   ├── local_auth_database.dart       # Accounts, session ID, onboarding, theme & language storage
│   ├── local_guide_database.dart      # Per-user guide checklists & bookmarks
│   ├── local_progress_database.dart   # Per-user quiz scores & daily challenge selections
│   └── question_database.dart         # 108 unique civic questions (4 options + explanations)
├── model/
│   ├── achievement_badge.dart         # AchievementCategory & AchievementBadge
│   ├── app_language.dart              # AppLanguage (en / ta)
│   ├── civic_guide.dart               # CivicGuide, ProcedureStep, OfficialReference
│   ├── daily_challenge.dart           # DailyChallenge
│   ├── daily_streak_summary.dart      # DailyStreakSummary & StreakDayStatus
│   ├── onboarding_page_data.dart      # Onboarding slide model
│   ├── progress_analytics.dart        # ProgressAnalytics, weekly points & category stats
│   ├── quiz_pack.dart                 # QuizDifficulty, QuizQuestion, QuizPack
│   ├── quiz_result_summary.dart       # Correct / incorrect / unanswered result calculations
│   ├── quiz_score.dart                # Persisted quiz attempt model
│   └── user_account.dart              # Local & guest UserAccount model
├── screens/
│   ├── splash_screen.dart             # Animated logo splash screen
│   ├── onboarding_screen.dart         # 3-slide swipeable introduction
│   ├── auth_screen.dart               # Sign in, Register & Continue as guest
│   ├── home_screen.dart               # Welcome banner, daily challenge, streak & recent scores
│   ├── civic_guide_screen.dart        # Searchable, filterable & bookmarkable guides list
│   ├── civic_guide_detail_screen.dart # Eligibility, documents, step checklist & official links
│   ├── quizzes_screen.dart            # Custom quiz builder & quick-start packs
│   ├── timed_quiz_screen.dart         # Countdown quiz, instant feedback, results & retry flows
│   ├── progress_screen.dart           # Accuracy KPIs, 7-day chart, badges & quiz history
│   └── profile_screen.dart            # Profile edit, theme, language, reset & logout
├── service/
│   ├── achievement_service.dart       # Evaluates 9 badges from scores & streaks
│   ├── auth_service.dart              # PBKDF2-HMAC-SHA256 hashing, auth, theme & language APIs
│   ├── civic_content_localizer.dart   # Tamil translations for guides & daily challenges
│   ├── civic_guide_service.dart       # 6 official procedure guides & word-start search
│   ├── home_dashboard_service.dart    # Daily challenge rotation, 5-q daily quiz & streaks
│   └── quiz_service.dart              # Filtering, shuffling, pack building & scoring
├── theme/
│   └── app_theme.dart                 # Material 3 navy, white, saffron & green themes
└── widget/
    ├── achievements_section.dart      # Filterable achievement badges list
    ├── civquiz_logo.dart              # Vector custom-painted tricolor ring logo
    ├── daily_challenge_card.dart      # Daily question, streak tracker & 5-q quiz CTA
    ├── recent_scores_section.dart     # Home dashboard recent scores list
    ├── section_header.dart            # Reusable header with tricolor accent bar
    ├── tricolor_accent_bar.dart       # Saffron–white–green accent strip
    ├── weekly_performance_chart.dart  # 7-day rolling accuracy bar chart
    └── welcome_banner.dart            # Personalized navy hero banner
```

---

## 4. End Users

- **Students & Competitive Exam Aspirants** preparing for civics, polity, and general awareness sections who want quick offline practice tests with immediate explanations.
- **Indian Citizens** looking for clear, step-by-step guidance on common government procedures (RTI, Voter ID, Passport, Aadhaar, PAN, and CPGRAMS) with verified `.gov.in` links.
- **Tamil & English-Speaking Learners** seeking a bilingual civic interface, daily challenges, and procedure guides that work seamlessly without internet connectivity.
- **Low-Connectivity / Privacy-Conscious Users** who prefer learning tools with zero cloud tracking, optional guest access, and fully local storage.

---

## 5. Main Features and Their Benefits

| Feature | What It Does | Benefit to Users |
|---|---|---|
| **Consistent Civic Theme (Light & Dark)** | Material 3 theme using **Navy Blue (`#0B2545`)**, **White (`#FFFFFF` / `#F6F8FB`)**, **Saffron (`#FF9933`)**, and **Green (`#138808`)** with `System`, `Light`, and `Dark` modes. | Clean, readable, accessible interface day or night that reflects a civic identity. |
| **Animated Splash & 3-Page Onboarding** | Vector `CivQuizLogo` splash animation followed by three swipeable onboarding slides introducing Civic Guides, Quizzes, and Progress Tracking. | Helps first-time users understand the app immediately; onboarding completion is persisted locally. |
| **Secure Local Accounts & Guest Mode** | Register/sign in locally with 16-byte random salts (`Random.secure()`), **PBKDF2-HMAC-SHA256** (`10,000` iterations), and constant-time hash comparison—or tap **Continue as guest**. | No plaintext passwords stored, no backend dependency, and instant zero-friction access for guests. |
| **5-Tab Navigation Shell** | `IndexedStack`-based bottom navigation with **Home**, **Guide**, **Quiz**, **Progress**, and **Profile**. | Fast switching between sections while preserving screen scroll position and state. |
| **Home Dashboard & Daily Challenge** | Personalized welcome banner, rotating daily civic question, 5-question daily timed quiz, **consecutive-day streak tracker** (current, best, total, 7-day dots), and recent scores. | Encourages consistent daily learning habits with immediate score updates. |
| **Civic Guides with Verified References** | 6 offline guides covering **Eligibility**, **Required Documents**, persistent **Interactive Readiness & Step Checklists**, safety advisories, and copy-to-clipboard official links (`rtionline.gov.in`, `voters.eci.gov.in`, `passportindia.gov.in`, `myaadhaar.uidai.gov.in`, `uidai.gov.in`, `incometax.gov.in`, `onlineservices.proteantech.in`, `pgportal.gov.in`). | Prevents reliance on lookalike third-party sites and helps citizens prepare paperwork step by step offline. |
| **Search & Offline Bookmarks** | Word-start search across titles, categories, summaries, documents, step titles, and issuing authorities (e.g., `RTI`, `UIDAI`, `ECI`), plus per-user bookmarking and a **Saved (`N`)** filter chip. | Quickly locate and revisit frequently needed government procedures. |
| **108-Question Offline Database** | 108 unique questions across **Constitution**, **Rights & Law**, **Governance**, and **Civic Services** (27 per category; 9 Easy, 9 Medium, 9 Hard each), each with 4 distinct options and an explanation. | Rich, varied practice with zero internet requirement and no duplicate prompts. |
| **Custom Quiz Selection & Timed Engine** | Build quizzes by category, difficulty (`Any`, `Easy` 20s/q, `Medium` 18s/q, `Hard` 15s/q), and count (`5`, `10`, `15`), or launch 4 quick-start packs. Includes live `MM:SS` timer, warning colors, and **auto-submit at `00:00`**. | Simulates realistic timed exams while adapting to available time and skill level. |
| **Instant Feedback, Results & Answer Review** | Locks each answer immediately with green/red highlight and explanation; results screen shows overall score, proportional breakdown bar, **Correct / Incorrect / Unanswered** tiles, filterable review, **Retry incorrect**, and per-question **Retry question**. | Turns mistakes into targeted learning right away. |
| **Progress Analytics & Weekly Chart** | KPI cards (**Accuracy**, **Quizzes**, **Best Score**), custom 7-day rolling accuracy bar chart, **Accuracy by Category** bars, and filterable **Quiz History** (`All` / `Quizzes` / `Daily`). | Gives clear visibility into strengths, weak topics, and weekly consistency. |
| **Achievements & Badges** | 9 automatically evaluated badges across **Quiz Milestones** (First Step, Civic Learner, Civic Scholar), **Perfect Scores** (Bullseye, Precision Pro, All-Rounder), and **Streaks** (Getting Started, Weekly Champion, Dedicated Citizen). | Rewards progress across volume, mastery, and consistency. |
| **Profile & Settings** | Edit local display name, switch theme (`System` / `Light` / `Dark`), switch language (`English` / `தமிழ்`), view unlocked badges & saved guides count, reset progress (with optional checklist clear), and sign out. | Full personal control over appearance, language, and local data. |
| **English & Tamil (`தமிழ்`) Support** | Live, persisted switching between English and Tamil across the interface, all 6 civic guides, and all 7 daily challenges (exact `.gov.in` URLs preserved). | Makes civic learning and procedure guides accessible to both English and Tamil users. |

> **Current Content Scope Note:** The **108-question timed quiz bank** in `Source-Code/lib/database/question_database.dart` is currently in English, while the interface labels, all 6 civic guides, and all 7 daily challenges support both English and Tamil.

---

## 6. Technologies Used

| Category | Technology / Package | Version / Detail |
|---|---|---|
| **Framework** | Flutter | `3.44.3` (stable) |
| **Language** | Dart | `3.12.2` (`sdk: ^3.12.2`) |
| **UI System** | Material 3 | Custom `AppTheme.light` & `AppTheme.dark` |
| **Local Storage** | `shared_preferences` | `^2.5.6` (Android & Web) |
| **Cryptography** | `crypto` | `^3.0.8` (PBKDF2-HMAC-SHA256) |
| **Icons** | `cupertino_icons`, Material Icons | `^1.0.8`, `uses-material-design: true` |
| **Linting** | `flutter_lints` | `^6.0.0` |
| **Testing** | `flutter_test` | 12 test files, 49 passing unit, widget & end-to-end tests |
| **Charts & Branding** | Built-in Flutter widgets & `CustomPainter` | Zero third-party charting or image assets required |
| **Android Build** | Gradle Kotlin DSL, Java 17 | `applicationId = "com.example.civquiz"` |

---

## 7. Installation and Usage Steps

### Prerequisites
- Flutter SDK (`3.44.3` or compatible Dart `^3.12.2`)
- Android SDK & JDK 17 (for building/running on Android)
- Git
- Google Chrome (optional, for Web preview)

### Run From Source

```powershell
# 1. Clone the repository
git clone https://github.com/guruprasanth1702/civvvv.git
cd civvvv\Source-Code

# 2. Fetch dependencies
flutter pub get

# 3. Verify static analysis and tests
flutter analyze
flutter test

# 4. Run on a connected Android device or emulator
flutter run

# Optional: preview in Chrome
flutter run -d chrome
```

### Build and Install Release APK

```powershell
cd Source-Code
flutter build apk --release
```

The release APK is generated at:
`Source-Code\build\app\outputs\flutter-apk\app-release.apk`

Install it on a connected Android device via USB debugging:

```powershell
adb install Source-Code\build\app\outputs\flutter-apk\app-release.apk
```

### Verification Status

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | `No issues found!` |
| Automated Tests | `flutter test` | `49` passed across `12` test files (`achievement_test.dart`, `auth_test.dart`, `civic_guide_test.dart`, `end_to_end_flow_test.dart`, `home_dashboard_test.dart`, `language_support_test.dart`, `profile_settings_test.dart`, `progress_test.dart`, `question_database_test.dart`, `quiz_selection_test.dart`, `timed_quiz_test.dart`, `widget_test.dart`) |
| Android Release APK | `flutter build apk --release` | Built `app-release.apk` (`49.4 MB` / `51,810,736` bytes) |

### First-Time Usage Guide
1. Launch **CivQuiz** — view the animated splash screen (or tap to skip).
2. Swipe through the 3 onboarding slides (**Civic Guides**, **Interactive Quizzes**, **Progress Tracking**) or tap **Skip**.
3. Create a local account, sign in, or tap **Continue as guest**.
4. Use the bottom navigation bar to:
   - **Home:** Complete the daily challenge, track your streak, or start the 5-question daily quiz.
   - **Guide:** Search/filter procedures, bookmark favorites, check off eligibility/documents/steps, and copy verified `.gov.in` links.
   - **Quiz:** Customize category, difficulty, and question count, or launch a quick-start pack with instant feedback and auto-submit timer.
   - **Progress:** Review accuracy KPIs, 7-day performance chart, category bars, earned badges, and history.
   - **Profile:** Edit your display name, switch **System / Light / Dark** theme, toggle **English / தமிழ்**, reset progress, or sign out.
