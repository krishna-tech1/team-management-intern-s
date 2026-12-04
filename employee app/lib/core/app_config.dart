class AppConfig {
  /// Production backend REST API base URL (override via --dart-define=API_BASE_URL=...)
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://team-management-intern-s-one.vercel.app/api',
  );
}
