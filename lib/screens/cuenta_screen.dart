import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P7 · Cuenta: total primero y aviso de platos sin enviar (RF09, RF10, PN-01).
class CuentaScreen extends StatelessWidget {
  const CuentaScreen({super.key, this.volverA = 'Carta'});

  /// Pantalla a la que vuelve «Volver» (la de origen).
  final String volverA;

  @override
  Widget build(BuildContext context) {
    final s = MesaScope.of(context);
    final tt = Theme.of(context).textTheme;
    return CcPantalla(
      titulo: 'Cuenta',
      volverA: volverA,
      cuerpo: [
        if (s.platosSinEnviar > 0) ...[
          MensajeEstado(
            tipo: TipoMensaje.aviso,
            titulo: 'Tienes ${s.platosSinEnviar} plato(s) sin enviar a cocina',
            detalle: 'No están en la cuenta.',
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacementNamed(Rutas.pedido),
            child: const Text('Revisar y enviar mi pedido'),
          ),
        ],
        if (s.cuentaPedida != null)
          MensajeEstado(
            tipo: TipoMensaje.exito,
            titulo: 'Cuenta pedida a las ${hora(s.cuentaPedida!)} (demostración)',
            detalle: 'El camarero te la traerá a la mesa.',
            accion: TextButton(onPressed: s.cancelarCuenta, child: const Text('Cancelar solicitud')),
          ),
        if (s.enviados.isEmpty)
          const MensajeEstado(tipo: TipoMensaje.info, titulo: 'Todavía no has enviado ningún pedido',
              detalle: 'La cuenta aparecerá aquí cuando lo hagas.')
        else ...[
          const SizedBox(height: CcSpace.e3),
          // Total primero y después el detalle (RF10, B12).
          TextoVoz('Total: ${euros(s.totalCuenta)}', style: tt.headlineSmall),
          const SizedBox(height: CcSpace.e3),
          Semantics(header: true, headingLevel: 2, child: Text('Detalle', style: tt.titleMedium)),
          for (final l in s.enviados)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: TextoVoz('${l.cantidad} × ${l.plato.nombre}'),
              // Cantidad, precio por unidad y opciones; el subtotal va a la derecha.
              subtitle: TextoVoz('${l.cantidad} × ${euros(l.unitario)}${l.opciones.isEmpty ? '' : ' · ${l.opciones}'}'),
              trailing: TextoVoz(euros(l.importe), style: tt.titleSmall),
            ),
        ],
        Text('El pago se hace con el camarero. No se cobra en la app.', style: tt.bodySmall),
      ],
      inferior: const BloqueMesa(),
    );
  }
}
