import 'package:flutter/material.dart';

import 'tokens.dart';

/// Tema de CartaClara construido a partir de los tokens medidos.
///
/// Decisiones de accesibilidad:
/// * Tipografía Atkinson Hyperlegible (diseñada para baja visión) y cuerpo de
///   16 px como mínimo; nunca se fija `textScaler`, el escalado del sistema se
///   respeta.
/// * Todos los botones miden al menos 48 × 48 (principal 56) y
///   `materialTapTargetSize` es `padded`.
/// * El foco se dibuja como un anillo de 3 px por fuera del control, sobre el
///   fondo de la página, porque el azul de foco no contrasta con el primario.
/// * Selección, error y deshabilitado no dependen solo del color: el tema añade
///   bordes de distinto grosor y los componentes muestran icono y texto.
/// Factor de los iconos según el texto del sistema: crecen con él, con un
/// máximo de 1,75× (24 → 42 px) para que no tapen el texto (auditoría).
double escalaIconos(TextScaler escala) => (escala.scale(24) / 24).clamp(1.0, 1.75);

/// Tema con los iconos escalados por [escalaIconos]. Los botones fijan su propio
/// tamaño de icono, así que se ajusta en cada tema de botón.
ThemeData buildCartaClaraTheme({double escalaIconos = 1}) {
  final base = _temaBase();
  if (escalaIconos == 1) return base;
  final enBoton = WidgetStatePropertyAll(20 * escalaIconos);
  return base.copyWith(
    iconTheme: base.iconTheme.copyWith(size: 24 * escalaIconos),
    filledButtonTheme: FilledButtonThemeData(style: base.filledButtonTheme.style?.copyWith(iconSize: enBoton)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: base.outlinedButtonTheme.style?.copyWith(iconSize: enBoton)),
    textButtonTheme: TextButtonThemeData(style: base.textButtonTheme.style?.copyWith(iconSize: enBoton)),
    iconButtonTheme: IconButtonThemeData(
        style: (base.iconButtonTheme.style ?? const ButtonStyle()).copyWith(iconSize: WidgetStatePropertyAll(24 * escalaIconos))),
  );
}

