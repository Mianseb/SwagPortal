# SwagHub Portal – Home and navigation update

## Changes
- Restored the shared dark navy bottom navigation with the original orange selected state.
- Four evenly spaced destinations: Home, Shop, Orders, Profile.
- Removed the floating Scan control from bottom navigation; the existing scan route/page is retained but is not a tab.
- Removed Employee Scan from Home quick actions.
- Replaced the four-across quick action row with a responsive two-column layout.
- Preserved the existing brand colour definitions and other feature-screen source files.
- Renamed the points summary field from sessions to logins. The count is still demo data (9) until real login events are recorded.
- Kept Home inside a scrollable sliver layout and gave its scaffold the existing navy background.

## Local verification required
Flutter/Dart were not available in the editing environment. Run these commands in Android Studio before release:

```bash
dart format .
flutter pub get
flutter analyze
flutter test
flutter run
```

The archive has been structurally checked, but a successful device build is not claimed.
