#!/usr/bin/env python3
"""Cada pantalla del juego, dibujada desde la ROM con las mismas listas y los mismos calculos que el programa. Del cartucho en marcha solo se
toman los datos de la partida (que caballos corren, donde esta cada uno, cuanto dinero hay); ni un punto de imagen. tests/test_juego.py compara
el resultado con la VRAM del cartucho, punto a punto.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

_l = np.frombuffer(F.B(0x7800, 0x800), np.uint8).reshape(256, 8)
_c = np.repeat(np.frombuffer(F.B(0x8800, 0x100), np.uint8)[:, None], 8, 1)
JUEGOS = {"titulo": (_l, _c)}                                     # 0x4218
_l, _c = _l.copy(), _c.copy()
_l[:64] = np.frombuffer(F.B(0x8000, 0x200), np.uint8).reshape(64, 8)
_c[:128] = np.frombuffer(F.B(0x8900, 0x400), np.uint8).reshape(128, 8)
JUEGOS["juego"] = (_l, _c)                                        # 0x4282
SPRITES = np.unpackbits(np.frombuffer(F.B(0x9800, 0x100), np.uint8)).reshape(8, 2, 16, 8)
BLANCO = 0x20


def caracter(juego, n, fondo):
    l, c = JUEGOS[juego]
    b = np.unpackbits(l[n]).reshape(8, 8)
    o = np.where(b == 1, (c[n] >> 4)[:, None], (c[n] & 15)[:, None])
    return np.where(o == 0, fondo, o).astype(np.uint8)


_banco = {}


def banco(juego, fondo):
    if (juego, fondo) not in _banco:
        _banco[juego, fondo] = np.stack([caracter(juego, n, fondo) for n in range(256)])
    return _banco[juego, fondo]


class Pantalla:
    def __init__(self, juego, fondo):
        self.juego, self.fondo = juego, fondo
        self.n = np.full((24, 32), BLANCO, np.uint8)
        self.sprites = []                                          # [(Y, X, dibujo, color)]

    def pon(self, fila, col, bs):
        a = fila * 32 + col
        bs = np.frombuffer(bytes(bs), np.uint8)
        self.n.reshape(-1)[a:a + len(bs)] = bs

    def lista(self, a):                                            # 0x6BB6
        for _, f, c, b in F.lista(a):
            self.pon(f, c, b)

    def numero(self, fila, col, bs, cifras, modo=0):               # 0x454C
        s = bytes(bs).hex()[:cifras + (cifras & 1)][cifras & 1:]
        base = 0 if modo & 1 else 0x30
        o = [base + int(c) for c in s]
        if not modo & 2:
            for i in range(len(o) - 1):
                if o[i] != base:
                    break
                o[i] = BLANCO
        self.pon(fila, col, o)

    def indices(self):
        im = banco(self.juego, self.fondo)[self.n].transpose(0, 2, 1, 3).reshape(192, 256).copy()
        cuantos = np.zeros(192, int)
        puesto = np.zeros((192, 256), bool)
        for y, x, d, c in self.sprites:
            if y == 0xD0:
                break
            if c & 0x80:
                x -= 32
            for f in range(16):
                q = (y + 1 + f) & 255
                if q >= 192:
                    continue
                cuantos[q] += 1
                if cuantos[q] > 4:
                    continue
                for k in range(16):
                    if 0 <= x + k < 256 and SPRITES[d >> 2, k >> 3, f, k & 7] and not puesto[q, x + k] and c & 15:
                        puesto[q, x + k] = True
                        im[q, x + k] = c & 15
        return im


def titulo(jugador=1, cursor=True):
    p = Pantalla("titulo", 0)
    p.lista(0x6C3D)
    if cursor:
        y, x, d, c = F.B(0x7060, 4)
        p.sprites = [(y, x + 0x18 * (jugador - 1), d, c)]
    return p


def cuadro_de_letras(jugadores):
    """0x6BCF."""
    p = Pantalla("titulo", 0)
    p.lista(0x6D11)
    for i in range(jugadores):
        p.pon(7 + 2 * i, 2, [0x31 + i])
    for f in range(11):
        for c in range(8):
            p.pon(2 + 2 * f, 14 + 2 * c, [0x80 + 16 * c + f, BLANCO])
    return p


def nombres(jugadores, escritos, actual=None, letra=0xFA, cursor=True):
    """`escritos`: {jugador: bytes}; `actual`: los nueve caracteres del que escribe."""
    p = cuadro_de_letras(jugadores)
    for j, b in escritos.items():
        p.pon(7 + 2 * j, 4, b)
    if cursor:
        y, x, d, c = F.B(0x706A, 4)
        p.sprites = [(y + ((letra & 15) - 10) * 16 & 255, x + ((letra >> 4) - 15) * 16, d, c)]
    return p


def encabezado(p, reunion, dia, carrera, corren, tipo, marca):
    """0x5165."""
    p.lista(0x51F4)
    for c, v in ((2, reunion), (5, dia), (9, carrera), (12, corren)):
        p.pon(1, c, [0x30 + v])
    p.pon(1, 18, F.B(0x520D + 2 * ((tipo >> 4) - 1), 2))
    k = tipo & 15
    if k == 0:
        a = 0x5215
    elif k >= 4:
        a = 0x5215 + 6 * (k - 3)
    elif not marca & 0x80:
        a = 0x5233
    else:
        v = marca & 0x7F
        a = 0x5239 + 6 * sum(v >= t for t in (0x11, 0x19, 0x21, 0x31))
    p.pon(1, 24, F.B(a, 6))


def nombre(numero, semilla):
    v = (numero + semilla) * 17 & 255
    s = F.B(0x537B + 4 * (v >> 4), 4)
    t = F.B(0x53BB + 4 * (v & 15), 4)
    k = s.find(b"\xDA")
    return s + t if k < 0 else (s[:k] + t + b"\xDA" * 4)[:8]


def resultado(v):
    """0x540B: cinco caracteres."""
    if not v:
        return F.B(0x5468, 5)
    return F.B(0x546D + 3 * ((v >> 5) - 1), 3) + bytes([0x35 + (v >> 3 & 3), 0x8B + 16 * (v & 7)])


PAREJAS = [(i, j) for i in range(1, 8) for j in range(i + 1, 9)]


def sitio(i, j):
    """Columna y fila del rotulo de una pareja (0x5512)."""
    c, f = F.B(0x5512 + 2 * (i - 1), 2)
    return c, f + j - i - 1


def apuestas(d):
    """La pantalla de apuestas. d: reunion, dia, carrera, corren, tipo, marca, semilla, caballos [(numero, estilo, r1, r2)], puntuaciones,
    pagos [28], jugador (ocho letras), dinero (cuatro bytes), boletos [28], cursor (Y, X, dibujo, color)."""
    p = Pantalla("juego", 2)
    encabezado(p, d["reunion"], d["dia"], d["carrera"], d["corren"], d["tipo"], d["marca"])
    for i, (num, est, r1, r2) in enumerate(d["caballos"]):         # 0x5257
        p.pon(3 + i, 2, [0x31 + i])
        p.pon(3 + i, 5, nombre(num, d["semilla"]))
        p.pon(3 + i, 14, F.B(0x53FB + 4 * est, 4))
        p.pon(3 + i, 19, resultado(r1))
        p.pon(3 + i, 25, resultado(r2))
    p.lista(0x54DA)
    for i, j in PAREJAS:                                           # 0x5482
        c, f = sitio(i, j)
        p.pon(f, c, [0x8C + 16 * (i - 1), 0x9D + 16 * (j - 2)])
    for k, (i, j) in enumerate(PAREJAS):                           # 0x58C4
        c, f = sitio(i, j)
        v = d["pagos"][k]
        if v > 99:
            p.pon(f, c + 3, [0xDF])
        elif v:
            p.numero(f, c + 2, bytes([int(str(v), 16)]), 2)
    orden = sorted(range(d["corren"]), key=lambda i: -d["puntuaciones"][i])    # 0x5926: el de menos numero, delante en los empates
    for i, m in zip(orden, (0xF6, 0xF7, 0xF8, 0xF9, 0xFE)):
        p.pon(3 + i, 3, [m])
    if d.get("jugador") is not None:
        p.pon(22, 2, d["jugador"])
        p.numero(22, 15, d["dinero"], 8)
        for k, (i, j) in enumerate(PAREJAS):
            if d["boletos"][k]:
                c, f = sitio(i, j)
                p.numero(f, c + 4, bytes.fromhex("%04d" % d["boletos"][k]), 3, 1)
    if d.get("cursor"):
        p.sprites = [d["cursor"]]
    return p


def carrera(d):
    """La carrera. d: lo del encabezado, apostantes [(nombre, [parejas])], segundos (minutos, segundos) o None, puestos [dorsales] o None, letras del
    rotulo del centro, meta (bool), cajones (bool), valla (0 a 3), cartel (columna, diez caracteres) o None, borde (0 a 3), desde (0 a 7), sprites."""
    p = Pantalla("juego", 5)
    encabezado(p, d["reunion"], d["dia"], d["carrera"], d["corren"], d["tipo"], d["marca"])
    p.lista(0x6D7A)
    for k, (nom, parejas) in enumerate(d["apostantes"]):           # 0x5F1E
        p.pon(5 + k, 2, nom)
    p.lista(0x6D9A + 36 * len(d["apostantes"]))
    for k, (nom, parejas) in enumerate(d["apostantes"]):           # 0x5FED... pero antes que el paisaje
        for q, par in enumerate(parejas[:10]):
            p.pon(5 + k, 10 + 2 * q, [0x7C + 16 * (par >> 4), 0x7D + 16 * (par & 15)])
    for f in range(15, 22):                                        # 0x6055
        p.pon(f, 0, [F.B(0x60F0 + (f + 1 & 1), 1)[0]] * 32)
        if d.get("cajones"):
            p.pon(f, 27, F.B(0x60D4 + (f + 1 & 1), 1))
        if d.get("meta"):
            p.pon(f, 2, F.B(0x60D4 + (f + 1 & 1), 1))
    # 0x6A25: la valla y el cartel
    fila = bytearray([0x67] * 32)
    if d["cartel"]:
        c, t = d["cartel"]
        t = t[5:] if d["valla"] >= 2 or c == 25 and t[0] == 0x17 else t[:5]          # el de salida empieza corrido (0x6EBB)
        fila[c:c + 5] = t[:max(0, 32 - c)]
    p.pon(13, 0, fila)
    p.pon(14, 0, [0x4A + d["valla"]] * 32)
    # 0x6ACF: el borde y los letreros
    b = d["borde"]
    p.pon(22, 0, [(0x6C, 0x6D, 0x6E, 0x6F)[b]] * 32)
    p.pon(23, 0, F.B((0x6B96 if b in (0, 2) else 0x6BA6) + d["desde"], 8) * 4)
    if d.get("tiempo"):
        m, s = d["tiempo"]
        p.numero(3, 5, [m], 2)
        p.numero(3, 8, [s], 2, 2)
    for k, n in enumerate(d.get("puestos") or []):
        if n is None:
            p.pon(3, 17 + 3 * k, [BLANCO])
        elif n:
            p.pon(3, 17 + 3 * k, [0x30 + n])
    if d.get("rotulo"):
        p.lista(d["rotulo"])
    p.sprites = d["sprites"]
    return p


def resultados(d):
    """0x5E11. d: lo del encabezado, llegada [(dorsal, numero de caballo)], semilla, tiempo, diferencias [4], ganadora (a, b), paga (dos bytes),
    jugadores [(nombre, boletos, cobro o None, dinero)]."""
    p = Pantalla("juego", 12)
    encabezado(p, d["reunion"], d["dia"], d["carrera"], d["corren"], d["tipo"], d["marca"])
    p.lista(0x6F54)
    for k, (dorsal, num) in enumerate(d["llegada"][:5]):
        p.pon(3 + k, 7, [0x30 + dorsal])
        p.pon(3 + k, 11, nombre(num, d["semilla"]))
    p.pon(3, 20, F.B(0x6FE9, 3))
    p.numero(3, 23, [d["tiempo"][0]], 2)
    p.pon(3, 25, F.B(0x6FFB, 1))
    p.numero(3, 26, [d["tiempo"][1]], 2, 2)
    for k, v in enumerate(d["diferencias"]):
        i = next((i for i, t in enumerate((0x80, 0x40, 0x20, 0x10)) if v & t), 4)
        if i < 4:
            p.pon(4 + k, 20, F.B(0x6FEC + 3 * i, 3))
        else:
            p.pon(4 + k, 22, F.B(0x6FF8, 3))
            p.numero(4 + k, 20, [v], 1)
    p.numero(9, 17, [d["ganadora"][0]], 1)
    p.numero(9, 21, [d["ganadora"][1]], 1)
    p.numero(9, 24, d["paga"], 4)
    for k, (nom, boletos, cobro, dinero) in enumerate(d["jugadores"]):
        p.pon(12 + k, 2, nom)
        if boletos:
            p.numero(12 + k, 10, bytes.fromhex("%04d" % boletos), 3)
            p.numero(12 + k, 13, cobro, 8)
            p.pon(12 + k, 21, F.B(0x6FFC, 1))
        p.numero(12 + k, 22, dinero, 8)
        p.pon(12 + k, 30, F.B(0x6FFC, 1))
    return p


def final(jugadores):
    """0x5EAE. jugadores: [(nombre, dinero en cinco bytes)]."""
    p = Pantalla("juego", 0)
    p.lista(0x701D)
    for k, (nom, dinero) in enumerate(jugadores):
        p.pon(9 + k, 7, nom)
        p.numero(9 + k, 15, dinero, 10)
        p.pon(9 + k, 25, F.B(0x6FFC, 1))
    return p


# ------------------------------------------------------------ de la memoria del cartucho a los datos de cada pantalla
def _cabeza(m):
    return dict(reunion=m.mem[0xE005] & 15, dia=m.mem[0xE004] & 15, carrera=m.mem[0xE006] & 15, corren=m.mem[0xE007] & 15, tipo=m.mem[0xE008],
                marca=m.mem[0xE009], semilla=m.mem[0xE31E])


def _sprites(b):
    return [tuple(b[i:i + 4]) for i in range(0, len(b), 4)]


def de_apuestas(m, jugador=True, pagos=None):
    d = _cabeza(m)
    cs = [m.caballo(i) for i in range(d["corren"])]
    v = pagos or bytes(m.vram[0x3B00:0x3B54])                       # `pagos`: la tabla de la memoria, por si la de la VRAM se guardo mal
    a = 0xE01C + 14 * m.mem[0xE00A]
    d.update(caballos=[(c["numero"], c["estilo"]) + c["resultados"] for c in cs],
             puntuaciones=[m.mem[0xE224 + 2 * i] << 8 | m.mem[0xE225 + 2 * i] for i in range(d["corren"])],
             pagos=[int(v[3 * k + 1:3 * k + 3].hex()) for k in range(28)])
    if jugador:
        d.update(jugador=bytes(m.mem[a:a + 8]), dinero=bytes(m.mem[0xE00C:0xE010]),
                 boletos=[int(bytes(m.mem[0xE235 + 3 * k:0xE237 + 3 * k]).hex()) for k in range(28)])
        d["cursor"] = tuple(m.vram[0x1C00:0x1C04])                 # con Y = 0xD0, escondido
    return d


def de_carrera(m, sprites, apostantes):
    """`sprites`: los 64 bytes que se mandaron la ultima vez a la VRAM. `apostantes`: se leen antes, que la marca se borra."""
    d = _cabeza(m)
    f = m.mem[0xE317]
    d.update(apostantes=apostantes, sprites=_sprites(sprites), valla=f & 3, borde=f >> 4 & 3, desde=m.mem[0xE31A] & 7,
             cartel=(m.mem[0xE315], bytes(m.mem[0xE2B4:0xE2BE])) if m.mem[0xE316] else None, tiempo=(m.mem[0xE302], m.mem[0xE303]),
             meta=m.mem[0xE2B4] == 0x60 and (m.mem[0xE002] != 1))
    return d


def apostantes(m):
    """Los que han apostado, con sus parejas de mas a menos boletos (0x5F86)."""
    o = []
    for j in range(m.mem[0xE001]):
        a = 0xE01C + 14 * j
        if m.mem[a + 13] & 1:
            v = bytes(m.vram[0x3C00 + 128 * j:0x3C00 + 128 * j + 84])
            q = [(-int(v[3 * k + 1:3 * k + 3].hex()), k, v[3 * k]) for k in range(28)]
            o.append((bytes(m.mem[a:a + 8]), [par for n, _, par in sorted(q) if n]))
    return o


def de_resultados(m):
    d = _cabeza(m)
    ll = [m.mem[0xE305 + i] for i in range(5)]
    v = bytes(m.vram[0x3B00:0x3B54])
    a, b = sorted(ll[:2])
    k = PAREJAS.index((a, b))
    d.update(llegada=[(n, m.mem[0xE20C + 3 * (n - 1)]) for n in ll], tiempo=(m.mem[0xE302], m.mem[0xE303]), diferencias=bytes(m.mem[0xE30E:0xE312]),
             ganadora=(a, b), paga=v[3 * k + 1:3 * k + 3])
    pago = int(d["paga"].hex())
    js = []
    for j in range(m.mem[0xE001]):
        f = 0xE01C + 14 * j
        n = int(bytes(m.vram[0x3C00 + 128 * j + 3 * k + 1:0x3C00 + 128 * j + 3 * k + 3]).hex())
        js.append((bytes(m.mem[f:f + 8]), n, bytes.fromhex("%08d" % (n * pago * 100)) if n else None, bytes(m.mem[f + 9:f + 13])))
    d["jugadores"] = js
    return d


def de_final(m):
    return [(bytes(m.mem[0xE01C + 14 * j:0xE024 + 14 * j]), bytes(m.mem[0xE024 + 14 * j:0xE029 + 14 * j])) for j in range(m.mem[0xE001])]