ThemeData _temaBase() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: CcColors.primario,
    onPrimary: CcColors.sobrePrimario,
    primaryContainer: CcColors.primarioContenedor,
    onPrimaryContainer: CcColors.sobrePrimarioContenedor,
    secondary: CcColors.primario,
    onSecondary: CcColors.sobrePrimario,
    secondaryContainer: CcColors.primarioContenedor,
    onSecondaryContainer: CcColors.sobrePrimarioContenedor,
    tertiary: CcColors.aviso,
    onTertiary: CcColors.fondo,
    tertiaryContainer: CcColors.avisoContenedor,
    onTertiaryContainer: CcColors.aviso,
    error: CcColors.error,
    onError: CcColors.fondo,
    errorContainer: CcColors.errorContenedor,
    onErrorContainer: CcColors.sobreErrorContenedor,
    surface: CcColors.fondo,
    onSurface: CcColors.texto,
    onSurfaceVariant: CcColors.texto2,
    surfaceContainerLowest: CcColors.fondo,
    surfaceContainerLow: CcColors.superficie,
    surfaceContainer: CcColors.superficie,
    surfaceContainerHigh: CcColors.superficie,
    surfaceContainerHighest: CcColors.deshabilitado,
    outline: CcColors.borde,
    outlineVariant: CcColors.borde,
  );

  // La familia va en cada estilo: los botones usan estos TextStyle tal cual y,
  // sin ella, se dibujaban con la fuente por defecto (Roboto) y no con Atkinson.
  const family = 'AtkinsonHyperlegible';
  const textTheme = TextTheme(
    headlineSmall: TextStyle(fontFamily: family, fontSize: 26, fontWeight: FontWeight.w700, height: 1.25),
    titleLarge: TextStyle(fontFamily: family, fontSize: 22, fontWeight: FontWeight.w700, height: 1.25),
    titleMedium: TextStyle(fontFamily: family, fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
    titleSmall: TextStyle(fontFamily: family, fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
    bodyLarge: TextStyle(fontFamily: family, fontSize: 16, height: 1.4),
    bodyMedium: TextStyle(fontFamily: family, fontSize: 16, height: 1.4),
    bodySmall: TextStyle(fontFamily: family, fontSize: 14, height: 1.4, color: CcColors.texto2),
    labelLarge: TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w700),
    labelMedium: TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w700),
    labelSmall: TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w700),
  );

  WidgetStateProperty<BorderSide?> lado(Color normal, double grosor) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(
            color: CcColors.foco,
            width: CcFocus.grosor,
            strokeAlign: BorderSide.strokeAlignOutside,
          );
        }
        if (states.contains(WidgetState.disabled)) {
          return const BorderSide(color: CcColors.deshabilitado, width: 2);
        }
        return BorderSide(color: normal, width: grosor);
      });

  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(CcRadius.s));
  const padding = EdgeInsets.symmetric(horizontal: CcSpace.e4, vertical: CcSpace.e3);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: family,
    textTheme: textTheme,
    scaffoldBackgroundColor: CcColors.fondo,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    focusColor: CcColors.foco.withAlpha(0x1F),
    appBarTheme: const AppBarTheme(
      backgroundColor: CcColors.fondo,
      foregroundColor: CcColors.texto,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: family,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: CcColors.texto,
      ),
      shape: Border(bottom: BorderSide(color: CcColors.borde)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(CcTarget.minimo, CcTarget.principal)),
        padding: const WidgetStatePropertyAll(padding),
        shape: WidgetStatePropertyAll(forma),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return CcColors.deshabilitado;
          if (s.contains(WidgetState.pressed)) return CcColors.primarioOscuro;
          return CcColors.primario;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.disabled) ? CcColors.sobreDeshabilitado : CcColors.sobrePrimario),
        side: lado(CcColors.primario, 2),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(CcTarget.minimo, CcTarget.minimo)),
        padding: const WidgetStatePropertyAll(padding),
        shape: WidgetStatePropertyAll(forma),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        foregroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.disabled) ? CcColors.sobreDeshabilitado : CcColors.primario),
        backgroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.disabled) ? CcColors.deshabilitado : CcColors.fondo),
        side: lado(CcColors.borde, 2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(CcTarget.minimo, CcTarget.minimo)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: CcSpace.e2)),
        foregroundColor: const WidgetStatePropertyAll(CcColors.primario),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
        ),
        side: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused)
            ? const BorderSide(color: CcColors.foco, width: CcFocus.grosor)
            : BorderSide.none),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(CcTarget.minimo, CcTarget.minimo)),
        foregroundColor: const WidgetStatePropertyAll(CcColors.primario),
        side: lado(CcColors.borde, 2),
        shape: WidgetStatePropertyAll(forma),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CcColors.fondo,
      contentPadding: const EdgeInsets.symmetric(horizontal: CcSpace.e4, vertical: CcSpace.e4),
      helperStyle: textTheme.bodySmall,
      errorStyle: const TextStyle(fontFamily: family, fontSize: 14, color: CcColors.sobreErrorContenedor, fontWeight: FontWeight.w700),
      errorMaxLines: 3,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CcRadius.s),
        borderSide: const BorderSide(color: CcColors.borde, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CcRadius.s),
        borderSide: const BorderSide(color: CcColors.foco, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CcRadius.s),
        borderSide: const BorderSide(color: CcColors.error, width: 3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(CcRadius.s),
        borderSide: const BorderSide(color: CcColors.foco, width: 3),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: CcColors.borde, width: 2),
      fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? CcColors.primario : CcColors.fondo),
      checkColor: const WidgetStatePropertyAll(CcColors.sobrePrimario),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? CcColors.primario : CcColors.borde),
    ),
    listTileTheme: const ListTileThemeData(
      minVerticalPadding: CcSpace.e3,
      contentPadding: EdgeInsets.symmetric(horizontal: CcSpace.e4),
      iconColor: CcColors.primario,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: CcColors.borde, thickness: 1),
  );
}
