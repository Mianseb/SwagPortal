# SwagHub Portal localization status

## Included source
- Complete `lib/` directory from the older clean baseline supplied for this task.
- The supplied `pubspec.yaml` copied unchanged (Flutter localization, intl, and generate enabled).
- Existing `LocaleCubit` persists the selected language and `AppTranslation` rebuilds widgets that call `context.tr(...)` when the locale changes.
- Existing language selector lists 24 languages.

## Important limitation
This source is NOT yet fully translated on every screen. The current `app_strings.dart` contains only a small shared vocabulary (about 26 translated keys per language). Several screens still contain hard-coded English labels and messages, and the rest of the UI falls back to English. The generated `AppLocalizations` class currently supports English only. Therefore, it would be inaccurate to describe this delivery as complete 24-language support.

## Files that still need localization work
At minimum, inspect and migrate all user-facing strings in:
- `features/cart/presentation/cart_page.dart`
- `features/checkout/presentation/checkout_page.dart` and `order_placed_page.dart`
- `features/orders/presentation/orders_page.dart`
- `features/transaction/presentation/transaction_page.dart`
- `features/scan/presentation/scan_page.dart`
- `features/home/presentation/home_page.dart` and its widgets
- `features/portal/presentation/portal_pages.dart` and `help_support_page.dart`
- `features/product/presentation/product_page.dart`
- `features/auth/presentation/` pages
- `core/widgets/` shared widgets

Dynamic content such as employee names, product names, site names, order IDs, dates, and point values should remain data, not be translated. Status labels and all user-facing action/error/empty-state messages should be translated.

## Build verification
Flutter/Dart SDK was not available in the execution environment, so `flutter pub get`, `dart format`, `flutter analyze`, tests, and a device build were not run. Run these in the project environment before using this source.
