# Pantry Stock Manager (`26BCA052`)

**Student:** Rethish.S.M (`26BCA052`)  
**Domain:** Food & Nutrition — Ingredient Stock Management  
**Tagline:** *Manage Your Pantry Smartly*

A complete, offline-first **Flutter & Dart** mobile application designed to help home cooks track kitchen ingredients, prevent duplicate grocery purchases, and receive automatic low-stock warnings before essential items run out.

---

## Key Features

- **Branded Splash Screen** — Forest Green theme with pantry icon, app title, and tagline.
- **Live Home Dashboard** — Real-time totals (Total, Available, Low Stock), quick search bar, category shortcuts, low-stock warnings, recently added items, and Quick Add button.
- **Ingredient Management (CRUD)** — Add, view, edit, delete (with confirmation dialog), and quickly increment/decrement stock quantities.
- **Automatic Low-Stock Detection** — Flags items as `LOW STOCK` (`quantity <= minStockLevel`) or `OUT OF STOCK` (`quantity <= 0`) with red warning indicators and a live badge on the **Low Stock** tab.
- **Duplicate Prevention** — Warns when adding an ingredient that already exists and offers to update the existing stock quantity instead.
- **Search, Filter & Sort** — Instant search by name/category/notes, filter by stock status (`All`, `In Stock`, `Low Stock`) or any of 8 categories, and sort by `Newest`, `A–Z`, `Z–A`, or `Lowest Stock`.
- **SQLite Persistence** — Full `sqflite` database on Android (with a schema-compatible `SharedPreferences` adapter for Chrome Web preview).
- **Theme & Settings** — Material 3 Light, Dark, and System theme modes persisted via `SharedPreferences`, database summary card, sample pantry loader, and Clear Inventory confirmation.

---

## Technology Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter `3.50.4` (Material 3) |
| Language | Dart `3.14.4` |
| State Management | `provider` (`^6.1.6`) |
| Local Database | SQLite via `sqflite` (`^2.4.8`) + `path` |
| Preferences | `shared_preferences` (`^2.5.6`) |
| Formatting | `intl` (`^0.20.3`) |
| Target Platform | Android (plus Chrome Web preview) |

---

## Project Structure

```text
26BCA052/
  README.md
  IMPLEMENTATION_PLAN.md
  CHANGELOG.md
  apk/
  assets/screenshots/
  Source-Code/
    pubspec.yaml
    lib/
      main.dart
      models/ingredient.dart
      database/database_helper.dart
      providers/ingredient_provider.dart
      screens/
      widgets/
      utils/
    test/widget_test.dart
```

---

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test

# Preview on Chrome Web
flutter run -d chrome --web-port=8080

# Run on Android device / emulator
flutter run

# Build release Android APK (requires Android SDK)
flutter build apk --release
```

---

## Verification Status

- `flutter analyze`: **0 errors, 0 warnings**
- `flutter test`: **7 / 7 tests passed**
- Development progression tracked commit-by-commit in [CHANGELOG.md](CHANGELOG.md).
