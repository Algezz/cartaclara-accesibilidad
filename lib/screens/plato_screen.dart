import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P4 · Plato: detalle y configuración (RF02, RF04).
class PlatoScreen extends StatefulWidget {
  const PlatoScreen({super.key, required this.platoId});
  final int platoId;

  @override
  State<PlatoScreen> createState() => _PlatoScreenState();
}

class _PlatoScreenState extends State<PlatoScreen> {
  static const _puntos = ['Poco hecha', 'Al punto', 'Muy hecha'];
  String? _punto; // Obligatoria sin preselección (A09).
  int _cantidad = 1;
  bool _faltaPunto = false;

  @override
  Widget build(BuildContext context) {
    final p = platoPorId(widget.platoId);
    final tt = Theme.of(context).textTheme;
    return CcPantalla(
      titulo: p.nombre,
      volverA: 'Carta',
      cuerpo: [
        const FasesPedido(actual: 1),
        const SizedBox(height: CcSpace.e3),
        Text(euros(p.precioCentimos), style: tt.headlineSmall?.copyWith(color: CcColors.primario)),
        if (p.descripcion.isNotEmpty) Text(p.descripcion),
        const SizedBox(height: CcSpace.e4),
        Semantics(header: true, child: Text('Alérgenos', style: tt.titleMedium)),
        Text('${p.textoAlergenos}.'),
        if (p.agotado)
          const MensajeEstado(tipo: TipoMensaje.aviso, titulo: 'Agotado hoy',
              detalle: 'Este plato no se puede añadir al pedido. Pregunta al camarero por alternativas.'),
        if (p.pideElPunto && !p.agotado) ...[
          const SizedBox(height: CcSpace.e4),
          Semantics(header: true, child: Text('Punto de la carne (obligatorio: elige uno)', style: tt.titleMedium)),
          if (_faltaPunto)
            const MensajeEstado(tipo: TipoMensaje.error, titulo: 'falta elegir el punto de la carne.',
                detalle: 'Elige una opción para poder añadir el plato.'),
          RadioGroup<String>(
            groupValue: _punto,
            onChanged: (v) => setState(() { _punto = v; _faltaPunto = false; }),
            child: Column(
              children: [for (final o in _puntos) RadioListTile<String>(value: o, title: Text(o))],
            ),
          ),
        ],
        if (!p.agotado) ...[
          const SizedBox(height: CcSpace.e4),
          Semantics(header: true, child: Text('Cantidad', style: tt.titleMedium)),
          Row(
            children: [
              IconButton(
                tooltip: 'Quitar uno',
                onPressed: _cantidad > 1 ? () => setState(() => _cantidad--) : null,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: CcSpace.e4),
              Semantics(liveRegion: true, label: 'Cantidad $_cantidad', excludeSemantics: true,
                  child: Text('$_cantidad', style: tt.headlineSmall)),
              const SizedBox(width: CcSpace.e4),
              IconButton(
                tooltip: 'Añadir uno',
                onPressed: _cantidad < 9 ? () => setState(() => _cantidad++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ],
      inferior: BloqueMesa(
        encima: FilledButton(
          onPressed: p.agotado
              ? null
              : () {
                  if (p.pideElPunto && _punto == null) {
                    setState(() => _faltaPunto = true);
                    return;
                  }
                  MesaScope.of(context).anadir(LineaPedido(plato: p, cantidad: _cantidad, punto: _punto));
                  Navigator.of(context).pop();
                },
          child: Text(p.agotado ? 'No disponible' : 'Añadir al pedido · ${euros(p.precioCentimos * _cantidad)}'),
        ),
      ),
    );
  }
}
