import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pantallaMovil(WidgetTester t) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> pulsar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
}

void main() {
  testWidgets('P1 → P2: el código erróneo muestra el error y conserva el texto', (t) async {
    await pantallaMovil(t);
    await t.pumpWidget(CartaClaraApp());
    await t.enterText(find.byType(TextField), '12');
    await pulsar(t, find.text('Continuar'));
    await t.pump();
    expect(find.textContaining('Error: El código debe tener 4 cifras'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await t.enterText(find.byType(TextField), '4821');
    await pulsar(t, find.text('Continuar'));
    await t.pump();
    await pulsar(t, find.text('Sí, ver la carta'));
    await t.pumpAndSettle();
    expect(find.text('Carta'), findsOneWidget);
  });

  testWidgets('R1: filtrar por alérgenos y volver a la carta', (t) async {
    await pantallaMovil(t);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await pulsar(t, find.textContaining('¿Tienes alguna alergia?'));
    await t.pumpAndSettle();
    await pulsar(t, find.text('Gluten'));
    await t.pump();
    await pulsar(t, find.textContaining('Mostrar'));
    await t.pumpAndSettle();
    expect(find.textContaining('Mostrando'), findsOneWidget);
  });

  testWidgets('R2: el punto obligatorio muestra un error con texto', (t) async {
    await pantallaMovil(t);
    final s = mesaDePrueba();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await pulsar(t, find.text('Entrecot de ternera'));
    await t.pumpAndSettle();
    await pulsar(t, find.textContaining('Añadir al pedido'));
    await t.pump();
    expect(find.textContaining('Error: falta elegir el punto'), findsOneWidget);
    await pulsar(t, find.text('Al punto'));
    await t.pump();
    await pulsar(t, find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    expect(s.platosSinEnviar, 1);
  });

  testWidgets('R3: pedir la cuenta sin pedidos enviados no registra solicitud', (t) async {
    await pantallaMovil(t);
    final s = mesaDePrueba(conPedido: true);
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await pulsar(t, find.text('Pedir la cuenta'));
    await t.pumpAndSettle();
    expect(s.cuentaPedida, isNull);
    expect(find.textContaining('sin enviar a cocina'), findsOneWidget);
  });

  testWidgets('R3: llamar al camarero confirma en la misma pantalla', (t) async {
    await pantallaMovil(t);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await pulsar(t, find.text('Llamar al camarero'));
    await t.pump();
    expect(find.textContaining('Camarero avisado a las'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
