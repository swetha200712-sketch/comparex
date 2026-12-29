# CompareX

**Government Scheme & Service Comparison Guide**

Citizens need simpler access to accurate details about government scheme comparison. **CompareX** provides a focused, offline-first digital guide with organized scheme information, personalized eligibility checks, calculated benefit estimates, side-by-side comparison, document checklists, and next-step guidance.

## Features
- **Explore Schemes**: Search and filter 8 major government schemes by category (Agriculture, Health, Housing, Education & Savings, Business & Credit, Pension & Savings, Energy & Welfare).
- **Eligibility & Benefit Calculator**: Enter age, income, gender, occupation, location, family size, savings goal, and loan need for instant ranked eligibility matches and estimated benefits.
- **Side-by-Side Comparison**: Compare up to 3 schemes across benefits, eligibility, processing time, mode, fee, required documents, highlights, limitations, and official portals — with a "Recommended Best Fit" banner, diff highlighter, and print view.
- **Document Checklist & Next Steps**: Deduplicated document readiness tracker with progress bar and ordered application steps, persisted locally in `localStorage`.
- **Light & Dark Theme**: Responsive Material 3-inspired UI with mobile bottom navigation and desktop top pills.

## Run Locally
Open `Source-Code/index.html` directly in a browser, or serve it with Python:

```powershell
cd Source-Code
python -m http.server 8080
```

Then visit `http://localhost:8080`.

## Project Structure
- `Source-Code/` — CompareX web app (`index.html`, `styles.css`, `app.js`, `data/schemes.js`)
- `IMPLEMENTATION_PLAN.md` — Architecture, tool audit, and verification plan
- `CHANGELOG.md` — Commit-by-commit progression history
- `setup/` — Agent skills and keylogger utilities

## Disclaimer
CompareX provides organized educational reference data. Always verify final eligibility, interest rates, deadlines, and rules on the official `.gov.in` portal before applying.
