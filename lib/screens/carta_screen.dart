import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P2 · Carta: secciones con encabezado y alérgenos en texto (RF02, A05).
class CartaScreen extends StatelessWidget {
  const CartaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = MesaScope.of(context);
    final visibles = carta.where((p) => p.cumple(s.filtro)).toList();
    final secciones = {for (final p in carta) p.seccion};
    final tt = Theme.of(context).textTheme;
    return CcPantalla(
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
          onPressed: () => Navigator.of(context).pushNamed(Rutas.filtro),
          icon: const Icon(Icons.filter_list),
          label: Text('¿Tienes alguna alergia? Filtrar la carta por alérgenos · '
              '${s.filtro.isEmpty ? 'ningún filtro activo' : '${s.filtro.length} activos'}'),
        ),
        if (s.filtro.isNotEmpty)
          MensajeEstado(
            tipo: TipoMensaje.info,
            titulo: 'Mostrando ${visibles.length} de ${carta.length} platos',
            detalle: 'Sin: ${s.filtro.join(', ').toLowerCase()}. Se ocultan también los platos con posibles trazas o sin información.',
            accion: TextButton(onPressed: () => s.aplicarFiltro({}), child: const Text('Quitar filtros')),
          ),
        for (final sec in secciones)
          if (visibles.any((p) => p.seccion == sec)) ...[
            Padding(
              padding: const EdgeInsets.only(top: CcSpace.e5, bottom: CcSpace.e2),
              child: Semantics(header: true, child: Text(sec, style: tt.titleMedium)),
            ),
            for (final p in visibles.where((p) => p.seccion == sec)) _FilaPlato(plato: p),
          ],
      ],
      inferior: const BloqueMesa(mostrarPedido: true),
    );
  }
}

class _FilaPlato extends StatelessWidget {
  const _FilaPlato({required this.plato});
  final Plato plato;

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
              onTap: () => Navigator.of(context).pushNamed(Rutas.plato, arguments: plato.id),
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
                              const Text('Agotado hoy', style: TextStyle(fontWeight: FontWeight.w700, color: CcColors.sobreDeshabilitado)),
                            Text(plato.textoAlergenos, style: tt.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: CcSpace.e3),
                      Text(euros(plato.precioCentimos), style: tt.titleSmall?.copyWith(color: CcColors.primario)),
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
