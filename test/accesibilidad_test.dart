import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:cartaclara/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Comprobaciones automáticas con la Accessibility Guideline API de Flutter
/// (PR04 objetivos táctiles, PR02 contraste, PR03 etiquetas).
void main() {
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

  testWidgets('La carta sigue siendo operable con texto al 200 %', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Llamar al camarero'), findsOneWidget);
  });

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
