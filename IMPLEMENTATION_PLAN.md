# Pantry Stock Manager — Implementation Plan

**Student Repository:** `26BCA052` (Rethish.S.M)  
**Domain:** Food & Nutrition — Ingredient Stock Management  
**Platform:** Android (Flutter / Dart) with Web preview support  

---

## 1. Goal & Problem Statement

Home cooks frequently purchase duplicate grocery ingredients because they forget what is already available in their pantry, and occasionally run out of essential items unexpectedly.

**Pantry Stock Manager** provides a clean, offline-first mobile inventory where users can:
- Add, view, edit, and delete kitchen ingredients with quantities and units.
- Detect low-stock ingredients automatically when `quantity <= minStockLevel`.
- Search, filter by category or stock status, and sort alphabetically or by lowest stock.
- Prevent duplicate entries by prompting to update existing ingredient stock instead.
- Persist all data locally using SQLite (`sqflite`) on Android (and a schema-compatible `SharedPreferences` adapter on Chrome Web).

---

## 2. Screens & Bottom Navigation

| Screen | File | Purpose |
|---|---|---|
| Splash Screen | `lib/screens/splash_screen.dart` | Branded Forest Green splash with tagline *"Manage Your Pantry Smartly"* |
| Home Dashboard | `lib/screens/home_screen.dart` | Hero welcome card, Total/Available/Low-Stock stats, search, categories, warnings, recent items |
| Ingredients | `lib/screens/ingredients_screen.dart` | Full inventory with search, stock filter, category chips, sorting, quick `+`/`-`, edit, delete |
| Add / Edit Ingredient | `lib/screens/add_ingredient_screen.dart` | Validated entry form with 8 categories, 6 units, optional expiry date & notes, duplicate detection |
| Low Stock Alerts | `lib/screens/low_stock_screen.dart` | Dedicated screen listing items at or below minimum threshold with **Update Stock** restock flow |
| Settings | `lib/screens/settings_screen.dart` | Theme mode (Light/Dark/System), database stats, sample data loader, clear inventory, about info |

**Bottom Navigation Tabs:** `Home` · `Ingredients` · `Low Stock` (with live red count badge) · `Settings`

---

## 3. Data Model & Persistence

SQLite table `ingredients` (`pantry_stock_manager.db`, schema v1):

| Column | Type | Notes |
|---|---|---|
| `id` | `INTEGER PRIMARY KEY AUTOINCREMENT` | Unique ingredient ID |
| `name` | `TEXT NOT NULL` | Ingredient name |
| `category` | `TEXT NOT NULL` | Vegetables, Fruits, Grains, Spices, Dairy Products, Pulses, Oils, Other Ingredients |
| `quantity` | `REAL NOT NULL DEFAULT 0` | Current available stock |
| `unit` | `TEXT NOT NULL` | Kilograms, Grams, Litres, Millilitres, Pieces, Packets |
| `min_stock_level` | `REAL NOT NULL DEFAULT 0` | Low-stock threshold |
| `expiry_date` | `TEXT` | Optional ISO-8601 date |
| `notes` | `TEXT` | Optional notes |
| `created_at` | `TEXT NOT NULL` | ISO-8601 creation timestamp |
| `updated_at` | `TEXT NOT NULL` | ISO-8601 last update timestamp |

**Automatic Low-Stock Rule:**
- `quantity <= 0` → `OUT OF STOCK` (red warning)
- `quantity <= minStockLevel` → `LOW STOCK` (red warning)
- `quantity > minStockLevel` → `IN STOCK` (green status)

---

## 4. Theme & Folder Architecture

- **Theme:** Material 3 with Forest Green (`#1B5E20`) primary, Light Green (`#66BB6A`) secondary, clean light grey background (`#F5F7F5`), plus full Dark Mode support saved in `SharedPreferences`.
- **Architecture:** Provider state management (`IngredientProvider`) over `DatabaseHelper` singleton.

```text
Source-Code/lib/
  main.dart
  models/ingredient.dart
  database/database_helper.dart
  providers/ingredient_provider.dart
  screens/
    splash_screen.dart
    main_navigation_screen.dart
    home_screen.dart
    ingredients_screen.dart
    add_ingredient_screen.dart
    low_stock_screen.dart
    settings_screen.dart
  widgets/
    dashboard_card.dart
    ingredient_card.dart
    search_bar.dart
    ingredient_detail_sheet.dart
    restock_dialog.dart
  utils/
    app_colors.dart
    app_constants.dart
    app_theme.dart
```

---

## 5. Verification

- `flutter analyze`: 0 errors, 0 warnings
- `flutter test`: 7/7 unit & widget tests passing
- Runtime preview verified on Chrome Web (`flutter run -d chrome --web-port=8080`)
- Android SDK setup pending for release `.apk` / `.aab` build
