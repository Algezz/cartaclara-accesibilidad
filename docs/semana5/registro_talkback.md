# Primera prueba con TalkBack: R1 (consultar la carta y filtrar por alérgenos)

Semana 5, punto 7 del enunciado. Recorrido R1: del acceso a la mesa al detalle de un plato compatible con una alergia a los frutos de cáscara.

> **Cómo la hicimos.** Recorrimos R1 con TalkBack activado el 24/11/2026. Para tener el texto exacto de cada anuncio, repetimos el recorrido en el emulador y guardamos el registro de TalkBack paso a paso.
>
> - **Gestos:** deslizar, doble toque y explorar al tocar. En el emulador los mandamos desde su consola (`adb emu event mouse`), que TalkBack recibe como toques reales (`GESTURE_SWIPE_RIGHT detected` en el registro).
> - **Lo que dice TalkBack:** está copiado del registro detallado de TalkBack (`logcat`, `SpeechControllerImpl: Speaking fragment text=…`).
> - **Registro y capturas:** `talkback/registro_logcat.md` y una captura por paso en `talkback/paso_*.jpg`. La franja oscura de abajo de cada captura es la «salida de voz» de TalkBack.
> - **Auditoría:** R2 y R3 con TalkBack están en `talkback_R2_R3/`. Los tres puntos abiertos (A1–A3) se corrigieron en la auditoría (`auditoria.md`).

## Datos de la prueba

| Dato | Valor |
|---|---|
| Fecha | 24/11/2026 |
| Quién la hace | El grupo (coordina Lucas Fuente) |
| Dispositivo | Emulador `Pixel_10` (Android Studio), 1080 × 2424 |
| Android | 16 (API 36) |
| TalkBack | 16.0.0.777931756, con «Mostrar salida de voz» y registro VERBOSE |
| Idioma del sistema y voz | Español (España). Voz de «Speech Recognition and Synthesis from Google» |
| Velocidad de voz | Predeterminada |
| App | CartaClara, commit `2bd422e` (antes de las correcciones de esta fase) |
| Navegación usada | Deslizar a la derecha o izquierda, doble toque y explorar al tocar. En el emulador, desde su consola; el código se escribe con `adb input text` |

En la columna «Anuncia», cada «|» separa los fragmentos que TalkBack manda a la voz. El número entre corchetes es el paso de `registro_logcat.md`.

## Recorrido

