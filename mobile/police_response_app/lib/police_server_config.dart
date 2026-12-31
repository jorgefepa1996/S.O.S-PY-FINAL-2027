/// Configuración fail-closed del servidor institucional.
///
/// Ambos valores se provisionan durante el build autorizado; nunca se solicitan
/// al agente ni se aceptan desde notificaciones o almacenamiento local.
class PoliceServerConfig {
  static const String _baseUrl = String.fromEnvironment('POLICE_API_BASE_URL');
  static const String _allowedHosts = String.fromEnvironment('POLICE_API_ALLOWED_HOSTS');

  static Uri? get configuredUri => validate(_baseUrl, _allowedHosts);

  static String? get baseUrl {
    final uri = configuredUri;
    if (uri == null) return null;
    return uri.origin;
  }

  /// Valida origen HTTPS y coincidencia exacta con la lista provisionada.
  /// Solo admite el origen raíz para evitar que rutas arbitrarias cambien el API.
  static Uri? validate(String rawUrl, String allowedHosts) {
    final raw = rawUrl.trim();
    final hosts = allowedHosts
        .split(',')
        .map((host) => host.trim().toLowerCase())
        .where((host) => host.isNotEmpty)
        .toSet();
    if (raw.isEmpty || hosts.isEmpty) return null;

    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.hasPort && uri.port != 443) ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.host.toLowerCase().endsWith('.')) {
      return null;
    }
    if (!hosts.contains(uri.host.toLowerCase())) return null;
    return Uri(scheme: 'https', host: uri.host.toLowerCase());
  }
}
