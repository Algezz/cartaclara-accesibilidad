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
