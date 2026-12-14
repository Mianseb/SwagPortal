SwagHub Portal update
=====================

This bundle contains the updated lib/, assets/, android/ and pubspec.yaml from the supplied project.

Changes in this update:
- Preserved the existing SwagHub navy/orange visual design.
- Added a Latest Swag Received expandable allocation section to Home using the existing points ledger.
- Added a dedicated Transactions screen with Reward Allocation and Purchase History filters.
- Connected the Home balance history, Recent Activity "See all", and Transactions quick action to the Transactions screen.
- Connected the Home notification bell to a Notifications screen.
- Connected Profile rows for Account Information, Notifications, Preferences, Help & Support, and About SwagHub.
- Added employee/account information and help FAQ content.
- Connected Operator Mode's associate lookup to Employee Scan and replaced empty tap handlers with explicit notices where live operator services are not integrated.
- Kept existing shop, product details, favourites, cart, checkout and orders implementation intact.

Important integration notes:
- The supplied project currently uses mock/local repositories. Authentication, catalogue, points, orders, push notifications, live inventory and operator pickup actions are not connected to a production backend.
- Notifications and preferences are informational UI only in this build; push delivery and persisted preference controls require backend/platform integration.
- Android Gradle cache folders and local.properties were intentionally excluded; Android Studio/Flutter will regenerate local build files.

Validation:
- Checked all Dart imports resolve within the supplied lib tree.
- Flutter/Dart SDK binaries are not available in this environment, so `flutter pub get`, `dart format`, `flutter analyze`, and Android build could not be run. Do not treat this bundle as analyzer/build-certified until those commands pass locally.


Updates in this revision (28 Oct 2026)
- Fixed Latest Swag Received ExpansionTile shape/padding so it does not draw internal horizontal divider lines.
- Corrected mock employee site to SNN5 - FC (Dublin, IE).
- Added mock username misamiua to the employee model and displayed it in Profile and Account Information.
- Added Help & Support report form with affected-area chips, multiline description, multi-image gallery selection, previews/removal, 10-image maximum, and 2 MB per-image validation.
- Added Access & onboarding guidance tab.
- Important: the supplied project has no support-report API. The form explicitly states that reports are prepared locally and are not sent. Connect an approved backend endpoint before treating this as live support submission.
- Added image_picker dependency. Flutter/Dart SDK was unavailable in this environment, so flutter pub get, flutter analyze, tests, and Android build were not executed.
