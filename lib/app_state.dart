import 'package:flutter/widgets.dart';

import 'data/demo_data.dart';

/// Suplemento de un acompañamiento opcional (memoria v4, RF04).
const suplementoAcompanamiento = 150;

class LineaPedido {
  LineaPedido({required this.plato, this.cantidad = 1, this.punto, this.acompanamiento});
  final Plato plato;
  int cantidad;
  String? punto;

  /// Nulo equivale a «Sin extras».
  String? acompanamiento;
  int get unitario => plato.precioCentimos + (acompanamiento == null ? 0 : suplementoAcompanamiento);
  int get importe => unitario * cantidad;

  /// Opciones elegidas en texto, para P5, P6 y P7.
  String get opciones => [
        if (punto != null) punto!,
        if (acompanamiento != null) 'con ${acompanamiento!.toLowerCase()}',
      ].join(' · ');
}

/// Un envío a cocina con su número, para confirmarlo en P6 (PN-05).
class Envio {
  Envio(this.numero, this.hora, this.lineas);
  final String numero;
  final DateTime hora;
  final List<LineaPedido> lineas;
}

/// Estado de la mesa en memoria. Sin caducidad por inactividad (RNF-A10).
class MesaState extends ChangeNotifier {
  /// Hora actual; los tests la fijan para que las capturas no cambien.
  DateTime Function() reloj = DateTime.now;
  String? mesa;
  final Set<String> filtro = {};
  final List<LineaPedido> pedido = [];
  final List<LineaPedido> enviados = [];
  final List<Envio> envios = [];
  DateTime? camareroAvisado;
  // Resultados del bloque de mesa que se anuncian (prueba de R3): pulsar otra
  // vez «Camarero avisado» y cancelar el aviso no decían nada.
  bool camareroYaAvisado = false;
  bool camareroCancelado = false;
  DateTime? cuentaPedida;

  int get platosSinEnviar => pedido.fold(0, (s, l) => s + l.cantidad);
  int get totalSinEnviar => pedido.fold(0, (s, l) => s + l.importe);
  int get totalCuenta => enviados.fold(0, (s, l) => s + l.importe);

  void abrirMesa(String m) { mesa = m; notifyListeners(); }
  void aplicarFiltro(Set<String> f) { _limpiarAvisosMesa(); filtro..clear()..addAll(f); notifyListeners(); }
  void anadir(LineaPedido l) { _limpiarAvisosMesa(); pedido.add(l); notifyListeners(); }
  void eliminar(LineaPedido l) { pedido.remove(l); notifyListeners(); }
  void recuperar(int i, LineaPedido l) { pedido.insert(i, l); notifyListeners(); }
  void actualizar(LineaPedido l, {required int cantidad, String? punto, String? acompanamiento}) {
    l
      ..cantidad = cantidad
      ..punto = punto
      ..acompanamiento = acompanamiento;
    notifyListeners();
  }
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
    _limpiarAvisosMesa();
    envios.add(Envio((42 + envios.length).toString().padLeft(4, '0'), reloj(), [...pedido]));
    enviados.addAll(pedido);
    pedido.clear();
    notifyListeners();
    return true;
  }
  void avisarCamarero() {
    camareroYaAvisado = camareroAvisado != null;
    camareroCancelado = false;
    camareroAvisado ??= reloj();
    notifyListeners();
  }

  void cancelarCamarero() {
    camareroAvisado = null;
    camareroYaAvisado = false;
    camareroCancelado = true;
    notifyListeners();
  }

  /// «Aviso cancelado» y «ya avisado» desaparecen con la siguiente acción.
  void _limpiarAvisosMesa() {
    camareroYaAvisado = false;
    camareroCancelado = false;
  }

  /// No se registra la cuenta si aún no hay pedidos enviados (PN-01, semana 3).
  bool pedirCuenta() {
    _limpiarAvisosMesa();
    if (enviados.isEmpty) return false;
    cuentaPedida ??= reloj();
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
