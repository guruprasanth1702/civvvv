# CivQuiz

Offline-first Android quiz application built with Flutter and Dart (with Web enabled for quick browser preview).

## Project Configuration

- **Package name:** `civquiz`
- **Android Application ID:** `com.example.civquiz`
- **Display Name:** `CivQuiz`
- **Platforms:** Android, Web
- **Offline posture:** No `INTERNET` permission declared in `android/app/src/main/AndroidManifest.xml`
- **Flutter / Dart SDK:** Flutter 3.44.3 / Dart 3.12.2

## Structure

```text
civquiz/
├── android/                  # Android project (no internet permission)
├── web/                      # Web preview target
├── lib/
│   ├── core/                 # App constants and shared config
│   ├── database/             # Local offline database helpers & schema
│   ├── model/                # Data models
│   ├── screens/              # App screens (Home, Quizzes, Progress)
│   ├── service/              # Quiz & business logic services
│   ├── theme/                # Material 3 light & dark themes
│   ├── widget/               # Reusable UI widgets
│   ├── app.dart              # App root & bottom navigation shell
│   └── main.dart             # Entry point
├── test/
│   └── widget_test.dart      # App shell & navigation widget tests
└── pubspec.yaml
```

## Common Commands

```powershell
cd d:\civvvv\civquiz
flutter pub get
flutter analyze
flutter test
flutter run                   # Android device / emulator
flutter run -d chrome         # Web preview
flutter build apk --release   # Release Android APK
```
