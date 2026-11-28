import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/cc_widgets.dart';
import '../theme/tokens.dart';

/// P6 · Resultado del envío (RF06). El fallo se muestra en P5, sin cambiar de
/// pantalla, para no perder el pedido ni el contexto (RF07).
class EnvioScreen extends StatelessWidget {
  const EnvioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final envio = MesaScope.of(context).envios.lastOrNull;
    final tt = Theme.of(context).textTheme;
    return CcPantalla(
      titulo: 'Pedido enviado',
      cuerpo: [
        const FasesPedido(actual: 3),
        const SizedBox(height: CcSpace.e3),
        // Número de pedido: confirma que el pedido llegó y que es el último paso (PN-05).
        MensajeEstado(
          tipo: TipoMensaje.exito,
          titulo: envio == null
              ? 'Pedido recibido en cocina (demostración)'
              : 'Pedido n.º ${envio.numero} recibido en cocina (demostración)',
          detalle: envio == null
              ? 'No hace falta hacer nada más.'
              : 'Enviado a las ${hora(envio.hora)}. No hace falta hacer nada más.',
        ),
        if (envio != null)
          for (final l in envio.lineas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: CcSpace.e1),
              child: TextoVoz(
                '${l.cantidad} × ${l.plato.nombre}${l.opciones.isEmpty ? '' : ' · ${l.opciones}'}',
                style: tt.bodyMedium,
              ),
            ),
      ],
      inferior: BloqueMesa(
        encima: FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Volver a la carta'),
        ),
      ),
    );
  }
}
