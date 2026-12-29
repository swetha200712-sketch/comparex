# Implementation Plan — CompareX

## 1. Goal
- **App Name**: CompareX
- **Basis**: Government scheme & service comparison
- **Statement**: Citizens need simpler access to accurate details about scheme comparison. CompareX provides a focused digital guide with organized information, requirements, and next-step guidance.
- **Outcome**: Users can enter relevant details for scheme comparison, examine calculated or side-by-side results, and make a better informed choice.

## 2. Environment Note
| Tool | Status | Notes |
|---|---|---|
| `git` | PASS | 2.55.0.windows.5 |
| `python` | PASS | 3.14.7 |
| `node` / `npm` | PASS | Installed |
| `flutter` | MISSING | Not installed in PATH on this machine |
| `adb` | MISSING | Not installed in PATH on this machine |

Because Flutter/ADB are not available in this environment, **CompareX** is delivered as a zero-dependency, offline-first, mobile-first web application inside `Source-Code/` so it runs immediately in any browser. It can also be ported cleanly to Flutter once the Flutter SDK is installed.

## 3. Screens & Navigation
Bottom navigation on mobile (top pills on desktop) with 4 focused views:
1. **Explore**: Hero summary with live stats, search bar, category filter chips, scheme cards with match status badge, shortlist star, and compare toggle.
2. **Compare**: Side-by-side matrix for 2–3 schemes with quick presets, "Recommended Best Fit" banner, "Highlight Differences" toggle, and Print Summary.
3. **Eligibility (Calculator)**: Citizen profile form (age, income, gender, occupation, location, family size, savings goal, loan need, horizon) with instant ranked results and calculated benefit formulas.
4. **Guide & Checklist**: Deduplicated interactive document readiness checklist (with progress bar) and step-by-step application guidance with official `.gov.in` links and helplines.
5. **Detail Modal**: Deep-dive view for any scheme with pass/fail eligibility checks against the user's profile.

## 4. Data Model & Offline Persistence
- Dataset: `Source-Code/data/schemes.js` (8 curated Indian government schemes: PM-KISAN, PM-JAY, PMAY, Sukanya Samriddhi Yojana, PM Mudra Yojana, Atal Pension Yojana, PM Ujjwala Yojana, NSP Scholarships).
- Persistence: Browser `localStorage` (`comparex_state_v1`) stores user profile, compared scheme IDs, shortlisted IDs, document checklist ticks, highlight-differences toggle, and light/dark theme preference. No login, backend, or external tracking required.

## 5. Theme & Folder Structure
- Material 3-inspired civic palette (deep civic blue primary `#1b4965`, warm amber accent `#d97706`, emerald eligible `#047857`) with full Light & Dark mode support.
```text
Source-Code/
├── index.html          # Semantic app shell, navigation, modal
├── styles.css          # Responsive light/dark design system & print styles
├── app.js              # State, eligibility engine, compare matrix, checklist
├── data/
│   └── schemes.js      # Structured scheme catalog & benefit calculators
└── README.md
```

## 6. Verification Plan
- JavaScript syntax checks using `node --check` on `data/schemes.js` and `app.js`.
- Smoke-test scheme data loading and eligibility/benefit calculations with Node.js.
- Serve locally via `python -m http.server` and verify HTTP 200 for all assets.
