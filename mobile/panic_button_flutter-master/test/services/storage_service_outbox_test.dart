import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();
  });

  Map<String, dynamic> envelope(String id, String emergencyId, String type) => {
        'messageId': id,
        'ownerUid': 'citizen-uid',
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
    expect((await storage.getPendingCriticalMessages()), hasLength(1));

    await storage.acknowledgeCriticalMessage('sos-2', emergencyId: 'EMG-2', ownerUid: 'citizen-uid');
    expect((await storage.getPendingCriticalMessages()), isEmpty);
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

    final pending = await storage.getPendingCriticalMessages();
    final sos = pending.singleWhere((item) => item['messageId'] == 'sos-3');
    final location = pending.singleWhere((item) => item['messageId'] == 'loc-3');
    expect(sos['createdAt'], isNot('later'));
    expect(location['createdAt'], 'newer-location');
  });
}
