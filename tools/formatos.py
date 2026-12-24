#!/usr/bin/env python3
"""Los formatos del cartucho: letras, listas de texto, nombres de los caballos y tabla de carreras. Todo leido de la ROM."""
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
ORG = 0x4000


def _lee():
    with open(os.path.join(RAIZ, "challengederby.rom"), "rb") as f:
        return f.read()


ROM = _lee()


def B(a, n=1):
    return ROM[a - ORG:a - ORG + n]


def W(a):
    return ROM[a - ORG] | ROM[a - ORG + 1] << 8


# Las letras: caracteres 0x80 a 0xFF (dibujos en 0x7C00). Leidas mirando los dibujos (letras.png).
FILAS = {
    0x80: "アイウエオラリルレロァ①1M回©", 0x90: "カキクケコワヲンーッィ②2_日'", 0xA0: "サシスセソガギグゲゴゥ③3_目?",
    0xB0: "タチツテトザジズゼゾェ④4_万(", 0xC0: "ナニヌネノダヂヅデドォ⑤5_下)", 0xD0: "ハヒフヘホバビブベボ ⑥6_円★",
    0xE0: "マミムメモパピプペポC⑦7_S百", 0xF0: "ヤャユュヨョ◎○△▲E⑧R_× "}
LETRAS = {}
for _b, _s in FILAS.items():
    for _i, _c in enumerate(_s):
        LETRAS[_b + _i] = _c
for _i in range(8):                             # 0x9D, 0xAD... : guion y cifra
    LETRAS[0x8D + 16 * _i] = "M" if _i == 0 else "-%d" % (_i + 1)
for _i in range(10):
    LETRAS[0x30 + _i] = str(_i)
LETRAS[0x20] = LETRAS[0xDA] = " "


def texto(bs):
    return "".join(LETRAS.get(b, "<%02X>" % b) for b in bs)


def lista(a):
    """Una lista de 0x6BB6: [(direccion, fila, columna, bytes)]."""
    o = []
    while B(a)[0] != 0xFF:
        col, fila, n = B(a)[0], B(a + 1)[0], W(a + 2)
        o.append((a, fila, col, B(a + 4, n)))
        a += 4 + n
    return o


PREFIJOS = [texto(B(0x537B + 4 * i, 4)).rstrip() for i in range(16)]
SUFIJOS = [texto(B(0x53BB + 4 * i, 4)).rstrip() for i in range(16)]


def nombre(numero, semilla=0):
    """El nombre de un caballo (0x5316): su numero, corrido segun la partida, por 17."""
    v = (numero + semilla) * 17 & 255
    return PREFIJOS[v >> 4] + SUFIJOS[v & 15]


ESTILOS = [texto(B(0x53FB + 4 * i, 4)).rstrip() for i in range(4)]
CLASES = ["新馬", "1", "2", "3", "オープン", "ツクダ賞", "サツキ賞", "ダービー"]


def carrera(reunion, dia, n):
    """El tipo de una carrera (0x4CDF): (distancia 0 a 4, clase 0 a 7)."""
    v = B(0x6D2E + (reunion - 1) * 16 + (dia - 1) * 8 + n - 1)[0]
    return v >> 4, v & 15


if __name__ == "__main__":
    for a in (0x6C3D, 0x6D11, 0x51F4, 0x54DA, 0x5DF6, 0x5DFF, 0x5E08, 0x6D7A, 0x6F54, 0x701D):
        for d, f, c, b in lista(a):
            print("%04X  (%2d,%2d) %s" % (d, f, c, texto(b)))
    for a, n, m in ((0x520D, 2, 4), (0x5215, 6, 5), (0x5233, 6, 6), (0x53FB, 4, 4), (0x5468, 5, 1), (0x546D, 3, 7), (0x6FE9, 3, 6), (0x6FFB, 1, 2), (0x4BFD, 8, 1)):
        print("%04X " % a, [texto(B(a + i * n, n)) for i in range(m)])
    print([nombre(i) for i in range(1, 17)])
    for r in (1, 2, 3):
        for d in (1, 2):
            print(r, d, [carrera(r, d, k) for k in range(1, 9)])
