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

    await outbox.enqueueAction(agentA, 'POST', '/assignments/1/ack', {});
    await outbox.enqueueAction(agentB, 'POST', '/assignments/2/ack', {});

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

    await outbox.enqueueAction(production, 'POST', '/assignments/1/ack', {});
    await outbox.enqueueAction(staging, 'POST', '/assignments/2/ack', {});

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
    await outbox.enqueueAction(agent, 'POST', '/first', {});
    await outbox.enqueueAction(agent, 'POST', '/second', {});

    final attempted = <String>[];
    final failed = await outbox.flush(agent, (item) async {
      attempted.add(item['path'] as String);
      throw Exception('sin conexión');
    });

    expect(attempted, ['/first']);
    expect(failed.pending, 2);

    final retried = <String>[];
    final success = await outbox.flush(agent, (item) async {
      retried.add(item['path'] as String);
      return true;
    });

    expect(retried, ['/first', '/second']);
    expect(success.sent, 2);
    expect(success.pending, 0);
  });

  test('no despacha un registro manipulado con UID o servidor ajeno', () async {
    final agent = scope('agent-A');
    store.values[agent.storageKey] = '''
      [{"id":"forged","kind":"action","scopeUid":"agent-B",
        "scopeServer":"$serverA","method":"POST","path":"/forged",
        "body":{},"createdAt":"2026-12-26T00:00:00Z"}]
    ''';

    final sent = <Map<String, dynamic>>[];
    final result = await outbox.flush(agent, (item) async {
      sent.add(item);
      return true;
    });

    expect(sent, isEmpty);
    expect(result.sent, 0);
    expect(result.pending, 0);
  });

  test('normaliza el origen HTTPS y elimina la barra raíz', () {
    final normalized = PoliceOutboxScope(
      uid: 'agent-A',
      serverOrigin: 'https://API.ORION.EXAMPLE/',
    );
    expect(normalized.serverOrigin, 'https://api.orion.example');
  });

  test('genera claves de almacenamiento distintas para cada agente y servidor', () {
    expect(scope('agent-A').storageKey, isNot(scope('agent-B').storageKey));
    expect(scope('agent-A', serverA).storageKey,
        isNot(scope('agent-A', serverB).storageKey));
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
