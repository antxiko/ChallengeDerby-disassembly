#!/usr/bin/env python3
"""Lo que paga cada pareja (0x5520-0x58A2), en Python y en la misma aritmetica decimal del Z80, fallos incluidos.
tests/test_juego.py lo coteja con el cartucho.

    puntuaciones([(fuerza, remate)], distancia) -> [int]       en decimal empaquetado, como las guarda el juego
    pago(p, q, azar=None) -> int                               veces lo apostado
"""
import formatos as F

PTS_FUERZA = [F.W(0x56F3 + 2 * i) for i in range(8)]
PTS_REMATE = list(F.B(0x5703, 8))
CURVA = {a: (F.W(a), F.W(a + 2), F.B(a + 4)[0]) for a in range(0x570B, 0x5738, 5)}
RESTA = [F.W(0x58A3 + 2 * i) for i in range(9)]


def _daa(a, n, h, c):
    d = 0
    if (a & 15) > 9 or h:
        d = 6
    if a > 0x99 or c:
        d |= 0x60
        c = 1
    return (a - d if n else a + d) & 255, c


def _add8(a, b, c):
    r = a + b + c
    return _daa(r & 255, 0, (a & 15) + (b & 15) + c > 15, r >> 8)


def _sub8(a, b, c):
    r = a - b - c
    return _daa(r & 255, 1, (a & 15) - (b & 15) - c < 0, int(r < 0))


def suma(h, b):                                       # 0x55F4
    lo, c = _add8(h & 255, b & 255, 0)
    return _add8(h >> 8, b >> 8, c)[0] << 8 | lo


def resta(h, b):                                      # 0x55FF
    lo, c = _sub8(h & 255, b & 255, 0)
    return _sub8(h >> 8, b >> 8, c)[0] << 8 | lo


def signo(h):                                         # 0x560A
    return (~(0x66 + (h >> 8)) & 255) << 8 | -(0x66 + (h & 255)) & 255


def recta(h, tramo, arreglada=False):                 # 0x569A; arreglada: la division, bien hecha
    desde, base, pend = CURVA[tramo]
    h = resta(h, desde)
    if not h or not pend:
        h = 0
    else:
        p = pend & 0xBF
        if p & 0x80:
            p &= 0x7F
            if arreglada:
                h = int(str(int("%x" % h) // p), 16)
            else:
                n, a = 0, p
                while True:                           # 0x56CB: solo mira el byte bajo, y se para si llega a 0x80
                    h = resta(h, p)
                    if a & 0x80 or (h & 255) < p:
                        break
                    n, a = n + 1, h & 255
                h = n
        else:
            b = h
            for _ in range(p - 1 & 255):
                h = suma(h, b)
    if pend & 0x40:
        h = signo(h)
    return suma(h, base)


def curvas(d, distancia, arreglada=False):            # 0x5618: d, el doble de la diferencia con la media
    if d & 0x8000:
        if d >> 8 != 0x99:
            d, t = 0, 0x570B
        else:
            t = 0x5710 if d & 255 <= 0x40 else 0x5715
    else:
        t = 0x571A if d & 255 <= 0x60 and not (arreglada and d >> 8) else 0x571F
    uno = recta(d, t, arreglada)
    if uno >> 8 == 0:
        t = 0x5724 if uno <= 0x40 else 0x5729
    else:
        t = 0x572E if uno & 255 <= 0x60 else 0x5733
    dos = recta(uno, t, arreglada)
    h = uno
    for _ in range(distancia - 1):
        h = suma(h, dos)
    return 1 if not h or h & 0x8000 else h


def puntuaciones(caballos, distancia, arreglada=False):
    p = [suma(PTS_FUERZA[f], PTS_REMATE[r]) for f, r in caballos]
    t = 0
    for v in p:
        t = suma(t, v)
    media = 0
    while True:                                       # 0x55AA
        t = resta(t, len(p))
        if t < 0x100 and t <= len(p):
            break
        media = suma(media, 1)
    o = []
    for v in p:
        d = resta(v, media)
        o.append(curvas(suma(d, d), distancia, arreglada))
    return o


def pago(p, q, azar=None):                            # 0x57CA y 0x5763-0x5779
    a, b = max(p, q), min(p, q)
    if not a or not b:
        return 0
    k, m = (2, b >> 8) if b >> 8 else (1, b >> 4) if b >> 4 else (0, b)
    h = a
    for _ in range(m - 1):
        h = suma(h, a)
    while h >> 8 == 0:
        k = k - 1 & 255
        h = (h & 0xF0) << 4 | (h & 15) << 4
    if h >> 8 >= 0x10:
        k = k + 1 & 255
        h >>= 4
    h = resta(RESTA[(h >> 8) - 1], h & 255)           # en total, 1100 menos h
    if k & 0x80:
        h = 0x999
    else:
        for _ in range(k):
            h >>= 4
        if h >> 8 >= 0x10:
            h = 0x999
        elif not h >> 8 and h in (8, 9) and azar is not None:
            h = suma(h, azar & 7) if azar & 8 else resta(h, azar & 3)
    h = resta(h, 2)
    return 2 if h & 0x8000 or h < 2 else int("%x" % h)
