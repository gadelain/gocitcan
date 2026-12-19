<p align="center">
  <img src="docs/screenshots/icon.png" alt="GoCitCan icon" width="120">
</p>

<h1 align="center">GoCitCan</h1>

<p align="center">
  <a href="README.md">Français</a> · <strong>English</strong>
</p>

<p align="center">
  Prepare for the Canadian citizenship test in French or English, even without an internet connection.<br>
  Flutter app (Android, iOS, Web) with a local question bank.
</p>

<p align="center">
  <a href="https://github.com/gadelain/gocitcan/releases/latest"><img alt="Latest version" src="https://img.shields.io/badge/version-1.0.0-E3121B"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white">
  <img alt="Platforms" src="https://img.shields.io/badge/Android%20%7C%20iOS%20%7C%20Web-grey">
  <img alt="Offline" src="https://img.shields.io/badge/works-offline-E3121B">
</p>

## Screenshots

| Home | Choosing a set | Question | Correct answer | Mock exam |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="170"> | <img src="docs/screenshots/theme-sheet.png" width="170"> | <img src="docs/screenshots/quiz.png" width="170"> | <img src="docs/screenshots/feedback.png" width="170"> | <img src="docs/screenshots/exam.png" width="170"> |

## Install the app (Android)

1. Download [`GoCitCan-1.0.0.apk`](https://github.com/gadelain/gocitcan/releases/latest/download/GoCitCan-1.0.0.apk) from the [latest release](https://github.com/gadelain/gocitcan/releases/latest).
2. Open the file on your phone and allow installation from this source if Android asks.

## Features

- **Bilingual FR / EN**: the interface and the questions switch language instantly.
- **Tailored to your province or territory**: national questions plus questions about your region. Municipal questions are excluded by default and can be enabled in the settings.
- **Practice by topic**: 9 topics, short or long sets, priority to questions you have not mastered yet, immediate feedback with an explanation.
- **Official mock exam**: 20 questions, a 45-minute timer that keeps running in the background, question flagging, pass mark of 15 out of 20 (75%), detailed review.
- **Statistics and mistakes**: overall progress, mastery by topic, mock exam history and chart, and a “My mistakes only” mode available from the home screen.
- **Report a question**: a flag next to the feedback (and in the mock exam review) lets you report an incorrect answer, a wrong explanation, a typo or outdated information. The report is sent anonymously, or queued and sent at the next launch if the phone is offline.

## Run the project

Requirements: Flutter 3.50+ and Dart 3.14+.

```bash
flutter pub get
flutter gen-l10n
flutter run -d chrome      # quick test on the web
flutter run                # Android / iOS device or emulator
```

Build the APK:

```bash
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

## Tests and checks

```bash
flutter analyze
flutter test
```

## Project structure

```text
assets/                      # Font, sounds, icon
docs/screenshots/            # Screenshots used in this README
lib/
├── main.dart                # Entry point (SharedPreferences + Riverpod)
├── app.dart                 # MaterialApp.router, l10n, themes
├── l10n/                    # ARB files (fr/en) and generated localizations
├── core/                    # Models, question repository, settings, progress, router, widgets
└── features/
    ├── home/                # Home, onboarding, set selection
    ├── practice/            # Practice by topic and mistakes-only mode
    ├── exam/                # Timed mock exam and results
    ├── stats/               # Detailed statistics and mistake review
    └── settings/            # Language, province, appearance, animations, sounds
test/                        # Unit, widget and integration tests
feedback_worker/             # Cloudflare Worker: reports -> private GitHub issues
```
