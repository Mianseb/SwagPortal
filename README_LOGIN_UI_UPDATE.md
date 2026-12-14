# SwagHub Portal — supplied logo asset update

## What changed
- Replaced the hand-drawn wordmark and smile painter with the supplied high-resolution logo artwork.
- Cropped the artwork tightly around the logo and removed the solid navy background so it blends into the app's dark login background.
- Added `assets/branding/amazon_a_to_z_logo.png` and registered `assets/branding/` in `pubspec.yaml`.
- Updated `lib/core/widgets/brand_logo.dart` to display the image at a consistent aspect ratio with high-quality filtering.
- Existing login form and authentication code were not changed.

## Apply and verify
From the Flutter project root, run:

```bash
flutter clean
flutter pub get
dart format lib/core/widgets/brand_logo.dart
flutter analyze
flutter run
```

The Flutter SDK was not available in the build environment, so `flutter analyze` and a device build have not been run here. The ZIP includes `lib/`, `assets/`, `pubspec.yaml`, and this README; it does not replace native `android/` or `ios/` folders.
