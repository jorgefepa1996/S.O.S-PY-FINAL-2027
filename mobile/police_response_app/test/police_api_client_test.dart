import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sospy_police_response/police_api_client.dart';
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
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
