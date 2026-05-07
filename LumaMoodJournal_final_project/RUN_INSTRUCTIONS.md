# Luma Mood Journal

A clean, iOS-inspired AI mood journal Flutter app for Android and web.

## Included structure

- android/ - Android runner project
- web/ - Flutter web runner files
- lib/main.dart - Complete app UI and state
- test/widget_test.dart - Smoke test
- pubspec.yaml / pubspec.lock - Dependencies
- analysis_options.yaml - Flutter lint rules

## Run

```powershell
cd "LumaMoodJournal_final_project"
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome
```

For Android, open the folder in Android Studio or run:

```powershell
C:\flutter\bin\flutter.bat run -d android
```

## Verified before packaging

- flutter analyze: no issues
- flutter test: all tests passed
- flutter build web: successful
