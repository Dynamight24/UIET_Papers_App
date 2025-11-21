# UIET Past Papers - Flutter

This is a Flutter app to browse and upload UIET past papers.

## Setup
- Run `flutter pub get`
- Fix backend URL using `--dart-define=VITE_BACKEND_URL=...`
- For uploads, make sure `http_parser` is present (already added in pubspec)

## Run (example)
flutter run -d chrome --dart-define=VITE_BACKEND_URL=http://localhost:8081

