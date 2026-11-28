# Auditoría · CartaClara

Cierre de lo que el apartado 27 de la memoria v5 dejaba para la auditoría: correcciones en la app, pruebas técnicas PR06–PR15 y prueba con TalkBack de R2 y R3. Las pruebas con personas (U01, U03 y la repetición del primer clic de T1 y T2) están en `pruebas_personas.md`.

Entorno: Flutter 3.47.3; emulador `Pixel_10` (1080 × 2424, 6,3″), Android 16 (API 36), TalkBack 16.0.0.777931756, sistema en español (España). Fechas: 28/11/2026 – 30/11/2026.

## 1. Correcciones en la app

Cada corrección tiene su test en `test/auditoria_test.dart`, que falla con el código anterior, y se comprobó con TalkBack en el emulador.

| # | Punto del apartado 27 | Qué se cambió | Archivo | Test | Qué dice ahora TalkBack | Responsable |
|---|---|---|---|---|---|---|
| A1 | Foco al cambiar de pantalla (A07) | El título recibe el foco de entrada (`Focus(autofocus: true)`) y, al acabar la transición, el evento de foco de accesibilidad (`FocusSemanticEvent`). TalkBack descartaba el título por sus pruebas de enfocabilidad y ponía el foco en «Volver» | `lib/widgets/cc_widgets.dart` (`_TituloPantalla`) | «A07: al entrar en una pantalla, el foco va al título (no a «Volver»)» | Al abrir el filtro: «Filtrar por alérgenos, Mesa 12 \| Encabezado» (antes «Volver a Carta (sin cambios) \| Botón») | Javier González |
| A2 | Lectura doble | Causa: el título tenía `namesRoute`, así que TalkBack leía el nombre de la ventana y después el título enfocado. Se quita `namesRoute`. Además, «Mostrar N platos», «Cantidad» y las líneas de Mi pedido solo son región viva tras un cambio: antes se anunciaban al entrar | `cc_widgets.dart`, `filtro_screen.dart`, `plato_screen.dart`, `pedido_screen.dart` | «Lectura doble: el título no nombra la ruta…» y «Regiones vivas: … solo se anuncian al cambiar, no al entrar» | Al volver a la carta: «Carta, Mesa 12 \| Encabezado», una vez (antes «Carta, Mesa 12 \| Carta, Mesa 12 \| Encabezado \| Carta, Mesa 12 \| Encabezado») | Javier González |
| A3 | «Reintentar el envío» al 200 % | Con texto grande y error de envío, el botón va antes del mensaje en el bloque inferior | `pedido_screen.dart` | «P5 al 200 %: con el error de envío, «Reintentar el envío» se ve sin desplazar el bloque» | — | Carlos Miragaya |
| A4 | Iconos que no crecían con el texto | Los iconos se escalan con `MediaQuery.textScalerOf`, con un máximo de 1,75× (24 → 42 px), en el tema y en todos los botones | `lib/theme/theme.dart`, `lib/app.dart` | «Iconos: crecen con el texto del sistema, hasta 1,75×» | — | Carlos Miragaya |
| A5 | «Desmarcar todo» en P3 | Botón bajo «Mostrar N platos», desactivado si no hay nada marcado | `filtro_screen.dart` | «P3: «Desmarcar todo» quita todas las marcas y se anuncia el nuevo recuento» | Sin marcas: «Desmarcar todo \| Botón, inhabilitado». Al activarlo: «Mostrar 12 platos \| Botón» | Carlos Miragaya |
| A6 | Importes y cantidades en voz (K12) | En el registro, TalkBack recibía «9,00 €» y «2 × Croquetas». Etiqueta hablada con «euros» y «por», sin cambiar lo que se ve (`TextoVoz`, `voz()`) | `lib/data/demo_data.dart`, `cc_widgets.dart` y pantallas | «Importes y cantidades en voz: «euros» y «por», sin cambiar lo que se ve» | «Croquetas caseras (6 uds.) / Contiene: gluten, leche, huevo / 9,00 euros \| Botón»; «2 por Croquetas caseras (6 uds.), 18,00 euros» | Javier González |

## 2. TalkBack en R2 y R3 (PR08)

Responsable: Lucas Fuente. Fecha: 29/11/2026. Mismo procedimiento que R1: gestos de TalkBack y lo que anuncia en cada paso, copiado de su registro, con una captura por paso.

- Registro paso a paso: `docs/semana5/talkback_R2_R3/registro_logcat_R2_R3.md` (103 pasos: R2-01…65, R3-01…17 y verificación V-01…21).
- Hoja con lo esperado, lo anunciado y las correcciones: `docs/semana5/talkback_R2_R3/registro_talkback_R2_R3.md`.
- Capturas: `docs/semana5/talkback_R2_R3/paso_*.jpg`.

**Problemas encontrados y corregidos** (cada uno con su test en `auditoria_test.dart`, comprobados de nuevo con TalkBack):

