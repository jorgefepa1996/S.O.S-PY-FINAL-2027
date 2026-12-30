import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sospy_police_response/police_api_client.dart';
import 'package:sospy_police_response/police_http_transport.dart';
import 'package:sospy_police_response/police_session.dart';

class FakeUser implements User {
  FakeUser(this.uid);

  @override
  final String uid;

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token-$uid';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeFirebaseAuth implements FirebaseAuth {
  FakeFirebaseAuth(this.currentUser);

  @override
  User? currentUser;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  Future<void> signOut() async { currentUser = null; }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Observa la solicitud entregada al transporte, sin red ni credenciales reales.
class RecordingRedirectClient extends http.BaseClient {
  RecordingRedirectClient(this.status, this.location);

  final int status;
  final String location;
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode('<html>Redirección</html>')),
      status,
      headers: {'location': location, 'content-type': 'text/html'},
      request: request,
    );
  }
}

void main() {
  late FakeFirebaseAuth auth;
  late PoliceSession session;

  setUp(() {
    auth = FakeFirebaseAuth(FakeUser('agent-1'));
    session = PoliceSession(auth: auth);
  });

  test('GET envía token Firebase y encabezados JSON al origen HTTPS', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), 'https://api.institucion.example/api/police/mobile/me');
      expect(request.headers['authorization'], 'Bearer token-agent-1');
      expect(request.headers['accept'], 'application/json');
      expect(request.headers['content-type'], 'application/json');
      return http.Response(jsonEncode({'unit': {'id': 7}}), 200);
    });
    final api = PoliceApiClient(
      baseUrl: 'HTTPS://API.INSTITUCION.EXAMPLE/',
      session: session,
      client: client,
    );

    expect(await api.request('get', '/api/police/mobile/me'), {
      'unit': {'id': 7},
    });
    api.close();
  });

  test('POST y PATCH serializan el cuerpo como JSON', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response('{}', 200);
    });
    final api = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: client,
    );

    await api.request('POST', '/api/police/mobile/device-token', body: {
      'fcmToken': 'test-token',
      'platform': 'android',
    });
    await api.request('PATCH', '/api/police/mobile/assignments/asg_12345678901234567890/status', body: {
      'status': 'en_route',
    });

    expect(requests.map((request) => request.method), ['POST', 'PATCH']);
    expect(jsonDecode(requests[0].body), {
      'fcmToken': 'test-token',
      'platform': 'android',
    });
    expect(jsonDecode(requests[1].body), {'status': 'en_route'});
    api.close();
  });

  test('rechaza métodos y rutas que no pertenecen al contrato permitido', () async {
    final api = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: MockClient((_) async => http.Response('{}', 200)),
    );

    expect(
      () => api.request('DELETE', '/api/police/mobile/me'),
      throwsArgumentError,
    );
    expect(
      () => api.request('GET', '//evil.example/path'),
      throwsArgumentError,
    );
    expect(
      () => api.request('GET', 'api/police/mobile/me'),
      throwsArgumentError,
    );
    api.close();
  });

  test('convierte respuestas HTTP de error en PoliceApiException', () async {
    final api = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: MockClient((_) async => http.Response(
        jsonEncode({'error': 'Transición no permitida'}),
        409,
      )),
    );

    await expectLater(
      api.request('PATCH', '/api/police/mobile/assignments/asg_12345678901234567890/status'),
      throwsA(
        isA<PoliceApiException>()
            .having((error) => error.status, 'status', 409)
            .having((error) => error.message, 'message', 'Transición no permitida'),
      ),
    );
    api.close();
  });

  test('rechaza JSON inválido y detecta cambio de agente durante la solicitud', () async {
    final invalidJsonApi = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: MockClient((_) async => http.Response('no-json', 200)),
    );
    await expectLater(
      invalidJsonApi.request('GET', '/api/police/mobile/me'),
      throwsFormatException,
    );
    invalidJsonApi.close();

    final identityApi = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: MockClient((_) async {
        auth.currentUser = FakeUser('agent-2');
        return http.Response('{}', 200);
      }),
    );
    await expectLater(
      identityApi.request('GET', '/api/police/mobile/me'),
      throwsStateError,
    );
    identityApi.close();
  });

  test('descarta respuesta anterior tras cerrar sesión y volver con el mismo UID', () async {
    final started = Completer<void>();
    final result = Completer<http.Response>();
    final api = PoliceApiClient(
      baseUrl: 'https://api.institucion.example',
      session: session,
      client: MockClient((_) {
        started.complete();
        return result.future;
      }),
    );
    final pending = api.request('GET', '/api/police/mobile/me');
    final expected = expectLater(pending, throwsStateError);
    await started.future;
    await PoliceSession(auth: auth).signOut();
    auth.currentUser = FakeUser('agent-1');
    result.complete(http.Response('{"old":true}', 200));
    await expected;
    api.close();
  });

  test('GET, POST y PATCH rechazan redirecciones antes de leer JSON', () async {
    for (final method in ['GET', 'POST', 'PATCH']) {
      for (final status in [301, 302, 303, 307, 308]) {
        for (final location in [
          'https://otro.example/recepcion',
          'https://api.institucion.example/otra-ruta',
          '/otra-ruta',
        ]) {
          final client = RecordingRedirectClient(status, location);
          final api = PoliceApiClient(
            baseUrl: 'https://api.institucion.example',
            session: session,
            client: client,
          );
          try {
            await expectLater(
              api.request(method, '/api/police/mobile/me', body: {'test': true}),
              throwsA(isA<PoliceApiException>()
                  .having((error) => error.status, 'status', status)
                  .having((error) => error.message, 'message',
                      'El servidor institucional devolvió una redirección no permitida.')),
            );
            expect(client.requests, hasLength(1));
            final request = client.requests.single;
            expect(request.method, method);
            expect(request.url.origin, 'https://api.institucion.example');
            expect(request.followRedirects, isFalse);
            expect(request.headers['authorization'], 'Bearer token-agent-1');
            expect((request as http.Request).body,
                method == 'GET' ? '' : '{"test":true}');
          } finally {
            api.close();
          }
        }
      }
    }
  });

  test('el transporte compartido de ubicación no sigue redirecciones', () async {
    final client = RecordingRedirectClient(307, 'https://otro.example/recepcion');
    try {
      final response = await sendPoliceJsonRequest(
        client,
        method: 'POST',
        uri: Uri.parse('https://api.institucion.example/api/police/mobile/location'),
        headers: {'Authorization': 'Bearer token-ficticio', 'Content-Type': 'application/json'},
        body: {'location': {'latitude': 0, 'longitude': 0}},
      );
      expect(response.statusCode, 307);
      expect(client.requests, hasLength(1));
      final request = client.requests.single as http.Request;
      expect(request.followRedirects, isFalse);
      expect(request.url.origin, 'https://api.institucion.example');
      expect(jsonDecode(request.body), {'location': {'latitude': 0, 'longitude': 0}});
    } finally {
      client.close();
    }
  });

  test('el cliente HTTP real no contacta el destino de un redirect local', () async {
    final destination = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = http.Client();
    var originRequests = 0;
    var destinationRequests = 0;
    destination.listen((request) async {
      destinationRequests++;
      await request.response.close();
    });
    origin.listen((request) async {
      originRequests++;
      request.response.statusCode = HttpStatus.found;
      request.response.headers.set(
        HttpHeaders.locationHeader,
        'http://127.0.0.1:${destination.port}/destino',
      );
      await request.response.close();
    });
    try {
      // HTTP de loopback solo para probar el transporte. PoliceApiClient
      // sigue exigiendo un origen HTTPS institucional en producción.
      final response = await sendPoliceJsonRequest(
        client,
        method: 'GET',
        uri: Uri.parse('http://127.0.0.1:${origin.port}/origen'),
        headers: const {'Authorization': 'Bearer token-sintetico'},
      ).timeout(const Duration(seconds: 5));
      expect(response.statusCode, HttpStatus.found);
      expect(originRequests, 1);
      expect(destinationRequests, 0);
    } finally {
      client.close();
      await origin.close(force: true);
      await destination.close(force: true);
    }
  });

  test('rechaza orígenes HTTP, rutas, credenciales y puertos alternativos', () {
    for (final origin in <String>[
      'http://api.institucion.example',
      'https://user:pass@api.institucion.example',
      'https://api.institucion.example:8443',
      'https://api.institucion.example/base',
      'https://api.institucion.example?target=other',
      'https://api.institucion.example#fragment',
    ]) {
      expect(
        () => PoliceApiClient(baseUrl: origin, session: session),
        throwsArgumentError,
        reason: origin,
      );
    }
  });
}
