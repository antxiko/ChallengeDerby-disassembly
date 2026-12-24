#!/usr/bin/env python3
"""Lo medido en 2.400 carreras jugadas por el cartucho (50 temporadas de 48), sin tocar la memoria. Los datos, en tests/carreras.json.gz.

Uso: medidas.py                     las tablas, sacadas de los datos guardados
     medidas.py mide N semilla ruta juega N temporadas y las guarda (unos 45 segundos cada una)
     medidas.py iguales N           N carreras por distancia con tools/carrera.py: ocho caballos al azar, todos los datos igual de probables
"""
import collections
import gzip
import itertools
import json
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import cuotas as Q  # noqa: E402

DATOS = os.path.join(os.path.dirname(AQUI), "tests", "carreras.json.gz")
PAREJAS = [(i, j) for i in range(1, 8) for j in range(i + 1, 9)]
CAMPOS = ("numero", "estilo", "empeno", "fuerza", "valor", "premios", "ha_ganado", "forma", "remate")
ESTILOS = ("NIGE", "SENKOU", "JIZAI", "OIKOMI")


def temporada(semilla, vuelta, carreras=48):
    """Una temporada en el cartucho, sin apostar. Lo que se espera entre tecla y tecla sale de la semilla."""
    import maquina as M
    m = M.Maquina()
    m.enciende()
    r = random.Random(semilla * 1000 + vuelta)
    m.cuadros(r.randrange(1, 400))
    m.jugadores(1)
    m.cuadros(r.randrange(1, 300))
    m.nombres()
    o = []
    for k in range(carreras):
        m.cuadros(r.randrange(1, 120))
        n = m.mem[M.CORREN] & 15
        f = {"t": vuelta, "k": k, "tipo": m.mem[M.TIPO], "marca": m.mem[0xE009], "c": [[c[q] for q in CAMPOS] + list(c["resultados"]) for c in map(m.caballo, range(n))],
             "p": [m.mem[M.PUNTUACION + 2 * i] << 8 | m.mem[M.PUNTUACION + 2 * i + 1] for i in range(n)],
             "pagos": [int(bytes(m.vram[0x3B01 + 3 * i:0x3B03 + 3 * i]).hex()) for i in range(28)]}
        m.toca("arriba", M.ESPERA_APUESTA)
        m.pulsa("espacio")
        assert m.hasta(0x4F8B)
        m.pulsa()
        assert m.hasta(0x5BB1) and m.hasta(0x5DB7)
        f["llegada"] = list(m.mem[M.LLEGADA:M.LLEGADA + n])
        f["dif"] = list(m.mem[0xE30E:0xE312])
        f["tiempo"] = m.mem[0xE302] * 60 + int("%x" % m.mem[0xE303])
        assert m.hasta(M.ESPERA_RESULTADOS)
        o.append(f)
        if k < 47:
            m.toca("espacio", M.ESPERA_APUESTA)
    return o


def lee(ruta=DATOS):
    with gzip.open(ruta, "rt", encoding="utf-8") as f:
        o = json.load(f)
    for r in o:
        r["c"] = [dict(zip(CAMPOS, c)) for c in r["c"]]
        n = len(r["c"])
        r["orden"] = sorted(range(n), key=lambda i: -r["p"][i])       # como lo da el pronostico
        r["muestra"], r["mal"] = [0] * 28, False
        for k, (i, j) in enumerate(PAREJAS):
            if j <= n:                                                 # lo que se ve: la media de los dieciseis finales posibles del azar
                v = [Q.pago(r["p"][i - 1], r["p"][j - 1], z) for z in range(16)]
                r["muestra"][k] = sum(v) / 16
                r["mal"] |= r["pagos"][k] not in v
        r["gana"] = PAREJAS.index(tuple(sorted(r["llegada"][:2])))
    return o


def por(rs, campo, cuantos=1):
    """{valor: (cuantos, % que llegan entre los `cuantos` primeros)}."""
    t, g = collections.Counter(), collections.Counter()
    for r in rs:
        for i, c in enumerate(r["c"]):
            v = i + 1 if campo == "dorsal" else c[campo]
            t[v] += 1
            g[v] += i + 1 in r["llegada"][:cuantos]
    return {v: (t[v], 100 * g[v] / t[v]) for v in sorted(t)}


