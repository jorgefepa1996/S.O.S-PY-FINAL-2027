import 'dart:convert';

import 'package:http/http.dart' as http;

/// Envía una solicitud JSON sin seguir redirecciones, incluso al mismo origen.
/// El llamador comprueba el origen autorizado y conserva sus reglas de sesión.
Future<http.Response> sendPoliceJsonRequest(
  http.Client client, {
  required String method,
  required Uri uri,
  required Map<String, String> headers,
  Map<String, dynamic>? body,
}) async {
  final request = http.Request(method, uri)
    ..followRedirects = false
    ..headers.addAll(headers);
  if (body != null) {
    request.body = jsonEncode(body);
  }
  final response = await client.send(request);
  return http.Response.fromStream(response);
}
