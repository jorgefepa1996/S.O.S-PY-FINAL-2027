import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  test('persiste la emergencia cuya recepción confirmó el servidor', () async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();

    await storage.markEmergencyDeliveryConfirmed('EMG-ACK-42');

    expect(storage.confirmedEmergencyId, 'EMG-ACK-42');
  });

  test('ignora identificadores vacíos al guardar una confirmación', () async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();

    await storage.markEmergencyDeliveryConfirmed('  ');

    expect(storage.confirmedEmergencyId, isNull);
  });
}
