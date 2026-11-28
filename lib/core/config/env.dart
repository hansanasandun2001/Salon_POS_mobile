/// App settings that come from `--dart-define` at run/build time.
/// Example: flutter run --dart-define=API_BASE_URL=https://example.com
class Env {
  const Env._();

  /// Backend base URL. No default on purpose: if it is missing we want to know.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// True when API_BASE_URL was given.
  static bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;
}
