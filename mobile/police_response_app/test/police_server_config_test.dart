import 'package:flutter_test/flutter_test.dart';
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
}
