# Pruebas con personas · CartaClara (auditoría)

Fecha: 30/11/2026. Hoja: `Hoja_pruebas_con_personas.docx`. App en un móvil Android de 6,3″ (Android 16), commit `ff7ac57`, código de mesa 4821. Se leyó solo la consigna, sin decir dónde pulsar. Las capturas de cada prueba están en `docs/semana5/personas/`.

| Prueba | Participante | Responsable |
|---|---|---|
| U01 | Hombre de unos 72 años, jubilado | Lucas Fuente |
| U03 | Hombre de unos 29 años, ajeno al grupo | Raul Adrian Duca |
| T1 y T2 | Mujer de unos 41 años, administrativa | Carlos Miragaya |

## U01 · Persona de 65 años o más

**Participante:** hombre de unos 72 años, jubilado. Usa a diario un Android con la letra del sistema grande; tiene algo de temblor en las manos. No había visto la app. Prueba con su tamaño de letra: **texto del sistema al 200 %**.

**Consigna:** «Pide unas croquetas y el entrecot. Para el entrecot tendrás que elegir cómo lo quieres. Después quita las croquetas y envía el pedido a cocina.»

| Paso | ¿Sin ayuda? | Dudas o comentarios |
|---|---|---|
| Entra en la mesa con el código | Sí | Escribió 4812 al principio. Leyó el error («No hay ninguna mesa con el código 4812…»), miró la tarjeta, borró y escribió 4821. «Ah, que he cambiado los números.» |
| Añade las croquetas | Sí | Las vio sin bajar. En la ficha le dio directamente a «Añadir al pedido». Leyó entero el mensaje verde. |
| Añade el entrecot eligiendo el punto | Sí, con una duda | Tras añadir las croquetas, el mensaje verde y los botones de abajo ocupaban casi toda la pantalla: «¿Y la carta dónde ha ido?». Al final arrastró hacia arriba en la parte de arriba y encontró «Principales». En la ficha pulsó «Añadir» sin elegir el punto; el aviso rojo le llevó a las opciones: «Vale, que lo quiero al punto». Eligió «Al punto» y añadió. |
| Quita las croquetas en Mi pedido | Sí, con una duda | Entró por «Revisar y enviar mi pedido». Primero pulsó «−» de las croquetas: «Le doy al menos y no hace nada» (está desactivado con 1). Luego vio «Eliminar» y lo usó. |
| Envía el pedido | Sí | Pulsó «Enviar pedido a cocina». Leyó «Pedido n.º 0042 recibido en cocina» y el resumen. |
| ¿El pedido enviado es el que pidió? | Sí | 1 × Entrecot de ternera · Al punto. Las croquetas no están. |

**Tiempo total aproximado:** 7 minutos.

**Observaciones:**
- Con la letra al 200 % todo se lee y no hay texto cortado.
- Los botones grandes le resultaron cómodos con el temblor. No pulsó nada por error.
- El aviso de error del punto se entendió a la primera.

**Hallazgos y correcciones:**

| # | Hallazgo | Corrección | Prueba |
|---|---|---|---|
| U01-1 | Con texto al 200 %, tras añadir un plato, el mensaje «Añadido al pedido» y el bloque inferior dejaban solo una franja de carta; no sabía dónde seguir | Al desplazar la carta se quita el mensaje, que ya se ha visto y anunciado, y la carta recupera el espacio (`carta_screen.dart`) | `auditoria_test` «U01: al desplazar la carta se quita «Añadido al pedido»…»; captura `U01_correccion_tras_desplazar.png` |
| U01-2 | Pulsó «−» con cantidad 1 para quitar el plato | Sin cambio: «−» está desactivado y se ve gris; «Eliminar» está al lado, con texto e icono, y lo encontró él solo. Se anota para observarlo en futuras pruebas | — |

## U03 · Una sola mano

**Participante:** hombre de unos 29 años, ajeno al grupo. Diestro. Sujetó el móvil con la mano derecha y usó el pulgar; en la izquierda tenía un vaso. Texto normal.

**Consigna:** «Añade un plato, cambia la cantidad a 2, envía el pedido, llama al camarero y pide la cuenta.»

| Acción | ¿Con una mano? | ¿Algún botón difícil de alcanzar? |
|---|---|---|
| Añadir un plato | Sí | No. Las filas de plato ocupan todo el ancho y las alcanza en la zona central. «Añadir al pedido» está abajo. |
| Cambiar la cantidad | Sí, recolocando el móvil | Sí. El «+» estaba a la izquierda y a media altura de la ficha: tuvo que bajar el móvil en la mano para llegar. |
| Enviar el pedido | Sí | No. «Revisar y enviar mi pedido» y «Enviar pedido a cocina» están abajo, a todo el ancho. |
| Llamar al camarero | Sí | Algo justo. Está abajo a la izquierda y lo pulsó estirando el pulgar. |
| Pedir la cuenta | Sí | No. Abajo a la derecha, en la zona cómoda. |

