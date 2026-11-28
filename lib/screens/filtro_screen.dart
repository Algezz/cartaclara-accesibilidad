import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../widgets/cc_widgets.dart';
import '../theme/tokens.dart';

/// P3 · Filtro de alérgenos a pantalla completa (RF03). Widgets estándar:
/// [CheckboxListTile] ya expone nombre, rol «casilla» y estado marcado.
class FiltroScreen extends StatefulWidget {
  const FiltroScreen({super.key});

  @override
  State<FiltroScreen> createState() => _FiltroScreenState();
}

class _FiltroScreenState extends State<FiltroScreen> {
  late final Set<String> _borrador = {...MesaScope.of(context).filtro};
  // Región viva solo tras el primer cambio: si no, «Mostrar N platos» se anunciaba al entrar.
  bool _cambiado = false;

  @override
  Widget build(BuildContext context) {
    final n = carta.where((p) => p.cumple(_borrador)).length;
    return CcPantalla(
      titulo: 'Filtrar por alérgenos',
      volverA: 'Carta (sin cambios)',
      cuerpo: [
        const Text('Marca lo que no puedes tomar. Se ocultarán los platos que lo contengan, los que '
            'puedan tener trazas (pequeñas cantidades que pasan al plato en la cocina) y los que no tengan información.'),
        const SizedBox(height: CcSpace.e3),
        for (final a in alergenos)
          CheckboxListTile(
            value: _borrador.contains(a),
            onChanged: (v) => setState(() { v! ? _borrador.add(a) : _borrador.remove(a); _cambiado = true; }),
            title: Text(a),
            // El nombre oficial no es el de la calle: quien busca «frutos secos»
            // dudaba entre este y «Cacahuete» (prueba T1).
            subtitle: a == 'Frutos de cáscara' ? const Text('Frutos secos: nueces, almendras, avellanas…') : null,
            controlAffinity: ListTileControlAffinity.leading,
          ),
        const SizedBox(height: CcSpace.e3),
        Text('Información declarada por el restaurante de demostración. Si tienes una alergia grave, '
            'confírmalo también con el personal.', style: Theme.of(context).textTheme.bodySmall),
      ],
      inferior: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () {
              MesaScope.of(context).aplicarFiltro(_borrador);
              Navigator.of(context).pop();
            },
            // Región viva: al marcar una casilla, TalkBack lee el nuevo recuento
            // (antes solo decía «seleccionado», fase 4).
            child: Semantics(liveRegion: _cambiado, child: Text('Mostrar $n platos')),
          ),
          const SizedBox(height: CcSpace.e3),
          // Como en el prototipo. Desactivado si no hay nada marcado; al pulsarlo,
          // la región viva de arriba anuncia el nuevo recuento.
          OutlinedButton(
            onPressed: _borrador.isEmpty
                ? null
                : () => setState(() {
                      _borrador.clear();
                      _cambiado = true;
                    }),
            child: const Text('Desmarcar todo'),
          ),
        ],
      ),
    );
  }
}
