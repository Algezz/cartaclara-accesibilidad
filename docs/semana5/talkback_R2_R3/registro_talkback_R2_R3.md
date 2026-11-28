# Prueba con TalkBack: R2 (componer y enviar el pedido) y R3 (camarero y cuenta)

Auditoría, PR08. Responsable: Lucas Fuente (coordinador).

| Dato | Valor |
|---|---|
| Fecha | 29/11/2026 |
| Dispositivo | Emulador `Pixel_10` (Android Studio), 1080 × 2424 |
| Android | 16 (API 36) |
| TalkBack | 16.0.0.777931756, con «Mostrar salida de voz» y registro detallado |
| Idioma y voz | Español (España), voz de Google |
| App | CartaClara, commit `7d66017` (con las correcciones de foco, lectura doble e importes en voz); compilada con `--dart-define=FALLO_ENVIO=true` para que el primer envío falle |
| Navegación | Deslizar, doble toque y explorar al tocar, desde la consola del emulador |

Lo que dice TalkBack en cada paso está copiado de su registro (`registro_logcat_R2_R3.md`, con una captura por paso: `paso_R2-NN.jpg`, `paso_R3-NN.jpg` y `paso_V-NN.jpg`). Cada «|» separa fragmentos de voz.

## R2 · Componer y enviar el pedido

| Paso | Acción | Debería anunciar | Anuncia | Problema | Corrección |
|---|---|---|---|---|---|
| R2-01 | Entrar en la carta | Título de la carta | «Carta, Mesa 12 \| Encabezado» | — | — |
| R2-02/03 | Abrir «Croquetas caseras» | Plato con precio en euros y, al abrirlo, el título | «Croquetas caseras (6 uds.) / Contiene: gluten, leche, huevo / 9,00 euros \| Botón» y «Croquetas caseras (6 uds.), Mesa 12 \| Encabezado» | — | — |
| R2-04…13 | Recorrer la ficha | Fase, precio, descripción, alérgenos y cantidad en orden | Fase, «9,00 euros», descripción, «Alérgenos», «Cantidad», **«Cantidad 1» antes de «Quitar uno de Croquetas…»**, «Añadir uno…», «Añadir al pedido · 9,00 euros» | La cantidad se leía antes que el botón «−» | Fila con orden explícito (−, cantidad, +). Verificado en V-02…V-04 |
| R2-14/15 | «Añadir uno» | Nueva cantidad | «Cantidad 2» | — | — |
| R2-16/17 | «Añadir al pedido» | Confirmación sin mover el foco | «Añadido al pedido: 2 por Croquetas caseras (6 uds.). Tu pedido: 2 plato(s), 18,00 euros. Aún no se ha enviado.» | — | — |
| R2-18…23 | Ir al entrecot y abrirlo | Plato y título | «Entrecot de ternera / Sin alérgenos declarados / 18,00 euros \| Botón…» y «Entrecot de ternera, Mesa 12 \| Encabezado» | — | — |
| R2-24/25 | «Añadir» sin elegir el punto | Error, sin mover el foco | «Error: falta elegir el punto de la carne. / Elige una opción para poder añadir el plato.» | — | — |
| R2-26/27 | Elegir «Al punto» | «Seleccionado» | Tras el doble toque: «Añadir uno de Entrecot de ternera \| Botón» | **Al desaparecer el error, TalkBack perdió la opción elegida y saltó a otro control** | Encabezado, error y opciones en un solo elemento de la lista. Verificado en V-07/V-08: «seleccionado» |
| R2-28/29 | «Añadir al pedido» | Confirmación | «Añadido al pedido: 1 por Entrecot de ternera. Tu pedido: 3 plato(s), 36,00 euros…» | — | — |
| R2-30…40 | Tocar «Revisar y enviar mi pedido» | Nombre del botón | Nada; el doble toque reabrió el entrecot (R2-31) | **Explorar al tocar no encontraba el botón: Android conservaba la posición del bloque inferior de su primer dibujo** | Bloque inferior sin nodo de desplazamiento propio. Verificado en V-12: «Revisar y enviar mi pedido · 1 sin enviar / 8,50 euros \| Botón» |
| R2-41…45 | Llegar al botón deslizando y abrir Mi pedido | Botón y título | «Revisar y enviar mi pedido · 3 sin enviar / 36,00 euros \| Botón…» y «Mi pedido, Mesa 12 \| Encabezado» | — | — |
| R2-46…53 | Recorrer Mi pedido | Líneas con cantidad y euros, y sus botones | «2 por Croquetas caseras (6 uds.), 18,00 euros», «Quitar uno de…», «Añadir uno de…», «Eliminar Croquetas…», «1 por Entrecot de ternera, 18,00 euros / Al punto»… | — | — |
| R2-54/55 | Eliminar las croquetas | «Eliminado» y foco en «Deshacer» | «Eliminado: Croquetas caseras (6 uds.)» | El foco no iba a «Deshacer» | Foco a «Deshacer» tras eliminar. Verificado en V-15: «Eliminado: … \| Deshacer \| Botón» |
| R2-56/57 | «Deshacer» | Confirmación de la recuperación | «Mi pedido, Mesa 12 \| Encabezado» | **No se anunciaba nada y el foco saltaba al título** | «Recuperado: …» en región viva y foco de vuelta a «Eliminar». Verificado en V-16 |
| R2-58/59 | «Enviar pedido a cocina» (falla) | Carga y error, sin mover el foco | «Enviando el pedido a cocina… \| Error: no se ha podido enviar el pedido. / No se ha perdido nada…» | — | — |
| R2-60 | «Reintentar el envío» | Carga y número de pedido | «Enviando el pedido a cocina… \| Pedido n.º 0042 recibido en cocina (demostración) / Enviado a las 17:22…» | — | — |
| R2-61…65 | Recorrer P6 | Fase 3 y líneas enviadas | «Fase 3 de 3: Resultado», «2 por Croquetas caseras (6 uds.)», «1 por Entrecot de ternera · Al punto», «Volver a la carta \| Botón» | — | — |

