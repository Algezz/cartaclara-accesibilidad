import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// Tiempo simulado de envío a cocina: deja ver y anunciar el estado de carga.
const retrasoEnvio = Duration(milliseconds: 800);

/// P5 · Mi pedido: revisar, corregir, deshacer y enviar (RF05, RF06, RF07).
class PedidoScreen extends StatefulWidget {
  const PedidoScreen({super.key});

  @override
  State<PedidoScreen> createState() => _PedidoScreenState();
}

class _PedidoScreenState extends State<PedidoScreen> {
  (int, LineaPedido)? _eliminado;
  String? _guardado;
  bool _falloEnvio = false;
  bool _enviando = false;
  // Línea cuya cantidad acaba de cambiar: solo esa es región viva. Si lo
  // fueran todas, TalkBack las leía todas al entrar en la pantalla.
  LineaPedido? _cambiada;
  String? _recuperado;
  // Foco de entrada para llevar a TalkBack al control lógico tras eliminar o
  // deshacer (prueba de R2): si no, saltaba a otra línea o al título.
  final _focoDeshacer = FocusNode();
  final _focoEliminar = <LineaPedido, FocusNode>{};

  FocusNode _focoDe(LineaPedido l) => _focoEliminar.putIfAbsent(l, FocusNode.new);

