import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// PR06 · R1, R2 y R3 solo con pulsaciones: ninguna acción necesita arrastrar
/// ni mantener pulsado. Si un control no se ve, se desplaza la pantalla hasta él
/// (desplazamiento estándar, el mismo que hace TalkBack al pasar de elemento) y
/// se cuenta.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  var pulsaciones = 0;
  final desplazamientos = <String>[];
  Future<void> toca(WidgetTester t, Finder f) async {
    if (f.hitTestable().evaluate().isEmpty) {
      desplazamientos.add(f.toString());
      await buscar(t, f); // la lista aún no lo ha construido
      await t.ensureVisible(f);
      await t.pumpAndSettle();
    }
    expect(f.hitTestable(), findsOneWidget, reason: 'visible: $f');
    await t.tap(f.hitTestable());
    await t.pumpAndSettle();
    pulsaciones++;
  }

  testWidgets('PR06: R1–R3 solo con pulsaciones', (t) async {
    final s = await arrancar(t);
    // R1: código, carta, filtro y plato.
    await toca(t, find.byType(TextField));
    await t.enterText(find.byType(TextField), '4821');
    await toca(t, find.text('Continuar'));
    await toca(t, find.text('Sí, ver la carta'));
    await toca(t, find.textContaining('¿Tienes alguna alergia?'));
    await toca(t, find.text('Frutos de cáscara'));
    await toca(t, boton('Mostrar'));
    expect(find.textContaining('Mostrando 7 de 12 platos'), findsOneWidget);
    await toca(t, find.text('Entrecot de ternera'));
    expect(find.text('Sin alérgenos declarados.'), findsOneWidget);
    // R2: punto, cantidad, añadir, revisar y enviar.
    await toca(t, find.text('Al punto'));
    await toca(t, find.byTooltip('Añadir uno de Entrecot de ternera'));
    await toca(t, boton('Añadir al pedido'));
    await toca(t, boton('Revisar y enviar mi pedido'));
    await toca(t, boton('Enviar pedido a cocina'));
    expect(find.textContaining('Pedido n.º 0042 recibido en cocina'), findsOneWidget);
    // R3: camarero y cuenta.
    await toca(t, boton('Volver a la carta'));
    await toca(t, find.text('Llamar al camarero'));
    expect(find.textContaining('Camarero avisado a las'), findsOneWidget);
    await toca(t, find.text('Pedir la cuenta'));
    expect(find.text('Total: 36,00 €'), findsOneWidget);
    expect(s.cuentaPedida, isNotNull);
    // ignore: avoid_print
    print('PR06 pulsaciones=$pulsaciones arrastres=0 pulsaciones_largas=0 desplazamientos=${desplazamientos.length} $desplazamientos');
  });
}
