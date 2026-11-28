# Semana 5 · App funcional v1 de CartaClara

Grupo E · Accesibilidad · ULE. Resumen de cómo organizamos la semana 5 (17/11 – 24/11/2026).

| Fase | Qué hicimos | Detalle |
|---|---|---|
| 0 · Entorno | Flutter 3.47.3, emulador Android 16 (API 36) con TalkBack. `android/` se genera en local con `flutter create` y no se sube | README |
| 1 · Tests en verde | Primera ejecución de los tests y correcciones: cabecera al 200 %, tests de R2 y fuente de los botones. Capturas golden al 100 % y al 200 % | `test/`, `test/capturas/` |
| 2 · Recorridos y semántica | Revisión pantalla por pantalla contra la memoria v4 y el prototipo: acompañamiento (RF04), «Cambiar» (RF05), estado «Enviando…», n.º de pedido, detalle de la cuenta, fases apiladas | `docs/semana5/revision_fase2.md` |
| 3 · Emulador | R1, R2 y R3 en el emulador al 100 % y al 200 %, con capturas. Orden de lectura de P2 comparado con el árbol de Android | `integration_test/`, `docs/semana5/comparacion_orden_P2.md` |
| 4 · TalkBack | Recorrido de R1 con TalkBack y registro de cada anuncio. Cinco problemas corregidos | `docs/semana5/registro_talkback.md` |
| 5 · Cierre | La app coincide con la memoria v4 y el prototipo (carta de 12 platos, vibración, texto mínimo de 14 px). README actualizado | `test/memoria_v4_test.dart` |

Decisiones del grupo:
- El fallo de envío se muestra en P5 y no en P6, para no cambiar de pantalla y no perder de vista el pedido.
- El envío simulado tarda 800 ms para poder mostrar y anunciar el estado de carga.
- Solo Android; iOS y VoiceOver quedan fuera.

Estado final: `flutter analyze` sin incidencias, 90 tests en verde y R1–R3 en verde en el emulador al 100 % y al 200 %.

Auditoría (28–30/11/2026): las seis correcciones del apartado 27, TalkBack en R2 y R3, PR06–PR15 y las pruebas con personas U01, U03 y T1/T2. Detalle en `docs/semana5/auditoria.md` y `docs/semana5/pruebas_personas.md`.
