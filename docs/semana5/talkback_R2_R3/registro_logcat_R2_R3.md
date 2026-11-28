# Registro de TalkBack · R2 y R3

Texto que TalkBack envía a la voz en cada paso, copiado de su registro detallado (`logcat`, `SpeechControllerImpl: Speaking fragment text=…`). Cada «|» separa fragmentos.

Emulador `Pixel_10`, Android 16 (API 36), TalkBack 16.0.0.777931756, sistema en español (España). Gestos: deslizar, doble toque y explorar al tocar, enviados desde la consola del emulador. App compilada con `--dart-define=FALLO_ENVIO=true` para que el primer envío falle. Fecha: 29/11/2026.

## R2 · Componer y enviar el pedido

Inicio: mesa 4821 ya confirmada; se entra en la carta con «Sí, ver la carta».

## Paso R2-01 · Activar «Sí, ver la carta»
TalkBack: Carta, Mesa 12|Encabezado

## Paso R2-02 · Tocar «Croquetas caseras» (explorar al tocar)
TalkBack: Croquetas caseras (6 uds.) / Contiene: gluten, leche, huevo / 9,00 euros|Botón

## Paso R2-03 · Doble toque: abrir el plato
TalkBack: Croquetas caseras (6 uds.), Mesa 12|Encabezado

## Paso R2-04 · Deslizar a la derecha
TalkBack: Fase 1 de 3: Preparar pedido|1 de 10, En la lista, 10 elementos

## Paso R2-05 · Deslizar a la derecha
TalkBack: 9,00 euros|3 de 10

## Paso R2-06 · Deslizar a la derecha
TalkBack: De jamón, con bechamel.|4 de 10

## Paso R2-07 · Deslizar a la derecha
TalkBack: Alérgenos|Encabezado, 6 de 10

## Paso R2-08 · Deslizar a la derecha
TalkBack: Contiene: gluten, leche, huevo.|7 de 10

## Paso R2-09 · Deslizar a la derecha
TalkBack: Cantidad|Encabezado, 9 de 10

## Paso R2-10 · Deslizar a la derecha
TalkBack: Cantidad 1|10 de 10

## Paso R2-11 · Deslizar a la derecha
TalkBack: Quitar uno de Croquetas caseras (6 uds.)|Botón, inhabilitado

## Paso R2-12 · Deslizar a la derecha
TalkBack: Añadir uno de Croquetas caseras (6 uds.)|Botón|Toca dos veces para activar

## Paso R2-13 · Deslizar a la derecha
TalkBack: Añadir al pedido · 9,00 euros|Botón, Fuera de la lista|Toca dos veces para activar

## Paso R2-14 · Tocar «Añadir uno de Croquetas»
TalkBack: Añadir uno de Croquetas caseras (6 uds.)|Botón, 10 de 10, En la lista, 10 elementos

## Paso R2-15 · Doble toque: añadir uno
TalkBack: Cantidad 2

## Paso R2-16 · Tocar «Añadir al pedido»
TalkBack: Añadir al pedido · 18,00 euros|Botón, Fuera de la lista|Toca dos veces para activar

## Paso R2-17 · Doble toque: añadir al pedido
TalkBack: Añadido al pedido: 2 por Croquetas caseras (6 uds.). Tu pedido: 2 plato(s), 18,00 euros. Aún no se ha enviado.

## Paso R2-18 · Deslizar a la derecha (siguiente plato)
TalkBack: Ensalada de queso de cabra / Contiene: leche, frutos de cáscara, mostaza / 10,50 euros

## Paso R2-19 · Deslizar a la derecha
TalkBack: Principales|Encabezado

## Paso R2-20 · Deslizar a la derecha
TalkBack: Entrecot de ternera / Sin alérgenos declarados / 18,00 euros|Botón|Toca dos veces para activar

## Paso R2-21 · Deslizar a la derecha
TalkBack: Merluza a la gallega / Contiene: pescado / 16,00 euros|Botón|Toca dos veces para activar

## Paso R2-22 · Deslizar a la izquierda (volver al entrecot)
TalkBack: Entrecot de ternera / Sin alérgenos declarados / 18,00 euros|Botón|Toca dos veces para activar

## Paso R2-23 · Doble toque: abrir el entrecot
TalkBack: Entrecot de ternera, Mesa 12|Encabezado

## Paso R2-24 · Tocar «Añadir al pedido» sin elegir el punto
TalkBack: Añadir al pedido · 18,00 euros|Botón|Toca dos veces para activar

