# SwagHub Portal — Responsive layout update

## Changes in this update

- `lib/core/widgets/brand_logo.dart`: logo scales to the available parent width, maintains the source aspect ratio, and is capped on wide devices.
- `lib/features/shop/presentation/shop_page.dart`: product grid selects 2, 3, or 4 columns based on the available cross-axis width.
- `lib/features/products/presentation/shop_page.dart`: product grid selects 2, 3, or 4 columns based on available width.
- Existing login layout already uses `SafeArea`, `LayoutBuilder`, a scroll view, keyboard inset padding, and a max-width constraint.

## Test locally

Use a recent Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`:

```bash
flutter clean
flutter pub get
dart format lib
flutter analyze
flutter test
flutter run
```

Test at minimum: a narrow phone (around 320–360 logical pixels wide), a typical phone, a large phone, landscape, and a tablet. Also test with the software keyboard open and with system text scaling increased.

## Scope / validation note

This update improves the shared logo and both product-grid implementations. Responsive design still needs device testing; fixed-size decorative elements and page-specific layouts may need further tuning based on analyzer results and real device screenshots. Flutter/Dart SDK was unavailable in the editing environment, so `flutter analyze`, tests, and device builds could not be run here. Native `android/` and `ios/` folders are not included in this source bundle.