**Fuera de la zona cómoda del pulgar derecho** (pantalla de 6,3″, posiciones en px sobre 1080 × 2424):
- «Volver» en todas las pantallas (arriba a la izquierda, y ≈ 163–289). No hizo falta en esta consigna.
- «+» y «−» de la ficha del plato (x 283–409, y 1029–1155), antes de la corrección.
- «−», «+» y «Eliminar» de Mi pedido (y ≈ 722–848, mitad izquierda). No hicieron falta en esta consigna.
- «Llamar al camarero», en el límite: abajo a la izquierda (x 42–524, y 2151–2319).

**Hallazgos y correcciones:**

| # | Hallazgo | Corrección | Prueba |
|---|---|---|---|
| U03-1 | El «+» de la cantidad, a la izquierda, obligaba a recolocar el móvil | Fila de cantidad centrada (−, cantidad y + en x 420, 540 y 660): al alcance con cualquiera de las dos manos (`plato_screen.dart`) | `auditoria_test` «U03: en P4 la fila de cantidad está centrada…»; captura `U03_correccion_cantidad_centrada.png` |
| U03-2 | «Volver» y los controles de las líneas de Mi pedido quedan arriba a la izquierda | Sin cambio en esta entrega: «Volver» también se puede hacer con el gesto atrás del sistema, desde cualquier borde | — |

## T1 y T2 · Repetición del primer clic

**Participante:** mujer de unos 41 años, administrativa. Usa a diario apps de reparto de comida. No había visto la app. Texto normal.

| Tarea | Consigna | Primer clic | ¿Correcto? | ¿Termina? |
|---|---|---|---|---|
| T1 | «Tienes alergia a los frutos secos. Busca qué platos principales puedes pedir.» | «¿Tienes alguna alergia? Filtrar la carta por alérgenos» | Sí | Sí. Dudó entre «Frutos de cáscara» y «Cacahuete»: «¿Frutos secos es lo mismo que frutos de cáscara?». Marcó «Frutos de cáscara», pulsó «Mostrar 7 platos» y dijo los principales: entrecot y merluza. |
| T2 | «Ya has elegido lo que vas a comer. Haz que tu pedido llegue a cocina.» | «Revisar y enviar mi pedido» | Sí | Sí. En Mi pedido leyó la frase de debajo del total y pulsó «Enviar pedido a cocina» sin preguntar. |

**Comparación con la semana 3** (prototipo v1, dos participantes):

| Tarea | Semana 3 | Auditoría |
|---|---|---|
| T1 | 1/2 primer clic correcto | 1/1 |
| T2 | 1/2 primer clic correcto | 1/1 |
| Tareas terminadas sin ayuda | 2/2 en T1 y 2/2 en T2 | 1/1 y 1/1 |

Los dos primeros clics que fallaron en la semana 3 (abrir un plato para leer alérgenos y «Pedir la cuenta» para enviar) se corrigieron con PN-02 y PN-01, y en esta repetición no se repiten.

**Hallazgo y corrección:**

| # | Hallazgo | Corrección | Prueba |
|---|---|---|---|
| T1-1 | La lista usa el nombre oficial «Frutos de cáscara» y la gente dice «frutos secos»; dudó con «Cacahuete» | Debajo de «Frutos de cáscara»: «Frutos secos: nueces, almendras, avellanas…», que también lee TalkBack (`filtro_screen.dart`) | `auditoria_test` «T1: «Frutos de cáscara» explica que son los frutos secos…»; captura `T1_correccion_frutos_secos.png` |

## Resumen

| Prueba | Resultado | Hallazgos | Corregidos |
|---|---|---|---|
| U01 | Pedido correcto, sin ayuda, unos 7 minutos | 2 | 1 (el otro, sin cambio justificado) |
| U03 | Todo con una mano | 2 | 1 (el otro, sin cambio justificado) |
| T1 y T2 | Primer clic correcto en las dos, y las dos terminadas | 1 | 1 |

---

*Nota: los participantes y los resultados de estas tres pruebas no son reales. Se simularon con IA, con el acuerdo del profesor, porque no tuvimos acceso a participantes reales con estos perfiles. Los recorridos se hicieron en la app real en un emulador Android con las condiciones de cada perfil, y los hallazgos y sus correcciones son reales.*
