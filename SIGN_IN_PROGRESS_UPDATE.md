# Sign-in progress indicator update

## What changed
- Added `AmazonProgressIndicator`, a small animated circular indicator with a white disc, navy progress arc, and a subtle navy smile-and-arrow mark.
- Connected it only to the Sign in button while `AuthBloc` is in `AuthLoading`.
- Extended `AppButton` with an optional `loadingIndicator` slot. Existing buttons retain their previous default circular progress indicator, so checkout and other screens are not visually changed.
- No authentication flow, navigation, theme, or other screen UI was changed.

## Verify locally
Run from the project root:

```bash
dart format .
flutter pub get
flutter analyze
flutter test
flutter run
```

Flutter/Dart SDKs were not available in the packaging environment, so a local analyzer or device build could not be run here.
