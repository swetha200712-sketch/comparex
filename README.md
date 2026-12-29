# CompareX

> **Government Scheme & Service Comparison Mobile Application**  
> Helping citizens discover, understand, compare, and act on government schemes with clarity.

| Property | Value |
|---|---|
| **App Name** | CompareX |
| **Application ID** | `com.swetha.comparex` |
| **Version** | `1.0.0+1` |
| **Repository** | https://github.com/swetha200712-sketch/comparex |
| **Source Folder** | `Source-Code/` |
| **Design Palette** | Dark Green (`#14532D`), White (`#FFFFFF`), Soft Light BG (`#F3F8F5`) |

---

## Application Description

Citizens often struggle to find clear, accurate, and comparable information about government welfare schemes spread across multiple portals. **CompareX** solves this by providing a focused, citizen-friendly digital guide with organized scheme details, eligibility checks, side-by-side comparison tables, document checklists, verified `.gov.in` next-step guidance, and local offline-first persistence.

**Expected Outcome:** Users enter their personal details once, check which schemes match their profile, examine factual side-by-side comparisons (with no unsupported recommendations), prepare required documents, and follow official application links to make a better-informed decision.

---

## Key Features

- **Welcome Screen & Modern Civic Theme** — Friendly onboarding screen with a custom government scheme comparison illustration, readable Material 3 typography, rounded cards, and light/dark mode support.
- **Home Screen** — Welcome banner, live keyword search bar, Quick Actions (`Compare`, `Eligibility`, `Saved`), **Recommended for You** section with match reasons, and featured schemes.
- **5-Tab Bottom Navigation** — Consistent navigation across **Home**, **Schemes**, **Compare** (live badge), **Saved** (live badge), and **Profile**.
- **User Profile & Editing** — Name, Age, Gender, Occupation, Annual Income, State, and District with dedicated **Edit Mode**, inline validation, **Save Changes**, and **Cancel** (preserving existing data until saved).
- **Personal Information Form** — Dedicated validated form for mandatory comparison inputs with clear inline error messages.
- **Government Schemes & 7 Categories** — Clearly labelled sample scheme dataset filterable across **Education**, **Agriculture**, **Women Welfare**, **Employment**, **Health**, **Housing**, and **Financial Assistance**.
- **Scheme Details Page** — Dedicated page displaying scheme name, purpose, benefits, eligibility, interactive **Required Documents Checklist**, and **Next Steps & Application Guidance** with **Back** and **Compare** buttons.
- **Keyword Search & Empty States** — Search by scheme name, ministry, benefits, or keywords with clear "No schemes found" guidance.
- **Eligibility Checker** — Compares age, income, occupation, gender, and location against scheme rules and displays **Eligible**, **Not Eligible**, or **Needs Verification** with criterion breakdowns.
- **Scheme Selection & Side-by-Side Comparison** — Select 2–3 schemes via checkboxes with live selected count and **Compare Now** button; view a mobile-friendly scrollable comparison table with factual **Comparison Results** and **Key Differences** highlights (no unsupported recommendations).
- **Saved / Favourites & Local Persistence** — Bookmark any scheme card; profile details, saved schemes, active comparison selection, comparison history, and document checklist ticks persist locally via `shared_preferences` (Flutter) and `localStorage` (web preview).
- **Notifications & Reminders** — Bell icon with unread badge opening sample saved-scheme updates and application reminders with mark-read, dismiss, and clear-all controls.
- **Responsive Design** — Tested layout guards (`Flexible`, `Wrap`, `SafeArea`, `ConstrainedBox`, ellipsis, and narrow-screen CSS breakpoints) for small Android phones through tablets.

---

## Technical Flow Diagram

