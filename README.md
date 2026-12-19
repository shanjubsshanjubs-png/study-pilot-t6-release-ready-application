# StudyPilot - T6: AI Feature, Testing and Release Build

**Internship:** Megsyra Solutions - App Development (26T-M2-AD)
**Task:** T6 - Integrate an AI-powered feature, perform testing and prepare a production release build
**Output:** Release-ready mobile application
**Project:** P03 - AI-Powered Student Productivity App

## Overview

T6 completes StudyPilot with an AI study assistant, an automated test suite and a documented release build.

## AI assistant

The Assistant tab is a chat that answers questions about the student's own tasks.

| Mode | How it works |
|------|--------------|
| **Built-in smart planner** (default) | Rule-based planner that reads the task list. Works offline and needs no key. |
| **AI model (Gemini)** | Paste a free Gemini API key in AI settings. The app sends the question and the task list to the Gemini API and shows the reply. |

Quick suggestions: Plan my day, What's most urgent?, Show my progress, Study tips. Loading and error states are handled (invalid key, rate limit, no internet).

**Security:** the API key is entered at runtime and kept in memory only. It is never written into the code, saved on the device or uploaded to GitHub.

## Testing

Automated tests live in `test/` and run with `flutter test`:

| File | What it checks |
|------|----------------|
| `validators_test.dart` | Email, password and required-field rules |
| `auth_service_test.dart` | Login, wrong password, roles, registration, duplicate email |
| `task_controller_test.dart` | Add, complete, update, remove, search and filter |
| `local_planner_test.dart` | AI planner answers (plan, overdue, urgent, progress, help) |
| `widget_test.dart` | Onboarding to login and form validation |

Manual test cases: `docs/TEST_CASES.md`.

## Release build

Steps, signing notes and checklist: `RELEASE.md`. In short:

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Project structure (new in T6)

```
lib/
  core/services/ai_service.dart       # Gemini API client + built-in fallback
  core/services/local_planner.dart    # rule-based planner
  features/assistant/assistant_screen.dart
test/                                 # automated tests
docs/TEST_CASES.md
RELEASE.md
```

## Screenshots

Add your screenshots to a `screenshots/` folder (assistant chat, AI settings, passing `flutter test`, release APK on the phone).

## Author

Add your name and college here.

## AI assistance

This project was built with AI assistance (Claude by Anthropic), as permitted by the internship guidelines. I ran, tested and customised the code myself.