def apuesta(rs, elige):
    """Un boleto a cada pareja que diga `elige(r)`: (apuestas, % de aciertos, lo que vuelve por cada boleto)."""
    n = a = v = 0
    for r in rs:
        for k in elige(r):
            n += 1
            if k == r["gana"]:
                a += 1
                v += r["muestra"][k]
    return n, 100 * a / n, v / n


def pareja(i, j):
    return PAREJAS.index((min(i, j) + 1, max(i, j) + 1))


def todas(r):
    return [k for k in range(28) if r["muestra"][k]]


def favoritos(r):
    return [pareja(*r["orden"][:2])]


def dos_senkou(r):
    s = [i for i, c in enumerate(r["c"]) if c["estilo"] == 1]
    return [pareja(i, j) for i, j in itertools.combinations(s, 2)]


def iguales(n, semilla=7):
    """Carreras de tools/carrera.py con ocho caballos sacados a suertes."""
    import carrera as C
    r, o = random.Random(semilla), []
    for d in (1, 2, 3, 4):
        for _ in range(n):
            cs = [tuple(r.randrange(q) for q in (4, 8, 8, 4, 8)) for _ in range(8)]
            x = C.corre(cs, d, r.randrange(1, 65536) | 1 << 8, r.randrange(300, 65536), r.randrange(8), [r.choice((0, 1, 1, 2)) for _ in range(8)])
            o.append({"distancia": d, "c": [dict(zip(("estilo", "empeno", "fuerza", "forma", "remate"), c)) for c in cs], "llegada": [v + 1 for v in x.llegada]})
    return o


def tabla(rs, campos):
    for q in campos:
        print("  %-8s" % q, "  ".join("%s: %.1f/%.0f" % (ESTILOS[v] if q == "estilo" else v, por(rs, q)[v][1], por(rs, q, 2)[v][1]) for v in por(rs, q)))


def main():
    a = sys.argv[1:]
    if a[:1] == ["mide"]:
        o = []
        for t in range(int(a[1])):
            o += temporada(int(a[2]), t)
            with gzip.open(a[3], "wt", encoding="utf-8") as f:
                json.dump(o, f)
        return
    if a[:1] == ["iguales"]:
        rs = iguales(int(a[1]))
        for d in (0, 1, 2, 3, 4):
            q = [r for r in rs if d in (0, r["distancia"])]
            print("distancia", d or "todas", len(q), "carreras: % que gana / % que llega entre los dos primeros")
            tabla(q, ("estilo", "fuerza", "forma", "remate", "empeno", "dorsal"))
        for e in range(4):
            q = {v: [0, 0] for v in range(8)}
            for r in rs:
                for i, c in enumerate(r["c"]):
                    if c["estilo"] == e:
                        q[c["empeno"]][0] += 1
                        q[c["empeno"]][1] += r["llegada"][0] == i + 1
            print(ESTILOS[e], "segun el empeno:", "  ".join("%d: %.1f" % (v, 100 * g / t) for v, (t, g) in q.items()))
        return
    rs = lee()
    print(len(rs), "carreras del cartucho: % que gana / % que llega entre los dos primeros")
    tabla(rs, ("estilo", "fuerza", "forma", "remate", "dorsal"))
    p = collections.Counter(r["orden"].index(r["llegada"][0] - 1) + 1 for r in rs)
    print("puesto en el pronostico del ganador:", {k: "%.1f%%" % (100 * p[k] / len(rs)) for k in sorted(p)})
    for n, f in (("todas las parejas", todas), ("los dos primeros del pronostico", favoritos), ("dos SENKOU", dos_senkou)):
        print("%-32s %6d apuestas, %.1f %% de aciertos, vuelve %.2f" % ((n,) + apuesta(rs, f)))
    print("tabla de pagos mal guardada: %d; y cambia lo que se cobra por la ganadora: %d" % (
        sum(r["mal"] for r in rs), sum(r["mal"] and r["pagos"][r["gana"]] not in {Q.pago(*[r["p"][i - 1] for i in PAREJAS[r["gana"]]], z) for z in range(16)} for r in rs)))
    print("con foto: %d" % sum(any(v & 0x80 for v in r["dif"]) for r in rs))
    for d in (1, 2, 3, 4):
        t = sorted(r["tiempo"] for r in rs if r["tipo"] >> 4 == d)
        print("distancia %d: %d carreras, tiempo de %d'%02d a %d'%02d, el de en medio %d'%02d" % ((d, len(t)) + divmod(t[0], 60) + divmod(t[-1], 60) + divmod(t[len(t) // 2], 60)))


if __name__ == "__main__":
    main()
