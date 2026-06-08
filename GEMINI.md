# HHT — AgoraCloud Merchandising And Material Management

## Project Overview

This is a Flutter mobile application (Android-first) that replicates the **ACMM Store HHT (Hand-Held Terminal)** system used for in-store merchandising and material management.

The app is UI-only at this stage — no backend integration yet. All data shown is demo/hardcoded for development and design validation purposes.

---

## Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Target Platform | Android (primary), Web/Chrome (dev preview) |
| State Management | `setState` (local, no external package) |
| Navigation | `Navigator` with `MaterialPageRoute` |
| Theme | Custom — `AppColors` + `AppTheme` in `lib/theme/` |

---

## Project Structure

```
lib/
├── main.dart                   # App entry point → boots LoginScreen
├── theme/
│   └── app_theme.dart          # AppColors, AppTheme (primary blue #2979C8)
├── widgets/
│   └── custom_app_bar.dart     # Reusable two-row header (Store/User ID + title)
└── screens/
    ├── login_screen.dart       # Login screen (ACMM Store header, credentials, LOGIN)
    ├── main_menu_screen.dart   # 11-item grid menu
    └── stock_take_screen.dart  # Stock Take — barcode scan, item details, batch card
```

---

## Key Design Rules

- **Primary color:** `#2979C8` (blue) — used for app bars, buttons, labels
- **App bar:** Always two rows — `Store  XXXX` / `User ID  XXXX` on top, page title below
- **Exact text:** All UI labels must match the original screenshots word-for-word
- **No backend:** Focus is UI only — all item lookups use demo data in `_demoData`
- **Android-first:** Design targets HHT Android device dimensions; web is for preview only

---

## Screen Flow

```
LoginScreen
    └── [LOGIN] ──► MainMenuScreen
                        └── [Stock Take] ──► StockTakeScreen
                                                ├── Scan barcode → item details + batch card
                                                ├── [COMPLETE] → Confirm Submit dialog
                                                │       └── [OK] → SUCCESS dialog
                                                │               └── [OK] → back to barcode (reset)
                                                └── [Back] → "Incomplete" discard dialog
```

---

## Custom App Bar (`custom_app_bar.dart`)

Two variants:
- **`LoginAppBar`** — used only on login screen (no user ID shown)
- **`CustomAppBar`** — used on all other screens, accepts `storeId`, `userId`, `title`, `showBack`, `action`

Both use `ClipRect` + fixed-height `SizedBox` to prevent `RenderFlex` overflow on web.

Fixed heights:
```dart
const double _kStatusBarHeight = 36.0;
const double _kTotalAppBarHeight = _kStatusBarHeight + kToolbarHeight; // 92px
```

---

## Stock Take — Demo Barcodes

| Barcode | Item Description |
|---|---|
| `12345` | #EASYSURE HCG URINE CASSETTE 30S |
| `57868` | POTASSIUM PERMANGGANATE CRYSTAL BP 500G |

Type either barcode in the Barcode/Item field and press **Enter** to load item details.

---

## Main Menu Items

1. Ordering
2. Receiving
3. Return
4. Confirm Return
5. Transfer Out
6. Verify Transfer
7. Transfer Note
8. Material Requisition
9. Disposal
10. **Stock Take** ← fully implemented
11. CDO Confirm Pickup

Only **Stock Take** is fully built. All others show a placeholder screen.

---

## Running the App

```bash
# Android device/emulator
flutter run

# Chrome browser (dev preview)
flutter run -d chrome

# Analyze code
flutter analyze lib/
```

Hot reload: `r` | Hot restart: `R` | Quit: `q`

---

## Development Notes

- Do **not** use `WillPopScope` — use `PopScope` with `onPopInvokedWithResult` (Flutter 3.12+)
- Capture `Navigator.of(context)` before any `await` to avoid `use_build_context_synchronously` lint
- The `LoginScreen` import in `stock_take_screen.dart` is intentional — used for future logout/session-end navigation if needed
- Store ID is hardcoded as `0049`, HHT ID as `586` — will be dynamic when backend is connected
