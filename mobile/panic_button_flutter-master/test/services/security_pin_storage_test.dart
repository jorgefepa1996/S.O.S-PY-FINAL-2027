import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Security PIN storage', () {
    late StorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
    });

    test('does not provide a default or accept a legacy four-digit PIN', () async {
      expect(storage.securityCode, isEmpty);
      await SharedPreferences.getInstance().then(
        (prefs) => prefs.setString('security_code', '1234'),
      );
      expect(storage.securityCode, isEmpty);
    });

    test('accepts only six-digit PINs', () async {
      await expectLater(storage.saveSecurityCode('1234'), throwsArgumentError);
      await expectLater(storage.saveSecurityCode('12A456'), throwsArgumentError);
      await storage.saveSecurityCode('583104');
      expect(storage.securityCode, '583104');
    });
  });
}
