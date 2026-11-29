# CartaClara

**Repositorio:** <https://github.com/Algezz/cartaclara-accesibilidad>

Carta y pedido accesibles en bares y restaurantes. Práctica final de **Accesibilidad** (4.º de Ingeniería Informática, Universidad de León, curso 2026/2027). **Grupo E**: Carlos Miragaya Muiños, Javier González García, Lucas Fuente Rodríguez (coordinador) y Raul Adrian Duca.

**Estado: entrega final, con auditoría.** Los tres recorridos críticos se completan de principio a fin con datos locales, sin backend:
- **R1:** consultar la carta y filtrar por alérgenos.
- **R2:** hacer y enviar el pedido.
- **R3:** llamar al camarero y pedir la cuenta.

Código de mesa de demostración: **4821**.

## Cómo probar la app (paso a paso)

### 1. Lo que hace falta

- **Flutter 3.47 o superior.** Instalación: <https://docs.flutter.dev/get-started/install>. Comprueba que todo está bien con `flutter doctor`.
- **Android Studio** con un emulador Android (API 34 o superior), o un móvil Android con la depuración USB activada.

Está probado con Flutter 3.47.3 en un emulador Pixel con Android 16 (API 36). La accesibilidad se prueba con **TalkBack en Android**; iOS y VoiceOver quedan fuera de esta entrega.

### 2. Descargar el código

```bash
git clone https://github.com/Algezz/cartaclara-accesibilidad.git
cd cartaclara-accesibilidad
```

También se puede descargar como ZIP desde el botón **Code → Download ZIP** de esta página.

### 3. Preparar el proyecto (solo la primera vez)

La carpeta `android/` no está en el repositorio: se genera con la versión de Flutter de cada uno, para no fijar versiones de Gradle.

```bash
flutter create --platforms=android --org es.unileon.grupoe .
flutter pub get
```

`flutter create` añade además un test de ejemplo (`test/widget_test.dart`) que no es de este proyecto: bórralo.

```bash
rm test/widget_test.dart          # macOS y Linux
del test\widget_test.dart         # Windows
```

Opcional: para que TalkBack anuncie el nombre de la app como «CartaClara», cambia `android:label="cartaclara"` por `android:label="CartaClara"` en `android/app/src/main/AndroidManifest.xml`.

### 4. Ejecutar

Arranca el emulador desde Android Studio (Device Manager) o conecta el móvil, y después:

```bash
flutter run
```

Al abrirse, escribe el código de mesa **4821**.

Para probar el mensaje de error y el reintento cuando el pedido no se puede enviar:

```bash
flutter run --dart-define=FALLO_ENVIO=true
```

Para probar la accesibilidad en el dispositivo: activa TalkBack (Ajustes → Accesibilidad → TalkBack) y, para el texto grande, sube el tamaño de fuente del sistema (Ajustes → Pantalla → Tamaño de fuente).

## Ejecutar los tests

```bash
flutter analyze
flutter test                                    # tests de widgets, incluidas las capturas golden
flutter test --exclude-tags capturas            # sin capturas (en otro sistema pueden variar unos píxeles)
flutter test --update-goldens --tags capturas   # regenera las capturas al 100 % y al 200 % en test/capturas/
flutter test integration_test -d <dispositivo>  # R1, R2 y R3 en un dispositivo o emulador Android
```

`<dispositivo>` es el identificador que muestra `flutter devices`.

Con el emulador arrancado, este script ejecuta los recorridos y hace capturas reales con `adb exec-out screencap`:

```bash
tool/capturas_emulador.sh docs/semana5/capturas_emulador 100
```

Para el 200 %, antes `adb shell settings put system font_scale 2.0` y al acabar `adb shell settings put system font_scale 1.0`.

