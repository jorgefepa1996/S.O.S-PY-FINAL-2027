import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_outbox.dart';

class MemoryOutboxStore implements PoliceOutboxStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  late MemoryOutboxStore store;
  late PoliceOutbox outbox;
  const serverA = 'https://api.orion.example';
  const serverB = 'https://api-backup.orion.example';

  setUp(() {
    store = MemoryOutboxStore();
    outbox = PoliceOutbox(store: store);
  });

  PoliceOutboxScope scope(String uid, [String server = serverA]) =>
      PoliceOutboxScope(uid: uid, serverOrigin: server);

  test('aisla acciones entre agentes que comparten el mismo dispositivo', () async {
    final agentA = scope('agent-A');
    final agentB = scope('agent-B');

    await outbox.enqueueAction(agentA, 'POST', '/api/police/mobile/assignments/asg_12345678901234567890/ack', {});
    await outbox.enqueueAction(agentB, 'POST', '/api/police/mobile/assignments/asg_abcdefghijabcdefghij/ack', {});

    expect(await outbox.pendingCount(agentA), 1);
    expect(await outbox.pendingCount(agentB), 1);

    final sentByA = <Map<String, dynamic>>[];
    await outbox.flush(agentA, (item) async {
      sentByA.add(item);
      return true;
    });

    expect(sentByA, hasLength(1));
    expect(sentByA.single['scopeUid'], 'agent-A');
    expect(await outbox.pendingCount(agentA), 0);
    expect(await outbox.pendingCount(agentB), 1);
  });

  test('aisla colas del mismo agente cuando cambia el servidor', () async {
    final production = scope('agent-A', serverA);
    final staging = scope('agent-A', serverB);

    await outbox.enqueueAction(production, 'POST', '/api/police/mobile/assignments/asg_12345678901234567890/ack', {});
    await outbox.enqueueAction(staging, 'POST', '/api/police/mobile/assignments/asg_abcdefghijabcdefghij/ack', {});

    expect(await outbox.pendingCount(production), 1);
    expect(await outbox.pendingCount(staging), 1);

    await outbox.clear(production);
    expect(await outbox.pendingCount(production), 0);
    expect(await outbox.pendingCount(staging), 1);
  });

  test('no lee ni reenvía la cola antigua sin ámbito de identidad', () async {
    store.values['sospy_police_outbox_v1'] =
        '[{"id":"legacy","kind":"action","method":"POST","path":"/old","body":{}}]';

    final sent = <Map<String, dynamic>>[];
    final result = await outbox.flush(scope('agent-A'), (item) async {
      sent.add(item);
      return true;
    });

    expect(sent, isEmpty);
    expect(result.sent, 0);
    expect(await outbox.pendingCount(scope('agent-A')), 0);
    expect(store.values, contains('sospy_police_outbox_v1'));
  });

  test('conserva FIFO y pendientes si el envío falla', () async {
    final agent = scope('agent-A');
    await outbox.enqueueAction(agent, 'POST', '/api/police/mobile/assignments/asg_12345678901234567890/ack', {});
    await outbox.enqueueAction(agent, 'POST', '/api/police/mobile/assignments/asg_abcdefghijabcdefghij/ack', {});

    final attempted = <String>[];
    final failed = await outbox.flush(agent, (item) async {
      attempted.add(item['path'] as String);
      throw Exception('sin conexión');
    });

    expect(attempted, ['/api/police/mobile/assignments/asg_12345678901234567890/ack']);
    expect(failed.pending, 2);

    final retried = <String>[];
    final success = await outbox.flush(agent, (item) async {
      retried.add(item['path'] as String);
      return true;
    });

    expect(retried, ['/api/police/mobile/assignments/asg_12345678901234567890/ack', '/api/police/mobile/assignments/asg_abcdefghijabcdefghij/ack']);
    expect(success.sent, 2);
    expect(success.pending, 0);
  });

  test('solo encola ACK y cambios de estado admitidos por el backend', () async {
    final agent = scope('agent-A');
    await outbox.enqueueAction(
      agent, 'POST', '/api/police/mobile/assignments/asg_12345678901234567890/ack', {},
    );
    await outbox.enqueueAction(
      agent, 'PATCH', '/api/police/mobile/assignments/asg_12345678901234567890/status',
      {'status': 'en_route'},
    );
    await outbox.enqueueAction(
      agent, 'PATCH', '/api/police/mobile/assignments/asg_12345678901234567890/status',
      {'status': 'on_scene'},
    );

    expect(await outbox.pendingCount(agent), 3);
  });

  test('rechaza métodos, rutas, segmentos y estados fuera del contrato', () async {
    final agent = scope('agent-A');
    final invalid = <List<dynamic>>[
      ['DELETE', '/api/police/mobile/assignments/asg_12345678901234567890/ack', <String, dynamic>{}],
      ['GET', '/api/police/mobile/assignments/asg_12345678901234567890/ack', <String, dynamic>{}],
      ['POST', '/api/police/mobile/assignments/1/other', <String, dynamic>{}],
      ['POST', '/api/police/mobile/assignments/asg_12345678901234567890/ack/extra', <String, dynamic>{}],
      ['POST', '/api/police/mobile/assignments/../ack', <String, dynamic>{}],
      ['PATCH', '/api/police/mobile/assignments/1/status', <String, dynamic>{'status': 'resolved'}],
      ['PATCH', '/api/police/mobile/assignments/1/status', <String, dynamic>{'status': 'completed'}],
      ['PATCH', '/api/police/mobile/assignments/1/status', <String, dynamic>{'status': 'on_scene', 'admin': true}],
    ];

    for (final operation in invalid) {
      await expectLater(
        outbox.enqueueAction(
          agent,
          operation[0] as String,
          operation[1] as String,
          operation[2] as Map<String, dynamic>,
        ),
        throwsArgumentError,
      );
    }
    expect(await outbox.pendingCount(agent), 0);
  });

  test('bloquea una operación no admitida ya persistida sin borrarla', () async {
    final agent = scope('agent-A');
    store.values[agent.storageKey] = jsonEncode([
      {
        'id': 'legacy-action',
        'kind': 'action',
        'scopeUid': agent.uid,
        'scopeServer': agent.serverOrigin,
        'method': 'PATCH',
        'path': '/api/police/mobile/assignments/1/status',
        'body': {'status': 'resolved'},
      }
    ]);

    await expectLater(
      outbox.flush(agent, (_) async => true),
      throwsStateError,
    );
    expect(store.values[agent.storageKey], contains('resolved'));
  });

  test('solo encola ubicaciones con el esquema y rangos aceptados por el backend', () async {
    final agent = scope('agent-A');
    final valid = <String, dynamic>{
      'location': {
        'latitude': -25.3,
        'longitude': -57.6,
        'accuracy': 12.5,
        'source': 'gps',
        'capturedAt': '2026-12-26T18:00:00.000Z',
      },
    };

    await outbox.enqueueLatestLocation(agent, valid);
    expect(await outbox.pendingCount(agent), 1);

    final invalid = <Map<String, dynamic>>[
      {'location': {'latitude': 91, 'longitude': 0, 'source': 'gps', 'capturedAt': '2026-12-26T18:00:00Z'}},
      {'location': {'latitude': 0, 'longitude': 181, 'source': 'gps', 'capturedAt': '2026-12-26T18:00:00Z'}},
      {'location': {'latitude': '0', 'longitude': 0, 'source': 'gps', 'capturedAt': '2026-12-26T18:00:00Z'}},
      {'location': {'latitude': 0, 'longitude': 0, 'accuracy': -1, 'source': 'gps', 'capturedAt': '2026-12-26T18:00:00Z'}},
      {'location': {'latitude': 0, 'longitude': 0, 'source': 'satellite', 'capturedAt': '2026-12-26T18:00:00Z'}},
      {'location': {'latitude': 0, 'longitude': 0, 'source': 'gps', 'capturedAt': 'invalid'}},
      {'location': {'latitude': 0, 'longitude': 0, 'source': 'gps', 'capturedAt': '2026-12-26T18:00:00Z', 'admin': true}},
      {'latitude': 0, 'longitude': 0},
    ];

    for (final body in invalid) {
      await expectLater(
        outbox.enqueueLatestLocation(agent, body),
        throwsArgumentError,
      );
    }
    expect(await outbox.pendingCount(agent), 1);
  });

  test('rechaza timestamps GPS más de cinco minutos en el futuro', () async {
    final agent = scope('agent-A');
    final futureTooFar = DateTime.now().toUtc().add(const Duration(minutes: 6));
    final futureWithinLimit = DateTime.now().toUtc().add(const Duration(minutes: 4));
    Map<String, dynamic> bodyFor(DateTime capturedAt) => {
      'location': {
        'latitude': -25.3,
        'longitude': -57.6,
        'source': 'gps',
        'capturedAt': capturedAt.toIso8601String(),
      },
    };

    await expectLater(
      outbox.enqueueLatestLocation(agent, bodyFor(futureTooFar)),
      throwsArgumentError,
    );
    await outbox.enqueueLatestLocation(agent, bodyFor(futureWithinLimit));
    expect(await outbox.pendingCount(agent), 1);
  });

  test('bloquea ubicación persistida fuera del contrato sin borrarla', () async {
    final agent = scope('agent-A');
    store.values[agent.storageKey] = jsonEncode([
      {
        'id': 'invalid-location',
        'kind': 'location',
        'scopeUid': agent.uid,
        'scopeServer': agent.serverOrigin,
        'method': 'POST',
        'path': '/api/police/mobile/location',
        'body': {'location': {'latitude': 120, 'longitude': 0}},
      }
    ]);

    await expectLater(
      outbox.flush(agent, (_) async => true),
      throwsStateError,
    );
    expect(store.values[agent.storageKey], contains('120'));
  });

  test('rechaza UID vacío y servidores que no sean origen HTTPS', () {
    expect(
      () => PoliceOutboxScope(uid: ' ', serverOrigin: serverA),
      throwsArgumentError,
    );
    expect(
      () => PoliceOutboxScope(uid: 'agent-A', serverOrigin: 'http://api.orion.example'),
      throwsArgumentError,
    );
    expect(
      () => PoliceOutboxScope(uid: 'agent-A', serverOrigin: '$serverA/untrusted-path'),
      throwsArgumentError,
    );
  });
}
