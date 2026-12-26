import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/permission_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('py.sospy.ciudadana/physical_buttons');
  final service = PermissionService();
  var nativeCalls = 0;

  setUp(() {
    nativeCalls = 0;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      nativeCalls++;
      if (call.method == 'isAccessibilityServiceEnabled') return true;
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('consulta el canal nativo correcto en Android', () async {
    expect(await service.isAccessibilityServiceEnabled(), isTrue);
    expect(nativeCalls, 1);
  });

  test('no intenta abrir configuración de accesibilidad en iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    expect(await service.isAccessibilityServiceEnabled(), isFalse);
    await service.requestAccessibilityPermission();
    expect(nativeCalls, 0);
  });
}