| Archivo de test | Qué comprueba |
|---|---|
| `test/navegacion_test.dart` | R1–R3: código erróneo, filtro, punto obligatorio, envío con fallo y reintento, cuenta |
| `test/accesibilidad_test.dart` | Accessibility Guideline API (targets de 48 × 48, etiquetas y contraste) al 100 % y al 200 %, sin texto cortado y con la fuente Atkinson Hyperlegible |
| `test/semantica_test.dart` | Orden de lectura, nombre, rol y estado de cada control, regiones vivas y correcciones de la prueba con TalkBack |
| `test/memoria_v4_test.dart` | Que la app coincide con la memoria v4 y el prototipo: carta de 12 platos, opciones, vibración, texto mínimo de 14 px, bloque de mesa y «Volver» |
| `test/auditoria_test.dart` | Correcciones de la auditoría: foco al título, sin lectura doble, importes en voz, iconos, «Desmarcar todo», bloque inferior al 200 % y hallazgos de TalkBack y de las pruebas con personas |
| `test/pruebas_tecnicas_test.dart` | PR07 (bloque de mesa), PR09 (errores sin perder datos), PR12 (envío único) y PR15 (filtro e importes) |
| `test/capturas_test.dart` | Capturas golden al 100 % y al 200 % (etiqueta `capturas`) |
| `integration_test/` | R1, R2 y R3 con la app real en el dispositivo, PR06 (solo pulsaciones) y PR14 (tiempos de respuesta) |

`flutter test` deja en `test/salida/` el orden de lectura esperado de P2, P3 y P4, para compararlo con TalkBack.

## Auditoría

- [`docs/semana5/auditoria.md`](docs/semana5/auditoria.md): correcciones, TalkBack en R2 y R3 y pruebas técnicas PR06–PR15, con resultados.
- [`docs/semana5/pruebas_personas.md`](docs/semana5/pruebas_personas.md): pruebas U01 (65 años o más, texto al 200 %), U03 (una sola mano) y repetición del primer clic de T1 y T2.

## Estructura

| Ruta | Contenido |
|---|---|
| `lib/theme/` | Tokens medidos del sistema visual (colores, espaciado, objetivos táctiles, foco) y el `ThemeData` |
| `lib/navigation/routes.dart` | Rutas P1–P7 con el `Navigator` estándar |
| `lib/widgets/cc_widgets.dart` | Estructura de pantalla, mensajes de estado, bloque fijo de mesa y fases del pedido |
| `lib/screens/` | P1 Acceso · P2 Carta · P3 Filtro · P4 Plato · P5 Mi pedido · P6 Envío · P7 Cuenta |
| `lib/data/demo_data.dart` | Los 12 platos de demostración del prototipo |
| `docs/semana5/` | Revisión de la semana 5, prueba con TalkBack, orden de lectura, capturas del emulador y salidas de los tests |
| `assets/fonts/` | Atkinson Hyperlegible (SIL Open Font License 1.1, ver `OFL.txt`) |

## Decisiones de accesibilidad

- **Controles:** widgets estándar siempre que se puede (`CheckboxListTile`, `RadioListTile`, `FilledButton`, `TextField`). `Semantics` solo donde hace falta: fila de plato en una sola parada, título con encabezado y mesa, y regiones vivas.
- **Objetivos táctiles:** al menos 48 × 48 (56 en las acciones principales), separados 8 px o más; «Eliminar», 12 px o más.
- **Contraste:** medido en toda la paleta, con texto a 4,5:1 o más y componentes a 3:1 o más. El anillo de foco se dibuja por fuera del control.
- **Texto:** no se fija `textScaler`. Con texto grande, la cabecera se desplaza con el contenido y las fases se apilan. Ningún texto mide menos de 14 px.
- **Errores:** empiezan por «Error:», llevan icono y explican cómo corregirlos. El fallo de envío se muestra en Mi pedido sin perder el pedido.
- **Resultados de cada acción:** se ven y se anuncian sin mover el foco, en el bloque fijo inferior. Avisar al camarero también vibra.
- **TalkBack:** al entrar en una pantalla, el foco va al título; los importes y cantidades se leen con «euros» y «por».
- **Iconos:** crecen con el texto, hasta 1,75×.
- **Más detalle:** las decisiones y lo encontrado en la prueba con TalkBack están en `docs/semana5/revision_fase2.md` y `docs/semana5/registro_talkback.md`.
