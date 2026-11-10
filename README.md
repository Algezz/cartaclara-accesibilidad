# CartaClara

Carta y pedido accesibles en bares y restaurantes. Práctica final de **Accesibilidad** (4.º Ingeniería Informática, Universidad de León, curso 2026/2027) · **Grupo E**: Carlos Miragaya Muiños, Javier González García, Lucas Fuente Rodríguez (coordinador) y Raul Adrian Duca.

Estado: **semana 4** · proyecto Flutter con el tema del sistema visual y la navegación base de las 7 pantallas. La implementación completa de los tres recorridos llega en la semana 5.

## Puesta en marcha

```bash
flutter create --platforms=android,ios --org es.unileon.grupoe .   # solo la primera vez: genera android/ e ios/
flutter pub get
flutter analyze
flutter test
flutter run
```

Las carpetas de plataforma se generan con la versión de Flutter de cada integrante para no fijar versiones de Gradle/AGP distintas a las de su SDK. Código de mesa de demostración: **4821**.

## Estructura

| Ruta | Contenido |
|---|---|
| `lib/theme/tokens.dart` | Tokens medidos del sistema visual: colores, espaciado, objetivos táctiles y foco |
| `lib/theme/theme.dart` | `ThemeData` (Material 3) construido con los tokens |
| `lib/navigation/routes.dart` | Rutas P1–P7 con `Navigator` estándar |
| `lib/widgets/cc_widgets.dart` | Estructura de pantalla, mensajes de estado, bloque fijo de mesa y fases del pedido |
| `lib/screens/` | P1 Acceso · P2 Carta · P3 Filtro · P4 Plato · P5 Mi pedido · P6 Envío · P7 Cuenta |
| `test/` | Navegación de R1–R3 y Accessibility Guideline API (targets, etiquetas, contraste, texto al 200 %) |
| `assets/fonts/` | Atkinson Hyperlegible (SIL Open Font License 1.1, ver `OFL.txt`) |

## Decisiones de accesibilidad incorporadas

- Objetivos táctiles de 48 × 48 px lógicos como mínimo (56 en acciones principales) y `MaterialTapTargetSize.padded`.
- Contraste medido de toda la paleta: texto ≥ 4,5:1 y componentes ≥ 3:1 (WCAG 2.2, 1.4.3 y 1.4.11).
- El azul de foco no contrasta con el primario (1,14:1): el anillo se dibuja por fuera del control, sobre el fondo.
- Errores con «Error:», icono y texto que explica cómo corregir; selección y estados con forma y texto, no solo color.
- No se fija `textScaler`: se respeta el tamaño de texto del sistema.
- Widgets estándar (`CheckboxListTile`, `RadioListTile`, `FilledButton`, `TextField`) y `MergeSemantics` en la fila de plato para una única parada de TalkBack.
