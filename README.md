# Expiry Alert

> A home-management mobile app that tracks the expiry dates of your daily
> products and reminds you before they expire.

![Dashboard](assets/screenshots/06-dashboard.png)

## The problem

Households buy food, medicines and cosmetics regularly, but expiry dates are
printed on individual packages and are easy to forget. The result is wasted
money and the risk of using something that has already expired.

## The solution

**Expiry Alert** lets you add a product once (scan its barcode or type it in),
stores its expiry date locally, and sends a daily reminder digest when
something is about to expire or has expired.

> Note: a barcode identifies a product but does **not** contain its expiry
> date. In v1 you scan the barcode and then enter the expiry date. Reading the
> printed date automatically (OCR) is a planned improvement.

## Features

| Area | What it does |
|---|---|
| **Dashboard** | Today's check-in: how many products need attention, Fresh / Soon / Expired counts, and the most urgent items. |
| **Products** | Full list sorted by expiry, with search (name or barcode) and category filters. |
| **Scan** | Camera barcode scanner (`mobile_scanner`) that pre-fills the product form; manual entry always available. |
| **Add / Edit** | Name, category, expiry date picker, quantity, notes. Editing also offers delete. |
| **Reminders** | Products grouped into Expired / Expiring soon / Later, a notifications toggle and a configurable lead time. |
| **Settings** | Theme (System / Light / Dark), default lead time, notifications, clear all data, about. |

Everything works **offline** and survives an app restart. There is no login and
no backend.

## Tech stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.50 (Material 3 via the `material_ui` package) |
| Language | Dart 3.14 |
| Local storage | Hive (`hive_ce` + `hive_ce_flutter`) |
| Barcode scanning | `mobile_scanner` |
| Notifications | `flutter_local_notifications` |
| IDs | `uuid` |
| Tests | `flutter_test` (unit + widget) |

## Architecture

The app follows a simple layered structure with a repository boundary, so the
storage engine can be swapped without touching the UI.

```
features/   one folder per screen (dashboard, products, scan, reminders, settings)
data/       models (Product, Category), repositories, Hive + in-memory stores, seed data
core/       theme, constants, date helpers, services (daily check, notifications)
widgets/    shared UI (app shell, expiry badge, empty state)
```

- `ProductRepository` abstracts storage. `HiveProductRepository` is used at
  runtime; `InMemoryProductRepository` is used in tests.
- `SettingsStore` is a `ChangeNotifier` backed by Hive, which drives live theme
  changes.
- `DailyCheck` runs once per day (after the UI starts) and sends a single
  digest notification.

### Project structure

```
ExpiryAlert/
├─ Source-Code/        the Flutter app (run all flutter commands here)
│  ├─ lib/
│  │  ├─ main.dart, app.dart
│  │  ├─ core/         theme, constants, date utils, services
│  │  ├─ data/         models, repositories, local (Hive), seed
│  │  ├─ features/     dashboard, products, scan, reminders, settings
│  │  └─ widgets/      shared widgets
│  └─ test/            unit + widget tests
├─ apk/                release APK / AAB output
├─ assets/screenshots/ screenshots for docs and store listings
├─ setup/              agent + commit tooling (project scaffolding)
├─ DESIGN.md           UI/UX design spec
├─ IMPLEMENTATION_PLAN.md  milestones and architecture plan
├─ CHANGELOG.md        commit-by-commit progression
└─ PROMPT.md           the build workflow prompt
```

### Data model

```dart
Product {
  String   id;
  String   name;
  String?  barcode;
  Category category;   // food | medicine | cosmetic | other
  DateTime expiryDate;
  int      quantity;
  String?  notes;
  DateTime createdAt;
  DateTime? notifiedAt;
}
```

Expiry status is **derived**, never stored: `expired` (past), `expiring`
(within the lead time, default 7 days) or `fresh`.

## Getting started

### Prerequisites

- Flutter SDK (3.50+) with Dart 3.14+
- For Android builds: Android SDK and a connected device or emulator
- Optional: Chrome or Edge for the web preview

### Run

```powershell
cd Source-Code
flutter pub get
flutter run                     # Android device / emulator
flutter run -d edge             # web preview (use chrome if installed)
```

## Testing

```powershell
cd Source-Code
flutter analyze     # static analysis
flutter test        # unit + widget tests
```

The suite covers the product model, date logic, repository behaviour, the daily
check and the main screens (navigation, search, add/edit, reminders, dashboard,
settings).

## Building release artifacts

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

Copy the outputs into `apk/`:

| File | Purpose |
|---|---|
| `apk/expiry_alert-1.0.0.apk` | Install directly on a device |
| `apk/expiry_alert-1.0.0.aab` | Upload to the Play Store |

> Release builds currently use the debug signing config. Configure a
> production keystore before publishing to a store. The `.apk`/`.aab` are build
> artifacts and are intentionally not committed to git.

## Screenshots

Available in `assets/screenshots/`:

| File | Screen |
|---|---|
| `01-app-shell.png` | App shell / navigation |
| `02-products-list.png` | Products list |
| `06-dashboard.png` | Dashboard summary |

## Out of scope for v1

Multi-user / family sharing, cloud sync and login, OCR of the printed expiry
date, shopping list and waste-cost analytics.
