import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();
  });

  test('clears a previously saved simulation mode on startup', () async {
    SharedPreferences.setMockInitialValues({'is_simulation_mode': true});

    await storage.init();

    final preferences = await SharedPreferences.getInstance();
    expect(storage.isSimulationMode, isFalse);
    expect(preferences.getBool('is_simulation_mode'), isNull);
  });

  Map<String, dynamic> envelope(String id, String emergencyId, String type, {String ownerUid = 'citizen-uid'}) => {
        'messageId': id,
        'ownerUid': ownerUid,
        'type': type,
        'data': {'emergencyId': emergencyId},
        'createdAt': DateTime.utc(2026, 12, 20).toIso8601String(),
      };

  test('concurrent enqueues do not overwrite each other', () async {
    await Future.wait([
      storage.enqueueCriticalMessage(envelope('sos-1', 'EMG-1', 'emergency_activated')),
      storage.enqueueCriticalMessage(envelope('loc-1', 'EMG-1', 'location_update')),
    ]);

    final pending = await storage.getPendingCriticalMessages(ownerUid: 'citizen-uid');
    expect(pending.map((item) => item['messageId']).toSet(), {'sos-1', 'loc-1'});
  });

  test('ACK with a different emergencyId does not remove the pending message', () async {
    await storage.enqueueCriticalMessage(envelope('sos-2', 'EMG-2', 'emergency_activated'));

    await storage.acknowledgeCriticalMessage('sos-2', emergencyId: 'EMG-OTHER', ownerUid: 'citizen-uid');
    expect((await storage.getPendingCriticalMessages(ownerUid: 'citizen-uid')), hasLength(1));

    await storage.acknowledgeCriticalMessage('sos-2', emergencyId: 'EMG-2', ownerUid: 'citizen-uid');
    expect((await storage.getPendingCriticalMessages(ownerUid: 'citizen-uid')), isEmpty);
  });

  test('legacy outbox migrates only when the original UID is provable', () async {
    await storage.savePendingCriticalMessages([
      {
        'messageId': 'legacy-sos-a',
        'type': 'emergency_activated',
        'data': {
          'emergencyId': 'EMG-A',
          'userProfile': {'uid': 'uid-a'},
        },
      },
      {
        'messageId': 'legacy-location-a',
        'type': 'location_update',
        'data': {'emergencyId': 'EMG-A'},
      },
      {
        'messageId': 'legacy-sos-b',
        'type': 'emergency_activated',
        'data': {
          'emergencyId': 'EMG-B',
          'userProfile': {'uid': 'uid-b'},
        },
      },
      {
        'messageId': 'legacy-orphan',
        'type': 'emergency_activated',
        'data': {'emergencyId': 'EMG-ORPHAN'},
      },
    ]);

    await storage.migrateLegacyCriticalMessagesForUid('uid-a');

    expect(
      (await storage.getPendingCriticalMessages(ownerUid: 'uid-a'))
          .map((item) => item['messageId']).toSet(),
      {'legacy-sos-a', 'legacy-location-a'},
    );
    expect(
      (await storage.getPendingCriticalMessages()).map((item) => item['messageId']).toSet(),
      {'legacy-sos-b', 'legacy-orphan'},
    );
  });

  test('outbox is isolated by Firebase UID', () async {
    await storage.enqueueCriticalMessage(
      envelope('sos-user-a', 'EMG-A', 'emergency_activated', ownerUid: 'uid-a'),
    );
    await storage.enqueueCriticalMessage(
      envelope('sos-user-b', 'EMG-B', 'emergency_activated', ownerUid: 'uid-b'),
    );

    expect(
      (await storage.getPendingCriticalMessages(ownerUid: 'uid-a'))
          .map((item) => item['messageId']),
      ['sos-user-a'],
    );
    expect(
      (await storage.getPendingCriticalMessages(ownerUid: 'uid-b'))
          .map((item) => item['messageId']),
      ['sos-user-b'],
    );

    await storage.acknowledgeCriticalMessage(
      'sos-user-a',
      emergencyId: 'EMG-A',
      ownerUid: 'uid-b',
    );
    expect(
      (await storage.getPendingCriticalMessages(ownerUid: 'uid-a')),
      hasLength(1),
    );
  });

  test('logout cleanup preserves the same UID outbox for safe retry', () async {
    await storage.enqueueCriticalMessage(
      envelope('sos-pending', 'EMG-PENDING', 'emergency_activated', ownerUid: 'uid-owner'),
    );

    await storage.clearUserData();

    expect(
      (await storage.getPendingCriticalMessages(ownerUid: 'uid-owner'))
          .map((item) => item['messageId']),
      ['sos-pending'],
    );
    expect(
      await storage.getPendingCriticalMessages(ownerUid: 'uid-other'),
      isEmpty,
    );
  });

  test('re-enqueue updates latest location but preserves original SOS activation', () async {
    await storage.enqueueCriticalMessage(envelope('sos-3', 'EMG-3', 'emergency_activated'));
    await storage.enqueueCriticalMessage({
      ...envelope('sos-3', 'EMG-3', 'emergency_activated'),
      'createdAt': 'later',
    });
    await storage.enqueueCriticalMessage(envelope('loc-3', 'EMG-3', 'location_update'));
    await storage.enqueueCriticalMessage({
      ...envelope('loc-3', 'EMG-3', 'location_update'),
      'createdAt': 'newer-location',
    });

    final pending = await storage.getPendingCriticalMessages(ownerUid: 'citizen-uid');
    final sos = pending.singleWhere((item) => item['messageId'] == 'sos-3');
    final location = pending.singleWhere((item) => item['messageId'] == 'loc-3');
    expect(sos['createdAt'], isNot('later'));
    expect(location['createdAt'], 'newer-location');
  });
}