| # | Problema | Corrección |
|---|---|---|
| TB-R2-1 | En P4 se leía «Cantidad 1» antes que «Quitar uno de…» | Orden explícito de la fila: −, cantidad, + |
| TB-R2-2 | Al elegir el punto tras el error, TalkBack perdía la opción elegida | Encabezado, error y opciones en un solo elemento de la lista |
| TB-R2-3 | Con el bloque inferior más alto (tras «Añadido al pedido»), explorar al tocar no encontraba «Revisar y enviar»: Android conservaba la posición del primer dibujo del bloque | Bloque inferior sin nodo de desplazamiento propio. Con texto grande puede ocupar hasta el 70 % de la pantalla |
| TB-R2-4 | Tras «Eliminar», el foco no iba a «Deshacer» | Foco a «Deshacer» |
| TB-R2-5 | «Deshacer» no se anunciaba y el foco saltaba al título | «Recuperado: …» anunciado y foco de vuelta a «Eliminar» |
| TB-R3-1 | Pulsar otra vez «Camarero avisado» no daba respuesta | «El camarero ya está avisado desde las…» |
| TB-R3-2 | «Cancelar aviso» no se anunciaba y el foco saltaba al título | «Aviso al camarero cancelado.» y foco en «Llamar al camarero» |

**PR08 · Cada resultado se anuncia sin mover el foco** (criterio A08). **Cumple** tras las correcciones. Anuncios registrados en el emulador, con el foco en el control que se pulsó:
- «Añadido al pedido: 2 por Croquetas… 18,00 euros. Aún no se ha enviado.»
- «Error: falta elegir el punto de la carne…»
- «Enviando el pedido a cocina…», «Error: no se ha podido enviar el pedido…» y «Pedido n.º 0042 recibido en cocina…»
- «Eliminado: …» y «Recuperado: …»
- «Camarero avisado a las…», «El camarero ya está avisado…» y «Aviso al camarero cancelado.»
- «Cuenta pedida a las…»

Las dos excepciones encontradas (TB-R2-5 y TB-R3-2) están corregidas.

## 3. Pruebas técnicas

Criterios del apartado 10 de la memoria. Salidas en `docs/semana5/salidas/`.

