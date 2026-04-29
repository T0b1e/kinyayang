# Kinyayang (กินยาหยัง)

> **Disclaimer: This is a frontend UI mockup only.** All data is hardcoded and no backend, database, authentication, or real notifications are implemented. This prototype exists solely to demonstrate the user interface and navigation flow.

A Thai-language medicine reminder app built with Flutter. Designed to help patients track their daily medications, monitor adherence, and manage prescription records.

---

## Features (UI only)

- **Home** — pulse action button, fire-streak + adherence cards, expandable calendar with medicine schedule
- **Medicines** — searchable medicine list with category filters, stock progress bars, low-stock banner; add-medicine form with full field set
- **History** — paginated log (7 records default), search by name, filter by date / medicine / status
- **Profile** — personal & medical info, master data management (hospitals, doctors, locations, units, categories, forms, allergies), notification toggles, caregiver sharing

---

## Tech Stack

| Layer | Library |
|-------|---------|
| Framework | Flutter 3.x |
| Fonts | Google Fonts — Kanit (headings) + Sarabun (body) |
| Calendar | table_calendar |
| Locale | intl (th_TH) |

---

## Getting Started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.19+ and Dart 3.x.

---

## Project Structure

```
lib/
├── app/
│   ├── navigation/        # MainScaffold + bottom nav
│   └── theme/             # AppColors, AppTheme
└── features/
    ├── home/              # HomePage
    ├── medicines/         # MedicinesPage, AddMedicinePage
    ├── history/           # HistoryPage, mock data
    └── profile/           # ProfilePage, MasterDataPage
```

---

## Notes

- All lists and records are in-memory mock data — nothing persists between sessions.
- Thai language is used throughout the UI as the target audience is Thai patients.
- Images under `assets/images/` (pill_01–03.jpg) are placeholder visuals.
