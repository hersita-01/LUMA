# Luma Mood Journal

Complete Flutter project package for Android and web.

## Project structure

```
LumaMoodJournal_complete_project/
  android/                 Android runner
  web/                     Web runner
  lib/main.dart            Complete app source
  test/widget_test.dart    Widget smoke test
  pubspec.yaml             Dependencies
  pubspec.lock             Locked dependency versions
  analysis_options.yaml    Flutter lints
  README.md
```

## How to run

```powershell
cd "LumaMoodJournal_complete_project"
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome
```

For Android:

```powershell
C:\flutter\bin\flutter.bat run -d android
```

## Verified before packaging

- `flutter test` passed
- `flutter build web` passed
- `flutter analyze` passes after excluding temporary packaging files
