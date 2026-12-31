import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/demo_citizen_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  DemoCitizenAuthService createService() => DemoCitizenAuthService();

  const account = {
    'ci': '1234567',
    'fullName': 'Ciudadano Demo',
    'email': 'demo@example.com',
    'phone': '0981000000',
    'emergencyName': 'Contacto Demo',
    'emergencyPhone': '0982000000',
    'password': 'demo123456',
  };

  Future<Map<String, dynamic>> register(DemoCitizenAuthService service) =>
      service.register(
        ci: account['ci']!,
        fullName: account['fullName']!,
        email: account['email']!,
        phone: account['phone']!,
        emergencyName: account['emergencyName']!,
        emergencyPhone: account['emergencyPhone']!,
        password: account['password']!,
      );

  test('crea cuenta ficticia y conserva sesión y perfil al reconstruir servicio', () async {
    final firstService = createService();
    final profile = await register(firstService);

    expect(profile['demo'], isTrue);
    expect(profile['dni'], '1234567');
    expect(profile['email'], 'demo@example.com');
    expect(profile.containsKey('password'), isFalse);

    final restoredService = createService();
    final restored = await restoredService.currentProfile();
    expect(restored?['uid'], profile['uid']);
    expect(restored?['fullName'], 'Ciudadano Demo');
  });

  test('permite iniciar sesión con CI o correo', () async {
    final service = createService();
    await register(service);
    await service.signOut();

    final byCi = await service.login(identifier: '1.234.567', password: 'demo123456');
    expect(byCi['dni'], '1234567');

    await service.signOut();
    final byEmail = await service.login(
      identifier: ' DEMO@EXAMPLE.COM ',
      password: 'demo123456',
    );
    expect(byEmail['email'], 'demo@example.com');
  });

  test('rechaza CI o correo duplicados', () async {
    final service = createService();
    await register(service);
    await service.signOut();

    await expectLater(
      register(service),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        'demo-account-already-in-use',
      )),
    );
  });

  test('rechaza contraseña incorrecta y no crea sesión', () async {
    final service = createService();
    await register(service);
    await service.signOut();

    await expectLater(
      service.login(identifier: '1234567', password: 'incorrecta'),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        'demo-wrong-password',
      )),
    );
    expect(await service.currentProfile(), isNull);
  });

  test('no persiste la contraseña en texto plano', () async {
    final service = createService();
    await register(service);
    final preferences = await SharedPreferences.getInstance();
    final serialized = preferences.getString('sospy_demo_citizen_accounts_v1')!;
    expect(serialized.contains('demo123456'), isFalse);
    expect(serialized.contains('passwordHash'), isTrue);
  });

  test('restablece contraseña demo con CI y correo coincidentes', () async {
    final service = createService();
    await register(service);

    await service.resetPassword(
      ci: '1.234.567',
      email: ' DEMO@EXAMPLE.COM ',
      newPassword: 'nuevaClave789',
    );

    expect(await service.currentProfile(), isNull);
    final profile = await service.login(
      identifier: '1234567',
      password: 'nuevaClave789',
    );
    expect(profile['dni'], '1234567');
  });

  test('rechaza recuperación demo si CI y correo no coinciden', () async {
    final service = createService();
    await register(service);

    await expectLater(
      service.resetPassword(
        ci: '1234567',
        email: 'otra@example.com',
        newPassword: 'nuevaClave789',
      ),
      throwsA(isA<StateError>().having(
        (error) => error.message,
        'message',
        'demo-recovery-account-not-found',
      )),
    );
    // Una recuperación rechazada no debe modificar la contraseña vigente.
    await service.signOut();
    final originalPasswordProfile = await service.login(
      identifier: '1234567',
      password: 'demo123456',
    );
    expect(originalPasswordProfile['dni'], '1234567');

    await service.signOut();
    await expectLater(
      service.login(identifier: '1234567', password: 'nuevaClave789'),
      throwsA(isA<StateError>()),
    );
  });
}
