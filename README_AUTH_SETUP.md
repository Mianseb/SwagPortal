# SwagHub Portal — local authentication and future API structure

## Current mode: local development authentication

The app currently uses `MockAuthRepository`. Login does not call ReqRes or any
remote server. A syntactically valid email address and a non-empty password
create a local development session using the existing demo employee profile.
This is deliberately a UI/workflow placeholder, not secure authentication and
not verification of an Amazon employee account.

## API code retained for later

The reusable transport foundation remains under `lib/core/network/`:

- `api_config.dart`: central API base URL and timeouts.
- `api_client.dart`: reusable GET, POST, PUT, PATCH and DELETE methods, JSON
  handling, timeouts and common HTTP/network error mapping.
- `api_exception.dart`: shared transport exception type.
- `connectivity_service.dart`: connectivity abstraction.

No feature currently calls `ApiClient`. There is no ReqRes URL, endpoint,
API key, ReqRes data source or ReqRes repository in the active project.

When an authorised backend becomes available:

1. Set `API_BASE_URL` at build time, for example with
   `--dart-define=API_BASE_URL=https://your-authorised-api.example`.
2. Create feature-specific remote data sources that use the shared `ApiClient`.
3. Implement a remote `AuthRepository` behind the existing `AuthRepository`
   interface.
4. Register that repository in `lib/app/service_locator.dart` instead of
   `MockAuthRepository`.
5. Keep credentials and provider secrets on a trusted backend; never embed
   privileged API keys in a released mobile app.

## Run locally

```bash
flutter pub get
dart format lib
flutter analyze
flutter test
flutter run
```

The project has not been build-verified in this environment because the Flutter
and Dart SDKs are unavailable here.
