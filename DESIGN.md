# Design Spec — Expiry Alert

## 1. Design principles

1. **Glanceable urgency** — the status of a product is readable in under a second (color + icon + days left).
2. **One-hand friendly** — primary actions sit low on the screen (FAB, bottom nav, save button).
3. **Calm by default** — a soft green identity; red/amber appear only when something needs attention.
4. **Offline-first** — every screen works with no network; no loading spinners for local data.

## 2. Design tokens

### Color (Material 3, seeded)

- **Seed color:** `#2E7D32` (fresh green)
- Semantic colors (same in light/dark, tuned per brightness):

| Status | Meaning | Light | Dark |
|---|---|---|---|
| Expired | past expiry date | `#D32F2F` (red) | `#FF8A80` |
| Expiring | ≤ lead time (default 7 days) | `#F57C00` (amber) | `#FFB74D` |
| Fresh | more than lead time left | `#2E7D32` (green) | `#81C784` |
| Neutral | chrome / surfaces | M3 surface tones | M3 surface tones |

Status is **never color-only**: each badge also has an icon (`error`, `warning`, `check`) and a label.

### Type scale (Material 3)

| Role | Size / weight | Used for |
|---|---|---|
| displaySmall | 36 / 700 | days-left number on detail |
| headlineSmall | 24 / 600 | screen titles |
| titleMedium | 16 / 600 | product name, card titles |
| bodyMedium | 14 / 400 | descriptions, dates |
| labelLarge | 14 / 500 | buttons, chips |
| labelSmall | 11 / 500 | badges |

### Shape, spacing, elevation

- Corner radius: cards `16`, inputs/chips `12`, badges `999` (pill), FAB `16`.
- Spacing scale: `4 / 8 / 12 / 16 / 24 / 32`.
- Cards: `elevation 0` with a subtle outline in light mode; filled surface in dark mode.

## 3. Navigation

Bottom `NavigationBar` (M3), 4 destinations + center FAB:

```
[ Dashboard ]  [ Products ]   ( + Scan )   [ Reminders ]  [ Settings ]
```

- Center is an extended FAB / docked FAB `+` that opens Scan.
- Selected tab uses the seed color; icons are outlined → filled when selected.

## 4. Screens (wireframes)

Legend: `▢` card, `●` status dot, `▸` list row, `[ ]` chip/button, `ᐧᐧᐧ` overflow.

### 4.1 Dashboard  (daily check-in hub)

The dashboard is the **daily home**: every time the app opens it re-checks all expiry
dates, shows what needs attention *today*, and triggers the daily reminder.

```
┌────────────────────────────────────────┐
│ Expiry Alert                      ⟨⚙⟩  │
│ Good morning · Wed 23 Dec               │
│ ┌──────────────────────────────────┐   │
│ │ Today: 2 products expire soon    │   │
│ │ 🔔 Reminder sent at 9:00         │   │
│ └──────────────────────────────────┘   │
│ ┌────────┐ ┌────────┐ ┌────────┐        │
│ │  12    │ │   4    │ │  38    │        │
│ │ Fresh  │ │ Soon   │ │ Expired│        │
│ └────────┘ └────────┘ └────────┘        │
│ Expiring soon                     See all│
│ ▢ ● Milk            2 days left   ▸     │
│ ▢ ● Paracetamol     5 days left   ▸     │
│ Recently added                          │
│ ▢ ▸ Bread           12 days left        │
│                                         │
│                ( + )  ← FAB              │
├────────────────────────────────────────┤
│ ⌂ Dashboard  Products  Reminders  ⚙ Settings │
└────────────────────────────────────────┘
```

**Daily check logic** (runs on app open and once per day):
1. Recompute status for every product from `expiryDate` vs today.
2. Build a "today" list = expired + expiring within the lead time.
3. If notifications are on and the daily reminder hasn't fired today, schedule/show
   one digest notification: *"2 products expire soon, 1 already expired."*
4. Mark the day as checked so it doesn't repeat.

### 4.2 Products

```
┌────────────────────────────────────────┐
│ Products                              │
│ ┌──────────────────────────────────┐   │
│ │ 🔍 Search products…              │   │
│ └──────────────────────────────────┘   │
│ [All] [Food] [Medicine] [Cosmetic] [Other] │
│ Sort: Soonest expiry ▾                  │
│ ── Expired ───────────────────────────  │
│ ▢ ● Yogurt          expired 2d ago  ▸  │
│ ── Expiring soon ────────────────────   │
│ ▢ ● Milk            2 days left    ▸  │
│ ── Fresh ────────────────────────────   │
│ ▢ ● Bread           12 days left   ▸  │
│ ▢ ● Shampoo         90 days left   ▸  │
│                          ( + )          │
└────────────────────────────────────────┘
```

Empty state: illustration + "No products yet" + `[ Scan a product ]`.

### 4.3 Scan

