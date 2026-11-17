import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:cartaclara/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Comprobaciones automáticas con la Accessibility Guideline API de Flutter
/// (PR04 objetivos táctiles, PR02 contraste, PR03 etiquetas).
void main() {
  // Fuente real: con la de pruebas (cada letra mide lo que su tamaño de fuente)
  // los textos ocupan mucho más y los cortes no reflejan la app.
  setUpAll(cargarFuentes);

  final pantallas = <String, Object?>{
    Rutas.acceso: null,
    Rutas.carta: null,
    Rutas.filtro: null,
    Rutas.plato: 4,
    Rutas.pedido: null,
    Rutas.cuenta: null,
  };

  for (final MapEntry(key: ruta) in pantallas.entries) {
    testWidgets('Guidelines en $ruta', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(CartaClaraApp(
        estado: mesaDePrueba(conPedido: true),
        rutaInicial: ruta == Rutas.acceso ? Rutas.acceso : ruta,
      ));
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  for (final ruta in [...pantallas.keys, Rutas.envio]) {
    testWidgets('$ruta sigue siendo operable con texto al 200 %', (t) async {
      t.view.physicalSize = const Size(1080, 2340);
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final h = t.ensureSemantics();
      final s = mesaDePrueba(conPedido: true)..avisarCamarero();
      await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: ruta));
      await t.pumpAndSettle();
      // Sin desbordamientos, sin texto cortado y con las acciones principales alcanzables.
      expect(t.takeException(), isNull);
      expect(textosCortados(t), isEmpty);
      // Con texto grande los controles siguen midiendo 48 × 48 y tienen nombre.
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      h.dispose();
      if (ruta != Rutas.acceso && ruta != Rutas.filtro) {
        await t.scrollUntilVisible(find.text('Pedir la cuenta'), 200,
            scrollable: find.byType(Scrollable).last);
        expect(find.text('Pedir la cuenta'), findsOneWidget);
      }
    });
  }

  testWidgets('P4 al 200 %: las fases del pedido se apilan y no parten palabras', (t) async {
    pantallaMovil(t, escalaTexto: 2.0);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    final r1 = t.getRect(find.text('1 Preparar pedido'));
    final r2 = t.getRect(find.text('2 Revisar y confirmar'));
    expect(r2.top, greaterThan(r1.bottom)); // una debajo de otra
    expect(r2.left, r1.left);
  });

  // Los botones se dibujaban con la fuente por defecto: su TextStyle no llevaba familia.
  for (final ruta in [Rutas.carta, Rutas.pedido, Rutas.cuenta]) {
    testWidgets('$ruta: todo el texto usa Atkinson Hyperlegible (19.2)', (t) async {
      await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: ruta));
      await t.pumpAndSettle();
      final textos = t.allRenderObjects.whereType<RenderParagraph>().where((p) {
        final familia = p.text.style?.fontFamily;
        return familia != 'MaterialIcons'; // los iconos son glifos de su propia fuente
      }).toList();
      expect(textos, isNotEmpty);
      for (final p in textos) {
        expect(p.text.style?.fontFamily, 'AtkinsonHyperlegible', reason: p.text.toPlainText());
      }
    });
  }

  test('La paleta cumple los umbrales medidos', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    expect(ratio(CcColors.texto, CcColors.fondo), greaterThanOrEqualTo(4.5));
    expect(ratio(CcColors.texto2, CcColors.superficie), greaterThanOrEqualTo(4.5));
    expect(ratio(CcColors.sobrePrimario, CcColors.primario), greaterThanOrEqualTo(4.5));
    expect(ratio(CcColors.sobreErrorContenedor, CcColors.errorContenedor), greaterThanOrEqualTo(4.5));
    expect(ratio(CcColors.sobreDeshabilitado, CcColors.deshabilitado), greaterThanOrEqualTo(4.5));
    expect(ratio(CcColors.borde, CcColors.fondo), greaterThanOrEqualTo(3));
    expect(ratio(CcColors.foco, CcColors.fondo), greaterThanOrEqualTo(3));
    // Medición que falla y motiva la separación del anillo de foco.
    expect(ratio(CcColors.foco, CcColors.primario), lessThan(3));
  });
}
