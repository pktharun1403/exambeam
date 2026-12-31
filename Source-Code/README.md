# ExamBeam

Flutter application package: `exambeam`.

All `flutter` commands run from this folder. Dart source is organized by responsibility:

```text
lib/
├── core/
├── models/
├── providers/
├── routes/
├── screens/
├── services/
├── theme/
├── utils/
└── widgets/
test/
```

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Deadline reminders

Save an exam, then open its details to choose one application-deadline reminder:
7, 3, or 1 day before the closing date. Android reminders are scheduled for
9:00 AM local time, and notification permission is requested when a reminder is
first enabled. Removing a saved exam cancels its reminder. Scheduled reminders
are not available in the web app.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