  void _enfocarTrasFrame(FocusNode nodo) =>
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) nodo.requestFocus(); });

  @override
  void dispose() {
    _focoDeshacer.dispose();
    for (final n in _focoEliminar.values) {
      n.dispose();
    }
    super.dispose();
  }

  Future<void> _cambiar(LineaPedido l) async {
    setState(() {
      _guardado = null;
      _recuperado = null;
      _eliminado = null;
    });
    final r = await Navigator.of(context).pushNamed(Rutas.plato, arguments: l);
    if (mounted) setState(() => _guardado = r as String?);
  }

  Future<void> _enviar(MesaState s) async {
    // Botón desactivado mientras se envía: una doble pulsación no duplica el pedido (F01).
    setState(() {
      _enviando = true;
      _falloEnvio = false;
      _eliminado = null;
      _guardado = null;
      _recuperado = null;
    });
    await Future<void>.delayed(retrasoEnvio);
    if (!mounted) return;
    if (!s.enviar()) {
      setState(() {
        _enviando = false;
        _falloEnvio = true;
      });
      return;
    }
    Navigator.of(context).pushReplacementNamed(Rutas.envio);
  }

  @override
  Widget build(BuildContext context) {
    final s = MesaScope.of(context);
    final tt = Theme.of(context).textTheme;
    final total = euros(s.totalSinEnviar);
    final grande = MediaQuery.textScalerOf(context).scale(16) > 24;
    final botonEnviar = FilledButton(
      onPressed: _enviando ? null : () => _enviar(s),
      child: _enviando
          ? const Row(mainAxisSize: MainAxisSize.min, children: [
              // El estado ya lo anuncia el mensaje de arriba: el indicador es decorativo.
              ExcludeSemantics(
                child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 3)),
              ),
              SizedBox(width: CcSpace.e3),
              Flexible(child: Text('Enviando…')),
            ])
          : TextoVoz(_falloEnvio ? 'Reintentar el envío · $total' : 'Enviar pedido a cocina · $total'),
    );
    return CcPantalla(
      titulo: 'Mi pedido',
      volverA: 'Seguir eligiendo',
      cuerpo: [
        const FasesPedido(actual: 2),
        if (s.pedido.isEmpty) const MensajeEstado(tipo: TipoMensaje.info, titulo: 'Tu pedido está vacío'),
        for (final (i, l) in s.pedido.indexed)
          Card(
            // Clave por línea: al eliminar una, las demás no se recrean y
            // TalkBack no cambia de control por su cuenta.
            key: ObjectKey(l),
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
                    liveRegion: identical(l, _cambiada),
                    label: voz('${l.cantidad} × ${l.plato.nombre}, ${euros(l.importe)}'),
                    excludeSemantics: true,
                    child: Row(children: [
                      Expanded(child: Text('${l.cantidad} × ${l.plato.nombre}', style: tt.titleSmall)),
                      Text(euros(l.importe), style: tt.titleSmall),
                    ]),
                  ),
                  if (l.opciones.isNotEmpty) Text(l.opciones, style: tt.bodySmall),
                  const SizedBox(height: CcSpace.e2),
                  // 12 px también entre filas: «Eliminar» puede bajar junto a − / + (memoria v4, 19.3).
                  Wrap(spacing: CcSpace.e3, runSpacing: CcSpace.e3, children: [
                    IconButton(
                      tooltip: 'Quitar uno de ${l.plato.nombre}',
                      onPressed: l.cantidad > 1 && !_enviando
                          ? () => setState(() {
                                l.cantidad--;
                                _cambiada = l;
                              })
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      tooltip: 'Añadir uno de ${l.plato.nombre}',
                      // Mismo límite que en la ficha del plato (1 a 9): RC-01 de la revisión cruzada.
                      onPressed: l.cantidad < 9 && !_enviando
                          ? () => setState(() {
                                l.cantidad++;
                                _cambiada = l;
                              })
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                    if (l.plato.pideElPunto)
                      OutlinedButton.icon(
                        onPressed: _enviando ? null : () => _cambiar(l),
                        icon: const Icon(Icons.edit),
                        label: Text('Cambiar', semanticsLabel: 'Cambiar opciones de ${l.plato.nombre}'),
                      ),
                    // Acción destructiva separada, con texto e icono, y con Deshacer.
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: CcColors.error,
                        side: const BorderSide(color: CcColors.error, width: 2),
                      ),
                      focusNode: _focoDe(l),
                      onPressed: _enviando
                          ? null
                          : () {
                              setState(() {
                                _eliminado = (i, l);
                                _recuperado = null;
                                s.eliminar(l);
                              });
                              _enfocarTrasFrame(_focoDeshacer);
                            },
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
          TextoVoz('Total: $total', style: tt.titleLarge),
          Text(
              'El pedido no se envía hasta que pulses «Enviar pedido a cocina». '
              'Al enviarlo llega a cocina y después puedes seguir pidiendo.',
              style: tt.bodySmall),
        ],
      ],
      // Los mensajes de resultado van en el bloque fijo, junto al botón que los
      // provoca: dentro de la lista quedaban fuera de la pantalla si estaba
      // desplazada y TalkBack no los leía (comprobado en el emulador).
      inferior: BloqueMesa(
        encima: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_enviando)
              const MensajeEstado(tipo: TipoMensaje.info, anunciar: true, titulo: 'Enviando el pedido a cocina…'),
            // Con texto grande, el error ocupa todo el bloque inferior y el botón
            // quedaba debajo: en ese caso «Reintentar» va primero (auditoría).
            if (s.pedido.isNotEmpty && grande && _falloEnvio) botonEnviar,
            if (_falloEnvio)
              const MensajeEstado(
                tipo: TipoMensaje.error,
                titulo: 'no se ha podido enviar el pedido.',
                detalle:
                    'No se ha perdido nada: tu pedido sigue guardado. Comprueba la conexión y vuelve a intentarlo.',
              ),
            if (_guardado != null) MensajeEstado(tipo: TipoMensaje.exito, titulo: _guardado!),
            if (_eliminado != null)
              MensajeEstado(
                tipo: TipoMensaje.info,
                anunciar: true,
                titulo: 'Eliminado: ${_eliminado!.$2.plato.nombre}',
                accion: TextButton(
                  focusNode: _focoDeshacer,
                  onPressed: () {
                    final (i, l) = _eliminado!;
                    setState(() {
                      s.recuperar(i, l);
                      _eliminado = null;
                      _recuperado = 'Recuperado: ${l.plato.nombre}';
                    });
                    // De vuelta al «Eliminar» de la línea recuperada, donde se estaba.
                    _enfocarTrasFrame(_focoDe(l));
                  },
                  child: const Text('Deshacer'),
                ),
              ),
            if (_recuperado != null) MensajeEstado(tipo: TipoMensaje.info, anunciar: true, titulo: _recuperado!),
            if (s.pedido.isNotEmpty && !(grande && _falloEnvio)) botonEnviar,
          ],
        ),
      ),
    );
  }
}
