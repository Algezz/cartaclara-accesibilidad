# CartaClara

Carta y pedido accesibles en bares y restaurantes. Práctica final de **Accesibilidad** (4.º Ingeniería Informática, Universidad de León, curso 2026/2027) · **Grupo E**: Carlos Miragaya Muiños, Javier González García, Lucas Fuente Rodríguez (coordinador) y Raul Adrian Duca.

Estado: **semana 5** · app funcional v1. Los tres recorridos (R1 consultar y filtrar la carta, R2 hacer el pedido, R3 llamar al camarero y pedir la cuenta) se completan de principio a fin con datos locales.

## Puesta en marcha

```bash
flutter create --platforms=android --org es.unileon.grupoe .   # solo la primera vez: genera android/
rm test/widget_test.dart                                        # test del contador que añade la plantilla
sed -i '' 's/android:label="cartaclara"/android:label="CartaClara"/' android/app/src/main/AndroidManifest.xml  # nombre que anuncia TalkBack (en Linux: sed -i)
flutter pub get
flutter analyze
flutter test                                    # todo, incluidas las capturas golden
flutter test --exclude-tags capturas            # sin capturas (en otro equipo pueden variar unos píxeles)
flutter test --update-goldens --tags capturas   # regenera las capturas al 100 % y al 200 % en test/capturas/
flutter run
flutter run --dart-define=FALLO_ENVIO=true       # simula un fallo al enviar el pedido
```

`flutter test` deja en `test/salida/` el orden de lectura que anunciaría el lector de pantalla en P2, P3 y P4, para compararlo con TalkBack.

`android/` no se sube al repositorio: cada integrante la genera con su versión de Flutter para no fijar versiones de Gradle/AGP distintas a las de su SDK. Probado con Flutter 3.47.3 y un emulador con Android 16 (API 36). Las capturas golden de `test/capturas/` se generaron en macOS: en otro sistema pueden diferir en el suavizado del texto; en ese caso, usad `--exclude-tags capturas` o regeneradlas. Código de mesa de demostración: **4821**.

## Estructura

| Ruta | Contenido |
|---|---|
| `lib/theme/tokens.dart` | Tokens medidos del sistema visual: colores, espaciado, objetivos táctiles y foco |
| `lib/theme/theme.dart` | `ThemeData` (Material 3) construido con los tokens |
| `lib/navigation/routes.dart` | Rutas P1–P7 con `Navigator` estándar |
| `lib/widgets/cc_widgets.dart` | Estructura de pantalla, mensajes de estado, bloque fijo de mesa y fases del pedido |
| `lib/screens/` | P1 Acceso · P2 Carta · P3 Filtro · P4 Plato · P5 Mi pedido · P6 Envío · P7 Cuenta |
| `test/` | Recorridos R1–R3, Accessibility Guideline API, orden de lectura, texto al 200 % y capturas |
| `assets/fonts/` | Atkinson Hyperlegible (SIL Open Font License 1.1, ver `OFL.txt`) |

## Decisiones de accesibilidad incorporadas

- Objetivos táctiles de 48 × 48 px lógicos como mínimo (56 en acciones principales) y `MaterialTapTargetSize.padded`.
- Contraste medido de toda la paleta: texto ≥ 4,5:1 y componentes ≥ 3:1 (WCAG 2.2, 1.4.3 y 1.4.11).
- El azul de foco no contrasta con el primario (1,14:1): el anillo se dibuja por fuera del control, sobre el fondo.
- Errores con «Error:», icono y texto que explica cómo corregir; selección y estados con forma y texto, no solo color.
- No se fija `textScaler`: se respeta el tamaño de texto del sistema.
- Widgets estándar (`CheckboxListTile`, `RadioListTile`, `FilledButton`, `TextField`) y `MergeSemantics` en la fila de plato para una única parada de TalkBack.
- Semana 5: el número de mesa se anuncia como valor del título (antes se leía delante), los cambios de cantidad y «Deshacer» se anuncian, el bloque inferior se desplaza con texto muy grande y el fallo de envío se muestra en la misma pantalla sin perder el pedido.
