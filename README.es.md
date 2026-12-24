# Challenge Derby - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Challenge Derby** (Pony Canyon, 1985) para MSX, un cartucho de 32 KB.

- **100 %** del binario explicado: 10.474 bytes de código y 22.294 de datos con nombre; ni un byte sin asignar.
- **47,3 %** de las instrucciones comentadas, 572 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Cómo se decide una carrera, con los números que el juego no enseña: [LA CARRERA](docs/es/LA-CARRERA.md). La apuesta con la que se gana dinero: [LAS APUESTAS](docs/es/LAS-APUESTAS.md).
- El estilo que gana de más, los cobros equivocados y el fallo de ranuras: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/ChallengeDerby-disassembly/es/>
(en inglés: <https://antxiko.github.io/ChallengeDerby-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `challengederby.rom` (sha1 `3abae41c...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
