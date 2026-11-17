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

/// Pulsa un elemento; si la lista aún no lo ha construido, baja hasta él.
Future<void> pulsar(WidgetTester t, Finder f) async {
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);
  }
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
