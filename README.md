# Pantry Watch

[![Flutter CI](https://github.com/yunusemrekayadev/pantry-watch/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/pantry-watch/actions/workflows/ci.yml)

Track what is in your pantry, fridge, and freezer. Pantry Watch puts the earliest recorded package dates first so you can decide what to use next. It works offline and is project 04 in the Flutter portfolio.

## Screenshots

| Inventory | Item details |
| --- | --- |
| <img src="docs/screenshots/inventory.png" alt="Inventory showing dated and undated stock, date filters, and search" width="300"> | <img src="docs/screenshots/item-details.png" alt="An item showing location, remaining quantity, package date, and the Use one action" width="300"> |

## Features

- Add and edit a stock entry with its quantity, storage location, and optional package date.
- Search by name and filter stock by dates that have passed, dates within seven days, or entries without a date. The seven-day window includes today.
- Use one unit at a time. The last unit removes the entry. Remove the remaining stock explicitly with confirmation.
- Switch between English and Türkçe, and between Light, Dark, and System appearance.

The date badges compare calendar dates entered by the user.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Provide responsive phone and tablet layouts with labeled controls and text status badges. |
| Drift and SQLite | Generate typed row and query APIs. Watch sorted inventory without manual refreshes and run stock changes in transactions. |
| Riverpod | Inject the repository and clock, expose the Drift stream to the interface, and keep date status and preferences reactive. |
| go_router | Defines inventory, add, detail, edit, and Settings routes. |
| SharedPreferencesAsync | Persists language and appearance independently from inventory. |
| Flutter localization and ARB | Generate typed English and Turkish interface strings. |

## Architecture

```mermaid
flowchart TD
    UI["Inventory, forms, and details"] --> STATE["Riverpod providers"]
    STATE --> CONTRACT["PantryRepository and typed results"]
    STATE --> DAY["Calendar-day and input rules"]
    REPO["DriftPantryRepository"] -. implements .-> CONTRACT
    REPO --> DB[("SQLite stock and date index")]
    SETTINGS["Appearance and language"] --> PREFS[("SharedPreferencesAsync")]
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── ios/
├── docs/screenshots/
├── integration_test/pantry_flow_test.dart
├── lib/
│   ├── core/
│   ├── features/pantry/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── main.dart
│   └── pantry_app.dart
├── test/
│   └── fixtures/schema_v1.sql
├── tool/check_coverage.dart
├── pubspec.yaml
└── pubspec.lock
```

## Database

First launch creates `pantry.sqlite` in the app's support directory. SQLite runs in a background isolate on Android and iOS. The app requires no account, server, or API key. The database stores item names, counts, locations, and package dates locally in the app sandbox. Android app backup is disabled.

| `pantry_items` column | SQLite type | Purpose |
| --- | --- | --- |
| `id` | `INTEGER PRIMARY KEY AUTOINCREMENT` | Stable stock identifier. |
| `name` | `TEXT NOT NULL` | Item name. |
| `quantity` | `INTEGER NOT NULL` | Current whole-unit count. SQLite enforces 1–9,999. |
| `date_day` | `INTEGER` | Optional package date stored as calendar days since 1970-01-01. |
| `location` | `TEXT NOT NULL DEFAULT 'pantry'` | Pantry, fridge, or freezer. |
| `revision` | `INTEGER NOT NULL DEFAULT 0` | Protects edits and removal from stale snapshots. |

The version 1 to 2 migration adds location and revision defaults and creates the `pantry_items_date` index on `(date_day, id)` in a transaction. The regression test opens a version 1 file, checks its saved rows and IDs, and verifies that migrated stock can still be changed. Date comparisons use local calendar days so changes in day length preserve the seven-day classification.

## Install and run

Use Flutter **3.47.7** and Dart **3.13.5**. Android requires its SDK and a device or emulator. iOS requires macOS and Xcode. Set the Runner signing team when using a physical iOS device.

```bash
git clone https://github.com/yunusemrekayadev/pantry-watch.git
cd pantry-watch
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter run
```

When editing the Drift schema, regenerate the checked-in code with `dart run build_runner build`.

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
flutter test integration_test -d emulator-5554
flutter build apk --debug
```

Use the device ID from `flutter devices` for integration tests. The suite covers calendar boundaries, validation, streamed updates, stale and concurrent writes, migration, localization, and reopening saved inventory.

GitHub Actions verifies formatting, generated Drift code, analysis, tests, the **60%** coverage target, and the Android debug APK. Coverage measures application code and excludes generated files. A successful run on a portfolio branch records a preview in the corresponding GitHub Environment. Find the APK in the run's **Artifacts** section.

| Branch and environment | Role |
| --- | --- |
| `dev` | Integrate feature changes. |
| `test` | Check a candidate build. |
| `main` | Keep the verified portfolio baseline. |

Commits follow Conventional Commits, for example `fix: guard stock edits against stale revisions`.

## Engineering skills demonstrated

Schema migration with existing data, type-safe reactive database queries, transactional inventory changes, date-only modeling, and dependency injection for testable Flutter screens.

## Roadmap

- Add optional on-device reminders for upcoming dates.
- Add a local import and export format for moving stock between devices.

## License

[MIT](LICENSE)
