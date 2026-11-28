# P2 Carta: orden de lectura esperado frente al árbol de accesibilidad de Android

- **Esperado:** `test/salida/orden_lectura_P2_carta.txt`. Lo genera el test «P2 Carta: el orden de lectura sigue la lógica de la pantalla» con `simulatedAccessibilityTraversal`, que recorre el árbol en el orden de TalkBack, y pedido de prueba de 2 platos.
- **Android:** `adb shell uiautomator dump` en el emulador `Pixel_10` (Android 16, API 36), con texto al 100 % y la app real.
  - El volcado de arriba es el de la carta recién abierta.
  - El de abajo se hizo tras desplazar la carta hasta el final.
  - Archivos: `salidas/fase3_uiautomator_P2_arriba.xml` y `salidas/fase3_uiautomator_P2_abajo.xml`.
  - Capturas: `capturas_emulador/emulador_P2_volcado_*_100.png`.
- La lista solo construye lo que está cerca de la pantalla. Por eso hacen falta dos volcados para cubrir la carta entera.
- Las «/» separan las líneas de un mismo nodo.

| # | Esperado (test) | Android (uiautomator) | Rol en Android | ¿Coincide? |
|---|---|---|---|---|
| 1 | Carta, Mesa 12 · encabezado | Carta, Mesa 12 | View enfocable | Sí (tras la corrección, ver abajo) |
| 2 | ¿Tienes alguna alergia? Filtrar la carta por alérgenos · ningún filtro activo · botón | Igual | Button | Sí |
| 3 | Entrantes · encabezado | Entrantes | View enfocable | Sí |
| 4 | Ensalada de la huerta / Sin alérgenos declarados / 8,50 € · botón | Igual | Button | Sí |
| 5 | Croquetas caseras (6 uds.) / Contiene: gluten, leche, huevo / 9,00 € · botón | Igual | Button | Sí |
| 6 | Ensalada de queso de cabra / Contiene: leche, frutos de cáscara, mostaza / 10,50 € · botón | Igual | Button | Sí |
| 7 | Principales · encabezado | Principales | View enfocable | Sí |
| 8 | Entrecot de ternera / Sin alérgenos declarados / 18,00 € · botón | Igual | Button | Sí |
| 9 | Merluza a la gallega / Contiene: pescado / 16,00 € · botón | Igual | Button | Sí |
| 10 | Arroz del día / Alérgenos: sin información / 14,00 € · botón | Igual | Button | Sí |
| 11 | Postres · encabezado | Postres | View enfocable | Sí |
| 12 | Tarta de queso / Contiene: …. Puede contener trazas de: frutos de cáscara / 6,00 € · botón | Igual | Button | Sí |
| 13 | Brownie / Agotado hoy / Contiene: … / 6,50 € · botón | Igual | Button | Sí |
| 14 | Bebidas · encabezado | Bebidas | View enfocable | Sí |
| 15 | Agua mineral 50 cl / Sin alérgenos declarados / 2,00 € · botón | Igual | Button | Sí |
| 16 | Revisar y enviar mi pedido · 2 sin enviar / 27,00 € · botón | No aparece | — | Esperado: en el emulador el pedido estaba vacío y el botón solo se muestra si hay platos sin enviar |
| 17 | Acciones de la mesa | Acciones de la mesa | View **enfocable, sin acción** | Sí, pero es una parada sin acción (ver abajo) |
| 18 | Llamar al camarero · botón | Llamar al camarero | Button | Sí |
| 19 | Pedir la cuenta · botón | Pedir la cuenta | Button | Sí |

Cada plato es un único `Button` con nombre, alérgenos y precio. Es el efecto del `MergeSemantics` de la fila: hay una sola parada por plato, como se pretendía.

## Hallazgos

1. **Mesa delante del título (corregido).**
   - Problema: en el primer volcado, el título se exponía como «**Mesa 12, Carta**». El número de mesa estaba en `value`, y el puente de Android compone la descripción como valor, etiqueta, pista (`AccessibilityBridge.getValueLabelHint`, en `engine/src/flutter/shell/platform/android/io/flutter/view/AccessibilityBridge.java`). El test daba «Carta, Mesa 12» porque nuestro ayudante unía primero la etiqueta.
   - Corrección: la mesa pasa a la etiqueta, detrás del título (`cc_widgets.dart`).
   - Test: el ayudante `describirNodo` sigue ahora el orden de Android. Con el código anterior, el test del orden de lectura falla.
2. **«Acciones de la mesa»** (corregido en la fase 4: se quitó la etiqueta del grupo). El contenedor con etiqueta aparece como una View enfocable sin acción, así que TalkBack se detendrá en él antes de los dos botones. Puede orientar o puede ser ruido (punto 3 del enunciado). Se decide con la prueba de TalkBack (fase 4).
3. **Encabezados.** `uiautomator` no muestra si un nodo es encabezado. Que TalkBack los anuncie como «encabezado» y que se pueda navegar por ellos se comprueba en la fase 4.
