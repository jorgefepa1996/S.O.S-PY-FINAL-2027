import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  Future<void> seed(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    await storage.init();
  }

  test('consume una activación de volumen reciente una sola vez', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await seed({
      'pending_physical_trigger': 'volume_up_down_chord',
      'pending_physical_trigger_at': now,
    });

    expect(await storage.consumePendingPhysicalTrigger(), 'volume_up_down_chord');
    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });

  test('descarta y limpia un gatillo vencido', () async {
    final old = DateTime.now().subtract(const Duration(minutes: 2)).millisecondsSinceEpoch;
    await seed({
      'pending_physical_trigger': 'android_widget',
      'pending_physical_trigger_at': old,
    });

    expect(await storage.consumePendingPhysicalTrigger(), isNull);
    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });

  test('rechaza gatillos no reconocidos', () async {
    await seed({
      'pending_physical_trigger': 'arbitrary_action',
      'pending_physical_trigger_at': DateTime.now().millisecondsSinceEpoch,
    });

    expect(await storage.consumePendingPhysicalTrigger(), isNull);
  });
}
