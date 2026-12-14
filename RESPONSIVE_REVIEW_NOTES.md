# SwagHub Portal source update

## Included changes
- Home quick actions now use the four supplied PNG assets.
- Quick-action artwork has its own `imageHeight` property. Changing it does not
  change title or subtitle font sizes.
- Quick-action grid adapts between 2, 3 and 4 columns based on available width.
- Grid item height accounts for larger layouts and accessibility text scaling.
- Removed the unused `lib/core/widgets/app_widgets.dart.tmp` temporary file.

## Where to tune the home artwork
`lib/features/home/presentation/home_page.dart`, inside `_QuickActionsGrid`:
- `imageHeight = 104.0` controls image height on phones.
- `imageHeight = 124.0` controls image height on wider layouts.

Text styling is independent in:
`lib/features/home/presentation/widgets/quick_action_tile.dart`
- Title: `fontSize: 13`
- Subtitle: `fontSize: 11`

## Asset declarations
The supplied upload contained `lib/` and `assets/`, but not `pubspec.yaml`,
platform folders, or test files. Add the four image paths to the existing
`flutter: assets:` section in your project's `pubspec.yaml` (see
`ASSET_DECLARATIONS.txt`). Do not replace your existing dependencies or
other asset declarations.

## Review / verification boundary
All supplied Dart source files were inspected for structure and common fixed
layout dimensions. This is a source-level review, not a complete build or
runtime test. Flutter and Dart SDK executables were not available in this
execution environment, and the uploaded archive did not contain the full
Flutter project. Device-specific responsiveness therefore still needs testing
on narrow phones, larger phones, tablets, landscape, and increased system text
size before release.