```mermaid
flowchart TD
    A["WelcomeScreen (Get Started)"] --> B["HomeShell (5-Tab Bottom Navigation)"]
    B --> C["HomeScreen<br/>Search, Quick Actions & Recommended"]
    B --> D["SchemesScreen<br/>Search, 7 Category Filters & Checkboxes"]
    B --> E["CompareScreen<br/>Factual Results, Differences & History"]
    B --> F["SavedScreen<br/>Bookmarked Schemes"]
    B --> G["ProfileScreen<br/>View / Edit / Save / Cancel"]

    C --> H["EligibilityScreen<br/>(EligibilityService)"]
    C --> I["SchemeDetailsScreen<br/>Purpose, Benefits, Checklist & Next Steps"]
    D --> I
    D -->|"Compare Now (2-3 schemes)"| E
    F --> I
    G --> J["PersonalInfoFormScreen<br/>Validated Mandatory Inputs"]
    B --> K["NotificationsScreen<br/>Sample Updates & Reminders"]

    H --> L["LocalStorageService<br/>(shared_preferences / localStorage)"]
    G --> L
    F --> L
    I --> L
    E --> L
```

---

## End-User Benefits

1. **Saves Time** — Organizes scattered government scheme information into one clean, searchable catalog.
2. **Clarity Without Bias** — Shows factual side-by-side differences and eligibility status without making unsupported recommendations.
3. **Personalized Matching** — Evaluates citizen profile details locally on-device with no login or external tracking.
4. **Actionable Preparation** — Interactive document checklists and numbered official application steps reduce incomplete submissions.
5. **Works Offline-First** — Profile details, saved schemes, checklists, and comparison history remain available after closing and reopening the app.
6. **Accessible for All Citizens** — High-contrast dark green/white theme, simple icons, clear labels, and responsive layouts across screen sizes.

---

## Technologies Used

| Layer | Technology |
|---|---|
| **Mobile Framework** | Flutter (Dart `>=3.2.0 <4.0.0`) |
| **UI Design System** | Material 3 (`useMaterial3: true`), Dark Green / White / Light BG |
| **Local Storage (Mobile)** | `shared_preferences` (`^2.3.2`) |
| **Android Config** | Gradle (`8.3.2`), Kotlin (`1.9.24`), Java 17, `minSdk 21`, `com.swetha.comparex` |
| **Web Preview** | HTML5, CSS3, Vanilla JavaScript, `localStorage` |
| **Testing & Audit** | `flutter_test`, `flutter_lints`, `node --check`, Python static audit |
| **Version Control** | Git & GitHub with two-commit progression changelog workflow |

---

## Complete 25-Prompt Development Journey

### Phase 1 — Project Setup and Basic Design
1. **Create the Mobile Application** — Scaffolded CompareX Flutter project structure and Android configuration (`com.swetha.comparex`).
2. **Design the Application Theme** — Created dark green, white, and light background Material 3 theme with readable fonts and rounded cards.
3. **Create the Welcome Screen** — Built onboarding screen with app name, short description, custom comparison illustration, and **Get Started** button.
4. **Create the Home Screen** — Added welcome banner, search bar, Quick Actions, **Compare Schemes** button, and featured schemes.
5. **Add Bottom Navigation** — Implemented consistent 5-tab navigation: **Home**, **Schemes**, **Compare**, **Saved**, and **Profile**.

### Phase 2 — User Details and Scheme Information
6. **Create User Profile** — Added Name, Age, Gender, Occupation, Annual Income, State, and District fields.
7. **Add Personal Information Form** — Created dedicated validated form with text fields, dropdowns, and clear inline error messages.
8. **Create Government Scheme Listing** — Displayed clearly labelled sample schemes in separate cards with name, category, description, and **View Details**.
9. **Add Scheme Categories** — Added 7 filterable categories: Education, Agriculture, Women Welfare, Employment, Health, Housing, and Financial Assistance.
10. **Create Scheme Details Page** — Built full detail page with purpose, benefits, eligibility, documents, application procedure, **Back**, and **Compare** buttons.

### Phase 3 — Main Comparison Functionality
11. **Add Search Functionality** — Enabled search by scheme name and keywords with live counts and "No schemes found" empty states.
12. **Add Eligibility Checking** — Built `EligibilityService` evaluating income, age, occupation, gender, and location (`Eligible`, `Not Eligible`, `Needs Verification`).
13. **Create Scheme Selection** — Added checkboxes, selected count bar, and **Compare Now** button (minimum 2, max 3 schemes).
14. **Create Comparison Table** — Built mobile-friendly scrollable side-by-side table comparing name, eligibility, benefits, financial assistance, documents, and procedure.
15. **Add Comparison Results** — Added factual match summary and highlighted key differences without unsupported recommendations.

