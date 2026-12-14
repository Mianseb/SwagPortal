# SwagHub Portal — Home Screen UI Update

This update is scoped to the Home dashboard only.

## Updated files
- `lib/features/home/presentation/home_page.dart`
- `lib/features/home/presentation/widgets/balance_card.dart`
- `lib/features/home/presentation/widgets/quick_action_tile.dart`
- `lib/features/home/presentation/widgets/activity_tile.dart`
- `lib/features/home/presentation/widgets/rewards_promo_banner.dart` (new)
- `lib/features/home/presentation/widgets/home_bottom_nav.dart` (new)
- `lib/app/app_router.dart` (selects the new light bottom navigation only on `/home`; other routes keep the existing `AppBottomNav`)

## Design
- Light grey/white dashboard with orange rewards accents.
- Balance card with existing `PointsCubit` data.
- Rewards promotion banner composed of native Flutter widgets.
- Four home navigation tabs: Home, Shop, Orders, Profile. No Scan button on Home navigation.
- `Sessions` is displayed as `Logins`. The value still comes from the existing `PointsSuccess.sessions` field; it is not a newly implemented login-event counter.
- Other feature pages' Dart source was not modified.

## Validation
Flutter/Dart tooling was not available in this environment, so `dart format`, `flutter analyze`, tests, and device builds were not run. Validate these in the local Flutter SDK before release.
