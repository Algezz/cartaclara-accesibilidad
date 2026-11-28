import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// PR14 · Filtrar, abrir un plato y cambiar la cantidad en 500 ms o menos.
/// 20 mediciones de cada acción: desde la pulsación hasta que se ve el resultado.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  String resumen(String accion, List<int> ms) {
    final media = ms.reduce((a, b) => a + b) / ms.length;
    final maximo = ms.reduce((a, b) => a > b ? a : b);
    final minimo = ms.reduce((a, b) => a < b ? a : b);
    return 'PR14 $accion: n=${ms.length} media=${media.toStringAsFixed(0)} ms '
        'min=$minimo ms max=$maximo ms valores=${ms.join(",")}';
  }

  /// Tiempo desde la pulsación hasta el primer fotograma en que se ve el
  /// resultado. Se para ahí: no se espera a que acaben la onda del toque ni la
  /// animación de la transición.
  Future<int> medir(WidgetTester t, Future<void> Function() accion, Finder resultado) async {
    final reloj = Stopwatch()..start();
    await accion();
    while (resultado.evaluate().isEmpty) {
      await t.pump(const Duration(milliseconds: 1));
      if (reloj.elapsedMilliseconds > 5000) fail('Sin resultado tras 5 s: $resultado');
    }
    final ms = reloj.elapsedMilliseconds;
    await t.pumpAndSettle();
    return ms;
  }

  testWidgets('PR14: 20 mediciones de filtrar, abrir un plato y cambiar la cantidad', (t) async {
    await arrancar(t);
    await entrarEnLaMesa(t);
    final filtrar = <int>[], abrir = <int>[], cantidad = <int>[];

    // Filtrar: en P3, marcar y aplicar «Gluten» hasta ver la carta filtrada.
    for (var i = 0; i < 20; i++) {
      await pulsar(t, find.textContaining('¿Tienes alguna alergia?'));
      await t.tap(find.text('Gluten'));
      await t.pumpAndSettle();
      filtrar.add(await medir(t, () => t.tap(boton('Mostrar')), find.textContaining('Mostrando')));
      await pulsar(t, find.text('Quitar filtros'));
    }

    // Abrir un plato desde la carta.
    for (var i = 0; i < 20; i++) {
      final plato = find.text('Croquetas caseras (6 uds.)');
      await t.ensureVisible(plato);
      await t.pumpAndSettle();
      abrir.add(await medir(t, () => t.tap(plato), find.byTooltip('Añadir uno de Croquetas caseras (6 uds.)')));
      // Cambiar la cantidad en la ficha (+ y −, alternando).
      final mas = find.byTooltip('Añadir uno de Croquetas caseras (6 uds.)');
      final menos = find.byTooltip('Quitar uno de Croquetas caseras (6 uds.)');
      cantidad.add(await medir(t, () => t.tap(mas), find.text('2')));
      cantidad.add(await medir(t, () => t.tap(menos), find.text('1')));
      await t.tap(find.bySemanticsLabel('Volver a Carta'));
      await t.pumpAndSettle();
    }

    final c20 = cantidad.take(20).toList();
    // ignore: avoid_print
    print(resumen('filtrar', filtrar));
    // ignore: avoid_print
    print(resumen('abrir_plato', abrir));
    // ignore: avoid_print
    print(resumen('cambiar_cantidad', c20));
    expect(filtrar.length, 20);
    expect(abrir.length, 20);
    expect(c20.length, 20);
  });
}
