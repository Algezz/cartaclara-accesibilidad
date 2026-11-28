/// Datos de demostración de la carta (sin backend): los 12 platos del prototipo
/// de alta fidelidad (array DISHES), con los mismos alérgenos, trazas y agotados.
library;

const alergenos = <String>[
  'Gluten', 'Crustáceos', 'Huevo', 'Pescado', 'Cacahuete', 'Soja', 'Leche',
  'Frutos de cáscara', 'Apio', 'Mostaza', 'Sésamo', 'Sulfitos', 'Altramuces', 'Moluscos',
];

class Plato {
  const Plato({
    required this.id,
    required this.seccion,
    required this.nombre,
    required this.precioCentimos,
    this.descripcion = '',
    this.contiene = const [],
    this.trazas = const [],
    this.conInformacion = true,
    this.agotado = false,
    this.pideElPunto = false,
  });

  final int id;
  final String seccion;
  final String nombre;
  final int precioCentimos;
  final String descripcion;
  final List<String> contiene;
  final List<String> trazas;
  final bool conInformacion;
  final bool agotado;
  final bool pideElPunto;

  /// Texto de alérgenos que se muestra y se anuncia: nunca depende de iconos.
  String get textoAlergenos {
    if (!conInformacion) return 'Alérgenos: sin información';
    var t = contiene.isEmpty ? 'Sin alérgenos declarados' : 'Contiene: ${contiene.join(', ').toLowerCase()}';
    if (trazas.isNotEmpty) t += '. Puede contener trazas de: ${trazas.join(', ').toLowerCase()}';
    return t;
  }

  /// Un plato pasa el filtro si no contiene ni puede contener lo marcado y
  /// tiene información declarada.
  bool cumple(Set<String> filtro) =>
      filtro.isEmpty ||
      (conInformacion && !contiene.any(filtro.contains) && !trazas.any(filtro.contains));
}

/// Versión hablada de un texto con importes o cantidades: TalkBack recibía
/// «9,00 €» y «2 × Croquetas» tal cual. Lo que se ve no cambia.
String voz(String visible) => visible.replaceAll('\u00A0€', ' euros').replaceAll(' × ', ' por ');

/// Espacio de no separación: el importe y «€» no se parten de línea con texto grande.
String euros(int centimos) => '${(centimos / 100).toStringAsFixed(2).replaceAll('.', ',')}\u00A0€';

const carta = <Plato>[
  Plato(id: 1, seccion: 'Entrantes', nombre: 'Ensalada de la huerta', precioCentimos: 850,
      descripcion: 'Lechuga, tomate, cebolla y aceite de oliva.'),
  Plato(id: 2, seccion: 'Entrantes', nombre: 'Croquetas caseras (6 uds.)', precioCentimos: 900,
      descripcion: 'De jamón, con bechamel.', contiene: ['Gluten', 'Leche', 'Huevo']),
  Plato(id: 3, seccion: 'Entrantes', nombre: 'Ensalada de queso de cabra', precioCentimos: 1050,
      descripcion: 'Con nueces y vinagreta de miel.', contiene: ['Leche', 'Frutos de cáscara', 'Mostaza']),
  Plato(id: 4, seccion: 'Principales', nombre: 'Entrecot de ternera', precioCentimos: 1800,
      descripcion: '250 g a la plancha.', pideElPunto: true),
  Plato(id: 5, seccion: 'Principales', nombre: 'Merluza a la gallega', precioCentimos: 1600,
      descripcion: 'Con patata cocida y pimentón.', contiene: ['Pescado']),
  Plato(id: 6, seccion: 'Principales', nombre: 'Hamburguesa CartaClara', precioCentimos: 1350,
      descripcion: 'Pan brioche, ternera y queso.', contiene: ['Gluten', 'Leche', 'Huevo', 'Sésamo'],
      trazas: ['Frutos de cáscara'], pideElPunto: true),
  Plato(id: 7, seccion: 'Principales', nombre: 'Arroz del día', precioCentimos: 1400,
      descripcion: 'Consulta el arroz de hoy al camarero.', conInformacion: false),
  Plato(id: 8, seccion: 'Postres', nombre: 'Tarta de queso', precioCentimos: 600,
      descripcion: 'Con base de galleta.', contiene: ['Leche', 'Huevo', 'Gluten'], trazas: ['Frutos de cáscara']),
  Plato(id: 9, seccion: 'Postres', nombre: 'Fruta de temporada', precioCentimos: 450,
      descripcion: 'Según disponibilidad.'),
  Plato(id: 10, seccion: 'Postres', nombre: 'Brownie', precioCentimos: 650, descripcion: 'Con nueces.',
      contiene: ['Gluten', 'Huevo', 'Leche', 'Frutos de cáscara'], agotado: true),
  Plato(id: 11, seccion: 'Bebidas', nombre: 'Agua mineral 50 cl', precioCentimos: 200),
  Plato(id: 12, seccion: 'Bebidas', nombre: 'Refresco de cola', precioCentimos: 280),
];

Plato platoPorId(int id) => carta.firstWhere((p) => p.id == id);
