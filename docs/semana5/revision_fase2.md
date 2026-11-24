# Semana 5 · Fase 2: revisión de recorridos y semántica

Revisión de P1–P7 frente a los puntos 1 a 6 del enunciado. Las referencias son la memoria v4 (RF01–RF10, A01–A10, apartados 19.3 y 23) y el prototipo de alta fidelidad. Base: commit `cc290b9`.

Decisiones del grupo (17/11):
- Implementar RF04 (acompañamiento) y RF05 («Cambiar»).
- Mantener el fallo de envío en P5. Es un cambio respecto al prototipo, que lo llevaba a P6: así no se cambia de contexto y el pedido sigue a la vista.
- Simular el estado de carga del envío.

Leyenda de la columna «Prueba»:
- `sem`: `test/semantica_test.dart`
- `acc`: `test/accesibilidad_test.dart`
- `nav`: `test/navegacion_test.dart`
- `cap`: `test/capturas/`

## Hallazgos y correcciones

| # | Punto | Pantalla | Hallazgo | Corrección | Archivo | Prueba |
|---|---|---|---|---|---|---|
| 1 | 1 · Funcional | P4 | Faltaba el acompañamiento opcional con «Sin extras» por defecto (RF04) | Grupo de `RadioListTile` «Acompañamiento (opcional)», con un suplemento de 1,50 € que se suma al botón | `plato_screen.dart`, `app_state.dart` | sem «P4: el acompañamiento es opcional…» |
| 2 | 1 · Funcional | P5 | No se podían cambiar las opciones de un plato ya añadido (RF05) | Botón «Cambiar», que abre P4 en modo edición con «Guardar cambios» y vuelve a P5 con «Cambios guardados» | `pedido_screen.dart`, `plato_screen.dart`, `routes.dart` | sem «P5: «Cambiar» nombra el plato…» |
| 3 | 1 · Funcional | P6 | La confirmación no tenía número de pedido ni detalle de lo enviado (P6 y PN-05 de la memoria) | «Pedido n.º 0042 recibido en cocina», con la hora y las líneas enviadas | `envio_screen.dart`, `app_state.dart` | sem «P6: la confirmación lleva número…», cap `P6_envio_*` |
| 4 | 1 · Funcional | P7 | El desglose no daba el precio por unidad (RF10) | Encabezado «Detalle» y, en cada línea, «1 × 9,00 €» con las opciones; el subtotal va a la derecha | `cuenta_screen.dart` | sem «P7: total primero y detalle…», cap `P7_cuenta_*` |
| 5 | 2 · Semántica | P4 | «Quitar uno» y «Añadir uno» no nombraban el plato (memoria v4, apartado 23) | «Añadir uno de Entrecot de ternera». Se desactivan en 1 y en 9 | `plato_screen.dart` | sem «P4: − y + nombran el plato…» |
| 6 | 2 · Semántica | P4 | Los términos de cocina no se explicaban (A09) | Cada punto lleva su explicación como subtítulo del `RadioListTile` («Al punto · rosada por dentro»). Se lee en el mismo nodo | `plato_screen.dart` | sem «P4: el punto de la carne explica…» |
| 7 | 2 · Semántica | P4 | «Trazas» no se explicaba en la ficha (PN-03) | Texto explicativo cuando el plato tiene trazas | `plato_screen.dart` | Revisión manual (Tarta de queso) |
| 8 | 2 · Semántica | P5 | «Cambiar» necesita el plato en su nombre accesible | `semanticsLabel`: «Cambiar opciones de Entrecot de ternera» | `pedido_screen.dart` | sem «P5: «Cambiar» nombra el plato…» |
| 9 | 4 · Texto | P1 | Al 200 % la ayuda «4 cifras, por ejemplo 4821.» salía cortada con «…» | `helperMaxLines: 3` y `errorMaxLines: 5` | `acceso_screen.dart` | acc «/ sigue siendo operable con texto al 200 %», que ahora falla si hay texto cortado; cap `P1_acceso_200` |
| 10 | 4 · Texto | P4, P5, P6 | Al 200 % las fases del pedido partían palabras («Prep / arar / pedid / o») | Con texto por encima de 1,5× las fases se apilan | `cc_widgets.dart` | acc «P4 al 200 %: las fases del pedido se apilan…», cap `P4_plato_error_200` |
| 11 | 4 · Texto | P7 y todas | Al 200 % el importe se partía del símbolo («27,00 / €») | Espacio de no separación en `euros()` | `demo_data.dart` | cap `P7_cuenta_200` |
| 12 | 4 · Texto | Todas | El test del 200 % solo comprobaba desbordamientos | Comprueba además que no haya texto cortado y que se cumplan `androidTapTargetGuideline` y `labeledTapTargetGuideline` con la fuente real | `accesibilidad_test.dart` | acc «… sigue siendo operable con texto al 200 %» (7 pantallas) |
| 13 | 5 · Targets | P5 | Con «Cambiar», «Eliminar» baja de fila y quedaba a 8 px de «−». La memoria pide al menos 12 px para el destructivo | `runSpacing` de 12 px | `pedido_screen.dart` | cap `P5_pedido_100` |
| 14 | 6 · Estados | P5 | No había estado de carga, y una doble pulsación podía reenviar | «Enviando el pedido a cocina…» en una región viva y el botón desactivado («Enviando…») durante 800 ms simulados | `pedido_screen.dart` | sem «P5: mientras se envía…» |
| 15 | 6 · Estados | P2 | Al añadir un plato se volvía a la carta sin ninguna confirmación (A08) | P4 devuelve «Añadido al pedido: 1 × … Tu pedido: N plato(s), total. Aún no se ha enviado.» y P2 lo muestra en un mensaje de éxito que se anuncia | `plato_screen.dart`, `carta_screen.dart` | sem «P2: al añadir un plato…» |
| 16 | 6 · Estados | P2 | Faltaba el aviso de que ningún plato cumple el filtro | Mensaje de aviso. Con los datos de demostración no se da, porque la ensalada y el agua no tienen alérgenos | `carta_screen.dart` | Sin test: no se alcanza con los datos actuales |
| 17 | 1 · Funcional | P1, P3 | Faltaban dos textos del prototipo: «Sin cuenta ni registro…» (S01) y la nota sobre alergias graves | Textos añadidos | `acceso_screen.dart`, `filtro_screen.dart` | cap `P1_*` |

