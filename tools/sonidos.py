#!/usr/bin/env python3
"""Los sonidos, sacados ejecutando el motor del cartucho (0x45DA, una vez por interrupcion) con el encargo en 0xE42E. Lo que escribe en el
PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from maquina import Maquina  # noqa: E402

PIEZAS = [("fx_error", 1), ("musica_entrada", 3), ("fx_galope", 4), ("musica_salida_entera", 5), ("fx_cursor", 6)]
GALOPE = 360                                                           # no acaba nunca y su ritmo es al azar: seis segundos
CORTE = 4                                                              # lo que suena de la de salida (0x5CC2)


def captura(n, tope=2000, m=None):
    """(cuadros, cuadro al que vuelve o None)."""
    if not m:
        m = Maquina()
        m.enciende()
    m.cuadros(200)                                                     # el azar del galope sale de aqui
    m.mem[0xE31C], m.mem[0xE31D] = 0x35, 0x71
    m.sonidos()
    m.mem[0xE42E], m.mem[0xE42F] = n, 0
    o, principio = [], None
    for k in range(tope):
        m.llama(0x45DA)
        o.append([(r, v) for _, r, v in m.sonidos()])
        if not m.mem[0xE42E]:
            return o, None
        if n == 5:
            p = m.w(0xE430)
            if principio is None:
                principio, alto = p, p
            elif p < alto:                                             # 0xF8: ha vuelto a empezar
                return o[:-1], 0
            alto = max(alto, p)
        if n == 4 and k + 1 == GALOPE:
            return o, None
    raise AssertionError(n)


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for nom, n in PIEZAS:
        c, vuelta = captura(n)
        assert not ps.sonido_mudo(c), nom
        print("%-22s %d %5d cuadros, %.1f s%s" % (nom, n, len(c), len(c) / 60, "" if vuelta is None else ", vuelve al %d" % vuelta), flush=True)
        if n == 5:
            ps.a_mp3(ps.sintetiza(c[:CORTE] + [[(8, 0), (9, 0), (10, 0)]] + [[]] * 12, 60, {7: 0xB8}), os.path.join(carpeta, "fx_salida_como_suena.mp3"), False)
        c, k = ps.desarrolla(c, vuelta)
        ps.a_mp3(ps.sintetiza(c + [[]] * (0 if k else 12), 60, {7: 0xB8}), os.path.join(carpeta, nom + ".mp3"), k)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
