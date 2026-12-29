# CompareX

**Government Scheme & Service Comparison Mobile Application**

- **App Name**: `CompareX`
- **Application ID / Package**: `com.swetha.comparex`
- **Project Location**: `Source-Code/`

## Features
- **Explore Schemes**: Organized cards for government schemes (`PM-KISAN`, `PM-JAY`, `PMAY`, `SSY`, plus 4 more in the web preview).
- **Compare**: Side-by-side comparison selection (up to 3 schemes).
- **Eligibility**: Citizen profile & benefit calculator shell (full calculator working in the web preview).
- **Guide & Checklist**: Expandable next-step guidance with official portal details and helplines.
- **Material 3 Theme**: Light and dark mode support following system preferences.

## Flutter Project Structure (`Source-Code/`)
```text
Source-Code/
├── pubspec.yaml
├── analysis_options.yaml
├── android/
│   ├── build.gradle
│   ├── settings.gradle
│   ├── gradle.properties
│   └── app/
│       ├── build.gradle                 # applicationId = "com.swetha.comparex"
│       └── src/main/
│           ├── AndroidManifest.xml      # label="CompareX", INTERNET permission
│           ├── kotlin/com/swetha/comparex/MainActivity.kt
│           └── res/values{,-night}/styles.xml
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   └── theme/app_theme.dart
│   ├── models/scheme.dart
│   ├── data/schemes_data.dart
│   ├── widgets/scheme_card.dart
│   └── screens/
│       ├── home_shell.dart
│       ├── explore_screen.dart
│       ├── compare_screen.dart
│       ├── eligibility_screen.dart
│       └── guide_screen.dart
├── test/widget_test.dart
└── index.html, styles.css, app.js, data/schemes.js  # Instant offline web preview
```

## Run on Android Emulator (requires Flutter SDK & Android Studio)
```powershell
cd Source-Code
flutter pub get
flutter run                # Launch on running Android emulator
```

## Run Web Preview (zero dependencies)
```powershell
cd Source-Code
python -m http.server 8080
```
Then open `http://localhost:8080`.
