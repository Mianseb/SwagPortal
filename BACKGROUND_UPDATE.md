# SwagHub Portal background update

The login screen background has been refined in `lib/features/auth/presentation/login_page.dart`.

- Uses a dark navy gradient with restrained blue and amber ambient glows.
- Draws subtle curved light ribbons with `CustomPainter`; no full-screen screenshot or rasterized UI is used as the background.
- Keeps the existing login widgets, form validation, BLoC authentication flow, layout behavior, and branding intact.
- The decorative painter is excluded from accessibility semantics.

The source snapshot does not include the Android/iOS platform directories, and Flutter/Dart tooling was not available in this environment. Run `dart format .`, `flutter pub get`, `flutter analyze`, and `flutter test` in the complete project before building.
