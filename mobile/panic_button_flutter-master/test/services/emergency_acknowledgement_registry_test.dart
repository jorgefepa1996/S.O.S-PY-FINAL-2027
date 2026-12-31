import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/emergency_acknowledgement_registry.dart';

void main() {
  late EmergencyAcknowledgementRegistry registry;

  setUp(() {
    registry = EmergencyAcknowledgementRegistry();
  });

  test('solo confirma cuando coinciden messageId y emergencyId', () async {
    final sent = Completer<void>();
    final result = registry.waitForAck(
      messageId: 'emergency_activated_EMG-1',
      emergencyId: 'EMG-1',
      timeout: const Duration(seconds: 1),
      send: () async => sent.complete(),
    );
    await sent.future;

    expect(registry.complete('emergency_activated_EMG-1', 'EMG-OTHER', accepted: true), isFalse);
    expect(registry.complete('emergency_activated_OTHER', 'EMG-1', accepted: true), isFalse);
    expect(registry.complete('emergency_activated_EMG-1', 'EMG-1', accepted: true), isTrue);
    expect(await result, isTrue);
  });

  test('un rechazo del servidor finaliza como no confirmado', () async {
    final sending = Completer<void>();
    final result = registry.waitForAck(
      messageId: 'emergency_activated_EMG-2',
      emergencyId: 'EMG-2',
      timeout: const Duration(seconds: 1),
      send: () async => sending.complete(),
    );
    await sending.future;

    expect(registry.complete('emergency_activated_EMG-2', 'EMG-2', accepted: false), isTrue);
    expect(await result, isFalse);
  });

  test('timeout devuelve false y no depende de un ACK tardío', () async {
    final result = await registry.waitForAck(
      messageId: 'emergency_activated_EMG-3',
      emergencyId: 'EMG-3',
      timeout: const Duration(milliseconds: 1),
      send: () async {},
    );

    expect(result, isFalse);
    expect(registry.complete('emergency_activated_EMG-3', 'EMG-3', accepted: true), isFalse);
  });
}
