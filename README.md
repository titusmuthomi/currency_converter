# currency_converter

Flutter Training Resource

Convert between USD, EUR, GBP, JPY, CAD, AUD, CHF and INR. Uses a built-in static rates table and tries to refresh from the free, key-less open.er-api.com; falls back to the static table when offline. Depends on the `http` package.

## Run

This repo contains only Dart sources (`lib/`, `test/`, `pubspec.yaml`). Platform folders (android/, ios/, ...) are not included. Generate them once:

```
flutter create .
flutter pub get
flutter run
flutter test
```
