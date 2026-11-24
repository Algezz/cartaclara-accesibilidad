import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Móvil de referencia: 360 × 780 puntos lógicos (1080 × 2340 a 3x).
void pantallaMovil(WidgetTester t, {double altoLogico = 780, double escalaTexto = 1.0}) {
  t.view.physicalSize = Size(1080, altoLogico * 3);
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = escalaTexto;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
}

/// En los tests Flutter dibuja con una fuente de bloques. Para que las
/// capturas se parezcan a la app se cargan Atkinson Hyperlegible y los iconos.
Future<void> cargarFuentes() async {
  Future<void> cargar(String familia, List<File> archivos) async {
    final existentes = archivos.where((f) => f.existsSync()).toList();
    if (existentes.isEmpty) return;
    final loader = FontLoader(familia);
    for (final f in existentes) {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await loader.load();
  }

  await cargar('AtkinsonHyperlegible', [
    File('assets/fonts/AtkinsonHyperlegible-Regular.ttf'),
    File('assets/fonts/AtkinsonHyperlegible-Bold.ttf'),
  ]);

  // MaterialIcons está en la caché del SDK de Flutter.
  final candidatos = <File>[];
  final raiz = Platform.environment['FLUTTER_ROOT'];
  if (raiz != null) {
    candidatos.add(File('$raiz/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
  }
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidatos.add(File('${dir.path}/artifacts/material_fonts/MaterialIcons-Regular.otf'));
    candidatos.add(File('${dir.path}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
    dir = dir.parent;
  }
  await cargar('MaterialIcons', candidatos);
}

/// Texto que anunciaría un lector de pantalla para un nodo semántico.
String describirNodo(SemanticsNode n) {
  final d = n.getSemanticsData();
  // Mismo orden que Android (AccessibilityBridge.getValueLabelHint): valor,
  // etiqueta y pista. En los campos de texto, la etiqueta va primero.
  // ignore: deprecated_member_use
  final campo = d.hasFlag(ui.SemanticsFlag.isTextField);
  final partes = <String>[
    if (campo && d.label.isNotEmpty) d.label,
    if (d.value.isNotEmpty) d.value,
    if (!campo && d.label.isNotEmpty) d.label,
    if (d.tooltip.isNotEmpty) d.tooltip,
  ];
  if (partes.isEmpty) return '';
  // Android solo marca como encabezado un nodo con nivel (headingLevel > 0).
  // ignore: deprecated_member_use
  final rol = d.hasFlag(ui.SemanticsFlag.isHeader) && d.headingLevel > 0
      ? 'encabezado'
      // ignore: deprecated_member_use
      : d.hasFlag(ui.SemanticsFlag.isInMutuallyExclusiveGroup)
          ? 'opción'
          // ignore: deprecated_member_use
          : d.hasFlag(ui.SemanticsFlag.hasCheckedState)
              ? 'casilla'
              // ignore: deprecated_member_use
              : d.hasFlag(ui.SemanticsFlag.isTextField)
                  ? 'campo de texto'
                  // ignore: deprecated_member_use
                  : d.hasFlag(ui.SemanticsFlag.isButton)
                      ? 'botón'
                      : d.hasAction(ui.SemanticsAction.tap)
                          ? 'activable'
                          : '';
  // ignore: deprecated_member_use
  final estado = d.hasFlag(ui.SemanticsFlag.hasEnabledState) && !d.hasFlag(ui.SemanticsFlag.isEnabled)
      ? 'desactivado'
      : '';
  // ignore: deprecated_member_use
  final marcado = d.hasFlag(ui.SemanticsFlag.hasCheckedState)
      // ignore: deprecated_member_use
      ? (d.hasFlag(ui.SemanticsFlag.isChecked) ? 'marcada' : 'sin marcar')
      : '';
  return [partes.join(', '), rol, marcado, estado].where((s) => s.isNotEmpty).join(' · ');
}

/// Lista, en el orden en que los recorre un lector de pantalla, lo que se anuncia.
List<String> ordenDeLectura(WidgetTester t) => t.semantics
    .simulatedAccessibilityTraversal()
    .map(describirNodo)
    .where((s) => s.isNotEmpty)
    .toList();

void guardarTexto(String ruta, String contenido) {
  File(ruta)
    ..createSync(recursive: true)
    ..writeAsStringSync(contenido);
}

/// Si el nodo, o un antecesor, es una región viva: TalkBack la lee al cambiar.
bool enRegionViva(SemanticsNode? n) {
  for (; n != null; n = n.parent) {
    // ignore: deprecated_member_use
    if (n.getSemanticsData().hasFlag(ui.SemanticsFlag.isLiveRegion)) return true;
  }
  return false;
}

/// Textos que se cortan con «…» o pierden líneas.
List<String> textosCortados(WidgetTester t) => [
      for (final p in t.allRenderObjects.whereType<RenderParagraph>())
        if (p.didExceedMaxLines) p.text.toPlainText(),
    ];
