import 'package:cartaclara/screens/pedido_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'comun.dart';

/// R2 · Componer y enviar el pedido: del primer plato a la confirmación de
/// cocina, con error de opción, corrección, Deshacer y fallo de envío.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('R2: añadir, corregir, deshacer, fallo de envío y reintento', (t) async {
    final s = await arrancar(t, falloEnvio: true);
    await entrarEnLaMesa(t);

    // Croquetas, 2 unidades.
    await pulsar(t, find.text('Croquetas caseras (6 uds.)'));
    await pulsar(t, find.byTooltip('Añadir uno de Croquetas caseras (6 uds.)'));
    expect(find.text('Cantidad'), findsOneWidget);
    await pulsar(t, boton('Añadir al pedido'));
    expect(find.textContaining('Añadido al pedido: 2 × Croquetas'), findsOneWidget);
    await captura(t, 'P2_anadido');

    // Entrecot: sin punto da error; con punto y patatas se añade.
    await pulsar(t, find.text('Entrecot de ternera'));
    await pulsar(t, boton('Añadir al pedido'));
    expect(find.textContaining('Error: falta elegir el punto de la carne'), findsOneWidget);
    await captura(t, 'P4_plato_error');
    await pulsar(t, find.text('Al punto'));
    await pulsar(t, find.text('Patatas fritas'));
    expect(boton('Añadir al pedido · 19,50 €'), findsOneWidget);
    await pulsar(t, boton('Añadir al pedido'));
    expect(s.platosSinEnviar, 3);

    // Mi pedido: cambiar el punto, eliminar y deshacer.
    await pulsar(t, boton('Revisar y enviar mi pedido'));
    expect(find.byType(PedidoScreen), findsOneWidget);
    await captura(t, 'P5_pedido');
    await pulsar(t, find.text('Cambiar'));
    await pulsar(t, find.text('Muy hecha'));
    await pulsar(t, boton('Guardar cambios'));
    expect(find.textContaining('Cambios guardados'), findsOneWidget);
    expect(s.pedido.last.punto, 'Muy hecha');
    await pulsar(t, find.bySemanticsLabel('Eliminar Croquetas caseras (6 uds.)'));
    expect(find.textContaining('Eliminado: Croquetas'), findsOneWidget);
    await captura(t, 'P5_eliminado');
    await pulsar(t, find.text('Deshacer'));
    expect(s.platosSinEnviar, 3);

    // Envío que falla: el pedido se conserva y no se cambia de pantalla.
    await pulsar(t, boton('Enviar pedido a cocina'));
    expect(find.textContaining('Error: no se ha podido enviar el pedido'), findsOneWidget);
    // Sigue en P5. Se mira la pantalla, no el título: al 200 % el título se
    // desplaza con el contenido y, con la lista abajo, no está construido.
    expect(find.byType(PedidoScreen), findsOneWidget);
    expect(s.platosSinEnviar, 3);
    await captura(t, 'P5_fallo_envio');

    // Reintento: un solo envío con número de pedido.
    await pulsar(t, boton('Reintentar el envío'));
    expect(find.textContaining('Pedido n.º 0042 recibido en cocina'), findsOneWidget);
    expect(s.envios.length, 1);
    expect(s.platosSinEnviar, 0);
    await captura(t, 'P6_envio');
  });
}
