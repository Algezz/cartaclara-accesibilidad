import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/data/demo_data.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:cartaclara/widgets/cc_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// La app coincide con lo que dicen la memoria v4 y el prototipo de alta
/// fidelidad (ajustes de cierre de la semana 5).
void main() {
  test('1 · La carta tiene los 12 platos del prototipo', () {
    expect(carta.length, 12);
    expect(carta.map((p) => p.nombre), containsAll(['Hamburguesa CartaClara', 'Fruta de temporada', 'Refresco de cola']));
    final hamburguesa = carta.firstWhere((p) => p.nombre == 'Hamburguesa CartaClara');
    expect(hamburguesa.trazas, ['Frutos de cáscara']);
    expect(hamburguesa.pideElPunto, isTrue); // punto obligatorio y acompañamiento opcional
  });

  testWidgets('1 · Filtrar por frutos de cáscara muestra «Mostrando 7 de 12» (memoria v4, 22)', (t) async {
    pantallaMovil(t);
    final s = mesaDePrueba()..aplicarFiltro({'Frutos de cáscara'});
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    expect(find.text('Mostrando 7 de 12 platos'), findsOneWidget);
  });

  testWidgets('2 · La hamburguesa tiene acompañamiento opcional con «Sin extras» por defecto', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Hamburguesa CartaClara'));
    await t.pumpAndSettle();
    final sinExtras = t.widget<RadioListTile<String>>(find.widgetWithText(RadioListTile<String>, 'Sin extras'));
    final grupo = t.widget<RadioGroup<String>>(
        find.ancestor(of: find.text('Sin extras'), matching: find.byType(RadioGroup<String>)));
    expect(grupo.groupValue, sinExtras.value);
    expect(find.text('Añadir al pedido · 13,50 €'), findsOneWidget);
  });

  testWidgets('6 · Avisar al camarero vibra una vez, además del texto', (t) async {
    pantallaMovil(t);
    final llamadas = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      llamadas.add(c);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Llamar al camarero'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Camarero avisado ('));
    await t.pumpAndSettle();
    expect(llamadas.where((c) => c.method == 'HapticFeedback.vibrate'), hasLength(1));
    // La segunda pulsación no duplica el aviso: lo recuerda (prueba de R3).
    expect(find.textContaining('El camarero ya está avisado desde las'), findsOneWidget);
  });

  testWidgets('7 · Ningún estilo de texto del tema baja de 14 px', (t) async {
    // El tema montado (localizado) es el que tiene los tamaños definitivos.
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    final tt = Theme.of(t.element(find.byType(Scaffold))).textTheme;
    final estilos = <String, TextStyle?>{
      'displayLarge': tt.displayLarge, 'displayMedium': tt.displayMedium, 'displaySmall': tt.displaySmall,
      'headlineLarge': tt.headlineLarge, 'headlineMedium': tt.headlineMedium, 'headlineSmall': tt.headlineSmall,
      'titleLarge': tt.titleLarge, 'titleMedium': tt.titleMedium, 'titleSmall': tt.titleSmall,
      'bodyLarge': tt.bodyLarge, 'bodyMedium': tt.bodyMedium, 'bodySmall': tt.bodySmall,
      'labelLarge': tt.labelLarge, 'labelMedium': tt.labelMedium, 'labelSmall': tt.labelSmall,
    };
    for (final MapEntry(key: nombre, value: e) in estilos.entries) {
      expect(e?.fontSize, greaterThanOrEqualTo(14), reason: nombre);
    }
  });

  testWidgets('7 · Ningún texto de P2, P4 y P5 se dibuja por debajo de 14 px', (t) async {
    for (final ruta in [Rutas.carta, Rutas.plato, Rutas.pedido]) {
      pantallaMovil(t, altoLogico: 2400);
      await t.pumpWidget(const SizedBox()); // la ruta inicial solo vale al montar la app
      await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: ruta));
      await t.pumpAndSettle();
      for (final e in find.byType(Text).evaluate()) {
        final estilo = DefaultTextStyle.of(e).style.merge((e.widget as Text).style);
        expect(estilo.fontSize, greaterThanOrEqualTo(14), reason: '$ruta: ${(e.widget as Text).data}');
      }
    }
  });

  testWidgets('8 · Bloque de mesa en P2 y P4–P7, y no en P1 ni P3', (t) async {
    final con = [Rutas.carta, Rutas.plato, Rutas.pedido, Rutas.envio, Rutas.cuenta];
    for (final ruta in [...con, Rutas.acceso, Rutas.filtro]) {
      pantallaMovil(t);
      final s = mesaDePrueba(conPedido: true);
      if (ruta == Rutas.envio) s.enviar();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: ruta));
      await t.pumpAndSettle();
      expect(find.byType(BloqueMesa), con.contains(ruta) ? findsOneWidget : findsNothing, reason: ruta);
    }
  });

  testWidgets('9 · «Volver» nombra el destino; la carta no tiene «Volver»', (t) async {
    final esperado = <String, String?>{
      Rutas.carta: null,
      Rutas.filtro: 'Volver a Carta (sin cambios)',
      Rutas.plato: 'Volver a Carta',
      Rutas.pedido: 'Volver a Seguir eligiendo',
      Rutas.cuenta: 'Volver a Carta',
    };
    for (final MapEntry(key: ruta, value: volver) in esperado.entries) {
      pantallaMovil(t);
      final h = t.ensureSemantics();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: ruta));
      await t.pumpAndSettle();
      final orden = ordenDeLectura(t);
      if (volver == null) {
        expect(orden.where((l) => l.startsWith('Volver')), isEmpty, reason: ruta);
      } else {
        expect(orden.first, '$volver · botón', reason: ruta);
      }
      h.dispose();
    }
  });
}