## Ya correcto, sin cambios

| Punto | Comprobación | Evidencia |
|---|---|---|
| 2 · Widget estándar | P3: `CheckboxListTile` da nombre, rol de casilla y estado sin código adicional | sem «P3 Filtro: CheckboxListTile…» |
| 2 · Widget estándar | P1: `TextField` con `InputDecoration` incluye el error en la semántica del campo («Código de mesa, 12», con la pista «Error: El código debe tener 4 cifras…») | sem «P1: el error del código forma parte del campo» |
| 2 · `Semantics` explícito | P2: `MergeSemantics` + `Semantics(button: true)` en la fila de plato, para una sola parada con nombre, alérgenos, precio y rol | sem «P2 Carta: cada plato es una sola parada…» |
| 2 · `Semantics` explícito | El título lleva el número de mesa como valor (`header`, `namesRoute`). «Mesa 12» se lee una vez | sem «P2 Carta: el orden de lectura…» |
| 3 · Orden | P2: título, filtro, secciones con sus platos, barra del pedido y acciones de mesa | `test/salida/orden_lectura_P2_carta.txt` |
| 5 · Targets | Pautas de Android, iOS y etiquetas, más contraste, en 6 pantallas al 100 % y ahora también al 200 % | acc «Guidelines en …» |
| 6 · Error | P1 (código), P4 (punto obligatorio) y P5 (envío) empiezan por «Error:», con icono, texto que explica cómo corregir y anuncio por región viva | cap `P1_error_*`, `P4_plato_error_*` |
| 6 · Deshabilitado | Plato agotado: «No disponible». − en 1 y + en 9 | sem, cap |
| Navegación | El fallo de envío no cambia de pantalla. «Volver» nombra el destino. La cuenta vuelve a la pantalla de origen | nav, sem «Volver nombra…» |

