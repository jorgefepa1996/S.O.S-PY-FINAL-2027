import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_demo_auth_service.dart';
import 'package:sospy_police_response/police_demo_screens.dart';

class _MemoryPoliceDemoVault implements PoliceDemoVault {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    this.value = value;
  }

  @override
  Future<void> delete() async {
    value = null;
  }
}

void main() {
  testWidgets('recorre registro demo y estados de una asignación policial',
      (tester) async {
    final service = PoliceDemoAuthService(
      vault: _MemoryPoliceDemoVault(),
      saltFactory: () => 'widget-test-salt',
    );

    await tester.pumpWidget(
      MaterialApp(home: PoliceDemoAuthScreen(service: service)),
    );

    // Cambia explícitamente de ingreso a registro antes de completar el formulario.
    await tester.tap(find.text('Crear una cuenta policial ficticia'));
    await tester.pumpAndSettle();
    expect(find.text('Crear agente ficticio'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));

    await tester.enterText(find.byType(TextFormField).at(0), 'Agente Prueba');
    await tester.enterText(find.byType(TextFormField).at(1), 'DEMO-101');
    await tester.enterText(find.byType(TextFormField).at(2), 'agente101@demo.invalid');
    await tester.enterText(find.byType(TextFormField).at(3), 'clave123');
    // Cierra el teclado antes de desplazar y pulsar el botón de registro.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Crear cuenta ficticia'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Crear cuenta ficticia'));
    await tester.pumpAndSettle();

    expect(find.text('MODO DEMOSTRACIÓN · OFFLINE'), findsOneWidget);
    expect(find.textContaining('Agente Prueba'), findsOneWidget);
    expect(find.text('DEMO-101'), findsOneWidget);
    expect(find.text('Asignada · pendiente de aceptación'), findsOneWidget);

    await tester.tap(find.text('Aceptar asignación'));
    await tester.pumpAndSettle();
    expect(find.text('Aceptada'), findsOneWidget);

    await tester.tap(find.text('Marcar EN CAMINO'));
    await tester.pumpAndSettle();
    expect(find.text('En camino'), findsOneWidget);

    await tester.tap(find.text('Marcar EN ESCENA'));
    await tester.pumpAndSettle();
    expect(find.text('En escena'), findsOneWidget);
    expect(find.text('Secuencia demo completada'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Esta asignación y sus cambios de estado son ficticios'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining('Esta asignación y sus cambios de estado son ficticios'),
      findsOneWidget,
    );
  });
}
