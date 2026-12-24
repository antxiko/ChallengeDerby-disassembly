# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `challengederby.rom` (32.768 bytes, sha1 `3abae41cb742b76ff45dd178bd7db346137fe0fa`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make imagenes     # las imágenes de la web (necesita PIL)
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 32.768 |
| de ellos, código | 10.474 |
| y datos, con nombre | 22.294 |
| bytes sin identificar | 0 |
| instrucciones | 5.188 |
| instrucciones comentadas | 2.456 (47,3 %) |
| rutinas y etiquetas | 572 |

Las pantallas, dibujadas desde la ROM, son iguales a la memoria de vídeo del cartucho ejecutado, incluidas una carrera de 1.200 metros y el Derby enteros. Solo cambia la letra olvidada de la pantalla de nombres, que nosotros no pintamos. Todo está medido en nuestro emulador, no en un MSX.

Las 2.400 carreras están en el repositorio, en `tests/carreras.json.gz`.

## Cuatro programas a la vez

El juego lleva dentro **un pequeño sistema multitarea**. El cursor y el paisaje, la carrera, las apuestas y el título son cuatro programas distintos que se turnan. En cada interrupción se para el que estaba y sigue el primero que tenga algo que hacer.

Para colarse, el cartucho **cambia la dirección a la que iba a volver el MSX** (`gancho_interrupcion`, 0x4100).

## Un azar de dos bytes

Uno se mueve solo, y el otro se le suma (`azar`, 0x70B2). El segundo se repite cada diez tiradas. Cuando uno de los dos llega a cero, se toman otra vez del reloj.

## Un reloj que corre

Los segundos de la carrera no lo son: duran 36 sesentavos, algo más de medio (0x6938). Así, una carrera de 1.200 metros da un tiempo creíble, alrededor de un minuto.

Y la pista va al doble de velocidad cuando un caballo se acerca al borde (0x5DA2).

## La memoria

| Zona | Qué hay |
|---|---|
| 0x4000-0x72FF | el programa, los textos y los sonidos |
| 0x7800-0x7FFF | el rótulo del título, el katakana y los signos |
| 0x8000-0x81FF | los caracteres de la carrera |
| 0x8800-0x8CFF | los colores |
| 0x9800-0x98FF | los sprites |
| el resto | relleno, 0x00 y 0xFF |