| Paso | Acción | Debería anunciar | Anuncia (logcat) | Problema | Corrección |
|---|---|---|---|---|---|
| 1 | Abrir CartaClara | «Abrir la carta de tu mesa, encabezado» | «cartaclara» [1] | La app se anuncia en minúsculas, con el nombre que puso `flutter create`. El título no se lee al abrir | `android:label="CartaClara"` en el manifiesto. Verificado: «CartaClara» [v2] |
| 2 | Deslizar a la derecha | Instrucciones | «Escribe el código de 4 cifras que aparece en la tarjeta de tu mesa, junto al QR.» [2] | — | — |
| 3 | Deslizar a la derecha | «Código de mesa, cuadro de edición», con ayuda | «Cuadro de edición, \| Código de mesa \| 3 de 9» [3] y luego «Toca dos veces para editar texto» [4] | La ayuda «4 cifras, por ejemplo 4821.» es una parada aparte [4] | Ninguna (menor) |
| 4 | Doble toque y escribir «12» | Las cifras | «Mostrando Teclado numérico \| 12» [7] | — | — |
| 5 | Ir a «Continuar» y activarlo | «Continuar, botón». Luego el error | «Continuar \| Botón, 5 de 9 \| Toca dos veces para activar» [10]. Al activarlo: «Error: El código debe tener 4 cifras. Lo encontrarás en la tarjeta de la mesa, junto al QR.» [11] | — El error se anuncia sin mover el foco (A08) | — |
| 6 | Desde el campo, ¿se repite el error? | Error una sola vez | Hacia atrás: «Continuar…» [15], «Error: El código debe tener 4 cifras…» [16], «Editando, \| 12 \| Cuadro de edición, \| Código de mesa,» [17] | No se repite: el error es una parada propia y el campo no lo vuelve a leer | Cerrado el punto 1 pendiente de la revisión |
| 7 | Borrar, escribir «4821» y «Continuar» | «¿Es tu mesa?, encabezado» | «¿Es tu mesa? \| Fuera de la lista» [21] | — | — |
| 8 | Deslizar a la derecha | «Mesa 12 · Terraza, Restaurante de demostración CartaClara» | «Mesa 12 · Terraza / Restaurante de demostración CartaClara» [22c] y «Comprueba que el número coincide con el de la tarjeta de tu mesa.» [23] | — | — |
| 9 | Activar «Sí, ver la carta» | «Sí, ver la carta, botón». Luego «Carta, Mesa 12, encabezado» | «Sí, ver la carta \| Botón, 4 de 6» [24]. Al activarlo: «Carta, Mesa 12 \| ¿Tienes alguna alergia? Filtrar la carta por alérgenos · ningún filtro activo» [26] | El título va delante de la mesa (corrección de la fase 3 confirmada). Leído al navegar: «Carta, Mesa 12», **sin «Encabezado»** [46] | `headingLevel: 1` en el título. Verificado: «Carta, Mesa 12 \| Encabezado» [v4b] |
| 10 | Deslizar a la derecha | Botón del filtro | El foco ya estaba en el filtro al entrar [26]: «¿Tienes alguna alergia? …ningún filtro activo \| Botón \| Toca dos veces para activar» [45] | — | — |
| 11 | Activar el filtro | «Filtrar por alérgenos, encabezado» y «Volver a Carta (sin cambios), botón» | «Filtrar por alérgenos, Mesa 12 \| Volver a Carta (sin cambios) \| Botón \| Toca dos veces para activar» [48]. Al navegar, el título también sin «Encabezado» [49] | El foco va a «Volver», no al título (A07) | Título como encabezado: corregido con el paso 9. El foco en «Volver» queda abierto |
| 12 | Recorrer hasta «Frutos de cáscara» | Explicación de trazas y las casillas | «Marca lo que no puedes tomar… (pequeñas cantidades que pasan al plato en la cocina)…» [50], «no seleccionado, \| Gluten \| Casilla de verificación \| Toca dos veces para alternar» [51] y «…Frutos de cáscara…» [52] | — | — |
| 13 | Activar «Frutos de cáscara» | «Marcada». El botón cambia a «Mostrar 5 platos» | «seleccionado» [53] | El nuevo recuento no se anuncia | `liveRegion` en el texto del botón. Verificado: «Mostrar 5 platos \| Botón \| seleccionado» [v8] |
| 14 | Activar «Mostrar 5 platos» | «Mostrar 5 platos, botón». Vuelve a P2 | «Mostrar 5 platos \| Botón \| Toca dos veces para activar» [54] | — | — |
| 15 | Recorrer P2 | Título, filtro con estado, «Mostrando 5 de 9…» y «Quitar filtros» | «Carta, Mesa 12 \| ¿Tienes alguna alergia? … · **1 activos** \| Botón \| ¿Tienes alguna alergia? … · 1 activos» [56], «Mostrando 5 de 9 platos / Sin: frutos de cáscara. Se ocultan también…» [57] y «Quitar filtros \| Botón…» [58] | «1 activos» no concuerda. Además, la etiqueta del botón se lee dos veces al volver | «1 filtro activo» / «N filtros activos». Verificado [v12, v13]. La lectura doble queda abierta |
| 16 | Seguir deslizando | «Entrantes, encabezado» y cada plato en una sola parada, sin la ensalada de queso, el arroz, la tarta ni el brownie | «Entrantes \| Encabezado» [59], «Ensalada de la huerta / Sin alérgenos declarados / 8,50 € \| Botón \| Toca dos veces para activar» [60], «Croquetas…» [61], «Principales \| Encabezado» [62] y «Entrecot de ternera…» [63]. No aparecen los platos ocultos | — | — |
| 17 | Navegar por encabezados | Salta entre «Carta» y las secciones | No probado con el control de lectura. Las secciones dicen «Encabezado» [27, 31, 37, 40]. El título no, hasta la corrección [v4b] | Ver el paso 9 | Ver el paso 9 |
| 18 | Final de la carta (sin filtro) | «Llamar al camarero» y «Pedir la cuenta» | «Agua mineral 50 cl… \| Botón…» [41], «**Acciones de la mesa**» [42], «Llamar al camarero \| Botón…» [43] y «Pedir la cuenta \| Botón…» [44] | «Acciones de la mesa» es una parada sin rol ni acción (ruido, punto 3) | Quitada la etiqueta del grupo. Verificado: antes de «Llamar al camarero» ya no aparece [v6] |
| 19 | Activar «Entrecot de ternera» | Plato y luego «Entrecot de ternera, Mesa 12, encabezado» | «Entrecot de ternera / Sin alérgenos declarados / 18,00 € \| Botón…» [63]. Al activarlo: «Entrecot de ternera, Mesa 12 \| Volver a Carta \| Botón…» [64] | Igual que en el paso 11: foco en «Volver». El título sin «Encabezado» [65] | Ver los pasos 9 y 11 |
| 20 | Recorrer P4 | Fase, precio, descripción, «Alérgenos, encabezado» y alérgenos | «Fase 1 de 3: Preparar pedido» [66], «18,00 €» [67], «250 g a la plancha.» [68], «Alérgenos \| Encabezado» [69] y «Sin alérgenos declarados.» [70] | TalkBack recibía «18,00 €», no «euros» | Corregido en la auditoría: «18,00 euros» (K12) |
| 21 | Volver a la carta | Vuelve a P2 con el filtro activo | «Carta, Mesa 12 \| Entrecot de ternera / … / 18,00 € \| Botón \| Entrecot de ternera / … / 18,00 €» [71] | El foco vuelve al plato, bien, pero se lee dos veces | Corregido en la auditoría (lectura doble) |

