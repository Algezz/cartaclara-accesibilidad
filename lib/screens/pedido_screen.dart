import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P5 · Mi pedido: revisar, corregir, deshacer y enviar (RF05, RF06).
class PedidoScreen extends StatefulWidget {
  const PedidoScreen({super.key});

  @override
  State<PedidoScreen> createState() => _PedidoScreenState();
}

class _PedidoScreenState extends State<PedidoScreen> {
  (int, LineaPedido)? _eliminado;
  bool _falloEnvio = false;

  @override
  Widget build(BuildContext context) {
    final s = MesaScope.of(context);
    final tt = Theme.of(context).textTheme;
    return CcPantalla(
      titulo: 'Mi pedido',
      volverA: 'Seguir eligiendo',
      cuerpo: [
        const FasesPedido(actual: 2),
        if (_falloEnvio)
          const MensajeEstado(
            tipo: TipoMensaje.error,
            titulo: 'no se ha podido enviar el pedido.',
            detalle: 'No se ha perdido nada: tu pedido sigue guardado. Comprueba la conexión y vuelve a intentarlo.',
          ),
        if (_eliminado != null)
          MensajeEstado(
            tipo: TipoMensaje.info,
            anunciar: true,
            titulo: 'Eliminado: ${_eliminado!.$2.plato.nombre}',
            accion: TextButton(
              onPressed: () => setState(() { s.recuperar(_eliminado!.$1, _eliminado!.$2); _eliminado = null; }),
              child: const Text('Deshacer'),
            ),
          ),
        if (s.pedido.isEmpty) const MensajeEstado(tipo: TipoMensaje.info, titulo: 'Tu pedido está vacío'),
        for (final (i, l) in s.pedido.indexed)
          Card(
            margin: const EdgeInsets.symmetric(vertical: CcSpace.e2),
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: CcColors.borde),
              borderRadius: BorderRadius.circular(CcRadius.m),
            ),
            child: Padding(
              padding: const EdgeInsets.all(CcSpace.e3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Al cambiar la cantidad, TalkBack lee la línea actualizada.
                  Semantics(
                    liveRegion: true,
                    label: '${l.cantidad} × ${l.plato.nombre}, ${euros(l.importe)}',
                    excludeSemantics: true,
                    child: Row(children: [
                      Expanded(child: Text('${l.cantidad} × ${l.plato.nombre}', style: tt.titleSmall)),
                      Text(euros(l.importe), style: tt.titleSmall),
                    ]),
                  ),
                  if (l.punto != null) Text(l.punto!, style: tt.bodySmall),
                  const SizedBox(height: CcSpace.e2),
                  Wrap(spacing: CcSpace.e3, runSpacing: CcSpace.e2, children: [
                    IconButton(
                      tooltip: 'Quitar uno de ${l.plato.nombre}',
                      onPressed: l.cantidad > 1 ? () => setState(() => l.cantidad--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      tooltip: 'Añadir uno de ${l.plato.nombre}',
                      // Mismo límite que en la ficha del plato (1 a 9): RC-01 de la revisión cruzada.
                      onPressed: l.cantidad < 9 ? () => setState(() => l.cantidad++) : null,
                      icon: const Icon(Icons.add),
                    ),
                    // Acción destructiva separada, con texto e icono, y con Deshacer.
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CcColors.error,
                        side: const BorderSide(color: CcColors.error, width: 2),
                      ),
                      onPressed: () => setState(() { _eliminado = (i, l); s.eliminar(l); }),
                      icon: const Icon(Icons.delete),
                      label: Text('Eliminar', semanticsLabel: 'Eliminar ${l.plato.nombre}'),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        if (s.pedido.isNotEmpty) ...[
          const SizedBox(height: CcSpace.e3),
          Text('Total: ${euros(s.totalSinEnviar)}', style: tt.titleLarge),
          Text('El pedido no se envía hasta que pulses «Enviar pedido a cocina». '
              'Al enviarlo llega a cocina y después puedes seguir pidiendo.', style: tt.bodySmall),
        ],
      ],
      inferior: BloqueMesa(
        encima: s.pedido.isEmpty
            ? null
            : FilledButton(
                onPressed: () {
                  if (!s.enviar()) {
                    setState(() => _falloEnvio = true);
                    return;
                  }
                  Navigator.of(context).pushReplacementNamed(Rutas.envio);
                },
                child: Text(_falloEnvio
                    ? 'Reintentar el envío · ${euros(s.totalSinEnviar)}'
                    : 'Enviar pedido a cocina · ${euros(s.totalSinEnviar)}'),
              ),
      ),
    );
  }
}
