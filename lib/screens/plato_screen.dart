import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P4 · Plato: detalle y configuración (RF02, RF04). Con [editar] cambia las
/// opciones de una línea de Mi pedido (RF05).
///
/// Al salir devuelve a la pantalla anterior el mensaje de resultado, que esta
/// muestra y anuncia («Añadido al pedido…», «Cambios guardados…»).
class PlatoScreen extends StatefulWidget {
  const PlatoScreen({super.key, required this.platoId, this.editar});
  final int platoId;
  final LineaPedido? editar;

  @override
  State<PlatoScreen> createState() => _PlatoScreenState();
}

class _PlatoScreenState extends State<PlatoScreen> {
  // Términos de cocina explicados (A09).
  static const _puntos = {
    'Poco hecha': 'roja y jugosa por dentro',
    'Al punto': 'rosada por dentro',
    'Muy hecha': 'sin rosa por dentro',
  };
  static const _sinExtras = 'Sin extras';
  static const _acompanamientos = [_sinExtras, 'Patatas fritas', 'Ensalada'];

  late String? _punto = widget.editar?.punto; // Obligatoria sin preselección (A09).
  late String _acompanamiento = widget.editar?.acompanamiento ?? _sinExtras; // Opcional: «Sin extras».
  late int _cantidad = widget.editar?.cantidad ?? 1;
  bool _faltaPunto = false;
  // Región viva solo tras el primer cambio: si no, «Cantidad 1» se anunciaba al entrar.
  bool _cantidadCambiada = false;
  final _claveError = GlobalKey();