## Paso R2-25 · Doble toque: añadir
TalkBack: Error: falta elegir el punto de la carne. / Elige una opción para poder añadir el plato.

## Paso R2-26 · Tocar «Al punto»
TalkBack: no seleccionado, |Al punto / rosada por dentro|Botón de selección|Toca dos veces para alternar

## Paso R2-27 · Doble toque: elegir «Al punto»
TalkBack: Añadir uno de Entrecot de ternera|Botón|Toca dos veces para activar

## Paso R2-28 · Tocar «Añadir al pedido»
TalkBack: Añadir al pedido · 18,00 euros|Botón|Toca dos veces para activar

## Paso R2-29 · Doble toque: añadir
TalkBack: Añadido al pedido: 1 por Entrecot de ternera. Tu pedido: 3 plato(s), 36,00 euros. Aún no se ha enviado.|Entrecot de ternera / Sin alérgenos declarados / 18,00 euros

## Paso R2-30 · Tocar «Revisar y enviar mi pedido»
TalkBack: (nada)

## Paso R2-31 · Doble toque: abrir Mi pedido
TalkBack: Entrecot de ternera, Mesa 12|Encabezado

## Paso R2-32 · Deslizar a la derecha
TalkBack: Fase 1 de 3: Preparar pedido

## Paso R2-33 · Deslizar a la derecha
TalkBack: 18,00 euros

## Paso R2-34 · Deslizar a la derecha
TalkBack: 250 g a la plancha.

## Paso R2-35 · Deslizar a la derecha
TalkBack: Alérgenos|Encabezado

## Paso R2-36 · Deslizar a la derecha
TalkBack: Sin alérgenos declarados.

## Paso R2-37 · Deslizar a la derecha
TalkBack: Punto de la carne (obligatorio: elige uno)|Encabezado

## Paso R2-38 · Deslizar a la derecha
TalkBack: no seleccionado, |Poco hecha / roja y jugosa por dentro|Botón de selección|Toca dos veces para alternar

> Nota: en R2-30 el toque sobre «Revisar y enviar mi pedido» no se registró y el doble toque reabrió el entrecot, que tenía el foco (pasos R2-31 a R2-38). Se vuelve atrás y se repite.

## Paso R2-39 · Atrás (volver a la carta)
TalkBack: Carta, Mesa 12|Entrecot de ternera / Sin alérgenos declarados / 18,00 euros|Botón|Toca dos veces para activar

## Paso R2-40 · Tocar «Revisar y enviar mi pedido»
TalkBack: (nada)

## Paso R2-41 · Deslizar a la derecha (hacia el final de la carta)
TalkBack: Refresco de cola / Sin alérgenos declarados / 2,80 euros|Botón

## Paso R2-42 · Deslizar a la derecha (hacia el final de la carta)
TalkBack: Revisar y enviar mi pedido · 3 sin enviar / 36,00 euros|Botón|Toca dos veces para activar

## Paso R2-43 · Deslizar a la derecha (hacia el final de la carta)
TalkBack: Llamar al camarero|Botón|Toca dos veces para activar

## Paso R2-44 · Deslizar a la izquierda (volver a «Revisar y enviar»)
TalkBack: Revisar y enviar mi pedido · 3 sin enviar / 36,00 euros|Botón|Toca dos veces para activar

## Paso R2-45 · Doble toque: abrir Mi pedido
TalkBack: Mi pedido, Mesa 12|Encabezado

## Paso R2-46 · Deslizar a la derecha
TalkBack: Fase 2 de 3: Revisar y confirmar|1 de 6, En la lista, 6 elementos

## Paso R2-47 · Deslizar a la derecha
TalkBack: 2 por Croquetas caseras (6 uds.), 18,00 euros|2 de 6

## Paso R2-48 · Deslizar a la derecha
TalkBack: Quitar uno de Croquetas caseras (6 uds.)|Botón|Toca dos veces para activar

## Paso R2-49 · Deslizar a la derecha
TalkBack: Añadir uno de Croquetas caseras (6 uds.)|Botón|Toca dos veces para activar

## Paso R2-50 · Deslizar a la derecha
TalkBack: Eliminar Croquetas caseras (6 uds.)|Botón|Toca dos veces para activar

## Paso R2-51 · Deslizar a la derecha
TalkBack: 1 por Entrecot de ternera, 18,00 euros / Al punto|3 de 6