## Fase 3: hallazgos en el emulador

Emulador `Pixel_10`, Android 16 (API 36). R1, R2 y R3 en `integration_test/` pasan con `font_scale` 1.0 y 2.0. Hay 14 capturas reales por escala en `capturas_emulador/`.

| # | Hallazgo | Corrección | Archivo | Prueba |
|---|---|---|---|---|
| 18 | Con la carta desplazada, «Añadido al pedido» quedaba arriba, fuera de la pantalla y sin construir, así que TalkBack no lo leía (A08). Lo mismo con los mensajes de P5 | Los mensajes de resultado pasan al bloque fijo inferior, junto al botón que los provoca | `carta_screen.dart`, `pedido_screen.dart` | sem «P2: con la carta desplazada…», «P5 al 200 %: «Eliminado»…»; capturas `emulador_P2_anadido_*` |
| 19 | El error del punto (P4) quedaba arriba mientras el botón «Añadir» estaba abajo | La lista se desplaza hasta el encabezado «Punto de la carne», con el error debajo. El foco no se mueve | `plato_screen.dart` | sem «P4: el error del punto se desplaza a la vista…» |
| 20 | Android anunciaba «Mesa 12, Carta», con la mesa delante, porque la mesa estaba en `value` y Android compone valor, etiqueta, pista | La mesa pasa a la etiqueta: «Carta, Mesa 12». El ayudante de los tests sigue el orden de Android | `cc_widgets.dart`, `test/utilidades.dart` | `comparacion_orden_P2.md`; sem «P2 Carta: el orden de lectura…» |

## Fase 4: prueba con TalkBack (R1)

Registro completo en `registro_talkback.md`: prueba automatizada con lo que dice TalkBack sacado de `logcat` y gestos por la consola del emulador.

| # | Hallazgo | Corrección | Archivo | Prueba |
|---|---|---|---|---|
| 21 | El título no se anunciaba como «Encabezado»: Android exige `headingLevel > 0` | `headingLevel: 1` en el título y `2` en las secciones | `cc_widgets.dart` y pantallas | sem «TalkBack: el título y las secciones…»; logcat [v4b] |
| 22 | «Acciones de la mesa» era una parada sin acción | Quitada la etiqueta del grupo | `cc_widgets.dart` | sem «TalkBack: el bloque de mesa…»; logcat [v6] |
| 23 | Al marcar un alérgeno no se anunciaba el recuento | Región viva en «Mostrar N platos» | `filtro_screen.dart` | sem «TalkBack: en P3 el recuento…»; logcat [v8] |
| 24 | «1 activos» | «1 filtro activo» / «N filtros activos» | `carta_screen.dart` | sem «TalkBack: el filtro dice…»; logcat [v12] |
| 25 | La app se anunciaba como «cartaclara» | `android:label="CartaClara"` (README) | `AndroidManifest.xml` local | logcat [v2] |

Comprobado y sin problema:
- el error de P1 se lee una sola vez;
- la mesa va detrás del título;
- los platos se leen en una sola parada con rol de botón;
- las casillas dicen estado, nombre y rol.

## Fase 5: ajustes para que la app coincida con la memoria v4

Encargo del grupo (`Semana_5/Prompt_Claude_Code_ajustes_memoria.md`), aplicado el 24/11 salvo el punto 4. Tests en `test/memoria_v4_test.dart`.