  void _confirmar(Plato p) {
    if (p.pideElPunto && _punto == null) {
      setState(() => _faltaPunto = true);
      // El botón está abajo y el error junto a las opciones: se desplaza hasta
      // él para que se vea y se construya (si no, TalkBack no lo lee).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _claveError.currentContext;
        if (c != null && c.mounted) {
          Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250));
        }
      });
      return;
    }
    final s = MesaScope.of(context);
    final acomp = p.pideElPunto && _acompanamiento != _sinExtras ? _acompanamiento : null;
    final String mensaje;
    if (widget.editar case final l?) {
      s.actualizar(l, cantidad: _cantidad, punto: _punto, acompanamiento: acomp);
      mensaje = 'Cambios guardados: $_cantidad × ${p.nombre}';
    } else {
      s.anadir(LineaPedido(plato: p, cantidad: _cantidad, punto: _punto, acompanamiento: acomp));
      mensaje = 'Añadido al pedido: $_cantidad × ${p.nombre}. Tu pedido: ${s.platosSinEnviar} plato(s), '
          '${euros(s.totalSinEnviar)}. Aún no se ha enviado.';
    }
    Navigator.of(context).pop(mensaje);
  }

  @override
  Widget build(BuildContext context) {
    final p = platoPorId(widget.platoId);
    final tt = Theme.of(context).textTheme;
    final unitario = p.precioCentimos + (p.pideElPunto && _acompanamiento != _sinExtras ? suplementoAcompanamiento : 0);
    final accion = widget.editar == null ? 'Añadir al pedido' : 'Guardar cambios';
    return CcPantalla(
      titulo: p.nombre,
      volverA: widget.editar == null ? 'Carta' : 'Mi pedido',
      cuerpo: [
        const FasesPedido(actual: 1),
        const SizedBox(height: CcSpace.e3),
        TextoVoz(euros(p.precioCentimos), style: tt.headlineSmall?.copyWith(color: CcColors.primario)),
        if (p.descripcion.isNotEmpty) Text(p.descripcion),
        const SizedBox(height: CcSpace.e4),
        Semantics(header: true, headingLevel: 2, child: Text('Alérgenos', style: tt.titleMedium)),
        Text('${p.textoAlergenos}.'),
        // «Trazas» se explica donde aparece (PN-03 de la semana 3).
        if (p.trazas.isNotEmpty)
          Text('Trazas: pequeñas cantidades que pueden pasar al plato en la cocina. Si tienes alergia, evítalas.',
              style: tt.bodySmall),
        if (p.agotado)
          const MensajeEstado(tipo: TipoMensaje.aviso, titulo: 'Agotado hoy',
              detalle: 'Este plato no se puede añadir al pedido. Pregunta al camarero por alternativas.'),
        if (p.pideElPunto && !p.agotado) ...[
          const SizedBox(height: CcSpace.e4),
          // Encabezado, error y opciones en un solo elemento de la lista: al
          // desaparecer el error, la lista ya no recrea las opciones y TalkBack
          // no pierde el foco de la opción elegida (prueba de R2).
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                  key: _claveError, // se desplaza hasta aquí: encabezado y error debajo
                  header: true,
                  headingLevel: 2,
                  child: Text('Punto de la carne (obligatorio: elige uno)', style: tt.titleMedium)),
              if (_faltaPunto)
                const MensajeEstado(tipo: TipoMensaje.error, titulo: 'falta elegir el punto de la carne.',
                    detalle: 'Elige una opción para poder añadir el plato.'),
              RadioGroup<String>(
                groupValue: _punto,
                onChanged: (v) => setState(() {
                  _punto = v;
                  _faltaPunto = false;
                }),
                child: Column(
                  children: [
                    for (final MapEntry(key: o, value: explicacion) in _puntos.entries)
                      RadioListTile<String>(value: o, title: Text(o), subtitle: Text(explicacion)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: CcSpace.e4),
          Semantics(header: true, headingLevel: 2, child: Text('Acompañamiento (opcional)', style: tt.titleMedium)),
          RadioGroup<String>(
            groupValue: _acompanamiento,
            onChanged: (v) => setState(() => _acompanamiento = v!),
            child: Column(
              children: [
                for (final o in _acompanamientos)
                  RadioListTile<String>(
                    value: o,
                    title: Text(o),
                    subtitle: o == _sinExtras ? null : TextoVoz('más ${euros(suplementoAcompanamiento)}'),
                  ),
              ],
            ),
          ),
        ],
        if (!p.agotado) ...[
          const SizedBox(height: CcSpace.e4),
          Semantics(header: true, headingLevel: 2, child: Text('Cantidad', style: tt.titleMedium)),
          // Orden explícito: −, cantidad, +. Sin él, TalkBack leía «Cantidad 1»
          // antes que «Quitar uno» (prueba de R2).
          Semantics(
            container: true,
            explicitChildNodes: true,
            // Centrada: a la izquierda quedaba fuera de la zona cómoda del pulgar
            // derecho al usar el móvil con una mano (prueba U03).
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // El nombre del plato va en el nombre accesible (memoria v4, apartado 23).
                Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: IconButton(
                    tooltip: 'Quitar uno de ${p.nombre}',
                    onPressed: _cantidad > 1 ? () => setState(() { _cantidad--; _cantidadCambiada = true; }) : null,
                    icon: const Icon(Icons.remove),
                  ),
                ),
                const SizedBox(width: CcSpace.e4),
                Semantics(
                    sortKey: const OrdinalSortKey(1),
                    liveRegion: _cantidadCambiada,
                    label: 'Cantidad $_cantidad',
                    excludeSemantics: true,
                    child: Text('$_cantidad', style: tt.headlineSmall)),
                const SizedBox(width: CcSpace.e4),
                Semantics(
                  sortKey: const OrdinalSortKey(2),
                  child: IconButton(
                    tooltip: 'Añadir uno de ${p.nombre}',
                    onPressed: _cantidad < 9 ? () => setState(() { _cantidad++; _cantidadCambiada = true; }) : null,
                    icon: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
      inferior: BloqueMesa(
        encima: FilledButton(
          onPressed: p.agotado ? null : () => _confirmar(p),
          child: TextoVoz(p.agotado ? 'No disponible' : '$accion · ${euros(unitario * _cantidad)}'),
        ),
      ),
    );
  }
}
