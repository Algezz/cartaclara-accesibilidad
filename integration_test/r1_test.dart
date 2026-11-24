import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// R1 · Consultar la carta y filtrar por alérgenos: del acceso a la mesa al
/// detalle de un plato compatible.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('R1: código erróneo, mesa, filtro y detalle de un plato', (t) async {
    await arrancar(t);
    await captura(t, 'P1_acceso');

    // Código corto: error con «Error:», el texto escrito se conserva.
    await t.enterText(find.byType(TextField), '12');
    await pulsar(t, find.text('Continuar'));
    expect(find.textContaining('Error: El código debe tener 4 cifras'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await captura(t, 'P1_error');

    // Código inexistente.
    await t.enterText(find.byType(TextField), '1234');
    await pulsar(t, find.text('Continuar'));
    expect(find.textContaining('Error: No hay ninguna mesa con el código 1234'), findsOneWidget);

    await entrarEnLaMesa(t);
    await captura(t, 'P2_carta');

    // Filtro: frutos de cáscara. Se ocultan también trazas y platos sin información.
    await pulsar(t, find.textContaining('¿Tienes alguna alergia?'));
    expect(find.text('Filtrar por alérgenos'), findsOneWidget);
    await pulsar(t, find.text('Frutos de cáscara'));
    await captura(t, 'P3_filtro');
    await pulsar(t, find.textContaining('Mostrar'));
    expect(find.textContaining('Mostrando 7 de 12 platos'), findsOneWidget);
    expect(find.text('Ensalada de queso de cabra'), findsNothing);
    expect(find.text('Arroz del día'), findsNothing);
    await captura(t, 'P2_carta_filtrada');

    // Detalle de un plato compatible, con precio y alérgenos en texto.
    await pulsar(t, find.text('Entrecot de ternera'));
    expect(find.text('18,00 €'), findsOneWidget);
    await buscar(t, find.text('Sin alérgenos declarados.')); // al 200 % queda más abajo
    expect(find.text('Sin alérgenos declarados.'), findsOneWidget);
    await captura(t, 'P4_plato');

    // Volver a la carta: el filtro sigue activo y se puede quitar.
    await pulsar(t, find.text('Carta'));
    await pulsar(t, find.text('Quitar filtros'));
    expect(find.textContaining('Mostrando'), findsNothing);
  });
}