| # | Punto | Estado | Archivo | Test |
|---|---|---|---|---|
| 1 | Carta de 12 platos del prototipo; «Mostrando 7 de 12» con frutos de cáscara | Hecho | `demo_data.dart` | «1 · La carta tiene los 12 platos…», «1 · Filtrar por frutos de cáscara…» |
| 2 | Acompañamiento opcional («Sin extras», +1,50 €) | Ya estaba (fase 2). Ahora también en la hamburguesa | `plato_screen.dart` | «2 · La hamburguesa tiene acompañamiento…» |
| 3 | «Cambiar» en Mi pedido | Ya estaba (fase 2) | `pedido_screen.dart` | sem «P5: «Cambiar» nombra el plato…» |
| 4 | Fallo de envío en P6 | **No aplicado.** Por decisión del grupo (17/11) se queda en P5, sin cambio de contexto. El éxito con n.º de pedido y hora sí está en P6 | `pedido_screen.dart`, `envio_screen.dart` | nav «R2: si el envío falla…», sem «P6: la confirmación…» |
| 5 | «1 filtro activo» / «N filtros activos» | Hecho (fase 4) | `carta_screen.dart` | sem «TalkBack: el filtro dice…» |
| 6 | Vibración al avisar al camarero | Hecho (`HapticFeedback.mediumImpact`, solo el primer aviso) | `cc_widgets.dart` | «6 · Avisar al camarero vibra una vez…» |
| 7 | Ningún texto por debajo de 14 px | Hecho (`labelSmall` de 13 a 14) | `theme.dart` | «7 · Ningún estilo…», «7 · Ningún texto de P2, P4 y P5…» |
| 8 | Bloque de mesa en P2 y P4–P7, no en P1 ni P3 | Ya se cumplía | `cc_widgets.dart` y pantallas | «8 · Bloque de mesa…» |
| 9 | «Volver» con destino; la carta sin «Volver» | Ya se cumplía | `cc_widgets.dart` y pantallas | «9 · «Volver» nombra el destino…» |
| 10 | Solo TalkBack en Android, sin iOS | Ya se cumplía (no hay `ios/`). README actualizado | `README.md` | — |
| 11 | README con el enlace al repo y cómo ejecutar la app y los tests | Hecho | `README.md` | — |

## Queda para comprobar con TalkBack (fase 4) o para la semana 6

1. ~~**P1:** el error puede oírse dos veces~~. Comprobado en la fase 4: se oye una sola vez.
2. ~~**«Acciones de la mesa»:**~~ era ruido. Corregido en la fase 4 (#22).
3. **Regiones vivas en Android 16:** en R1 se comprobó que se leen el error de P1 y el recuento de P3 sin mover el foco. Quedan sin probar con TalkBack los mensajes de R2 y R3 («Añadido al pedido», «Enviando…», «Camarero avisado», «Eliminado») (A08).
4. **Cambio de pantalla (A07):** comprobado en la fase 4. TalkBack lee el título como título de la ventana, pero el foco va al primer elemento («Volver»), no al título. Abierto (A1 de `registro_talkback.md`).
5. **Símbolo «×»:** cómo lo lee TalkBack en «1 × Croquetas», y si los importes se leen como «euros» (K12).
6. **P2 y P5 al 200 %:** el bloque inferior ocupa hasta el 45 % de la pantalla.
   - En P2, de la carta solo se ve el filtro.
   - En P5, con un mensaje largo (el fallo de envío), «Reintentar el envío» queda debajo del mensaje y hay que desplazar el bloque para llegar a él.
   - No se pierde nada, porque las dos zonas se desplazan, pero la acción principal puede quedar oculta. Para la semana 6.
7. **Iconos:** no crecen con el texto. Es un detalle visual, no bloquea nada.
8. **P3:** no tiene «Desmarcar todo» como el prototipo. Es una función secundaria.
9. **Capturas de P1 con error en el emulador:** sale la barra flotante del teclado del emulador. No es de la app.
