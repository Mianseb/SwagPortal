# SwagHub Portal — Home and Navigation Fix

## Scope
This update uses the latest uploaded `lib/`, `assets/`, and Android project sources as its baseline. It changes only the home dashboard, the shared bottom navigation, the quick-action tile layout, and the router tab index mapping needed by that navigation. Other feature screens and their business logic were left in place.

## Fixes
- Rebuilt the home dashboard with a light background, greeting, points balance, rewards promo card, two-column quick actions, and recent activity.
- Removed the Employee Scan quick action from Home.
- Replaced the five-item floating-scan bottom bar with four evenly spaced tabs: Home, Shop, Orders, Profile. The existing Scan route and Scan screen are retained but are no longer a global bottom-navigation tab.
- Updated the balance metric label from `Sessions` to `Logins`; the underlying field is still `summary.sessions`, so it is not real authentication-event tracking.
- Removed the unregistered Help route constant. Help & Support currently shows a message because a real support screen/route is not present in the supplied source.
- Replaced the old four-column quick-action Row with a bounded two-column Wrap to avoid the previous constrained-layout risk on phone widths.

## Verification limits
The uploaded package did not include an iOS directory or a current `pubspec.lock`. Flutter and Dart command-line tools are unavailable in this environment, so `dart format`, `flutter analyze`, `flutter test`, and device build could not be run. Run these commands in Android Studio after extracting and reviewing the changes.
