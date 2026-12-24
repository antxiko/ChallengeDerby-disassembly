# Secretos y fallos

## El estilo con ventaja

El remate de un caballo **SENKOU** debería valer solo mientras va el primero. Para saberlo, el programa tendría que comparar su posición con la de los demás. Pero compara la de los demás con **su número de caballo**, de 0 a 7 (0x625D).

Así siempre cree que va delante, y **corre la carrera entera con el remate puesto**. Gana el 19,9 % de las veces. Con la comparación bien hecha ganaría el 12,8 %.

## Se cobra otra cosa

![se anuncia a 5](../imagenes/fallo_pago_antes.png)

![y paga 55](../imagenes/fallo_pago_despues.png)

*La pareja 1-3 se anuncia a 5, sale, y paga 55. Ha pasado jugando.*

El juego guarda la tabla de lo que paga cada pareja en la memoria de vídeo (`guarda_pagos`, 0x58B5). Corta las interrupciones para que nadie le moleste, pero **la rutina del MSX que usa las vuelve a permitir**. Si salta una a medias, el resto de la tabla se pierde, y al cobrar valen los números de otra carrera.

En 2.400 carreras pasó en 175, y en 73 le tocó a la pareja ganadora. Depende del momento exacto: en otro MSX puede pasar más o menos.

## Una letra olvidada

![la letra](../imagenes/fallo_letra.png)

*Abajo, junto a las letras, hay una ナ que no debería estar.*

Es de la pregunta anterior, y se queda sin borrar por la misma razón (0x4328). En otro MSX podría ser otra, o ninguna.

## El peor, de favorito

Las cuentas de lo que se paga dan saltos raros (0x5642). A 1.600 metros o más, un caballo malísimo puede dar la vuelta a la cuenta y **salir como el gran favorito**. Pasó dos veces en 2.400 carreras.

## No encuentra su propia mitad

Al arrancar, el cartucho tiene que averiguar en qué ranura está, y busca una que empiece por la letra «A» (0x4029). Se queda con la primera. Pero **todos los cartuchos empiezan por «AB»**, y muchas unidades de disco también.

Si hay otro en una ranura de número más bajo, coge los dibujos de ese. En la prueba, con una ROM vacía delante, **la pantalla se quedó entera en blanco**. Con el juego en la ranura 1 no pasa.

Circulan dos versiones arregladas por aficionados, **[f slot handling]** y **[f FX]**. Las dos preguntan al MSX en vez de adivinar, no tocan nada más y funcionan en esa misma prueba.

## El público que va y viene

![el público](../imagenes/publico.gif)

La baranda corre siempre hacia el mismo lado. Las cabezas dan un paso adelante y tres atrás, porque **en una cuenta se suma uno donde había que restarlo** (0x6B05).

## Cosas menores

- **Cien millones no caben**: con 100.000.500 yenes, la pantalla de apuestas pone 500 (0x5A46). En la clasificación final sí se ven.
- **Pregunta por el panel táctil** donde parece que quería los cursores (0x43EF). No se nota.
- **Casi la mitad del cartucho es relleno**: 16.136 bytes.
