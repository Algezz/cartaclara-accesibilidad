import 'package:cartaclara/app.dart';
import 'package:cartaclara/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Con `--dart-define=CAPTURAS=true` cada [captura] imprime una marca y espera
/// para que `tool/capturas_emulador.sh` haga `adb exec-out screencap`.
const conCapturas = bool.fromEnvironment('CAPTURAS');

Future<void> captura(WidgetTester t, String nombre) async {
  if (!conCapturas) return;
  await t.pumpAndSettle();
  // ignore: avoid_print
  print('CAPTURA:$nombre');
  await Future<void>.delayed(const Duration(seconds: 3));
}

/// Arranca la app real, sin estado de prueba.
Future<MesaState> arrancar(WidgetTester t, {bool falloEnvio = false}) async {
  final s = MesaState()..simularFallo = falloEnvio;
  await t.pumpWidget(CartaClaraApp(estado: s));
  await t.pumpAndSettle();
  return s;
}

/// Busca un elemento que la lista aún no ha construido: primero bajando y, si
/// no aparece, subiendo (al volver a una pantalla la lista puede estar desplazada).
Future<void> buscar(WidgetTester t, Finder f) async {
  if (f.evaluate().isNotEmpty) return;
  final lista = find.byType(Scrollable).first;
  try {
    await t.scrollUntilVisible(f, 300, scrollable: lista, maxScrolls: 30);
  } on StateError {
    await t.scrollUntilVisible(f, -300, scrollable: lista, maxScrolls: 30);
  }
}

/// Pulsa un elemento, desplazando la lista hasta él si hace falta.
Future<void> pulsar(WidgetTester t, Finder f) async {
  await buscar(t, f);
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// El botón principal con ese texto (no el texto de ayuda que lo menciona).
Finder boton(String texto) =>
    find.descendant(of: find.byType(FilledButton), matching: find.textContaining(texto));

/// P1 → P2 con el código de demostración.
Future<void> entrarEnLaMesa(WidgetTester t) async {
  await t.enterText(find.byType(TextField), '4821');
  await pulsar(t, find.text('Continuar'));
  await pulsar(t, find.text('Sí, ver la carta'));
  expect(find.text('Carta'), findsOneWidget);
}