## Paso R2-52 · Deslizar a la derecha
TalkBack: Quitar uno de Entrecot de ternera|Botón, inhabilitado

## Paso R2-53 · Deslizar a la derecha
TalkBack: Añadir uno de Entrecot de ternera|Botón|Toca dos veces para activar

## Paso R2-54 · Tocar «Eliminar» de las croquetas
TalkBack: Eliminar Croquetas caseras (6 uds.)|Botón, 2 de 6|Toca dos veces para activar

## Paso R2-55 · Doble toque: eliminar
TalkBack: Eliminado: Croquetas caseras (6 uds.)

## Paso R2-56 · Tocar «Deshacer»
TalkBack: Deshacer|Botón, Fuera de la lista|Toca dos veces para activar

## Paso R2-57 · Doble toque: deshacer
TalkBack: Mi pedido, Mesa 12|Encabezado

## Paso R2-58 · Tocar «Enviar pedido a cocina»
TalkBack: Enviar pedido a cocina · 36,00 euros|Botón|Toca dos veces para activar

## Paso R2-59 · Doble toque: enviar (el primer envío falla)
TalkBack: Enviando el pedido a cocina…|Error: no se ha podido enviar el pedido. / No se ha perdido nada: tu pedido sigue guardado. Comprueba la conexión y vuelve a intentarlo.

## Paso R2-60 · Doble toque: reintentar el envío
TalkBack: Enviando el pedido a cocina…|Pedido n.º 0042 recibido en cocina (demostración) / Enviado a las 17:22. No hace falta hacer nada más.

## Paso R2-61 · Deslizar a la derecha
TalkBack: Fase 3 de 3: Resultado|1 de 5, En la lista, 5 elementos

## Paso R2-62 · Deslizar a la derecha
TalkBack: Pedido n.º 0042 recibido en cocina (demostración) / Enviado a las 17:22. No hace falta hacer nada más.

## Paso R2-63 · Deslizar a la derecha
TalkBack: 2 por Croquetas caseras (6 uds.)|4 de 5

## Paso R2-64 · Deslizar a la derecha
TalkBack: 1 por Entrecot de ternera · Al punto|5 de 5

## Paso R2-65 · Deslizar a la derecha
TalkBack: Volver a la carta|Botón, Fuera de la lista|Toca dos veces para activar

## R3 · Llamar al camarero y pedir la cuenta

Inicio: tras enviar el pedido de R2 (n.º 0042), en «Pedido enviado».

## Paso R3-01 · Doble toque: «Volver a la carta»
TalkBack: Carta, Mesa 12|Encabezado

## Paso R3-02 · Tocar «Llamar al camarero»
TalkBack: Llamar al camarero|Botón|Toca dos veces para activar

## Paso R3-03 · Doble toque: llamar al camarero
TalkBack: Camarero avisado a las 17:23 (demostración) / Viene a tu mesa.

## Paso R3-04 · Tocar el botón (ahora «Camarero avisado»)
TalkBack: Camarero avisado (17:23)|Botón|Toca dos veces para activar

## Paso R3-05 · Doble toque otra vez
TalkBack: (nada)

## Paso R3-06 · Tocar «Cancelar aviso»
TalkBack: Cancelar aviso|Botón|Toca dos veces para activar

## Paso R3-07 · Doble toque: cancelar aviso
TalkBack: Carta, Mesa 12|Encabezado

## Paso R3-08 · Tocar «Pedir la cuenta»
TalkBack: Pedir la cuenta|Botón|Toca dos veces para activar

## Paso R3-09 · Doble toque: pedir la cuenta
TalkBack: Cuenta pedida a las 17:24 (demostración) / El camarero te la traerá a la mesa.|Cuenta, Mesa 12|Encabezado

## Paso R3-10 · Deslizar a la derecha
TalkBack: Cuenta pedida a las 17:24 (demostración) / El camarero te la traerá a la mesa.|1 de 8, En la lista, 8 elementos

## Paso R3-11 · Deslizar a la derecha
TalkBack: Cancelar solicitud|Botón|Toca dos veces para activar

## Paso R3-12 · Deslizar a la derecha
TalkBack: Total: 36,00 euros|3 de 8

## Paso R3-13 · Deslizar a la derecha
TalkBack: Detalle|Encabezado, 5 de 8

## Paso R3-14 · Deslizar a la derecha
TalkBack: 2 por Croquetas caseras (6 uds.) / 2 por 9,00 euros / 18,00 euros|6 de 8

