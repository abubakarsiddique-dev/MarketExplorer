/// API configuration for MarketExplorer.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.144.13.77:8000',
  );
}
