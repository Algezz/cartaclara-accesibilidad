import 'package:flutter/widgets.dart';

import 'data/demo_data.dart';

class LineaPedido {
  LineaPedido({required this.plato, this.cantidad = 1, this.punto});
  final Plato plato;
  int cantidad;
  String? punto;
  int get importe => plato.precioCentimos * cantidad;
}

/// Estado de la mesa en memoria. Sin caducidad por inactividad (RNF-A10).
class MesaState extends ChangeNotifier {
  String? mesa;
  final Set<String> filtro = {};
  final List<LineaPedido> pedido = [];
  final List<LineaPedido> enviados = [];
  DateTime? camareroAvisado;
  DateTime? cuentaPedida;

  int get platosSinEnviar => pedido.fold(0, (s, l) => s + l.cantidad);
  int get totalSinEnviar => pedido.fold(0, (s, l) => s + l.importe);
  int get totalCuenta => enviados.fold(0, (s, l) => s + l.importe);

  void abrirMesa(String m) { mesa = m; notifyListeners(); }
  void aplicarFiltro(Set<String> f) { filtro..clear()..addAll(f); notifyListeners(); }
  void anadir(LineaPedido l) { pedido.add(l); notifyListeners(); }
  void eliminar(LineaPedido l) { pedido.remove(l); notifyListeners(); }
  void recuperar(int i, LineaPedido l) { pedido.insert(i, l); notifyListeners(); }
  /// Simula un fallo de conexión al enviar (para probar el mensaje de error).
  /// Se activa con `flutter run --dart-define=FALLO_ENVIO=true`.
  bool simularFallo = const bool.fromEnvironment('FALLO_ENVIO');

  /// Devuelve false si el envío falla. En ese caso el pedido no se pierde.
  bool enviar() {
    if (simularFallo) {
      simularFallo = false; // el reintento sale bien
      notifyListeners();
      return false;
    }
    enviados.addAll(pedido);
    pedido.clear();
    notifyListeners();
    return true;
  }
  void avisarCamarero() { camareroAvisado ??= DateTime.now(); notifyListeners(); }
  void cancelarCamarero() { camareroAvisado = null; notifyListeners(); }

  /// No se registra la cuenta si aún no hay pedidos enviados (PN-01, semana 3).
  bool pedirCuenta() {
    if (enviados.isEmpty) return false;
    cuentaPedida ??= DateTime.now();
    notifyListeners();
    return true;
  }

  void cancelarCuenta() { cuentaPedida = null; notifyListeners(); }
}

/// Acceso al estado desde cualquier pantalla sin paquetes externos.
class MesaScope extends InheritedNotifier<MesaState> {
  const MesaScope({super.key, required MesaState state, required super.child}) : super(notifier: state);

  static MesaState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MesaScope>()!.notifier!;
}

String hora(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

@visibleForTesting
MesaState mesaDePrueba({bool conPedido = false}) {
  final s = MesaState()..mesa = '12';
  if (conPedido) {
    s.pedido
      ..add(LineaPedido(plato: platoPorId(2)))
      ..add(LineaPedido(plato: platoPorId(4), punto: 'Al punto'));
  }
  return s;
}