## R3 · Llamar al camarero y pedir la cuenta

| Paso | Acción | Debería anunciar | Anuncia | Problema | Corrección |
|---|---|---|---|---|---|
| R3-01 | Volver a la carta | Título | «Carta, Mesa 12 \| Encabezado» | — | — |
| R3-02/03 | «Llamar al camarero» | Confirmación con hora | «Camarero avisado a las 17:23 (demostración) / Viene a tu mesa.» | — | — |
| R3-04/05 | Pulsar otra vez «Camarero avisado» | Que ya está avisado | Nada | **La segunda pulsación no daba respuesta** | Mensaje «El camarero ya está avisado desde las…». Verificado en V-19 |
| R3-06/07 | «Cancelar aviso» | Confirmación de la cancelación | «Carta, Mesa 12 \| Encabezado» | **No se anunciaba y el foco saltaba al título** | «Aviso al camarero cancelado.» y foco en «Llamar al camarero». Verificado en V-21 |
| R3-08/09 | «Pedir la cuenta» | Confirmación y pantalla de la cuenta | «Cuenta pedida a las 17:24 (demostración) / El camarero te la traerá a la mesa. \| Cuenta, Mesa 12 \| Encabezado» | — | — |
| R3-10…17 | Recorrer la cuenta | Total primero y detalle en euros | «Cancelar solicitud», «Total: 36,00 euros», «Detalle \| Encabezado», «2 por Croquetas caseras (6 uds.) / 2 por 9,00 euros / 18,00 euros», «1 por Entrecot de ternera / 1 por 18,00 euros · Al punto / 18,00 euros», «El pago se hace con el camarero…» | — | — |

## Problemas encontrados y corregidos

| # | Problema | Corrección | Archivo | Test |
|---|---|---|---|---|
| TB-R2-1 | En P4 «Cantidad 1» se leía antes que «Quitar uno» | Orden explícito de la fila (`OrdinalSortKey`) | `plato_screen.dart` | `auditoria_test` «R2: en P4 la fila de cantidad se lee en orden» |
| TB-R2-2 | Al elegir el punto tras el error, TalkBack perdía la opción | Encabezado, error y opciones en un solo elemento de la lista | `plato_screen.dart` | «R2: al elegir una opción tras el error, la opción no se recrea» |
| TB-R2-3 | Explorar al tocar no encontraba los botones del bloque inferior cuando este crecía | Bloque inferior sin nodo de desplazamiento; con texto grande, hasta el 70 % de la pantalla | `cc_widgets.dart` | «R2: al 200 % y con «Añadido al pedido», los botones del bloque inferior se ven enteros» |
| TB-R2-4 | Tras eliminar, el foco no iba a «Deshacer» | Foco a «Deshacer» | `pedido_screen.dart` | «R2: al eliminar, el foco va a «Deshacer»…» |
| TB-R2-5 | «Deshacer» no se anunciaba y el foco saltaba al título | «Recuperado: …» en región viva y foco a «Eliminar» | `pedido_screen.dart` | Mismo test |
| TB-R3-1 | Pulsar otra vez «Camarero avisado» no decía nada | «El camarero ya está avisado desde las…» | `app_state.dart`, `cc_widgets.dart` | «R3: pulsar otra vez «Camarero avisado» lo recuerda…» |
| TB-R3-2 | «Cancelar aviso» no se anunciaba y el foco saltaba al título | «Aviso al camarero cancelado.» y foco a «Llamar al camarero» | `cc_widgets.dart` | Mismo test |

Todas las correcciones se repitieron con TalkBack (pasos V-01…V-21 del registro).

## Resultado

- R2 y R3 se completan solo con gestos de TalkBack.
- Todos los resultados (añadido, error, carga, envío, eliminado, recuperado, camarero avisado o ya avisado, aviso cancelado, cuenta pedida) se anuncian sin mover el foco del control que se pulsó, salvo los dos casos corregidos (TB-R2-5 y TB-R3-2).
- Importes y cantidades se leen como «euros» y «por».

## Limitación

Con el texto ×2 exacto (capturas golden), el bloque inferior de la carta con «Añadido al pedido» no cabe entero en una pantalla de 360 × 780 y «Pedir la cuenta» queda por debajo: hay que desplazar el bloque. En el emulador, con el escalado de Android 16 al 200 %, cabe entero.
