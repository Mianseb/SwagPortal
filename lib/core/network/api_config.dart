/// Central configuration for future remote API integrations.
///
/// Keep provider-specific URLs and endpoint paths out of UI and domain code.
/// Set API_BASE_URL at build time when an authorised backend is available.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration requestTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
