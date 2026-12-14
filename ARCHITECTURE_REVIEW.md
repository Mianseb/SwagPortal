# SwagHub Portal — focused architecture review

## Changes in this revision

- Extracted the login brand/welcome composition into `LoginBrandHeader`, leaving `LoginPage` responsible for form input and authentication-state rendering.
- Replaced the unexplained `SizedBox(height: compact ? 34 : 52)` spacing with named design tokens in `AppSpacing` that communicate intent and can be tuned centrally.
- Corrected `BrandLogo`: its previous `fontSize` argument was not used. The API now takes an explicit optional `width`, preserves the image aspect ratio, and clamps sizing to the available screen width.
- Extracted the accent divider and welcome rule into small private widgets inside the header component to keep the presentation code readable without creating project-wide abstractions for one-off elements.
- Removed the empty `app_widgets.dart.tmp` file.
- Kept the existing feature-first structure, BLoC/Cubit state management, repositories, domain models, and navigation rather than rewriting working parts without evidence.

## Important limitations

- This is a focused structural improvement, not a claim that every file has been fully audited or that the app is production-ready.
- Authentication and feature repositories still include mock/demo implementations. A real employee deployment requires an approved backend and authentication flow.
- Flutter/Dart tooling was not available in this environment, so `dart format`, `flutter analyze`, tests, and release builds could not be executed here.
- Review the complete Android/iOS project configuration and run the project checks locally before release.