## Comprobaciones generales

| # | Comprobación | Resultado (logcat) |
|---|---|---|
| G1 | Al cambiar de pantalla, ¿el foco va al título o a «Volver»? (A07) | TalkBack lee el título de la pantalla y deja el foco en el primer elemento: «Volver…» en P3 y P4 [48, 64] y el filtro en P2 [26]. **No iba al título**, como decía la memoria v4 (A07). Corregido en la auditoría: ahora el foco va al título |
| G2 | ¿Algún elemento que no diga qué es o qué hace? (A01) | «Acciones de la mesa» [42]: corregido. Todos los botones, casillas y el campo dicen su rol |
| G3 | ¿Algún icono o decoración que se lea y sobre? (punto 3) | No se leyó ningún icono. Ruido encontrado: «Acciones de la mesa» (corregido) y la lectura doble al volver a una pantalla (corregida en la auditoría) |
| G4 | ¿Los importes se entienden («8,50 euros»)? (K12) | TalkBack recibía «8,50 €». Corregido en la auditoría: ahora recibe «8,50 euros» |
| G5 | ¿Algún paso que no se pueda hacer sin ver la pantalla? | Ninguno: R1 se completó solo con gestos de TalkBack |

## Problemas encontrados y correcciones

| # | Paso | Problema | Gravedad | Corrección hecha | Archivo y test |
|---|---|---|---|---|---|
| T1 | 9, 11, 19 | El título de cada pantalla no se anunciaba como «Encabezado». Android solo marca un nodo como encabezado si tiene `headingLevel > 0` (`BaseRoleConfigurator.configureHeading`). Las secciones lo decían porque están dentro de una lista | Media | `headingLevel: 1` en el título y `2` en las secciones | `cc_widgets.dart` y pantallas. Test sem «TalkBack: el título y las secciones tienen nivel de encabezado». El ayudante `describirNodo` exige ahora el nivel |
| T2 | 18 | «Acciones de la mesa» era una parada sin rol ni acción | Baja | Sin etiqueta de grupo | `cc_widgets.dart`. Test sem «TalkBack: el bloque de mesa no añade una parada sin acción» |
| T3 | 13 | Al marcar un alérgeno no se anunciaba cuántos platos quedan | Media | Región viva en «Mostrar N platos» | `filtro_screen.dart`. Test sem «TalkBack: en P3 el recuento… es región viva» |
| T4 | 15 | «1 activos» | Baja | «1 filtro activo» / «N filtros activos» | `carta_screen.dart`. Test sem «TalkBack: el filtro dice «1 filtro activo»…» |
| T5 | 1 | La app se anunciaba como «cartaclara» | Baja | `android:label="CartaClara"`. `android/` no está en el repo: el README lo indica tras `flutter create` | Manifiesto local y README. Sin test automático |
| A1 | 11, 19 | El foco iba a «Volver» y no al título al cambiar de pantalla (A07) | Baja | **Corregido en la auditoría:** el título recibe el foco | `cc_widgets.dart` · `auditoria_test` «A07…» |
| A2 | 15, 21 | Al volver a una pantalla, el elemento con foco se leía dos veces | Baja | **Corregido en la auditoría:** el título ya no nombra la ruta | `cc_widgets.dart` · `auditoria_test` «Lectura doble…» |
| A3 | 20 | Los importes llegaban a la voz como «€» | Baja | **Corregido en la auditoría:** etiqueta hablada «euros» y «por» | `demo_data.dart`, `cc_widgets.dart` · `auditoria_test` «Importes y cantidades en voz…» |

Artefactos de la prueba, que no son de la app:
- En el paso 64, TalkBack deletreó «Volver a Carta» al revés: es un efecto de los toques inyectados durante la transición de pantalla.
- Avisos del sistema: el motor de voz [65] y el permiso de notificaciones de TalkBack, que se denegó.
