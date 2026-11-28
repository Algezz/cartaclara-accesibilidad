import 'dart:ui' as ui;

import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
import 'package:cartaclara/screens/pedido_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utilidades.dart';

/// Orden de lectura y semántica (semana 5). Cada test guarda lo que anunciaría
/// el lector de pantalla en test/salida/ para compararlo con TalkBack.
void main() {
  testWidgets('P2 Carta: el orden de lectura sigue la lógica de la pantalla', (t) async {
    // Pantalla muy alta para que toda la carta esté construida a la vez.
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();

    final orden = ordenDeLectura(t);
    guardarTexto('test/salida/orden_lectura_P2_carta.txt',
        [for (final (i, l) in orden.indexed) '${i + 1}. $l'].join('\n'));

    int pos(String texto) => orden.indexWhere((l) => l.contains(texto));
    // Título con el número de mesa en la etiqueta, en primer lugar.
    expect(pos('Carta, Mesa 12 · encabezado'), 0);
    expect(pos('Carta'), lessThan(pos('Filtrar la carta')));
    expect(pos('Filtrar la carta'), lessThan(pos('Entrantes')));
    expect(pos('Entrantes'), lessThan(pos('Ensalada de la huerta')));
    expect(pos('Principales'), lessThan(pos('Entrecot de ternera')));
    expect(pos('Postres'), lessThan(pos('Brownie')));
    expect(pos('Bebidas'), lessThan(pos('Revisar y enviar mi pedido')));
    expect(pos('Revisar y enviar mi pedido'), lessThan(pos('Llamar al camarero')));
    expect(pos('Llamar al camarero'), lessThan(pos('Pedir la cuenta')));
    // «Mesa 12» no se anuncia dos veces.
    expect(orden.where((l) => l.contains('Mesa 12')).length, 1);
    h.dispose();
  });

  testWidgets('P2 Carta: cada plato es una sola parada con nombre, alérgenos y precio', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    final croquetas = orden.firstWhere((l) => l.contains('Croquetas'));
    expect(croquetas, contains('Contiene: gluten, leche, huevo'));
    expect(croquetas, contains('9,00 euros')); // etiqueta hablada: «euros», no «€»
    expect(croquetas, contains('botón'));
    h.dispose();
  });

  testWidgets('P3 Filtro: CheckboxListTile da nombre, rol y estado sin código extra', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.filtro));
    await t.pumpAndSettle();
    // Sin ningún Semantics añadido, la fila ya se anuncia como casilla con su estado.
    final nodo = t.getSemantics(find.text('Gluten'));
    expect(describirNodo(nodo), 'Gluten · casilla · sin marcar');
    final datos = nodo.getSemanticsData();
    // ignore: deprecated_member_use
    expect(datos.hasFlag(ui.SemanticsFlag.isChecked), isFalse);
    expect(datos.hasAction(ui.SemanticsAction.tap), isTrue);
    await t.tap(find.text('Gluten'));
    await t.pumpAndSettle();
    // ignore: deprecated_member_use
    expect(t.getSemantics(find.text('Gluten')).getSemanticsData().hasFlag(ui.SemanticsFlag.isChecked), isTrue);
    final orden = ordenDeLectura(t);
    guardarTexto('test/salida/orden_lectura_P3_filtro.txt',
        [for (final (i, l) in orden.indexed) '${i + 1}. $l'].join('\n'));
    h.dispose();
  });

  testWidgets('P4 Plato: el error del punto se anuncia y explica cómo corregirlo', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final error = find.textContaining('Error: falta elegir el punto');
    expect(error, findsOneWidget);
    final orden = ordenDeLectura(t);
    expect(orden.any((l) => l.contains('Error: falta elegir el punto') && l.contains('Elige una opción')), isTrue);
    guardarTexto('test/salida/orden_lectura_P4_error.txt',
        [for (final (i, l) in orden.indexed) '${i + 1}. $l'].join('\n'));
    h.dispose();
  });

  testWidgets('Volver nombra la pantalla de destino', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(conPedido: true), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Revisar y enviar mi pedido · 2 sin enviar'));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t).first, contains('Volver a Seguir eligiendo'));
    await t.tap(find.text('Pedir la cuenta'));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t).first, contains('Volver a Mi pedido'));
    h.dispose();
  });

  // ---- Correcciones de la semana 5 (fase 2): un test por corrección ----

  testWidgets('P1: el error del código forma parte del campo (TextField estándar)', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp());
    await t.enterText(find.byType(TextField), '12');
    await t.tap(find.text('Continuar'));
    await t.pumpAndSettle();
    // Sin Semantics añadido: InputDecoration expone el error con el campo.
    final campo = t.getSemantics(find.byType(TextField)).getSemanticsData();
    expect(campo.label, contains('Código de mesa'));
    expect(campo.hint, startsWith('Error: El código debe tener 4 cifras'));
    h.dispose();
  });

  testWidgets('P4: − y + nombran el plato y se desactivan en 1 y en 9', (t) async {
    pantallaMovil(t, altoLogico: 2400); // toda la pantalla construida
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    expect(orden, contains('Quitar uno de Entrecot de ternera · botón · desactivado'));
    expect(orden, contains('Añadir uno de Entrecot de ternera · botón'));
    final mas = find.byTooltip('Añadir uno de Entrecot de ternera');
    await t.ensureVisible(mas);
    for (var i = 0; i < 8; i++) {
      await t.tap(mas);
      await t.pump();
    }
    expect(ordenDeLectura(t), contains('Añadir uno de Entrecot de ternera · botón · desactivado'));
    expect(ordenDeLectura(t), contains('Cantidad 9'));
    h.dispose();
  });

  testWidgets('P4: el punto de la carne explica cada término (A09)', (t) async {
    pantallaMovil(t, altoLogico: 2400); // toda la pantalla construida
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    // Nombre y explicación en el mismo nodo: TalkBack los lee juntos, con una pausa.
    expect(ordenDeLectura(t).where((l) => l.startsWith('Al punto')).single,
        'Al punto\nrosada por dentro · opción · sin marcar');
    h.dispose();
  });

  testWidgets('P4: el acompañamiento es opcional, empieza en «Sin extras» y suma 1,50\u00A0€ (RF04)', (t) async {
    pantallaMovil(t, altoLogico: 2400); // toda la pantalla construida
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    expect(find.text('Añadir al pedido · 18,00\u00A0€'), findsOneWidget);
    final patatas = find.text('Patatas fritas');
    await t.ensureVisible(patatas);
    await t.tap(patatas);
    await t.pumpAndSettle();
    expect(find.text('Añadir al pedido · 19,50\u00A0€'), findsOneWidget);
    h.dispose();
  });

  testWidgets('P2: al añadir un plato, la carta lo confirma en una región viva (A08)', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    await t.tap(find.text('Croquetas caseras (6 uds.)'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final aviso = find.textContaining('Añadido al pedido: 1 × Croquetas caseras (6 uds.)');
    expect(aviso, findsOneWidget);
    expect(enRegionViva(t.getSemantics(aviso)), isTrue);
    h.dispose();
  });

  testWidgets('P5: «Cambiar» nombra el plato y guarda las nuevas opciones (RF05)', (t) async {
    pantallaMovil(t, altoLogico: 2400); // toda la pantalla construida
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true);
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t), contains('Cambiar opciones de Entrecot de ternera · botón'));
    await t.tap(find.text('Cambiar'));
    await t.pumpAndSettle();
    expect(ordenDeLectura(t).first, 'Volver a Mi pedido · botón');
    final muyHecha = find.text('Muy hecha');
    await t.ensureVisible(muyHecha);
    await t.tap(muyHecha);
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Guardar cambios'));
    await t.pumpAndSettle();
    expect(find.text('Mi pedido'), findsOneWidget);
    expect(enRegionViva(t.getSemantics(find.textContaining('Cambios guardados'))), isTrue);
    expect(s.pedido.last.punto, 'Muy hecha');
    expect(s.pedido.length, 2);
    h.dispose();
  });

  testWidgets('P5: mientras se envía, el estado se anuncia y el botón no admite otra pulsación (F01)', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true);
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    final enviar = find.widgetWithText(FilledButton, 'Enviar pedido a cocina · 27,00\u00A0€');
    await t.tap(enviar);
    await t.pump(const Duration(milliseconds: 100));
    final cargando = find.text('Enviando el pedido a cocina…');
    expect(cargando, findsOneWidget);
    expect(enRegionViva(t.getSemantics(cargando)), isTrue);
    expect(ordenDeLectura(t), contains('Enviando… · botón · desactivado'));
    await t.tap(find.text('Enviando…'), warnIfMissed: false); // segunda pulsación: no hace nada
    await t.pumpAndSettle(retrasoEnvio);
    expect(find.text('Pedido enviado'), findsOneWidget);
    expect(s.envios.length, 1);
    expect(s.enviados.length, 2);
    h.dispose();
  });

  testWidgets('P6: la confirmación lleva número de pedido y lo enviado (PN-05)', (t) async {
    pantallaMovil(t);
    final s = mesaDePrueba(conPedido: true)..enviar();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.envio));
    await t.pumpAndSettle();
    expect(find.textContaining('Pedido n.º 0042 recibido en cocina'), findsOneWidget);
    expect(find.text('1 × Entrecot de ternera · Al punto'), findsOneWidget);
  });

  testWidgets('P7: total primero y detalle con encabezado y precio por unidad (RF10)', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true)..enviar();
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.cuenta));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    int pos(String x) => orden.indexWhere((l) => l.contains(x));
    expect(pos('Total: 27,00 euros'), lessThan(pos('Detalle · encabezado')));
    expect(pos('Detalle · encabezado'), lessThan(pos('Croquetas')));
    expect(orden.firstWhere((l) => l.contains('Croquetas')), contains('1 por 9,00 euros'));
    h.dispose();
  });

  // ---- Fase 3: en el emulador, con la lista desplazada, los mensajes quedaban fuera ----

  testWidgets('P2: con la carta desplazada, «Añadido al pedido» se ve en el bloque fijo', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final ultimo = find.text('Refresco de cola'); // último plato de la carta
    await t.scrollUntilVisible(ultimo, 300, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(ultimo);
    await t.pumpAndSettle();
    await t.tap(ultimo);
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final aviso = find.textContaining('Añadido al pedido: 1 × Refresco de cola');
    expect(aviso.hitTestable(), findsOneWidget); // en pantalla, no oculto arriba
    expect(enRegionViva(t.getSemantics(aviso)), isTrue);
    h.dispose();
  });

  testWidgets('P4: el error del punto se desplaza a la vista aunque se pulse desde abajo', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.plato));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Cantidad'), 300, scrollable: find.byType(Scrollable).first);
    await t.tap(find.textContaining('Añadir al pedido'));
    await t.pumpAndSettle();
    final error = find.textContaining('Error: falta elegir el punto');
    expect(error.hitTestable(), findsOneWidget);
    expect(enRegionViva(t.getSemantics(error)), isTrue);
    h.dispose();
  });

  testWidgets('P5 al 200 %: «Eliminado» y «Deshacer» se ven junto al botón de envío', (t) async {
    pantallaMovil(t, escalaTexto: 2.0);
    final h = t.ensureSemantics();
    final s = mesaDePrueba(conPedido: true);
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.pedido));
    await t.pumpAndSettle();
    final eliminar = find.bySemanticsLabel('Eliminar Entrecot de ternera');
    await t.scrollUntilVisible(eliminar, 300, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(eliminar); // entero, no asomando bajo el bloque inferior
    await t.pumpAndSettle();
    await t.tap(eliminar);
    await t.pumpAndSettle();
    expect(find.text('Eliminado: Entrecot de ternera').hitTestable(), findsOneWidget);
    await t.tap(find.text('Deshacer'));
    await t.pumpAndSettle();
    expect(s.pedido.length, 2);
    h.dispose();
  });

  // ---- Fase 4: hallazgos de la prueba con TalkBack ----

  testWidgets('TalkBack: el título y las secciones tienen nivel de encabezado', (t) async {
    pantallaMovil(t);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    expect(orden.first, 'Carta, Mesa 12 · encabezado');
    expect(orden, contains('Entrantes · encabezado'));
    expect(t.getSemantics(find.text('Entrantes')).getSemanticsData().headingLevel, 2);
    h.dispose();
  });

  testWidgets('TalkBack: el bloque de mesa no añade una parada sin acción', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    final orden = ordenDeLectura(t);
    expect(orden.where((l) => l.contains('Acciones de la mesa')), isEmpty);
    expect(orden.last, 'Pedir la cuenta · botón');
    h.dispose();
  });

  testWidgets('TalkBack: el filtro dice «1 filtro activo» y no «1 activos»', (t) async {
    pantallaMovil(t);
    final s = mesaDePrueba()..aplicarFiltro({'Frutos de cáscara'});
    await t.pumpWidget(CartaClaraApp(estado: s, rutaInicial: Rutas.carta));
    await t.pumpAndSettle();
    expect(find.textContaining('· 1 filtro activo'), findsOneWidget);
    s.aplicarFiltro({'Gluten', 'Leche'});
    await t.pumpAndSettle();
    expect(find.textContaining('· 2 filtros activos'), findsOneWidget);
  });

  testWidgets('TalkBack: en P3 el recuento «Mostrar N platos» es región viva', (t) async {
    pantallaMovil(t, altoLogico: 2400);
    final h = t.ensureSemantics();
    await t.pumpWidget(CartaClaraApp(estado: mesaDePrueba(), rutaInicial: Rutas.filtro));
    await t.pumpAndSettle();
    await t.tap(find.text('Frutos de cáscara'));
    await t.pumpAndSettle();
    final boton = find.text('Mostrar 7 platos');
    expect(boton, findsOneWidget);
    expect(enRegionViva(t.getSemantics(boton)), isTrue);
    h.dispose();
  });
}
