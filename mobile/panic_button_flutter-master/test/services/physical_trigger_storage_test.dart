import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();
  });

  test('consume una activación de volumen reciente una sola vez', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      'pending_physical_trigger': 'volume_up_down_chord',
      'pending_physical_trigger_at': now,
    });
    await storage.reload();

    expect(await storage.consumePendingPhysicalTrigger(), 'volume_up_down_chord');
    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });

  test('descarta y limpia un gatillo vencido', () async {
    final old = DateTime.now().subtract(const Duration(minutes: 2)).millisecondsSinceEpoch;
    SharedPreferences.setMockInitialValues({
      'pending_physical_trigger': 'android_widget',
      'pending_physical_trigger_at': old,
    });
    await storage.reload();

    expect(await storage.consumePendingPhysicalTrigger(), isNull);
    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });

  test('rechaza gatillos no reconocidos', () async {
    SharedPreferences.setMockInitialValues({
      'pending_physical_trigger': 'arbitrary_action',
      'pending_physical_trigger_at': DateTime.now().millisecondsSinceEpoch,
    });
    await storage.reload();

    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });
}
