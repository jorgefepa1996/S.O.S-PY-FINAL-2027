import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';
import 'package:sospy_police_response/police_server_config.dart';

void main() {
  group('PoliceServerConfig.validate', () {
    const allowlist = 'api.institucion.example, auth.institucion.example';

    test('acepta únicamente un host HTTPS incluido exactamente en allowlist', () {
      final uri = PoliceServerConfig.validate(
        'https://API.INSTITUCION.EXAMPLE/',
        allowlist,
      );
      expect(uri?.origin, 'https://api.institucion.example');
    });

    test('rechaza configuración ausente', () {
      expect(PoliceServerConfig.validate('', allowlist), isNull);
      expect(PoliceServerConfig.validate('https://api.institucion.example', ''), isNull);
    });

    test('rechaza HTTP y hosts no autorizados', () {
      expect(PoliceServerConfig.validate('http://api.institucion.example', allowlist), isNull);
      expect(PoliceServerConfig.validate('https://evil.example', allowlist), isNull);
      expect(PoliceServerConfig.validate('https://api.institucion.example.evil.example', allowlist), isNull);
    });

    test('rechaza credenciales, puertos alternativos, rutas, query y fragmentos', () {
      for (final value in <String>[
        'https://user:pass@api.institucion.example',
        'https://api.institucion.example:8443',
        'https://api.institucion.example/otro',
        'https://api.institucion.example?destino=otro',
        'https://api.institucion.example#fragmento',
      ]) {
        expect(PoliceServerConfig.validate(value, allowlist), isNull, reason: value);
      }
    });
  });

  testWidgets('muestra una pantalla segura cuando falta Firebase institucional', (tester) async {
    await tester.pumpWidget(const PoliceApp(
      startupError: 'Firebase institucional no está configurado.',
    ));

    expect(find.text('Configuración institucional pendiente'), findsOneWidget);
    expect(find.textContaining('El acceso institucional permanece bloqueado'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