| Prueba | Criterio (memoria) | Cómo se hizo | Resultado | ¿Cumple? | Responsable |
|---|---|---|---|---|---|
| **PR06** · Gestos (A06) | Ninguna acción depende de arrastrar o mantener pulsado | En la app no hay ningún gesto de arrastrar, deslizar ni pulsación larga (revisión del código). `integration_test/pr06_solo_pulsaciones_test.dart` hace R1, R2 y R3 en el emulador solo con pulsaciones. 29/11/2026 | 15 pulsaciones, 0 arrastres, 0 pulsaciones largas. Un desplazamiento de la ficha del entrecot para llegar a la cantidad (desplazamiento estándar, que TalkBack hace solo al pasar de elemento) | Sí | Raul Adrian Duca |
| **PR07** · Navegación previsible (A07) | Acciones de mesa siempre en el mismo bloque y orden; cada pantalla con título | Test `pruebas_tecnicas_test` «PR07»: posición de «Llamar al camarero» y «Pedir la cuenta» en P2, P4, P5, P6 y P7. Capturas `docs/semana5/capturas_emulador/emulador_P2_carta_100.png`, `P4_plato`, `P5_pedido`, `P6_envio`, `P7_cuenta`. 29/11/2026 | Misma posición en las 5 pantallas (en 360 × 780: «Llamar» x 58–158, y 712–752; «Cuenta» x 228–328, y 712–752), «Llamar» siempre a la izquierda. Las 7 pantallas tienen título y, tras A1, el foco va a él | Sí | Raul Adrian Duca |
| **PR08** · Confirmaciones (A08) | Cada resultado se ve en texto y se anuncia sin mover el foco | Registro de TalkBack de R2 y R3 (apartado 2) | 11 anuncios distintos registrados; 2 fallos encontrados y corregidos | Sí, tras las correcciones | Lucas Fuente |
| **PR09** · Pedido comprensible (A09) | Fases visibles, términos de cocina explicados, errores corregibles sin perder datos | Revisión de P4 y P5 y tests `semantica_test` «P4: el punto de la carne explica cada término», `navegacion_test` «P1 → P2: el código erróneo… conserva el texto», `pruebas_tecnicas_test` «PR09» y «PR12». 30/11/2026 | Fases «1 Preparar · 2 Revisar · 3 Resultado» en P4–P6. Cada punto lleva su explicación («Al punto · rosada por dentro»), los acompañamientos su suplemento y las trazas su definición. Tras un error se conservan el código escrito (P1); la cantidad, el acompañamiento y el precio (P4, «39,00 €» con 2 × entrecot y patatas), y el pedido entero (P5) | Sí | Javier González |
| **PR10** · Tiempo (A10) | El pedido no caduca y se conserva tras 30 minutos | Emulador: pedido de 2 × Croquetas, app en segundo plano (botón de inicio) desde las 17:48:15 y vuelta a las 18:18:40 (30 min 25 s). Capturas `docs/semana5/auditoria/PR10_antes.png` y `PR10_despues_30min.png`. 29/11/2026 | Al volver, Mi pedido sigue con «2 por Croquetas caseras (6 uds.), 18,00 euros» y el total igual. No hay ningún temporizador en la app | Sí | Raul Adrian Duca |
| **PR12** · Envío único (F01) | Un fallo o una doble pulsación no crean dos pedidos | Test `pruebas_tecnicas_test` «PR12» (fallo y doble pulsación en «Enviar» y en «Reintentar»), y en el emulador con `FALLO_ENVIO` (R2-58…60). 29/11/2026 | Tras el fallo, 0 envíos y el pedido entero (2 líneas). Tras reintentar con doble pulsación, 1 envío (n.º 0042), 2 líneas enviadas, total 27,00 €. Durante el envío el botón está desactivado | Sí | Raul Adrian Duca |
| **PR13** · Datos mínimos (S01) | Sin cuenta ni permisos; los datos se borran al salir de la mesa | `aapt2 dump permissions` del APK de distribución; en el emulador, ficheros de la app (`run-as`) y cerrar y volver a abrir la app. Captura `docs/semana5/auditoria/PR13_tras_cerrar.png`. 29/11/2026 | El APK de distribución no pide ningún permiso del sistema (solo el interno `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` de la propia app); la versión de depuración añade `INTERNET` para las herramientas de desarrollo. Sin cuenta ni registro. La app no guarda nada en disco (sin `shared_prefs` ni bases de datos): al cerrarla vuelve a «Abrir la carta de tu mesa», sin mesa ni pedido | Sí | Raul Adrian Duca |
| **PR14** · Respuesta (E01) | Filtrar, abrir un plato o cambiar la cantidad en 500 ms o menos | `integration_test/pr14_rendimiento_test.dart` en el emulador: 20 mediciones de cada acción, desde la pulsación hasta el primer fotograma con el resultado (versión de depuración, el caso más lento). Salida `docs/semana5/salidas/auditoria_pr06_pr14.txt`. 29/11/2026 | Filtrar: media 46 ms, máx. 70 ms. Abrir un plato: media 63 ms, máx. 71 ms. Cambiar la cantidad: media 30 ms, máx. 48 ms | Sí | Raul Adrian Duca |
| **PR15** · Carta e importes (D01) | El filtro no muestra platos con trazas o sin información; los importes cuadran | Tests `pruebas_tecnicas_test` «PR15» (3): las 105 combinaciones de 1 o 2 alérgenos sobre los 12 platos; un pedido con cantidades, suplemento y 4 platos; y la cuenta en pantalla. 29/11/2026 | En las 105 combinaciones, ningún plato mostrado contiene el alérgeno, sus trazas ni le falta información. Pedido de prueba: 18,00 + 19,50 + 40,50 + 25,20 = 103,20 €, igual al total de la cuenta; la cuenta en pantalla suma 9,00 + 18,00 = 27,00 € | Sí | Raul Adrian Duca |

## 4. Problemas nuevos y cómo se resolvieron

| # | Dónde salió | Problema | Resolución |
|---|---|---|---|
| N1 | TalkBack R2 | El bloque inferior conservaba en Android la posición de su primer dibujo (TB-R2-3) | Bloque sin nodo de desplazamiento propio |
| N2 | U01 | Al 200 %, tras añadir, el mensaje y el bloque inferior dejaban solo una franja de carta | El mensaje se quita al desplazar la carta |
| N3 | U03 | El «+» de la ficha quedaba fuera del alcance del pulgar derecho | Fila de cantidad centrada |
| N4 | T1 | «Frutos de cáscara» no se reconocía como «frutos secos» | Explicación bajo la casilla |
| N5 | Test del 200 % | Con texto ×2 exacto en una pantalla de 360 × 780, el bloque inferior de la carta con «Añadido al pedido» no cabe entero y «Pedir la cuenta» queda por debajo | Se queda como limitación: se alcanza desplazando el bloque y desaparece al desplazar la carta (N2). En el emulador al 200 % de Android 16 cabe entero |

## 5. Tests

`flutter analyze` sin incidencias. `flutter test`: 90 tests en verde.

| Archivo | Tests |
|---|---|
| `accesibilidad_test.dart` | 18 |
| `auditoria_test.dart` | 15 |
| `capturas_test.dart` | 14 |
| `memoria_v4_test.dart` | 8 |
| `navegacion_test.dart` | 8 |
| `pruebas_tecnicas_test.dart` | 6 |
| `semantica_test.dart` | 21 |

Tests de integración en el emulador: R1, R2 y R3 al 100 % y al 200 %, PR06 y PR14.
