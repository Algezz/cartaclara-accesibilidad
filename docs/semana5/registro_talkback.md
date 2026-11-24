# Primera prueba con TalkBack: R1 (consultar la carta y filtrar por alérgenos)

Semana 5, punto 7 del enunciado. Recorrido R1: del acceso a la mesa al detalle de un plato compatible con una alergia a los frutos de cáscara.

## Datos de la prueba

| Dato | Valor |
|---|---|
| Fecha | |
| Persona que hace la prueba | |
| Dispositivo | Emulador `Pixel_10` (Android Studio) |
| Android | 16 (API 36) |
| TalkBack | 16.0.0.777931756 |
| Idioma del sistema y voz | |
| Velocidad de voz | |
| App | CartaClara, commit |
| Navegación usada | Gestos o teclado |

La columna «Debería anunciar» sale del orden de lectura esperado (`test/salida/orden_lectura_P*.txt`) y del volcado de Android (`comparacion_orden_P2.md`). Los roles se escriben como los suele decir TalkBack en español; pueden variar algo en la forma («botón», «encabezado», «casilla», «cuadro de edición»). Lo que importa es el nombre, el rol, el estado y el orden.

Las columnas «Anuncia», «Problema» y «Corrección» se rellenan **solo** con lo que dicta la persona que hace la prueba.

## Recorrido

| Paso | Acción | Debería anunciar | Anuncia (dictado) | Problema | Corrección |
|---|---|---|---|---|---|
| 1 | Abrir CartaClara | «Abrir la carta de tu mesa, encabezado». Es el título de P1 | | | |
| 2 | Deslizar a la derecha | «Escribe el código de 4 cifras que aparece en la tarjeta de tu mesa, junto al QR.» | | | |
| 3 | Deslizar a la derecha | «Código de mesa, cuadro de edición», con la ayuda «4 cifras, por ejemplo 4821» | | | |
| 4 | Doble toque y escribir «12» | Las cifras al escribirlas | | | |
| 5 | Ir a «Continuar» y activarlo | «Continuar, botón». Al activarlo, el foco vuelve al campo y se oye «Error: El código debe tener 4 cifras. Lo encontrarás en la tarjeta de la mesa, junto al QR.» | | | |
| 6 | Deslizar desde el campo | ¿Se oye el error otra vez como elemento aparte? Es el punto 1 pendiente de la revisión | | | |
| 7 | Borrar, escribir «4821» y «Continuar» | Cambia la pantalla: «¿Es tu mesa?, encabezado» | | | |
| 8 | Deslizar a la derecha | «Mesa 12 · Terraza, Restaurante de demostración CartaClara». Luego «Comprueba que el número coincide…» | | | |
| 9 | Ir a «Sí, ver la carta» y activarlo | «Sí, ver la carta, botón». Al activarlo, «Carta, Mesa 12, encabezado» y no «Mesa 12, Carta» (corregido en la fase 3) | | | |
| 10 | Deslizar a la derecha | «¿Tienes alguna alergia? Filtrar la carta por alérgenos · ningún filtro activo, botón» | | | |
| 11 | Activar el filtro | Cambia la pantalla: «Filtrar por alérgenos, encabezado». Antes o después, «Volver a Carta (sin cambios), botón» | | | |
| 12 | Recorrer hasta «Frutos de cáscara» | Explicación de trazas. Luego cada alérgeno: «Gluten, casilla, no marcada»… | | | |
| 13 | Activar «Frutos de cáscara» | «Marcada». El botón inferior cambia a «Mostrar 5 platos» | | | |
| 14 | Ir a «Mostrar 5 platos» y activarlo | «Mostrar 5 platos, botón». Vuelve a P2 | | | |
| 15 | Recorrer P2 | «Carta, Mesa 12, encabezado». Luego el filtro «… · 1 activos, botón» y «Mostrando 5 de 9 platos. Sin: frutos de cáscara. Se ocultan también…». Luego «Quitar filtros, botón» | | | |
| 16 | Seguir deslizando | «Entrantes, encabezado». Después cada plato en **una sola parada**: «Ensalada de la huerta, Sin alérgenos declarados, 8,50 euros, botón». No deben aparecer la ensalada de queso, el arroz, la tarta ni el brownie | | | |
| 17 | Navegar por encabezados (control de lectura «Encabezados») | Salta entre «Carta», «Entrantes», «Principales» y «Bebidas» | | | |
| 18 | Llegar al final de la carta | «Acciones de la mesa» (¿parada sin acción?, punto 2 pendiente). Luego «Llamar al camarero, botón» y «Pedir la cuenta, botón» | | | |
| 19 | Volver a «Entrecot de ternera» y activarlo | «Entrecot de ternera, Sin alérgenos declarados, 18,00 euros, botón». Cambia la pantalla: «Entrecot de ternera, Mesa 12, encabezado» | | | |
| 20 | Recorrer P4 | «Fase 1 de 3: Preparar pedido». Luego «18,00 €» (¿dice «euros»?), «250 g a la plancha.», «Alérgenos, encabezado» y «Sin alérgenos declarados.» | | | |
| 21 | Volver a la carta | «Volver a Carta, botón» o el gesto atrás. El filtro sigue activo | | | |

## Comprobaciones generales (anotar sí/no y lo que se oiga)

| # | Comprobación | Resultado (dictado) |
|---|---|---|
| G1 | Al cambiar de pantalla, ¿el foco va al título o a «Volver»? (A07) | |
| G2 | ¿Hay algún elemento que no diga qué es o qué hace? (A01) | |
| G3 | ¿Algún icono o decoración que se lea y sobre? (punto 3) | |
| G4 | ¿Los importes se entienden («8,50 euros»)? (K12) | |
| G5 | ¿Algún paso que no se pueda hacer sin ver la pantalla? | |

## Problemas encontrados y correcciones

Se rellena después de la prueba, con lo que se haya dictado.

| # | Paso | Problema | Gravedad | Corrección hecha | Archivo y test |
|---|---|---|---|---|---|
| | | | | | |
