import 'dart:ui' as ui;

import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Correcciones de la auditoría (apartado 27 de la memoria v5).
void main() {
  /// Mensajes que la app manda a la plataforma por el canal de accesibilidad
  /// (por ejemplo, el evento de foco).
  List<Map<Object?, Object?>> escucharAccesibilidad(WidgetTester t) {
    final mensajes = <Map<Object?, Object?>>[];
    t.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (m) async {
      mensajes.add(m! as Map<Object?, Object?>);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, null));
    return mensajes;
  }

  testWidgets('A07: al entrar en una pantalla, el foco va al título (no a «Volver»)', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    final mensajes = escucharAccesibilidad(t);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('¿Tienes alguna alergia?'));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 500)); // espera tras la transición
    final titulo = t.getSemantics(find.text('Filtrar por alérgenos'));
    final datos = titulo.getSemanticsData();
    // ignore: deprecated_member_use
    expect(datos.hasFlag(ui.SemanticsFlag.isFocused), isTrue); // foco de entrada en el título
    final focos = mensajes.where((m) => m['type'] == 'focus').map((m) => m['nodeId']).toList();
    expect(focos.last, titulo.id); // evento de foco de accesibilidad al título
    h.dispose();
  });

  testWidgets('Lectura doble: el título no nombra la ruta, así TalkBack no lo repite', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final datos = t.getSemantics(find.text('Carta')).getSemanticsData();
    // ignore: deprecated_member_use
    expect(datos.hasFlag(ui.SemanticsFlag.namesRoute), isFalse);
    expect(datos.label, 'Carta, Mesa 12');
    expect(datos.headingLevel, 1);
    h.dispose();
  });

  testWidgets('Regiones vivas: «Mostrar N platos» y «Cantidad» solo se anuncian al cambiar, no al entrar', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.filtro));
    await t.pumpAndSettle();
    expect(enRegionViva(t.getSemantics(find.text('Mostrar 12 platos'))), isFalse);
    await t.tap(find.text('Gluten'));
    await t.pumpAndSettle();
    expect(enRegionViva(t.getSemantics(find.textContaining('Mostrar'))), isTrue);

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    expect(enRegionViva(t.getSemantics(find.text('1'))), isFalse);
    await t.tap(find.byTooltip('Añadir uno de Entrecot de ternera'));
    await t.pumpAndSettle();
    expect(enRegionViva(t.getSemantics(find.text('2'))), isTrue);
    h.dispose();
  });
}
