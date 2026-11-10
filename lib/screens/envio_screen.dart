import 'package:flutter/material.dart';

import '../widgets/cc_widgets.dart';
import '../theme/tokens.dart';

/// P6 · Resultado del envío (RF06, RF07). En la semana 5 se simulará también el fallo.
class EnvioScreen extends StatelessWidget {
  const EnvioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CcPantalla(
      titulo: 'Pedido enviado',
      cuerpo: const [
        FasesPedido(actual: 3),
        SizedBox(height: CcSpace.e3),
        MensajeEstado(
          tipo: TipoMensaje.exito,
          titulo: 'Pedido recibido en cocina (demostración)',
          detalle: 'No hace falta hacer nada más.',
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
