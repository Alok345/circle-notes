# CircleNote AI

An Android-focused Flutter project for capturing a screen selection, extracting text and making notes with AI-generated summaries. Notes are stored locally with Drift, and the app includes text-to-speech and sharing code.

## What's in the project

- `lib/features/` — onboarding, notes, settings and assistant screens
- `lib/services/` — selection, Gemini and text-to-speech services
- `lib/database/` — Drift database, note model and queries
- `android/` — Android platform integration

## Getting started

Install Flutter with a compatible Dart SDK (the project specifies Dart 3.3 to below 4.0), and set up an Android device or emulator.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

The app uses a Gemini API key, configured through its settings. Screen selection uses Android platform channels and needs the relevant device permissions.

The project currently declares `assets/images/` in `pubspec.yaml`, but that directory is not present in the repository. Create it locally before running Flutter if the asset check fails.
