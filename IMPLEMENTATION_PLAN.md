# Implementation Plan — Expiry Alert

## 1. Goal

**Statement:** A mobile app for households that tracks the expiry date of daily-use
products (food, medicines, cosmetics) and reminds the user before they expire.

**Outcome:** When you open the app you can add a product (scan its barcode or enter it
manually with its expiry date), see every product sorted by how soon it expires, and
get a clear reminder list of items expiring in the next days. Everything works offline
and survives an app restart.

## 2. Screens and navigation

Feature set is **frozen** to these seven, in this priority order:
Dashboard (daily check + notify) → Products → Scan → Add/Edit → Product detail →
Reminders → Settings.

| # | Screen | What it shows |
|---|---|---|
| 1 | Dashboard | Counts: expired / expiring in 7 days / fresh. Quick "expiring soon" list. |
| 2 | Products | Full list, search + filter by category, sorted by soonest expiry, color-coded status. |
| 3 | Scan / Add | Camera barcode scan → product form (name, category, expiry date) → save. |
| 4 | Product detail | All fields of one product, edit / delete, days-left indicator. |
| 5 | Reminders | Items grouped by expiry urgency; toggle notification settings. |
| 6 | Settings | Theme (light/dark/system), default reminder lead time, clear data. |

**Bottom navigation (4 tabs + center action):**
`Dashboard` · `Products` · `[Scan FAB]` · `Reminders` · `Settings`

## 3. Data model and persistence (offline-first)

```
Product
  id            String (uuid)
  name          String
  barcode       String?           // from scan, may be null for manual entry
  category      Category enum     // food | medicine | cosmetic | other
  expiryDate    DateTime
  quantity      int (default 1)
  notes         String?
  createdAt     DateTime
  notifiedAt    DateTime?         // last reminder sent, to avoid duplicates
```

- **Local storage:** Hive (pure Dart, works on Android *and* web) with a
  `ProductRepository` interface so storage can be swapped later.
- **No backend / no login** in v1 — the app is fully offline. Sync is a future item.
- **Derived status** (not stored): `expired` (< today), `expiring` (≤ lead time, default
  7 days), `fresh`.
- **Daily check**: on app open (once per day) recompute statuses, build today's list, and fire
  one digest reminder if there is anything to report. A `lastCheckedDate` flag prevents repeats.

## 4. Theme and structure

Material 3, light + dark, seeded color scheme, system-follow with manual override.

```
lib/
  main.dart
  app.dart                      // MaterialApp, theme, router
  core/
    theme/app_theme.dart
    constants.dart
    utils/date_utils.dart       // daysLeft, status, formatting
  data/
    models/product.dart
    models/category.dart
    repositories/product_repository.dart
    local/hive_product_repository.dart
  features/
    dashboard/dashboard_screen.dart
    products/products_screen.dart
    products/product_detail_screen.dart
    products/add_product_screen.dart
    scan/scan_screen.dart
    reminders/reminders_screen.dart
    settings/settings_screen.dart
  widgets/
    product_tile.dart
    expiry_badge.dart
    empty_state.dart
    app_scaffold.dart           // bottom nav + FAB
test/
  date_utils_test.dart
  product_model_test.dart
```

## 5. Milestones

| M | Deliverable | Screenshot |
|---|---|---|
| M1 | Flutter scaffold, Material 3 light/dark theme, bottom-nav shell with empty screens, app bar | `01-app-shell.png` |
| M2 | `Product` model, Hive repository, seed data, unit tests for model + date utils | `02-products-list.png` |
| M3 | Products screen (list, search, category filter, expiry badges) + add/edit/delete form | `03-add-product.png` |
| M4 | Barcode scan screen (`mobile_scanner`) → prefill form; manual date entry fallback | `04-scan-product.png` |
| M5 | Reminders: urgency grouping, **daily digest notification** (`flutter_local_notifications`, Android) + in-app reminder list | `05-reminders.png` |
| M6 | Dashboard daily check-in (today card + counts), settings (theme, lead time, clear data), polish, empty states | `06-dashboard.png` |

Each milestone is one working, commit-ready increment (split if it grows too big).

## 6. Verification at each milestone

- `flutter analyze` → 0 errors
- `flutter test` → all pass
- Run on Chrome (`flutter run -d chrome --web-port=8080`) and capture one real
  screenshot into `assets/screenshots/NN-name.png`
- Commit via the commit agent (change commit + `docs(changelog)` commit), push to origin

## 7. Risks / open questions

1. **Flutter is not installed** on this machine (Step 1 audit) → blocks M1 onward until the
   SDK is on PATH. `adb` is also missing for device runs.
2. **Barcode ≠ expiry date.** A barcode gives product identity only. v1 = scan → manual
   date entry. OCR of the printed date is a later milestone.
3. **Notifications on web are limited.** Push reminders work on Android; the web build
   shows in-app reminders only.
4. **Camera access on Chrome** may be restricted; scanning is verified on Android first.
5. **A keylogger is running** on this machine (`klog_main`, pid 6404) — unrelated to the app,
   but sessions are being recorded. User should stop it if unintended.
6. Project lives under OneDrive; long paths / sync locks can occasionally break Flutter
   builds.
