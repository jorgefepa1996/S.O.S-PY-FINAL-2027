import 'package:flutter/foundation.dart' show kDebugMode;

/// Permite enviar tokens Firebase únicamente al endpoint incluido en el build
/// autorizado. Un usuario no puede redirigir el token a un host arbitrario.
class DashboardEndpointPolicy {
  const DashboardEndpointPolicy({
    required this.primaryBaseUrl,
    this.fallbackBaseUrl = '',
    this.allowDebugLocalFallback = false,
  });

  static const configured = DashboardEndpointPolicy(
    primaryBaseUrl: String.fromEnvironment('SOSPY_API_BASE_URL'),
    fallbackBaseUrl: String.fromEnvironment('SOSPY_FALLBACK_API_BASE_URL'),
    allowDebugLocalFallback: kDebugMode,
  );

  final String primaryBaseUrl;
  final String fallbackBaseUrl;
  final bool allowDebugLocalFallback;

  bool isTrustedPrimary(String candidate) =>
      _matchesConfiguredHttps(candidate, primaryBaseUrl);

  bool isTrustedFallback(String candidate) {
    if (_matchesConfiguredHttps(candidate, fallbackBaseUrl)) return true;
    if (!allowDebugLocalFallback) return false;
    final uri = Uri.tryParse(candidate.trim());
    return uri != null &&
        uri.scheme == 'http' &&
        (uri.host == '10.0.2.2' || uri.host == 'localhost') &&
        uri.port == 3002 &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/') &&
        !uri.hasQuery &&
        !uri.hasFragment;
  }

  bool _matchesConfiguredHttps(String candidate, String configuredUrl) {
    final actual = Uri.tryParse(candidate.trim());
    final expected = Uri.tryParse(configuredUrl.trim());
    if (actual == null || expected == null) return false;
    if (actual.scheme != 'https' || expected.scheme != 'https') return false;
    if (actual.userInfo.isNotEmpty ||
        expected.userInfo.isNotEmpty ||
        actual.hasQuery ||
        expected.hasQuery ||
        actual.hasFragment ||
        expected.hasFragment) {
      return false;
    }
    if ((actual.path.isNotEmpty && actual.path != '/') ||
        (expected.path.isNotEmpty && expected.path != '/')) {
      return false;
    }
    return actual.host.toLowerCase() == expected.host.toLowerCase() &&
        actual.port == expected.port;
  }
}
