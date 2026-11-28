import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// PR14 · Filtrar, abrir un plato y cambiar la cantidad en 500 ms o menos.
/// 20 mediciones de cada acción: desde la pulsación hasta que la pantalla
/// queda quieta (incluye la transición de pantalla al abrir el plato).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  String resumen(String accion, List<int> ms) {
    final media = ms.reduce((a, b) => a + b) / ms.length;
    final maximo = ms.reduce((a, b) => a > b ? a : b);
    final minimo = ms.reduce((a, b) => a < b ? a : b);
    return 'PR14 $accion: n=${ms.length} media=${media.toStringAsFixed(0)} ms '
        'min=$minimo ms max=$maximo ms valores=${ms.join(",")}';
  }

  Future<int> medir(WidgetTester t, Future<void> Function() accion) async {
    final reloj = Stopwatch()..start();
    await accion();
    await t.pumpAndSettle();
    return reloj.elapsedMilliseconds;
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
      filtrar.add(await medir(t, () => t.tap(boton('Mostrar'))));
      await pulsar(t, find.text('Quitar filtros'));
    }

    // Abrir un plato desde la carta.
    for (var i = 0; i < 20; i++) {
      final plato = find.text('Croquetas caseras (6 uds.)');
      await t.ensureVisible(plato);
      await t.pumpAndSettle();
      abrir.add(await medir(t, () => t.tap(plato)));
      // Cambiar la cantidad en la ficha (+ y −, alternando).
      final mas = find.byTooltip('Añadir uno de Croquetas caseras (6 uds.)');
      final menos = find.byTooltip('Quitar uno de Croquetas caseras (6 uds.)');
      cantidad.add(await medir(t, () => t.tap(mas)));
      cantidad.add(await medir(t, () => t.tap(menos)));
      await t.pageBack();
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
