@Tags(['capturas'])
library;

import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Capturas al 100 % y al 200 % de texto (semana 5, «Escala de texto»).
///
/// Generarlas o actualizarlas:
///   flutter test --update-goldens --tags capturas
/// Quedan en test/capturas/. Son imágenes de la app dibujada por Flutter,
/// con la misma fuente; no sustituyen a probar en un móvil real.
void main() {
  setUpAll(cargarFuentes);

  // Ruta, si lleva pedido de prueba y acción previa a la captura.
  final casos = <String, (String, bool, Future<void> Function(WidgetTester)?)>{
    'P1_acceso': (Rutas.acceso, false, null),
    'P1_error': (
      Rutas.acceso,
      false,
      (t) async {
        await t.enterText(find.byType(TextField), '12');
        await t.tap(find.text('Continuar'));
        await t.pumpAndSettle();
      }
    ),
    'P2_carta': (Rutas.carta, true, null),
    'P4_plato_error': (
      Rutas.plato,
      false,
      (t) async {
        await t.tap(find.textContaining('Añadir al pedido'));
        await t.pumpAndSettle();
      }
    ),
    'P5_pedido': (Rutas.pedido, true, null),
    'P6_envio': (Rutas.envio, true, null),
    'P7_cuenta': (Rutas.cuenta, true, null),
  };

  for (final escala in [1.0, 2.0]) {
    for (final MapEntry(key: nombre, value: (ruta, conPedido, accion)) in casos.entries) {
      final pct = (escala * 100).round();
      testWidgets('Captura $nombre al $pct %', (t) async {
        pantallaMovil(t, escalaTexto: escala);
        // P1 se ve antes de abrir la mesa: sin «Mesa 12» en la cabecera.
        final estado = ruta == Rutas.acceso ? MesaState() : mesaDePrueba(conPedido: conPedido);
        estado.reloj = () => DateTime(2026, 11, 17, 13, 30);
        // P6 y P7 muestran lo enviado: el número de pedido y el desglose de la cuenta.
        if (ruta == Rutas.envio || ruta == Rutas.cuenta) estado.enviar();
        await t.pumpWidget(CartaClaraApp(estado: estado, rutaInicial: ruta));
        await t.pumpAndSettle();
        if (accion != null) await accion(t);
        // Sigue siendo operable: sin desbordamientos y con el bloque de mesa visible.
        expect(t.takeException(), isNull);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('capturas/${nombre}_$pct.png'));
      });
    }
  }
}
