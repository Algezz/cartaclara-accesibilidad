import 'dart:ui' as ui;

import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Correcciones de la auditoría (apartado 27 de la memoria v5).
void main() {
  setUpAll(cargarFuentes); // medidas con la fuente real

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

  testWidgets('P5 al 200 %: con el error de envío, «Reintentar el envío» se ve sin desplazar el bloque', (t) async {
    pantallaMovil(t, escalaTexto: 2.0);
    final s = mesaDePrueba(conPedido: true)..simularFallo = true;
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    final enviar = find.textContaining('Enviar pedido a cocina');
    await t.tap(enviar);
    await t.pumpAndSettle();
    expect(find.textContaining('Error: no se ha podido enviar'), findsOneWidget);
    final boton = find.textContaining('Reintentar el envío');
    final pantalla = t.getRect(find.byType(Scaffold));
    final r = t.getRect(boton);
    // Entero dentro de la pantalla, sin haber desplazado nada.
    expect(r.top, greaterThanOrEqualTo(0));
    expect(r.bottom, lessThanOrEqualTo(pantalla.bottom));
    expect(boton.hitTestable(), findsOneWidget);
  });

  testWidgets('Iconos: crecen con el texto del sistema, hasta 1,75×', (t) async {
    double campana() => t.getSize(find.byIcon(Icons.notifications)).width;
    pantallaMovil(t);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final normal = campana();
    pantallaMovil(t, escalaTexto: 2.0);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    expect(campana(), greaterThan(normal));
    expect(campana(), lessThanOrEqualTo(20 * 1.75));
  });

  testWidgets('P3: «Desmarcar todo» quita todas las marcas y se anuncia el nuevo recuento', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.filtro));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t), contains('Desmarcar todo · botón · desactivado'));
    await t.tap(find.text('Gluten'));
    await t.tap(find.text('Leche'));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t), contains('Desmarcar todo · botón'));
    await t.tap(find.text('Desmarcar todo'));
    await t.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is CheckboxListTile && w.value == true), findsNothing);
    final mostrar = find.text('Mostrar 12 platos');
    expect(mostrar, findsOneWidget);
    expect(enRegionViva(t.getSemantics(mostrar)), isTrue);
    h.dispose();
  });

  testWidgets('Importes y cantidades en voz: «euros» y «por», sin cambiar lo que se ve', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true)..enviar();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.cuenta));
    await t.pumpAndSettle();
    expect(find.text('Total: 27,00 €'), findsOneWidget); // se ve igual
    final orden = ordenDeLectura(t);
    expect(orden, contains('Total: 27,00 euros'));
    expect(orden.where((l) => l.contains('€') || l.contains('×')), isEmpty);
    expect(orden.firstWhere((l) => l.contains('Croquetas')), startsWith('1 por Croquetas caseras (6 uds.)'));
    h.dispose();
  });

  // ---- Hallazgos de la prueba con TalkBack de R2 y R3 ----

  bool enfocado(WidgetTester t, Finder f) =>
      // ignore: deprecated_member_use
      t.getSemantics(f).getSemanticsData().hasFlag(ui.SemanticsFlag.isFocused);

  testWidgets('R2: en P4 la fila de cantidad se lee en orden: −, cantidad, +', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    int pos(String x) => orden.indexWhere((l) => l.startsWith(x));
    expect(pos('Quitar uno de'), lessThan(pos('Cantidad 1')));
    expect(pos('Cantidad 1'), lessThan(pos('Añadir uno de')));
    h.dispose();
  });

  testWidgets('R2: al elegir una opción tras el error, la opción no se recrea (TalkBack no pierde el foco)', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final antes = t.getSemantics(find.text('Al punto')).id;
    await t.tap(find.text('Al punto'));
    await t.pumpAndSettle();
    expect(find.textContaining('Error:'), findsNothing);
    expect(t.getSemantics(find.text('Al punto')).id, antes); // mismo nodo
    h.dispose();
  });

  testWidgets('R2: al eliminar, el foco va a «Deshacer»; al deshacer, se anuncia y vuelve a «Eliminar»', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true);
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Eliminar Croquetas caseras (6 uds.)'));
    await t.pumpAndSettle();
    expect(enfocado(t, find.text('Deshacer')), isTrue);
    await t.tap(find.text('Deshacer'));
    await t.pumpAndSettle();
    final recuperado = find.text('Recuperado: Croquetas caseras (6 uds.)');
    expect(recuperado, findsOneWidget);
    expect(enRegionViva(t.getSemantics(recuperado)), isTrue);
    expect(enfocado(t, find.bySemanticsLabel('Eliminar Croquetas caseras (6 uds.)')), isTrue);
    expect(s.pedido.length, 2);
    h.dispose();
  });

  testWidgets('R3: pulsar otra vez «Camarero avisado» lo recuerda, y cancelar se anuncia y enfoca «Llamar»', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    final s = mesaDePrueba();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Llamar al camarero'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Camarero avisado ('));
    await t.pumpAndSettle();
    final ya = find.textContaining('El camarero ya está avisado desde las');
    expect(ya, findsOneWidget);
    expect(enRegionViva(t.getSemantics(ya)), isTrue);
    await t.tap(find.text('Cancelar aviso'));
    await t.pumpAndSettle();
    final cancelado = find.text('Aviso al camarero cancelado.');
    expect(enRegionViva(t.getSemantics(cancelado)), isTrue);
    expect(enfocado(t, find.text('Llamar al camarero')), isTrue);
    expect(s.camareroAvisado, isNull);
    h.dispose();
  });

  testWidgets('R2: al 200 % y con «Añadido al pedido», los botones del bloque inferior se ven enteros', (t) async {
    // Pantalla del emulador de referencia (Pixel, 1080 × 2424 a 2,625).
    t.view.physicalSize = const Size(1080, 2424);
    t.view.devicePixelRatio = 2.625;
    t.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final s = mesaDePrueba();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Ensalada de la huerta'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    expect(find.textContaining('Añadido al pedido'), findsOneWidget);
    final alto = t.getSize(find.byType(Scaffold)).height;
    // Con ×2 lineal, «Pedir la cuenta» queda por debajo y se alcanza desplazando
    // el bloque; con el escalado de Android 16 (no lineal) cabe entero.
    for (final texto in ['Revisar y enviar mi pedido', 'Llamar al camarero']) {
      final r = t.getRect(find.ancestor(of: find.textContaining(texto), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).first);
      expect(r.top, greaterThanOrEqualTo(alto * 0.25), reason: texto); // dentro del bloque inferior
      expect(r.bottom, lessThanOrEqualTo(alto), reason: texto); // entero en pantalla
    }
    // El bloque no tiene nodo de desplazamiento propio: Android recibe la
    // posición real de sus botones (antes la del primer dibujo).
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

  testWidgets('U01: al desplazar la carta se quita «Añadido al pedido» y vuelve el espacio', (t) async {
    pantallaMovil(t, escalaTexto: 2.0);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Ensalada de la huerta'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    expect(find.textContaining('Añadido al pedido'), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, -150));
    await t.pumpAndSettle();
    expect(find.textContaining('Añadido al pedido'), findsNothing);
  });

  testWidgets('U03: en P4 la fila de cantidad está centrada (zona del pulgar con una mano)', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    final ancho = t.getSize(find.byType(Scaffold)).width;
    final menos = t.getCenter(find.byTooltip('Quitar uno de Entrecot de ternera'));
    final mas = t.getCenter(find.byTooltip('Añadir uno de Entrecot de ternera'));
    expect(((menos.dx + mas.dx) / 2 - ancho / 2).abs(), lessThan(8));
  });

  testWidgets('T1: «Frutos de cáscara» explica que son los frutos secos, también para TalkBack', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.filtro));
    await t.pumpAndSettle();
    expect(find.text('Frutos secos: nueces, almendras, avellanas…'), findsOneWidget);
    expect(ordenDeLectura(t).firstWhere((l) => l.startsWith('Frutos de cáscara')), contains('Frutos secos'));
    h.dispose();
  });
}