## Paso R3-15 · Deslizar a la derecha
TalkBack: 1 por Entrecot de ternera / 1 por 18,00 euros · Al punto / 18,00 euros|7 de 8

## Paso R3-16 · Deslizar a la derecha
TalkBack: El pago se hace con el camarero. No se cobra en la app.|8 de 8

## Paso R3-17 · Deslizar a la derecha
TalkBack: Llamar al camarero|Botón, Fuera de la lista|Toca dos veces para activar


---

## Verificación tras las correcciones

Misma configuración; app sin `FALLO_ENVIO`. Se repiten los pasos donde salieron problemas.

## Paso V-01 · Abrir «Croquetas caseras»
TalkBack: Croquetas caseras (6 uds.), Mesa 12|Encabezado

## Paso V-02 · Tocar «Quitar uno»
TalkBack: Quitar uno de Croquetas caseras (6 uds.)|Botón, inhabilitado, 10 de 10, En la lista, 10 elementos

## Paso V-03 · Deslizar a la derecha
TalkBack: Cantidad 1

## Paso V-04 · Deslizar a la derecha
TalkBack: Añadir uno de Croquetas caseras (6 uds.)|Botón|Toca dos veces para activar

## Paso V-05 · Abrir «Entrecot de ternera»
TalkBack: Entrecot de ternera, Mesa 12|Encabezado

## Paso V-06 · «Añadir al pedido» sin punto
TalkBack: Botón|Error: falta elegir el punto de la carne. / Elige una opción para poder añadir el plato.

## Paso V-07 · Tocar «Al punto»
TalkBack: no seleccionado, |Al punto / rosada por dentro|Botón de selección|Toca dos veces para alternar

## Paso V-08 · Doble toque: elegir «Al punto»
TalkBack: seleccionado

## Paso V-09 · Doble toque: «Añadir al pedido»
TalkBack: Añadido al pedido: 1 por Entrecot de ternera. Tu pedido: 1 plato(s), 18,00 euros. Aún no se ha enviado.

## Paso V-10 · Tocar «Revisar y enviar mi pedido»
TalkBack: Toca dos veces para activar

> En V-10 la etiqueta del botón se solapó con el anuncio largo de V-09, que aún se estaba leyendo; solo queda la pista. Lo mismo explica los pasos sin texto de R2-30 y R2-40.

## Paso V-11 · Doble toque: abrir Mi pedido
TalkBack: Entrecot de ternera, Mesa 12|Encabezado

> Antes de V-12 se corrigió que el bloque inferior conservara en Android su posición del primer dibujo (por eso el toque en «Revisar y enviar» no respondía en R2-30, R2-40 y V-10). La app se reinstaló y se añadió la ensalada de la huerta.

## Paso V-12 · Tocar «Revisar y enviar mi pedido»
TalkBack: Revisar y enviar mi pedido · 1 sin enviar / 8,50 euros|Botón|Toca dos veces para activar

## Paso V-13 · Doble toque: abrir Mi pedido
TalkBack: Mi pedido, Mesa 12|Encabezado

## Paso V-14 · Tocar «Eliminar Ensalada de la huerta»
TalkBack: Eliminar Ensalada de la huerta|Botón, 2 de 5, En la lista, 5 elementos|Toca dos veces para activar

## Paso V-15 · Doble toque: eliminar
TalkBack: Eliminado: Ensalada de la huerta|Deshacer|Botón, Fuera de la lista|Toca dos veces para activar

## Paso V-16 · Doble toque (sobre el control con foco)
TalkBack: Recuperado: Ensalada de la huerta|Eliminar Ensalada de la huerta|Botón, 2 de 5, En la lista, 5 elementos

## Paso V-17 · Deslizar a la derecha
TalkBack: Total: 8,50 euros|4 de 5

## Paso V-18 · Doble toque: «Llamar al camarero»
TalkBack: Camarero avisado a las 17:38 (demostración) / Viene a tu mesa.

## Paso V-19 · Doble toque otra vez (el foco sigue en el botón)
TalkBack: El camarero ya está avisado desde las 17:38 (demostración) / Viene a tu mesa. Si ya no lo necesitas, cancela el aviso.

## Paso V-20 · Tocar «Cancelar aviso»
TalkBack: Cancelar aviso|Botón|Toca dos veces para activar

## Paso V-21 · Doble toque: cancelar aviso
TalkBack: Aviso al camarero cancelado.|Llamar al camarero|Botón|Toca dos veces para activar

