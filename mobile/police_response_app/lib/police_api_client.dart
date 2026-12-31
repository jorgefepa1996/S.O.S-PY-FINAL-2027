import 'dart:convert';

import 'police_http_transport.dart';
import 'police_session.dart';
import 'package:http/http.dart' as http;

/// Cliente REST autenticado de la aplicación policial.
///
/// Centraliza la construcción de URLs, la obtención del Firebase ID token,
/// los encabezados y el tratamiento uniforme de respuestas HTTP.
class PoliceApiException implements Exception {
  final int status;
  final String message;

  const PoliceApiException(this.status, this.message);

  @override
  String toString() => message;
}

class PoliceApiClient {
  PoliceApiClient({
    required String baseUrl,
    required PoliceSession session,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  })  : _baseUri = _normalizeOrigin(baseUrl),
        _session = session,
        _client = client ?? http.Client();

  final Uri _baseUri;
  final PoliceSession _session;
  final http.Client _client;
  final Duration timeout;

  static Uri _normalizeOrigin(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.hasPort && uri.port != 443) ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError.value(value, 'baseUrl', 'Se requiere un origen HTTPS institucional válido.');
    }
    return Uri(scheme: 'https', host: uri.host.toLowerCase());
  }

  Uri _endpoint(String path) {
    if (!path.startsWith('/') || path.startsWith('//')) {
      throw ArgumentError.value(path, 'path', 'La ruta API debe ser absoluta dentro del servidor institucional.');
    }
    final endpoint = _baseUri.resolve(path);
    if (endpoint.origin != _baseUri.origin) {
      throw ArgumentError.value(path, 'path', 'La ruta no puede cambiar el servidor institucional.');
    }
    return endpoint;
  }

  Future<Map<String, String>> _headers() async {
    final requestUid = _session.requireUid();
    final token = await _session.requireIdToken(forceRefresh: true);
    if (_session.currentUser?.uid != requestUid) {
      throw StateError('La identidad del agente cambió antes de enviar la solicitud.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final normalizedMethod = method.toUpperCase();
    if (!const {'GET', 'POST', 'PATCH'}.contains(normalizedMethod)) {
      throw ArgumentError.value(method, 'method', 'Método HTTP no admitido por el cliente policial.');
    }

    final requestUid = _session.requireUid();
    final headers = await _headers();
    if (_session.currentUser?.uid != requestUid) {
      throw StateError('La identidad del agente cambió antes de enviar la solicitud.');
    }
    final uri = _endpoint(path);
    final response = await sendPoliceJsonRequest(
      _client,
      method: normalizedMethod,
      uri: uri,
      headers: headers,
      body: normalizedMethod == 'GET' ? null : (body ?? const {}),
    ).timeout(timeout);

    if (_session.currentUser?.uid != requestUid) {
      throw StateError('La identidad del agente cambió mientras se procesaba la solicitud.');
    }
    // Las rutas autorizadas deben contestar directamente. No revelar el
    // destino de una redirección ni interpretar su cuerpo como éxito.
    if (response.statusCode >= 300 && response.statusCode < 400) {
      throw PoliceApiException(
        response.statusCode,
        'El servidor institucional devolvió una redirección no permitida.',
      );
    }

    dynamic data;
    if (response.body.isEmpty) {
      data = <String, dynamic>{};
    } else {
      try {
        data = jsonDecode(response.body);
      } on FormatException {
        throw const FormatException('El servidor policial devolvió una respuesta JSON inválida.');
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map
          ? data['error']?.toString()
          : null;
      throw PoliceApiException(
        response.statusCode,
        message == null || message.isEmpty
            ? 'Error HTTP ${response.statusCode}'
            : message,
      );
    }
    return data;
  }

  void close() => _client.close();
}
