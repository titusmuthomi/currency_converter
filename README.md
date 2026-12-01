# currency_converter

Flutter Training Resource

A currency converter for USD, EUR, GBP, JPY, CAD, AUD, CHF and INR.

## Features

- Amount input with validation (digits and one decimal point; empty, malformed or oversized values show an error and disable saving).
- From/To pickers, a swap button, a large result and the unit rate.
- "Amount in other currencies" list; tap a row to make it the target currency.
- Rates come from three tiers: live from the free, key-less https://open.er-api.com (5 s timeout), then the last live rates cached on the device, then a built-in static table. The app never requires network access or an API key, and shows which tier is in use, with a refresh button.
- Save conversions to a persisted History tab (newest first, max 50); delete single entries or clear all.
- Light, dark or system theme, persisted.

## Structure

- `lib/main.dart` app root and theme state
- `lib/home_page.dart` tab shell, rates loading, history handling
- `lib/convert_page.dart`, `lib/history_page.dart` screens
- `lib/rates.dart` rates table, conversion, fetch/cache/fallback logic
- `lib/validation.dart` amount parsing, validation, number formatting
- `lib/history.dart`, `lib/store.dart` history model and SharedPreferences JSON list store
- `lib/theme.dart` themes and toggle button

Dependencies: `http`, `shared_preferences`.

## Setup and run

This repo contains only Dart sources (`lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`). Platform folders (`android/`, `ios/`, `web/`, ...) are not included and are git-ignored. Generate them once, in the repo root:

```
flutter create .
flutter pub get
flutter run
```

Requires Flutter with Dart >= 3.3. Light and dark themes follow the system setting; the app bar button cycles system, light, dark and remembers the choice.

## Tests and analysis

```
flutter test
flutter analyze
```

Tests (`test/`): conversion math, rates parsing and the live/cached/built-in fallback chain (with `MockClient`), validation and formatting, persistence, and widget tests for conversion, validation, history, and theme.
