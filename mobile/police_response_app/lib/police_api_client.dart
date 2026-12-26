import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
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
    FirebaseAuth? auth,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  })  : _baseUri = _normalizeOrigin(baseUrl),
        _auth = auth ?? FirebaseAuth.instance,
        _client = client ?? http.Client();

  final Uri _baseUri;
  final FirebaseAuth _auth;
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
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No hay un agente autenticado para realizar la solicitud.');
    }
    final token = await user.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw StateError('Firebase no entregó un token de identidad válido.');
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

    final headers = await _headers();
    final uri = _endpoint(path);
    late final http.Response response;
    switch (normalizedMethod) {
      case 'POST':
        response = await _client
            .post(uri, headers: headers, body: jsonEncode(body ?? const {}))
            .timeout(timeout);
        break;
      case 'PATCH':
        response = await _client
            .patch(uri, headers: headers, body: jsonEncode(body ?? const {}))
            .timeout(timeout);
        break;
      default:
        response = await _client.get(uri, headers: headers).timeout(timeout);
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
