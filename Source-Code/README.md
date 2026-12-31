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

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