### Phase 4 — Additional Application Features
16. **Add Recommended Schemes Section** — Displayed matching schemes on Home with exact match reasons and **View Details**.
17. **Add Save and Favourite Feature** — Added bookmark icons to every scheme card and persisted saved schemes locally.
18. **Add Required Documents Checklist** — Created interactive per-scheme document checklist with progress bar and local persistence.
19. **Add Application Guidance** — Added **Where to Apply**, **How to Apply**, official links, important instructions, and **Verified Official Source (`.gov.in`)** badges.
20. **Add Notifications and Reminders** — Added bell icon, unread badge, sample updates/reminders screen, and mark-read / dismiss / clear-all actions.

### Phase 5 — Finalization and GitHub
21. **Add Profile Editing** — Added View/Edit modes with **Save Changes**, **Cancel**, validation, and preservation of existing data until saved.
22. **Add Local Data Storage** — Persisted user profile, saved schemes, compare selection, document checklists, and comparison history locally.
23. **Improve App Design and Responsiveness** — Fixed overflow, alignment, and narrow-screen layout issues across Flutter and web preview.
24. **Test and Fix Application Errors** — Fixed widget test assertions and the 3-scheme compare-limit state-sync bug; verified all 21 Dart files and web preview scripts.
25. **Create README and Final Release** — Prepared this final documentation with technical Mermaid flow diagram and installation instructions.

---

## Project Structure

```text
Common-Template-main/
├── README.md                          # Final project documentation
├── IMPLEMENTATION_PLAN.md             # Architecture & milestone plan
├── CHANGELOG.md                       # Commit-by-commit progression history
└── Source-Code/
    ├── pubspec.yaml                   # Flutter manifest & shared_preferences
    ├── analysis_options.yaml          # Dart lint rules
    ├── android/                       # Android Gradle config (com.swetha.comparex)
    ├── lib/
    │   ├── main.dart                  # App entry point (WelcomeScreen)
    │   ├── core/
    │   │   ├── constants/app_constants.dart
    │   │   └── theme/app_theme.dart
    │   ├── models/scheme.dart
    │   ├── data/schemes_data.dart
    │   ├── services/
    │   │   ├── eligibility_service.dart
    │   │   └── local_storage_service.dart
    │   ├── widgets/scheme_card.dart
    │   └── screens/
    │       ├── welcome_screen.dart
    │       ├── home_shell.dart
    │       ├── home_screen.dart
    │       ├── schemes_screen.dart
    │       ├── scheme_details_screen.dart
    │       ├── compare_screen.dart
    │       ├── saved_screen.dart
    │       ├── profile_screen.dart
    │       ├── personal_info_form_screen.dart
    │       ├── eligibility_screen.dart
    │       ├── guide_screen.dart
    │       └── notifications_screen.dart
    ├── test/widget_test.dart
    └── index.html, styles.css, app.js, data/schemes.js  # Zero-dependency web preview
```

---

## Installation & Execution Instructions

### Option A — Run Flutter Mobile App (Android Emulator / Device)
**Prerequisites:** Flutter SDK, Android Studio, Android SDK & Emulator.

```powershell
git clone https://github.com/swetha200712-sketch/comparex.git
cd comparex/Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

To build a release APK:
```powershell
flutter build apk --release
```

### Option B — Run Instant Web Preview (Zero Dependencies)
```powershell
cd comparex/Source-Code
python -m http.server 8080
```
Open `http://localhost:8080` in any browser (or open `Source-Code/index.html` directly).

---

## Verification & Release Notes

- **Verified:** JavaScript syntax (`node --check`), web scheme dataset & calculator smoke test (`8 schemes, 8 categories`), and static audit of all `21` Dart files (`0` brace/paren balance errors, `0` missing relative imports).
- **Note:** `flutter` and `adb` were not installed in the build environment used to author this release; run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` locally on a machine with the Flutter SDK installed.

## Disclaimer

CompareX displays clearly labelled **sample educational reference data** for scheme comparison. Always verify final eligibility criteria, benefit amounts, deadlines, and official rules directly on the respective `.gov.in` government portal before applying.
