# Amazon Swag launcher icon

The Android launcher icon now uses `assets/amazon_swag.png`.

- App display name: **Amazon Swag**
- Adaptive icon background: **#071A33** (deep navy)
- Adaptive icon foreground: `assets/amazon_swag.png`
- Android launcher density PNGs and Android 8+ adaptive icon resources are included.
- `flutter_launcher_icons` is configured in `pubspec.yaml` so the icons can be regenerated from the source asset.

To regenerate after replacing the source artwork:

```bash
flutter pub get
dart run flutter_launcher_icons
```

Then rebuild/reinstall the app. If the old icon remains cached by the launcher, uninstall the old app and install the new build.
