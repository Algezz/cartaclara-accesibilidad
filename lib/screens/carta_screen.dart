import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P2 · Carta: secciones con encabezado y alérgenos en texto (RF02, A05).
class CartaScreen extends StatefulWidget {
  const CartaScreen({super.key});

  @override
  State<CartaScreen> createState() => _CartaScreenState();
}

class _CartaScreenState extends State<CartaScreen> {
  /// Resultado que devuelve P4 al añadir un plato (A08: se ve y se anuncia).
  String? _aviso;

  Future<void> _abrirPlato(int id) async {
    setState(() => _aviso = null);
    final r = await Navigator.of(context).pushNamed(Rutas.plato, arguments: id);
    if (mounted) setState(() => _aviso = r as String?);
  }

  @override
  Widget build(BuildContext context) {
    final s = MesaScope.of(context);
    final visibles = carta.where((p) => p.cumple(s.filtro)).toList();
    final secciones = {for (final p in carta) p.seccion};
    final tt = Theme.of(context).textTheme;
    // Al desplazar la carta se quita «Añadido al pedido»: ya se ha visto y
    // anunciado, y con texto grande dejaba solo una franja de carta (prueba U01).
    return NotificationListener<UserScrollNotification>(
      onNotification: (n) {
        if (_aviso != null && n.direction != ScrollDirection.idle) setState(() => _aviso = null);
        return false;
      },
      child: CcPantalla(
        titulo: 'Carta',
        cuerpo: [
          // Botón de filtro destacado (PN-02 de la semana 3).
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: CcColors.primarioContenedor,
              foregroundColor: CcColors.sobrePrimarioContenedor,
              alignment: Alignment.centerLeft,
              side: const BorderSide(color: CcColors.primario, width: 2),
            ),
            onPressed: () {
              setState(() => _aviso = null);
              Navigator.of(context).pushNamed(Rutas.filtro);
            },
            icon: const Icon(Icons.filter_list),
            label: Text('¿Tienes alguna alergia? Filtrar la carta por alérgenos · ${switch (s.filtro.length) {
              0 => 'ningún filtro activo',
              1 => '1 filtro activo', // antes «1 activos» (fase 4)
              final n => '$n filtros activos',
            }}'),
          ),
          if (s.filtro.isNotEmpty)
            MensajeEstado(
              tipo: TipoMensaje.info,
              titulo: 'Mostrando ${visibles.length} de ${carta.length} platos',
              detalle:
                  'Sin: ${s.filtro.join(', ').toLowerCase()}. Se ocultan también los platos con posibles trazas o sin información.',
              accion: TextButton(onPressed: () => s.aplicarFiltro({}), child: const Text('Quitar filtros')),
            ),
          if (visibles.isEmpty)
            const MensajeEstado(
                tipo: TipoMensaje.aviso,
                anunciar: true,
                titulo: 'Ningún plato cumple todos los filtros',
                detalle: 'Quita algún alérgeno o pregunta al camarero.'),
          for (final sec in secciones)
            if (visibles.any((p) => p.seccion == sec)) ...[
              Padding(
                padding: const EdgeInsets.only(top: CcSpace.e5, bottom: CcSpace.e2),
                child: Semantics(header: true, headingLevel: 2, child: Text(sec, style: tt.titleMedium)),
              ),
              for (final p in visibles.where((p) => p.seccion == sec))
                _FilaPlato(plato: p, onTap: () => _abrirPlato(p.id)),
            ],
        ],
        // El resultado va en el bloque fijo: dentro de la lista quedaba fuera de
        // la pantalla si la carta estaba desplazada, y TalkBack no lo leía.
        inferior: BloqueMesa(
          mostrarPedido: true,
          encima: _aviso == null ? null : MensajeEstado(tipo: TipoMensaje.exito, titulo: _aviso!),
        ),
      ),
    );
  }
}

class _FilaPlato extends StatelessWidget {
  const _FilaPlato({required this.plato, required this.onTap});
  final Plato plato;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    // Semantics explícito: MergeSemantics por fuera del InkWell para que
    // TalkBack tenga una sola parada con nombre, alérgenos, precio, rol de
    // botón y la acción de abrir el plato en el mismo nodo.
    return Padding(
      padding: const EdgeInsets.only(bottom: CcSpace.e2),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: plato.agotado ? CcColors.deshabilitado : CcColors.fondo,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: CcColors.borde),
              borderRadius: BorderRadius.circular(CcRadius.m),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(CcRadius.m),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: CcTarget.principal),
                child: Padding(
                  padding: const EdgeInsets.all(CcSpace.e3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plato.nombre, style: tt.titleSmall),
                            if (plato.agotado)
                              const Text('Agotado hoy',
                                  style: TextStyle(fontWeight: FontWeight.w700, color: CcColors.sobreDeshabilitado)),
                            Text(plato.textoAlergenos, style: tt.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: CcSpace.e3),
                      TextoVoz(euros(plato.precioCentimos), style: tt.titleSmall?.copyWith(color: CcColors.primario)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
