# Plan semana 5 · App funcional v1 de CartaClara

Grupo E · Accesibilidad · ULE. Base: commit `126f935` (17/11/2026).
Fuentes: enunciado semana 5 (PDF págs. 12–14, numeradas 15–17), memoria v4 y prototipo de alta fidelidad.

## Lo que ya he comprobado (sin tocar código)

| Qué | Estado |
|---|---|
| Repo | Clonado en `~/Documents/repos/ule/cartaclara-accesibilidad` con `github-ule` (saluda «Hi Algezz!»). Commits como Javier González García con el correo de la universidad, porque la carpeta hereda el `includeIf` de `~/.gitconfig`. |
| Flutter | 3.47.3 stable, Dart 3.13.3. `flutter doctor`: Android correcto y licencias aceptadas. Solo avisa de que falta el simulador de iOS, que aquí no se usa. |
| Android SDK | `~/Library/Android/sdk`: emulador 37.1, build-tools 36. `adb` no está en el PATH; uso `~/Library/Android/sdk/platform-tools/adb`. |
| Emulador | AVD `Pixel_10`: API 36.1, `google_apis_playstore`, arm64. Cumple «API 34 o superior con Google APIs». También hay `AP_Profile_API36` (igual) y dos de API 29 y 33. No hay que instalar nada. |
| Tests | 4 archivos y 21 casos más 10 capturas golden. Nunca se han ejecutado. |

## Fase 0 · Entorno

1. Copiar la salida de `flutter doctor -v` a `docs/semana5/salidas/`.
2. `flutter create --platforms=android --org es.unileon.grupoe .`
   - Este comando añade `test/widget_test.dart`, el test del contador de la plantilla, que fallaría. Lo borro y lo explico.
   - Reviso que no cambie `lib/`, `pubspec.yaml` ni `analysis_options.yaml`.
3. `flutter pub get`, `flutter analyze` y `flutter test`, guardando la salida en `docs/semana5/salidas/fase0_*.txt`.
4. Arrancar `Pixel_10` y comprobar:
   - versión de Android,
   - que TalkBack está instalado (`pm list packages | grep talkback`). La imagen trae Play Store, pero no siempre trae TalkBack. Si falta, te digo cómo conseguirlo antes de seguir.

## Fase 1 · Tests en verde

- Arreglar los fallos uno a uno. Si el fallo está en el test (por ejemplo, un buscador ambiguo o una expectativa que no cuadra con la memoria v4), corrijo el test y explico por qué en el commit y en el resumen. No borro ninguno.
- Fallo que ya preveo: `dart_test.yaml` declara la etiqueta `capturas`, pero `flutter test` sin filtros también ejecuta los golden. Sin imágenes de referencia fallarán. Propongo dos cosas:
  - generarlas con `--update-goldens --tags capturas` y subirlas,
  - documentar en el README `flutter test --exclude-tags capturas` para el uso diario. Los golden dependen del sistema operativo y pueden cambiar en otro equipo.
- Revisar las 10 capturas a ojo (100 % y 200 %) antes de darlas por buenas.

## Fase 2 · Recorridos y semántica

Revisión pantalla por pantalla (P1–P7, bloque de mesa y mensajes) contra la memoria v4 (RF01–RF10, A01–A10, apartados 19.3 y 23) y el prototipo. Se apunta en una tabla en `docs/semana5/revision_fase2.md`:

| Punto del enunciado | Qué compruebo |
|---|---|
| 1. Funcional | R1, R2 y R3 de principio a fin, incluidos el código erróneo, la opción obligatoria, el plato agotado, «Deshacer», el fallo de envío con reintento sin duplicar y la cuenta sin pedidos. |
| 2. Semántica | Nombre, rol, estado, valor y agrupación. Por ejemplo, «Añadir uno de Entrecot de ternera», «Eliminar <plato>», el desactivado de − y + en 1 y en 9, y las fases con su estado actual. |
| 3. Orden de lectura | Que siga el orden de la pantalla, sin iconos decorativos ni texto repetido. |
| 4. Texto | Al 200 % y más: sin cortes, sin desplazamiento horizontal y sin `textScaler` fijado. |
| 5. Targets | Al menos 48×48, sin solaparse y con separación de 8 px o más. «Eliminar» a 12 px o más. |
| 6. Estados | Selección, carga (envío), error, éxito y deshabilitado, visibles y anunciados sin mover el foco (A08). |
| Extra | La casilla del enunciado «la navegación no cambia de contexto de forma inesperada», y el compromiso A07 de la memoria: el foco va al título al cambiar de pantalla. |

