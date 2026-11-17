import 'package:flutter/material.dart';

import '../app_state.dart';
import '../screens/acceso_screen.dart';
import '../screens/carta_screen.dart';
import '../screens/cuenta_screen.dart';
import '../screens/envio_screen.dart';
import '../screens/filtro_screen.dart';
import '../screens/pedido_screen.dart';
import '../screens/plato_screen.dart';

/// Rutas de las 7 pantallas del inventario (memoria v3, apartado 17.1).
abstract final class Rutas {
  static const acceso = '/'; // P1
  static const carta = '/carta'; // P2
  static const filtro = '/filtro'; // P3
  static const plato = '/plato'; // P4 · argumento: id del plato (int)
  static const pedido = '/pedido'; // P5
  static const envio = '/envio'; // P6
  static const cuenta = '/cuenta'; // P7
}

/// Navegación base con [Navigator] estándar. Cada pantalla tiene un nombre de
/// ruta y un título propio, que TalkBack anuncia al cambiar de pantalla.
Route<dynamic> generarRuta(RouteSettings settings) {
  final Widget pantalla = switch (settings.name) {
    Rutas.acceso => const AccesoScreen(),
    Rutas.carta => const CartaScreen(),
    Rutas.filtro => const FiltroScreen(),
    Rutas.plato => switch (settings.arguments) {
        final LineaPedido l => PlatoScreen(platoId: l.plato.id, editar: l),
        final int id => PlatoScreen(platoId: id),
        _ => const PlatoScreen(platoId: 4),
      },
    Rutas.pedido => const PedidoScreen(),
    Rutas.envio => const EnvioScreen(),
    Rutas.cuenta => CuentaScreen(volverA: settings.arguments as String? ?? 'Carta'),
    _ => const CartaScreen(),
  };
  // Sin tipo fijo: P4 devuelve a la pantalla anterior el mensaje de resultado.
  return MaterialPageRoute<Object?>(settings: settings, builder: (_) => pantalla);
}

/// Nombre visible de cada pantalla, para el botón «Volver».
String nombreDeRuta(String? ruta) => switch (ruta) {
      Rutas.filtro => 'Filtro',
      Rutas.plato => 'Plato',
      Rutas.pedido => 'Mi pedido',
      Rutas.envio => 'Pedido enviado',
      _ => 'Carta',
    };
