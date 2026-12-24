#!/usr/bin/env python3
"""Los dibujos sueltos y las animaciones de un solo elemento, sacados de la ROM sin ejecutar nada (tools/pinta.py, tools/formatos.py).

Uso: imagenes.py [carpeta]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
from maquina import imagen  # noqa: E402

GRIS, NEGRO = 14, 1


def amplia(a, k):
    return np.repeat(np.repeat(a, k, 0), k, 1)


def guarda(ruta, a, k):
    a = amplia(a.astype(np.uint8), k)
    imagen(a.tobytes(), a.shape[1]).save(ruta)
    print(os.path.basename(ruta), a.shape[1], "x", a.shape[0])


def gif(ruta, ims, dura, k):
    """`dura`: interrupciones de cada imagen."""
    t, ds = 0, []
    for d in dura:
        ds.append((round((t + d) * 100 / 60) - round(t * 100 / 60)) * 10)
        t += d
    g = [amplia(a.astype(np.uint8), k) for a in ims]
    g = [imagen(a.tobytes(), a.shape[1]) for a in g]
    g[0].save(ruta, save_all=True, append_images=g[1:], duration=ds, loop=0, optimize=False, disposal=1)
    print(os.path.basename(ruta), len(ims), "imagenes", "%.2f s" % (t / 60))


def hoja(juego, desde, hasta, fondo, por_fila=16, sep=1):
    n = hasta - desde
    f = (n + por_fila - 1) // por_fila
    o = np.full((f * (8 + sep) + sep, por_fila * (8 + sep) + sep), GRIS, np.uint8)
    for i in range(n):
        y, x = sep + i // por_fila * (8 + sep), sep + i % por_fila * (8 + sep)
        o[y:y + 8, x:x + 8] = P.caracter(juego, desde + i, fondo)
    return o


def fila(codigos, juego="juego", fondo=5):
    return np.hstack([P.caracter(juego, c, fondo) for c in codigos])


def sprite(o, y, x, d, color):
    s = P.SPRITES[d >> 2]
    b = np.hstack([s[0], s[1]])
    v = o[y:y + 16, x:x + 16]
    v[b[:v.shape[0], :v.shape[1]] == 1] = color


def caballo(paso, color, fondo=2):
    """Un caballo son dos sprites del mismo color: el de delante, dibujo 0, 8 o 16, y el de detras, cuatro mas (0x6130)."""
    o = np.full((16, 32), fondo, np.uint8)
    sprite(o, 0, 0, 8 * paso, color)
    sprite(o, 0, 16, 8 * paso + 4, color)
    return o


def recuadro(codigos, juego="juego", fondo=1):
    a = fila(codigos, juego, fondo)
    return np.pad(a, 2, constant_values=NEGRO)


def cartel(k, mitad=0):
    a = 0x6B50 + 10 * k + 5 * mitad
    return fila(F.B(a, 5))


def main(d):
    os.makedirs(d, exist_ok=True)
    r = lambda n: os.path.join(d, n)  # noqa: E731
    guarda(r("letras_titulo.png"), hoja("titulo", 0, 256, 0), 3)
    guarda(r("letras_juego.png"), hoja("juego", 0, 128, 0), 3)
    colores = F.B(0x6F4C, 8)
    guarda(r("caballos.png"), np.vstack([np.hstack([np.pad(caballo(p, c), 1, constant_values=2) for p in range(3)]) for c in colores]), 4)
    for i, c in enumerate(colores):
        gif(r("galope_%d.gif" % (i + 1)), [np.pad(caballo(p, c), 2, constant_values=2) for p in range(3)], [9] * 3, 5)
    guarda(r("carteles.png"), np.vstack([np.hstack([np.pad(cartel(k, q), 2, constant_values=2) for q in (0, 1)]) for k in range(7)]), 4)
    # la valla (0x6A35-0x6A55) y el publico con su baranda (0x6AE7-0x6AFE)
    valla = [np.vstack([fila([0x67] * 16), fila([0x4A + p] * 16)]) for p in range(4)]
    gif(r("valla.gif"), valla, [8] * 4, 4)
    borde = []
    for q in range(8):
        for p in range(4):
            # 0x6B02: un caracter mas en los pasos 0 y 2
            b = 0x6B96 if p in (0, 2) else 0x6BA6
            borde.append(np.vstack([fila([(0x6C, 0x6D, 0x6E, 0x6F)[p]] * 16), fila(F.B(b + (2 * q + (p >= 2)) % 8, 8) * 2)]))
    gif(r("publico.gif"), borde[:16], [4] * 16, 4)
    guarda(r("pronostico.png"), np.hstack([np.pad(P.caracter("juego", c, 2), 2, constant_values=2) for c in (0xF6, 0xF7, 0xF8, 0xF9, 0xFE, 0xDF)]), 6)
    cur = []
    for a, f in ((0x7060, 0), (0x706A, 0), (0x706E, 2)):
        o = np.full((20, 20), f, np.uint8)
        _, _, dib, c = F.B(a, 4)
        sprite(o, 2, 2, dib, c)
        cur.append(o)
    guarda(r("cursores.png"), np.hstack(cur), 5)
    # el paisaje: las ocho filas que no se mueven
    p = P.Pantalla("juego", 5)
    p.lista(0x6D9A)
    guarda(r("paisaje.png"), p.indices()[40:104], 3)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