Corrijo con cambios pequeños, siempre con widgets estándar antes que `Semantics`. Cada corrección de semántica lleva su test en `test/semantica_test.dart` y su propio commit.

## Fase 3 · Emulador

1. Añadir `integration_test` (viene con el SDK, no se descarga nada) y escribir `integration_test/r1_test.dart`, `r2_test.dart` y `r3_test.dart`.
2. Ejecutarlos en `Pixel_10` con `font_scale` 1.0 y después 2.0. Hacer capturas con `adb exec-out screencap -p` de P1, P2, P4 con error, P5 y P7 en las dos escalas. Al terminar, volver a `font_scale 1.0`.
   - Aviso: desde Android 14 el escalado no es lineal. Con 2.0, el texto grande crece menos de ×2. Las capturas del emulador son «200 % del sistema» y las golden son ×2 lineal, el caso más exigente. Lo explicaré así en la memoria.
3. Volcar el árbol de P2 con `uiautomator dump` y compararlo con `test/salida/orden_lectura_P2_carta.txt`.
   - Riesgo: Flutter solo construye el árbol de accesibilidad para Android cuando hay un servicio de accesibilidad activo. Si el volcado sale vacío (un solo `FlutterView`), lo repito en la fase 4 con TalkBack encendido y lo documento.

## Fase 4 · TalkBack (con persona)

- Instalar la app en el emulador. Cambia un ajuste del emulador, así que te lo enseño antes de ejecutarlo. Activar TalkBack por `adb`:
  ```bash
  adb shell settings put secure enabled_accessibility_services com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService
  ```
  Si no funciona, te dejo los pasos manuales.
- Hoja `docs/semana5/registro_talkback.md` para R1 (paso · qué debería anunciar · qué anuncia · problema · corrección). La columna «debería anunciar» sale del orden de lectura esperado.
- Tú haces el recorrido y me dictas lo que oyes. Yo solo relleno lo que me digas y después corrijo y anoto. No invento resultados.

## Fase 5 · Cierre

- `flutter analyze` sin incidencias, todos los tests en verde y README actualizado: comandos, `--exclude-tags`, integration tests y emulador.
- Commits pequeños «Semana 5: …» y push a `main` por `github-ule`. Te enseño el `git log` antes del push.
- Copia de las evidencias a `Trabajo_Accesibilidad/Semana_5/`:
  - `Capturas/`: `golden_P2_carta_100.png`, `emulador_P2_carta_200.png`, etc.
  - `Pruebas/`: registro de TalkBack, orden de lectura, salidas de los tests y volcado de `uiautomator`.
- Prompt autosuficiente para Claude en el chat, con todos los apartados que pediste.

## Decisiones que necesito antes de empezar

1. **¿Se sube `android/` al repo?** El README dice que cada integrante genera las carpetas de plataforma con su Flutter para no fijar versiones de Gradle, y por eso hoy no están. Propongo generarla en local y **no subirla**, respetando esa decisión. Los integration tests y el APK se reproducen con el comando del README. Si preferís que el repo sea ejecutable sin pasos previos, la subo.
2. **¿Solo Android o también iOS?** Tu prompt dice `--platforms=android` y el README dice `android,ios`. Propongo solo Android, porque no hay simulador de iOS instalado y VoiceOver (C01) no entra esta semana, y corregir el README.
3. **¿Se sube `PLAN_SEMANA5.md`?** Propongo subirlo en el primer commit de la fase 0 como registro del trabajo. Si no, lo dejo fuera de git.

---

## Estado al pausar (17/11/2026)

### Hecho

| Fase | Estado | Commits clave |
|---|---|---|
| 0 · Entorno | Hecha. Flutter 3.47.3, emulador `Pixel_10` (Android 16, API 36) con TalkBack 16.0 instalado. `android/` se genera en local y no se sube | `9280e1b` |
| 1 · Tests en verde | Hecha. Arreglados la cabecera al 200 %, dos tests de R2 y la fuente de los botones. Capturas golden en `test/capturas/` | `719e908` … `cc290b9` |
| 2 · Recorridos y semántica | Hecha. 17 correcciones: RF04 acompañamiento, RF05 «Cambiar», carga «Enviando…», n.º de pedido, detalle de la cuenta, fases apiladas, textos sin cortar… Detalle en `docs/semana5/revision_fase2.md` | `aca2ed6` … `4743d79` |
| 3 · Emulador | Hecha (ver «Fase 3 terminada») | Ver `git log` |

