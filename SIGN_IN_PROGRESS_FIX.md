# Sign-in progress visibility fix

## Root cause
The supplied project uses a mock/local authentication repository. It can complete sign-in very quickly, so `AuthBloc` emitted `AuthLoading` and then `AuthAuthenticated` almost immediately. The login screen correctly listened for `AuthLoading`, but the branded animation could disappear before it was perceptible.

## Fix
- Keep `AuthLoading` active for at least 900 ms during a submitted sign-in.
- Apply the minimum visible duration to both success and failure outcomes.
- Keep the existing Amazon-inspired white/navy animated indicator inside the Sign in button.
- Keep the loading duration in `AuthBloc`, so the UI remains presentation-only and no widget-specific timers are introduced.
- No changes to other screens, navigation, app theme, or authentication repository behavior.

## Verify
Run `dart format .`, `flutter analyze`, `flutter test`, and test a valid and invalid sign-in on a device. Flutter/Dart are not installed in the packaging environment, so no build or analyzer result is claimed here.
