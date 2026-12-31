import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/main.dart';

void main() {
  testWidgets('muestra las dos rutas sin inicializar Firebase', (tester) async {
    await tester.pumpWidget(const PoliceApp());
    expect(find.text('ENTRAR EN MODO DEMOSTRACIÓN'), findsOneWidget);
    expect(find.text('ACCESO INSTITUCIONAL'), findsOneWidget);
  });

  testWidgets('la ruta demo abre registro local sin pedir Firebase', (tester) async {
    await tester.pumpWidget(const PoliceApp());
    await tester.tap(find.text('ENTRAR EN MODO DEMOSTRACIÓN'));
    await tester.pumpAndSettle();
    expect(find.text('Crear una cuenta policial ficticia'), findsOneWidget);
    expect(find.textContaining('No es una identidad policial real'), findsOneWidget);
  });
}