Decisiones del grupo en la fase 2:
- Implementar RF04 y RF05.
- El fallo de envío se queda en P5. Es un cambio respecto al prototipo, que lo mostraba en P6.
- Simular la carga del envío durante 800 ms.

### Fase 3: qué hay y qué falta

Hecho:
- `integration_test/r1_test.dart`, `r2_test.dart` y `r3_test.dart`, más `comun.dart`.
- `tool/capturas_emulador.sh <carpeta> <sufijo>`: ejecuta los integration tests con `--dart-define=CAPTURAS=true` y hace `adb exec-out screencap` en cada `CAPTURA:<nombre>`.
- **Al 100 %:** R1, R2 y R3 pasan en el emulador. Hay 14 capturas reales en `docs/semana5/capturas_emulador/*_100.png` y la salida está en `docs/semana5/salidas/fase3_integration_100.txt`.
- **Fallo encontrado en el emulador y corregido:**
  - Problema: con la lista desplazada, «Añadido al pedido» (P2) y los mensajes de P5 quedaban fuera de la pantalla y sin construir, así que TalkBack no los leía (A08).
  - Corrección: los mensajes pasan al bloque fijo inferior. En P4, el error del punto se desplaza a la vista.
  - Tests de regresión: los tres de «Fase 3» en `test/semantica_test.dart`. Fallan con el código anterior.
- `flutter analyze` sin avisos y 57 tests de widgets en verde.

Falta:
1. **Al 200 %:** repetir los recorridos con `font_scale 2.0`. Se cortó a medias por la pausa: R3 había pasado, R1 y R2 no llegaron a terminar. Las capturas parciales se han borrado. Comando:
   ```bash
   adb shell settings put system font_scale 2.0
   tool/capturas_emulador.sh docs/semana5/capturas_emulador 200 > docs/semana5/salidas/fase3_integration_200.txt 2>&1
   adb shell settings put system font_scale 1.0
   ```
   El emulador ha quedado otra vez en `font_scale 1.0`.
2. **Árbol de P2:** volcarlo con `adb shell uiautomator dump` y compararlo con `test/salida/orden_lectura_P2_carta.txt`. Si sale vacío (un solo `FlutterView`), repetirlo en la fase 4 con TalkBack activo.
3. **Revisión:** actualizar `docs/semana5/revision_fase2.md` con el hallazgo del emulador, hacer los commits y escribir el resumen de la fase 3.

### Fases 4 y 5: sin empezar

Lo que hay que comprobar con TalkBack está en la sección final de `docs/semana5/revision_fase2.md`.

### Fase 3 terminada (17/11/2026, tras la pausa)

- **Recorridos:** R1, R2 y R3 pasan en el emulador al 100 % y al 200 %, con 14 capturas reales por escala.
- **Ajustes de los tests:** `buscar()` desplaza la lista en las dos direcciones. En R2 se comprueba la pantalla y no el título, porque al 200 % el título se desplaza con el contenido.
- **Árbol de P2:** el volcado de `uiautomator` coincide con el orden esperado (`docs/semana5/comparacion_orden_P2.md`). Destapó que Android anunciaba «Mesa 12, Carta»; ya está corregido a «Carta, Mesa 12».
- **Siguiente:** fase 4, TalkBack con persona.

### Fases 4 y 5 terminadas (24/11/2026)

- **Fase 4:** prueba de R1 con TalkBack, automatizada (no con persona). Los gestos se mandan por la consola del emulador y la voz se lee de `logcat`. Se corrigieron 5 problemas; quedan 3 abiertos. Detalle en `docs/semana5/registro_talkback.md`.
- **Fase 5:** ajustes para que la app coincida con la memoria v4 y el prototipo: carta de 12 platos, vibración al avisar al camarero, texto mínimo de 14 px y README. El fallo de envío se mantiene en P5 por decisión del grupo. Detalle en la tabla «Fase 5» de `docs/semana5/revision_fase2.md` y en `test/memoria_v4_test.dart`.
- **Estado final:** `flutter analyze` sin incidencias; 69 tests de widgets en verde (14 de ellos, capturas golden); integration tests R1–R3 en verde en el emulador al 100 % y al 200 %.
