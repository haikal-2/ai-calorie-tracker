class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String _privacyOverride = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  static const String _termsOverride = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: '',
  );

  static const String _deleteAccountOverride = String.fromEnvironment(
    'DELETE_ACCOUNT_URL',
    defaultValue: '',
  );

  static String get normalizedBaseUrl {
    final trimmed = apiBaseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static bool get isBackendConfigured =>
      normalizedBaseUrl.startsWith('https://');

  static String get privacyPolicyUrl => _privacyOverride.isNotEmpty
      ? _privacyOverride
      : (isBackendConfigured ? '$normalizedBaseUrl/privacy-policy' : '');

  static String get termsUrl => _termsOverride.isNotEmpty
      ? _termsOverride
      : (isBackendConfigured ? '$normalizedBaseUrl/terms' : '');

  static String get deleteAccountUrl => _deleteAccountOverride.isNotEmpty
      ? _deleteAccountOverride
      : (isBackendConfigured ? '$normalizedBaseUrl/delete-account' : '');
}
