# La carrera

## Los datos de un caballo

En cada temporada hay 64 caballos. De cada uno se sortean cuatro cosas que **no cambian nunca** (`crea_caballos`, 0x4C27):

| | Valores | ¿Se ve? |
|---|---|---|
| fuerza | de 0 a 7 | no |
| remate | de 0 a 7 | no |
| estilo | cuatro | sí |
| empeño en el estilo | de 0 a 7 | no |

Antes de cada carrera se sortea además **la forma del día**, de 0 a 3 (`sortea_forma`, 0x59C5). No sale en ningún sitio.

## Los cuatro estilos

El remate da más velocidad, pero solo a ratos. El estilo dice cuándo:

| | | Su remate vale |
|---|---|---|
| NIGE | escapado | al principio |
| SENKOU | delante | mientras vaya el primero, en teoría |
| JIZAI | libre | a ratos, al azar |
| OIKOMI | remata | al final |

## Paso a paso

Cada caballo se mueve una vez cada nueve sesentavos de segundo. En cada paso saca un número al azar y, según sus datos, avanza deprisa o despacio (`decide_avance`, 0x6165). La diferencia son unos tres puntos de pantalla, y se va sumando.

## Lo que pesa de verdad

Medido en 16.000 carreras de ocho caballos sacados a suertes. Si diera igual todo, cada uno ganaría el 12,5 %.

| | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| gana según su fuerza, % | 0,1 | 0,2 | 0,5 | 1,6 | 5,0 | 13,0 | 28,6 | **50,6** |
| según su remate, % | 6,9 | 8,3 | 9,9 | 11,5 | 12,8 | 14,9 | 17,0 | 18,6 |
| según su forma del día, % | 8,4 | 10,8 | 14,2 | 16,7 | | | | |

| Estilo | Gana |
|---|---|
| **SENKOU** | **19,9 %** |
| NIGE | 12,0 % |
| JIZAI | 9,4 % |
| OIKOMI | 8,6 % |

**La fuerza lo es casi todo.** El dorsal no pesa nada. Y SENKOU gana de más por un error, contado en [SECRETOS Y FALLOS](SECRETOS-Y-FALLOS.html).

El programa que lo mide (`tools/carrera.py`) hace las mismas cuentas que el cartucho. Con solo mirar la memoria al abrirse los cajones acierta la llegada, el tiempo y las diferencias: 16 carreras de 16.

## ¿Influye el jugador?

**En la carrera, no.** Desde que se abren los cajones está todo decidido, y ninguna tecla cambia nada.

Antes sí, sin saberlo. El azar se remueve cada vez que el programa mira si hay algo pulsado, así que esperar un poco más da otra carrera.

Y **la primera demostración es siempre la misma**: al encender el MSX y no tocar nada, gana el 1, y segundo, el 6. Está medido con una sola BIOS.

## Quién corre

Cada caballo lleva un valor, que sube o baja según el puesto en que acaba. **Solo sirve para decidir en qué carreras entra**; no corre ni más ni menos.

Al acabar el día, los 16 de menos valor se van y llegan otros nuevos (`cierra_el_dia`, 0x6893).
