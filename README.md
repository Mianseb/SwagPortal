# Swag Hub

Mobile-first Flutter UI for the Swag Hub employee rewards portal.

## Current stage

This version is UI-first and uses mock repositories. Backend/API implementations can replace the mock data sources without changing the presentation layer.

## Run

```bash
flutter clean
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

The visual target is the supplied Swag Hub reference: navy/orange Amazon-style mobile UI, five-item bottom navigation, product catalog, product detail, cart, pickup checkout, orders, transaction detail, employee scan, profile, and operator mode.