```
┌────────────────────────────────────────┐
│ ⟨ Back            Scan product     ⚡torch│
│                                         │
│        ┌────────────────────┐           │
│        │  camera preview    │           │
│        │   ┌────────────┐   │           │
│        │   │ ▬▬▬▬▬▬▬▬▬▬ │   │  ← frame  │
│        │   └────────────┘   │           │
│        └────────────────────┘           │
│   Point the camera at a barcode          │
│                                         │
│           [ Enter manually ]            │
└────────────────────────────────────────┘
```

On a successful scan → opens **Add product** with the barcode prefilled and a small chip
`▢ barcode 8901234567890`.

### 4.4 Add / Edit product

```
┌────────────────────────────────────────┐
│ ⟨ Back        Add product         Save   │
│ ▢ barcode 8901234567890   ✕             │
│ Name *                                  │
│ ┌──────────────────────────────────┐    │
│ │ Milk                             │    │
│ └──────────────────────────────────┘    │
│ Category                                │
│ [Food✓] [Medicine] [Cosmetic] [Other]    │
│ Expiry date *                           │
│ ┌──────────────────────────────────┐    │
│ │ 📅 25 Dec 2026                    │    │
│ └──────────────────────────────────┘    │
│ Quantity     [ − ]  1  [ + ]            │
│ Notes                                   │
│ ┌──────────────────────────────────┐    │
│ │ opened on Monday                 │    │
│ └──────────────────────────────────┘    │
│                                         │
│          [   Save product   ]           │
└────────────────────────────────────────┘
```

Validation: name required, expiry date required; inline error text under the field.

### 4.5 Product detail

```
┌────────────────────────────────────────┐
│ ⟨ Back                       ⟩ edit ⋮   │
│              ◯  (ring)                  │
│              2                          │
│           days left                     │
│           ● Expiring soon               │
│ ──────────────────────────────────────  │
│ Product    Milk                         │
│ Category   Food                         │
│ Expiry     25 Dec 2026                  │
│ Quantity   1                            │
│ Notes      opened on Monday             │
│ Barcode    8901234567890                │
│ Added      18 Dec 2026                  │
│                                         │
│   [ Mark as used ]   [ Delete ]          │
└────────────────────────────────────────┘
```

The ring shows days-left as progress; color follows status.

### 4.6 Reminders

```
┌────────────────────────────────────────┐
│ Reminders                  [ 🔔 on ]    │
│ Notify me [7 days ▾] before expiry       │
│ [ Expired ] [ Soon ] [ Later ]           │
│ ── Expired ───────────────────────────  │
│ ▢ ● Yogurt           expired 2d ago      │
│ ── Expiring this week ────────────────   │
│ ▢ ● Milk             2 days left        │
│ ▢ ● Paracetamol      5 days left        │
└────────────────────────────────────────┘
```

### 4.7 Settings

```
┌────────────────────────────────────────┐
│ Settings                              │
│ Appearance                              │
│   Theme  [ System ] [ Light ] [ Dark ]   │
│ Reminders                               │
│   Default lead time        7 days ▾     │
│   Notifications            [ toggle ]    │
│ Data                                    │
│   Clear all products…              ⟩     │
│ About                                   │
│   Expiry Alert   v1.0.0                 │
│   Made for households                   │
└────────────────────────────────────────┘
```

`Clear all products…` shows a destructive confirmation dialog.

## 5. Components

| Component | Purpose |
|---|---|
| `ExpiryBadge` | Pill with status color + icon + short label (`Expired`, `2d`, `Soon`) |
| `ProductTile` | Leading category icon, name, subtitle (expiry date), trailing badge |
| `StatusHeader` | Big days-left ring + status label (detail screen) |
| `CategoryChips` | Single-select filter / form category |
| `EmptyState` | Icon + title + optional action button |
| `SummaryCard` | Count + label used on the dashboard |

## 6. Interaction and states

- **Status is derived**, never stored: `expired` if date < today, `expiring` if ≤ lead time, else `fresh`.
- Every list has: loading (only when reading storage), empty, and populated states.
- **Daily notification**: a once-per-day digest at a fixed time (default 9:00) summarising
  expired + expiring-soon items; shown only if there is something to report.
- Haptic feedback on scan success and on destructive actions (Android).
- Accessibility: min touch target 48dp, text contrast ≥ 4.5:1, status always has text + icon.

## 7. Responsive

- Phone: single column, bottom navigation.
- Tablet / web wide: navigation rail on the left, product list becomes a 2-column grid.

## 8. Feature set (frozen)

v1 ships exactly these, no more:

1. **Dashboard** — daily check + notification
2. **Products** — list, search, filter
3. **Scan** — barcode → prefill
4. **Add / Edit product**
5. **Product detail**
6. **Reminders**
7. **Settings** (last)

Out of scope for v1: multi-user/family sharing, cloud sync and login, OCR of the printed
date, shopping list, waste-cost analytics, swipe gestures.
