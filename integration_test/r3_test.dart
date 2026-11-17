import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// R3 · Llamar al camarero y pedir la cuenta: de la solicitud a ver el
/// importe y la confirmación, sin depender del sonido.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('R3: camarero, cuenta sin pedidos y cuenta con pedido enviado', (t) async {
    final s = await arrancar(t);
    await entrarEnLaMesa(t);

    // Camarero: confirmación en la misma pantalla, sin avisos duplicados.
    await pulsar(t, find.text('Llamar al camarero'));
    expect(find.textContaining('Camarero avisado a las'), findsOneWidget);
    await captura(t, 'P2_camarero');
    final avisado = s.camareroAvisado;
    await pulsar(t, find.textContaining('Camarero avisado ('));
    expect(s.camareroAvisado, avisado);
    await pulsar(t, find.text('Cancelar aviso'));
    expect(s.camareroAvisado, isNull);

    // Cuenta sin pedidos enviados: no se registra la solicitud.
    await pulsar(t, find.text('Pedir la cuenta'));
    expect(find.text('Cuenta'), findsOneWidget);
    expect(find.text('Todavía no has enviado ningún pedido'), findsOneWidget);
    expect(s.cuentaPedida, isNull);
    await pulsar(t, find.text('Carta'));

    // Con un pedido enviado, la cuenta queda pedida y el total va primero.
    await pulsar(t, find.text('Merluza a la gallega'));
    await pulsar(t, boton('Añadir al pedido'));
    await pulsar(t, boton('Revisar y enviar mi pedido'));
    await pulsar(t, boton('Enviar pedido a cocina'));
    await pulsar(t, find.text('Pedir la cuenta'));
    expect(find.textContaining('Cuenta pedida a las'), findsOneWidget);
    expect(find.text('Total: 16,00 €'), findsOneWidget);
    expect(s.cuentaPedida, isNotNull);
    await captura(t, 'P7_cuenta');
  });
}
