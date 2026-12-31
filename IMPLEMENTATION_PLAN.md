# Implementation Plan — Rainwater Calculator

## 1. Goal (Restated from Statement & Outcome)
Build an offline-first Android Flutter application (**Rainwater Calculator**) that helps homeowners, builders, and sustainability-minded users estimate rainwater harvesting potential from rooftop area, rainfall data, and roof material runoff coefficients.

- **User Impact:** Simplifies estimating harvestable rainwater volume, tank sizing, and potential water savings without requiring an internet connection.
- **Functional Deliverable:** A working Flutter prototype with 4 core screens, bottom navigation, local persistence via `shared_preferences`, and a release APK in `apk/`.
- **Quality & Reliability:** Verified with `flutter analyze`, `flutter test`, and device/emulator testing.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Items (4 tabs)
1. **Dashboard** (`Icons.dashboard_outlined`)
2. **Calculator** (`Icons.calculate_outlined`)
3. **History** (`Icons.history_outlined`)
4. **Guide** (`Icons.menu_book_outlined`)

### Screens (one line each)
- **Dashboard (`dashboard_screen.dart`):** Overview of total saved calculations, latest estimated rainwater yield, quick-start CTA to the calculator, and water-saving highlights.
- **Calculator (`calculator_screen.dart`):** Input form for roof area (m²/ft²), annual or monthly rainfall (mm), and roof type/runoff coefficient, computing harvestable volume, recommended tank size, and saving results locally.
- **History (`history_screen.dart`):** Searchable/filterable list of previously saved calculations with summary metrics, detail view/expansion, and delete action.
- **Guide (`guide_screen.dart`):** Offline reference guide covering runoff coefficients by roof material, tank sizing tips, filtration basics, and maintenance checklists.

---

## 3. Data Model & Local Persistence (Offline-First)

- **Storage Engine:** `shared_preferences` (already in `pubspec.yaml`), storing JSON-encoded lists under a versioned key (`rainwater_calculations_v1`).
- **Model (`lib/models/calculation_record.dart`):**
  - `id`: `String` (timestamp/UUID)
  - `label`: `String` (user-provided name or default e.g. "Home Roof")
  - `roofArea`: `double` (in m², converted when input is ft²)
  - `areaUnit`: `String` (`m²` or `ft²`)
  - `rainfallMm`: `double` (mm/year)
  - `roofType`: `String` (e.g., Metal, Tile, Concrete, Green Roof)
  - `runoffCoefficient`: `double` (0.0 – 1.0)
  - `harvestableLiters`: `double` (`roofArea * rainfallMm * runoffCoefficient`)
  - `recommendedTankLiters`: `double`
  - `createdAt`: `DateTime` (ISO-8601 string in JSON)
- **Service (`lib/services/storage_service.dart`):** Wraps `SharedPreferences` to load, save, delete, and clear `CalculationRecord` lists offline.

---

## 4. Theme & Folder Structure

### Theme (`lib/theme/app_theme.dart`)
- **Material 3** (`useMaterial3: true`)
- **Light & Dark modes** following system preference (with optional toggle support).
- Color seed inspired by clean rainwater/teal-blue palette with accessible contrast ratios.

### `Source-Code/lib/` Structure
```text
lib/
├── main.dart                     # App entry point & initialization
├── app.dart                      # MaterialApp, theme, root navigation shell
├── core/                         # Constants, runoff coefficient table, defaults
├── models/                       # Data models (calculation_record.dart)
├── providers/                    # ChangeNotifier / state management for records & theme
├── routes/                       # Route definitions (if named navigation is needed)
├── screens/
│   ├── dashboard_screen.dart     # Summary overview
│   ├── calculator_screen.dart    # Rainwater harvesting calculator form
│   ├── history_screen.dart       # Saved calculations list
│   └── guide_screen.dart         # Offline reference guide
├── services/                     # Local persistence (storage_service.dart)
├── theme/
│   └── app_theme.dart            # Material 3 light & dark ThemeData
├── utils/                        # Formula helpers & unit converters
└── widgets/                      # Reusable cards, metric tiles, empty states
```

---

## 5. Milestones (M1 – M6)

| Milestone | Deliverable | Key Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1 — Foundation & Shell** | Finalize Material 3 light/dark `AppTheme`, bottom navigation shell (`app.dart`), and core constants/utils for rainwater formulas. | `assets/screenshots/01-app-shell.png` | `flutter analyze`, `flutter test` |
| **M2 — Data Model & Persistence** | Add `CalculationRecord` model, `StorageService` (`shared_preferences`), and `CalculationProvider` (`ChangeNotifier`) with unit tests. | — | `flutter analyze`, `flutter test` |
| **M3 — Calculator Screen** | Build full interactive calculator form with validation, unit toggle (`m²`/`ft²`), roof material selector, live result preview, and save action. | `assets/screenshots/02-calculator.png` | `flutter analyze`, `flutter test` |
| **M4 — Dashboard & History** | Wire `DashboardScreen` to live saved metrics and build `HistoryScreen` with saved records list, empty state, and delete action. | `assets/screenshots/03-dashboard.png`, `assets/screenshots/04-history.png` | `flutter analyze`, `flutter test` |
| **M5 — Guide Screen & Polish** | Build offline `GuideScreen` (runoff table, maintenance tips), dark mode polish, accessibility labels, and responsive spacing. | `assets/screenshots/05-guide.png` | `flutter analyze`, `flutter test` |
| **M6 — Release Build & Docs** | Final widget tests, build release APK into `apk/`, update `README.md` with real screenshots and outcomes, and verify end-to-end. | Updated `README.md` gallery | `flutter analyze`, `flutter test`, `flutter build apk --release` |

---

## 6. Verification at Each Milestone
1. Run `flutter analyze` inside `Source-Code/` — must report **0 errors**.
2. Run `flutter test` inside `Source-Code/` — all unit and widget tests must pass.
3. Capture updated screenshots into `assets/screenshots/` at the milestones listed above.
4. Commit each working increment cleanly using the repository's commit workflow.

---

## 7. Risks & Open Questions
- **Environment:** `flutter` and `adb` are currently **not** on `PATH` in this shell session; they will need to be installed or added to `PATH` before running `flutter analyze`, `flutter test`, or `flutter build apk --release`.
- **Skill / Keylogger Paths:** `SKILL.md` is located at `.agents/skills/commit-progression-changelog-builder/SKILL.md` (not under `setup/.agents/...`), and `setup/keylogger/Windows/logs/.gitkeep` is missing (a `log.txt` exists there instead).
- **App Icon:** `assets/icon.png` is not yet provided; the default Flutter launcher icon will be used unless a `1024×1024` icon is added.
- **State Management:** Should we use built-in `ChangeNotifier` (no extra dependency) or add `provider` to `pubspec.yaml`? Defaulting to `ChangeNotifier` + `ListenableBuilder` to keep dependencies minimal.
