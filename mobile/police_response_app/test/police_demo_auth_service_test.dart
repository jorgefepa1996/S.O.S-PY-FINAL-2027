import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_demo_auth_service.dart';

class MemoryPoliceDemoVault implements PoliceDemoVault {
  String? value;
  @override Future<String?> read() async => value;
  @override Future<void> write(String value) async { this.value = value; }
  @override Future<void> delete() async { value = null; }
}

void main() {
  late MemoryPoliceDemoVault vault;
  late PoliceDemoAuthService service;
  setUp(() {
    vault = MemoryPoliceDemoVault();
    service = PoliceDemoAuthService(vault: vault, saltFactory: () => 'test-salt');
  });

  test('registra cuenta ficticia y crea sesión local', () async {
    final account = await service.register(name: 'Agente Prueba', badgeCode: 'demo-001',
      email: 'AGENTE@DEMO.INVALID', password: 'clave123');
    expect(account.badgeCode, 'DEMO-001');
    expect(account.email, 'agente@demo.invalid');
    expect(await service.restoreSession(), isNotNull);
  });

  test('rechaza identificadores que podrían confundirse con reales', () async {
    await expectLater(service.register(name: 'Agente Prueba', badgeCode: 'PN-001',
      email: 'agente@policia.gov.py', password: 'clave123'), throwsArgumentError);
    expect(vault.value, isNull);
  });

  test('inicia sesión por código ficticio o correo local', () async {
    await service.register(name: 'Agente Prueba', badgeCode: 'DEMO-001',
      email: 'agente@demo.invalid', password: 'clave123');
    await service.signOut();
    expect((await service.signIn(identifier: 'DEMO-001', password: 'clave123')).name, 'Agente Prueba');
    await service.signOut();
    expect((await service.signIn(identifier: 'agente@demo.invalid', password: 'clave123')).badgeCode, 'DEMO-001');
  });

  test('rechaza contraseña incorrecta y conserva sesión cerrada', () async {
    await service.register(name: 'Agente Prueba', badgeCode: 'DEMO-001',
      email: 'agente@demo.invalid', password: 'clave123');
    await service.signOut();
    await expectLater(service.signIn(identifier: 'DEMO-001', password: 'incorrecta'), throwsStateError);
    expect(await service.restoreSession(), isNull);
  });

  test('logout conserva cuenta y elimina el estado autenticado', () async {
    await service.register(name: 'Agente Prueba', badgeCode: 'DEMO-001',
      email: 'agente@demo.invalid', password: 'clave123');
    await service.signOut();
    expect(await service.restoreSession(), isNull);
    expect((await service.signIn(identifier: 'DEMO-001', password: 'clave123')).name, 'Agente Prueba');
  });

  test('no almacena la contraseña en texto claro', () async {
    await service.register(name: 'Agente Prueba', badgeCode: 'DEMO-001',
      email: 'agente@demo.invalid', password: 'clave123');
    expect(vault.value, isNot(contains('clave123')));
    expect(vault.value, contains('passwordDigest'));
  });
}
