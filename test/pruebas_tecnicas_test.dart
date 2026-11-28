import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/data/demo_data.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:cartaclara/screens/pedido_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Pruebas técnicas de la auditoría (PR07, PR12 y PR15 de la memoria).
void main() {
  setUpAll(cargarFuentes);

  testWidgets('PR07: el bloque de mesa está en el mismo sitio y orden en P2 y P4–P7', (t) async {
    final posiciones = <String, (Rect, Rect)>{};
    for (final ruta in [Rutas.carta, Rutas.plato, Rutas.pedido, Rutas.envio, Rutas.cuenta]) {
      pantallaMovil(t);
      // Sin mensajes encima ni barra del pedido: se compara solo el bloque.
      final s = mesaDePrueba();
      if (ruta == Rutas.pedido) s.anadir(LineaPedido(plato: platoPorId(1)));
      if (ruta == Rutas.envio) s..anadir(LineaPedido(plato: platoPorId(1)))..enviar();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: ruta));
      await t.pumpAndSettle();
      final llamar = t.getRect(find.text('Llamar al camarero'));
      final cuenta = t.getRect(find.text('Pedir la cuenta'));
      expect(llamar.left, lessThan(cuenta.left), reason: '$ruta: «Llamar» a la izquierda');
      posiciones[ruta] = (llamar, cuenta);
      // ignore: avoid_print
      print('PR07 $ruta llamar=$llamar cuenta=$cuenta');
    }
    final (llamarP2, cuentaP2) = posiciones[Rutas.carta]!;
    for (final MapEntry(key: ruta, value: (llamar, cuenta)) in posiciones.entries) {
      expect(llamar, llamarP2, reason: ruta);
      expect(cuenta, cuentaP2, reason: ruta);
    }
  });

  testWidgets('PR12: con fallo de envío y doble pulsación no se duplica el pedido', (t) async {
    pantallaMovil(t);
    final s = mesaDePrueba(conPedido: true)..simularFallo = true;
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    // Doble pulsación rápida en «Enviar»: la segunda cae con el botón desactivado.
    final enviar = find.descendant(of: find.byType(FilledButton), matching: find.textContaining('Enviar pedido a cocina'));
    await t.tap(enviar);
    await t.pump(const Duration(milliseconds: 80));
    await t.tap(find.text('Enviando…'), warnIfMissed: false);
    await t.pumpAndSettle(retrasoEnvio);
    expect(find.textContaining('Error: no se ha podido enviar'), findsOneWidget);
    expect(s.envios, isEmpty);
    expect(s.pedido.length, 2); // el pedido sigue entero
    // Reintento, también con doble pulsación.
    await t.tap(find.descendant(of: find.byType(FilledButton), matching: find.textContaining('Reintentar el envío')));
    await t.pump(const Duration(milliseconds: 80));
    await t.tap(find.text('Enviando…'), warnIfMissed: false);
    await t.pumpAndSettle(retrasoEnvio);
    expect(find.textContaining('Pedido n.º 0042'), findsOneWidget);
    expect(s.envios.length, 1);
    expect(s.enviados.length, 2);
    expect(s.totalCuenta, 2700);
  });

  test('PR15: con cualquier filtro (1 o 2 alérgenos) nunca se muestran platos con el alérgeno, trazas o sin información', () {
    var combinaciones = 0;
    final filtros = <Set<String>>[
      for (final a in alergenos) {a},
      for (var i = 0; i < alergenos.length; i++)
        for (var j = i + 1; j < alergenos.length; j++) {alergenos[i], alergenos[j]},
    ];
    for (final f in filtros) {
      combinaciones++;
      for (final p in carta.where((p) => p.cumple(f))) {
        expect(p.conInformacion, isTrue, reason: '$f: ${p.nombre}');
        expect(p.contiene.any(f.contains), isFalse, reason: '$f: ${p.nombre}');
        expect(p.trazas.any(f.contains), isFalse, reason: '$f: ${p.nombre}');
      }
    }
    expect(combinaciones, 14 + 91);
    // ignore: avoid_print
    print('PR15 combinaciones=$combinaciones');
  });

  test('PR15: los importes de la cuenta cuadran (líneas, suplemento y total)', () {
    final s = MesaState()
      ..anadir(LineaPedido(plato: platoPorId(2), cantidad: 2)) // 2 × 9,00
      ..anadir(LineaPedido(plato: platoPorId(4), punto: 'Al punto', acompanamiento: 'Patatas fritas')) // 18 + 1,50
      ..anadir(LineaPedido(plato: platoPorId(6), cantidad: 3, punto: 'Al punto')) // 3 × 13,50
      ..anadir(LineaPedido(plato: platoPorId(12), cantidad: 9)); // 9 × 2,80
    expect(s.totalSinEnviar, 1800 + 1950 + 4050 + 2520);
    s.enviar();
    expect(s.totalCuenta, 10320);
    expect(s.enviados.fold(0, (a, l) => a + l.unitario * l.cantidad), s.totalCuenta);
    expect(euros(s.totalCuenta), '103,20 €');
  });

  testWidgets('PR15: la cuenta en pantalla suma lo enviado', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final s = mesaDePrueba(conPedido: true)..enviar();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.cuenta));
    await t.pumpAndSettle();
    expect(find.text('Total: 27,00 €'), findsOneWidget);
    expect(find.text('9,00 €'), findsOneWidget);
    expect(find.text('18,00 €'), findsOneWidget);
    expect(find.byType(PedidoScreen), findsNothing);
  });

  testWidgets('PR09: tras el error del punto se conservan la cantidad y el acompañamiento elegidos', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final s = mesaDePrueba();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Añadir uno de Entrecot de ternera'));
    await t.tap(find.text('Patatas fritas'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    expect(find.textContaining('Error: falta elegir el punto'), findsOneWidget);
    expect(find.text('Añadir al pedido · 39,00\u00A0€'), findsOneWidget); // 2 × (18 + 1,50)
    await t.tap(find.text('Al punto'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final l = s.pedido.single;
    expect((l.cantidad, l.punto, l.acompanamiento), (2, 'Al punto', 'Patatas fritas'));
  });
}
