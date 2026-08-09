import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thredz_application/main.dart'; // Tu import se queda igual

void main() {
  testWidgets('Thredz navigation smoke test', (WidgetTester tester) async {
    // 1. Construimos nuestra app con su nuevo nombre
    await tester.pumpWidget(const ThredzApp());

    // 2. Verificamos que al arrancar, estamos en la pestaña 0 (Armario)
    expect(find.text('👕 Mi Armario'), findsOneWidget);
    expect(find.text('💬 Comunidades'), findsNothing);

    // 3. Simulamos un toque (tap) en el botón de 'Feed' de la barra inferior
    await tester.tap(find.text('Feed'));
    await tester.pumpAndSettle(); // Esperamos a que termine la animación de cambio

    // 4. Verificamos que la pantalla ha cambiado correctamente a Comunidades
    expect(find.text('👕 Mi Armario'), findsNothing);
    expect(find.text('💬 Comunidades'), findsOneWidget);
  });
}