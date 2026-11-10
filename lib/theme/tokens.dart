import 'package:flutter/material.dart';

/// Sistema visual CartaClara v1 (semana 4).
///
/// Los valores coinciden con la tabla de contraste de la memoria v4: cada
/// combinación de texto/fondo usada en la app está medida (WCAG 2.2, 1.4.3 y
/// 1.4.11). No se deben añadir colores fuera de esta clase.
abstract final class CcColors {
  static const fondo = Color(0xFFFFFFFF);
  static const superficie = Color(0xFFF3F6F5);
  static const texto = Color(0xFF1B1F1E);
  static const texto2 = Color(0xFF4A5250);
  static const borde = Color(0xFF6E7876);

  static const primario = Color(0xFF0B5E57);
  static const primarioOscuro = Color(0xFF084540);
  static const sobrePrimario = Color(0xFFFFFFFF);
  static const primarioContenedor = Color(0xFFD7EFEC);
  static const sobrePrimarioContenedor = Color(0xFF06302C);

  static const error = Color(0xFFB3261E);
  static const errorContenedor = Color(0xFFFCE8E6);
  static const sobreErrorContenedor = Color(0xFF7A1A14);

  static const exito = Color(0xFF1E6B35);
  static const exitoContenedor = Color(0xFFE3F3E7);
  static const sobreExitoContenedor = Color(0xFF12431F);

  static const aviso = Color(0xFF7A4F00);
  static const avisoContenedor = Color(0xFFFFF1D6);

  /// Anillo de foco. Sobre el primario no alcanza 3:1 (1,14:1), por eso se
  /// dibuja siempre con una separación blanca de 2 px (ver [CcFocus]).
  static const foco = Color(0xFF1A4FD6);

  static const deshabilitado = Color(0xFFE4E7E6);
  static const sobreDeshabilitado = Color(0xFF5C6462);
}

/// Escala de espaciado (píxeles lógicos).
abstract final class CcSpace {
  static const double e1 = 4;
  static const double e2 = 8;
  static const double e3 = 12;
  static const double e4 = 16;
  static const double e5 = 24;
  static const double e6 = 32;
}

/// Objetivos táctiles: criterio docente de 48 × 48 px lógicos.
abstract final class CcTarget {
  static const double minimo = 48;
  static const double principal = 56;

  /// Separación mínima entre objetivos adyacentes.
  static const double separacion = 8;
}

abstract final class CcRadius {
  static const double s = 8;
  static const double m = 12;
}

/// Foco visible: separación blanca de 2 px y anillo azul de 3 px.
abstract final class CcFocus {
  static const double separacion = 2;
  static const double grosor = 3;
}
