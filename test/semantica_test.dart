import 'dart:ui' as ui;

import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:cartaclara/navigation/routes.dart';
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
    // Título con el número de mesa como valor, en primer lugar.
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
    expect(croquetas, contains('9,00 €'));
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
}
