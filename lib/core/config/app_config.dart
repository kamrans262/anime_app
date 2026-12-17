enum AppEnvironment { development, staging, production }

final class AppConfig {
  AppConfig({required this.environment, required String baseUrl})
    : apiBaseUrl = _validate(environment, baseUrl);

  static const appName = 'Donghua4All';
  static const productionApi =
      'https://lively-azure-snail-57.hostingersite.com/api/v1';

  final AppEnvironment environment;
  final Uri apiBaseUrl;

  factory AppConfig.fromDefines() {
    const name = String.fromEnvironment('APP_ENV', defaultValue: 'production');
    const url = String.fromEnvironment('API_BASE_URL');
    final environment = AppEnvironment.values.byName(name);
    if (environment != AppEnvironment.production && url.isEmpty) {
      throw const FormatException(
        'API_BASE_URL is required for non-production.',
      );
    }
    return AppConfig(
      environment: environment,
      baseUrl: url.isEmpty ? productionApi : url,
    );
  }

  static Uri _validate(AppEnvironment environment, String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'https' &&
            !(environment == AppEnvironment.development &&
                uri.scheme == 'http'))) {
      throw const FormatException('Invalid API base URL.');
    }
    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    if (!path.endsWith('/api/v1')) {
      throw const FormatException('API base URL must end in /api/v1.');
    }
    return uri.replace(path: '$path/');
  }
}
