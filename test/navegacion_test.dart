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
  // La lista crea sus elementos al desplazarse: si aún no existe, se busca bajando.
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  }
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
}

/// El botón, no el texto de ayuda que también lo menciona (PN-05).
Finder boton(String texto) =>
    find.descendant(of: find.byType(FilledButton), matching: find.textContaining(texto));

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

  testWidgets('R2: si el envío falla, el pedido se conserva y se puede reintentar', (t) async {
    await pantallaMovil(t);
    final s = mesaDePrueba(conPedido: true)..simularFallo = true;
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    await pulsar(t, boton('Enviar pedido a cocina'));
    await t.pumpAndSettle();
    expect(find.textContaining('Error: no se ha podido enviar'), findsOneWidget);
    expect(find.text('Mi pedido'), findsOneWidget); // no cambia de pantalla
    expect(s.platosSinEnviar, 2);
    await pulsar(t, boton('Reintentar el envío'));
    await t.pumpAndSettle();
    expect(find.text('Pedido enviado'), findsOneWidget);
    expect(s.enviados.length, 2);
  });

  testWidgets('R2 completo: carta → plato → pedido → envío', (t) async {
    await pantallaMovil(t);
    final s = mesaDePrueba();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await pulsar(t, find.text('Croquetas caseras (6 uds.)'));
    await t.pumpAndSettle();
    await pulsar(t, find.byTooltip('Añadir uno de Croquetas caseras (6 uds.)'));
    await t.pump();
    await pulsar(t, find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    await pulsar(t, find.textContaining('Revisar y enviar mi pedido'));
    await t.pumpAndSettle();
    await pulsar(t, boton('Enviar pedido a cocina'));
    await t.pumpAndSettle();
    expect(find.text('Pedido enviado'), findsOneWidget);
    expect(s.totalCuenta, 1800);
  });

  testWidgets('R3 completo: con pedido enviado, la cuenta queda pedida', (t) async {
    await pantallaMovil(t);
    final s = mesaDePrueba(conPedido: true)..enviar();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await pulsar(t, find.text('Pedir la cuenta'));
    await t.pumpAndSettle();
    expect(s.cuentaPedida, isNotNull);
    expect(find.textContaining('Cuenta pedida a las'), findsOneWidget);
    expect(find.text('Total: 27,00\u00A0€'), findsOneWidget);
  });
}
