#!/usr/bin/env python3
"""Las pantallas y las animaciones jugadas con las teclas. El cartucho corre en tools/maquina.py; de el salen los datos (donde esta cada caballo,
que hay apostado) y cada imagen la dibuja tools/pinta.py desde la ROM. Todas se comparan, punto a punto, con lo que pinta el cartucho.

Uso: escenas.py [carpeta] [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import pinta as P  # noqa: E402
from maquina import (CORREN, ESPERA_APUESTA, ESPERA_LETRA, ESPERA_RESULTADOS, ESPERA_TITULO, JUGADORES, SPRITES, Maquina, imagen)  # noqa: E402,F401

CADA = 3                                                               # una imagen cada tres interrupciones: 20 por segundo


class Camara:
    """Un cuadro del cartucho, dibujado desde la ROM."""

    def __init__(self, m):
        self.m, self.modo, self.ap, self.puestos, self.rotulo, self.cajones = m, "titulo", [], [0] * 5, None, True
        self.ims, self.dura, self.distintos, self.vistos = [], [], 0, 0
        self.n = 0
        self.cola = None                                               # el cartel que acaba de salir: su ultima columna aguanta un paso de valla

    def dibujo(self):
        m = self.m
        if self.modo == "titulo":
            v = bytes(m.vram[0x1C00:0x1C04])
            p = P.titulo()
            p.sprites = [tuple(v)]
        elif self.modo == "nombres":
            j = m.mem[0xE00A] - 1
            nom = {k: bytes(m.mem[0xE01C + 14 * k:0xE024 + 14 * k]) for k in range(j)}
            if j < m.mem[JUGADORES]:
                nom[j] = bytes(m.mem[0xE00F:0xE018])
            p = P.nombres(m.mem[JUGADORES], nom)
            p.sprites = [tuple(m.vram[0x1C00:0x1C04])]
        elif self.modo == "apuestas":
            p = P.apuestas(P.de_apuestas(m))
        elif self.modo == "carrera":
            d = P.de_carrera(m, bytes(m.vram[0x1C00:0x1C40]), self.ap)
            d.update(puestos=self.puestos, rotulo=self.rotulo, cajones=self.cajones)
            if self.cola == (m.mem[0xE317] & 3, m.mem[0xE318]):
                d["cartel"] = (0x1F, bytes(m.mem[0xE2B4:0xE2BE]))
            p = P.carrera(d)
        elif self.modo == "resultados":
            p = P.resultados(P.de_resultados(m))
        else:
            p = P.final(P.de_final(m))
        return p.indices()

    def compara(self):
        a = self.dibujo()
        k = int((a != np.frombuffer(self.m.indices(), np.uint8).reshape(192, 256)).sum())
        self.distintos += k
        self.vistos += 1
        return a, k

    def cuadro(self, graba=True):
        """Corre un cuadro, atendiendo a lo que cambia en la pantalla de la carrera."""
        m, fin = self.m, self.m.cuadro + 1
        while m.cuadro < fin:
            q = m.hasta(0x6489, 0x6427, 0x5DC9, 0x5DD4, 0x5DE6, 0x60D6, 0x6AA6, tope=fin - m.cuadro)
            if q == 0x6489 and not self.m.mem[0xE305]:
                v = [m.mem[0xE224 + 2 * i] for i in range(5)]
                self.puestos = [n or o for n, o in zip(v, self.puestos)]
            elif q == 0x6489:
                self.puestos = [m.mem[0xE224 + 2 * i] for i in range(5)]
            elif q == 0x6427:
                self.puestos = [None] * 5
            elif q == 0x60D6:
                self.cajones = False
            elif q == 0x6AA6:                                          # pasa por aqui en cada paso: solo cuenta la primera vez
                if m.mem[0xE316]:
                    self.cola = (m.mem[0xE317] & 3, m.mem[0xE318])
            elif q:
                self.rotulo = m.z.h << 8 | m.z.l
        if graba:
            self.n += 1
            if self.n % CADA == 0:
                self.foto()

    def foto(self):
        a, _ = self.compara()
        if self.ims and np.array_equal(self.ims[-1], a):
            self.dura[-1] += CADA
        else:
            self.ims.append(a)
            self.dura.append(CADA)

    def cuadros(self, n):
        for _ in range(n):
            self.cuadro()

    def toca(self, q, en, espera=8):
        self.m.toca(q, en, self.cuadro_ajeno)
        self.cuadros(espera)

    def cuadro_ajeno(self):
        """Lo llama Maquina.toca despues de correr un cuadro por su cuenta."""
        self.n += 1
        if self.n % CADA == 0:
            self.foto()

    def guarda(self, ruta, final=60, recorte=None, k=1):
        ims = [a if recorte is None else a[recorte[1]:recorte[3], recorte[0]:recorte[2]] for a in self.ims]
        ims = [np.repeat(np.repeat(a, k, 0), k, 1) for a in ims]
        self.dura[-1] += final
        t, ds = 0, []
        for d in self.dura:                                            # el GIF cuenta en centesimas: se redondea el tiempo acumulado
            ds.append((round((t + d) * 100 / 60) - round(t * 100 / 60)) * 10)
            t += d
        g = [imagen(a.tobytes(), a.shape[1]) for a in ims]
        g[0].save(ruta, save_all=True, append_images=g[1:], duration=ds, loop=0, optimize=False, disposal=1)
        print("%-26s %4d imagenes, %5.1f s, %d puntos distintos en %d comparadas, %d KB" % (
            os.path.basename(ruta), len(ims), t / 60, self.distintos, self.vistos, os.path.getsize(ruta) // 1024), flush=True)
        self.ims, self.dura = [], []


def png(ruta, a, k=2):
    a = np.repeat(np.repeat(a, k, 0), k, 1)
    imagen(a.tobytes(), a.shape[1]).save(ruta)


def a_las_apuestas(espera=0, jugadores=1):
    m = Maquina()
    m.enciende()
    m.cuadros(espera)
    m.jugadores(jugadores)
    m.nombres()
    return m


def acaba(m, c=None):
    """El cursor a la E y disparo, para el jugador que toca; con todos, llega a la carrera."""
    while m.mem[0xE010] != 2:
        if c:
            c.toca("arriba", ESPERA_APUESTA)
        else:
            m.toca("arriba", ESPERA_APUESTA)
    m.pulsa("espacio")
    assert m.hasta(0x4F8B)
    m.pulsa()
    return m.hasta(ESPERA_APUESTA, 0x5BB1)


def pasa_carrera(m):
    """Sin apostar, hasta las apuestas de la siguiente."""
    for _ in range(m.mem[JUGADORES]):
        acaba(m)
    assert m.hasta(ESPERA_RESULTADOS)
    m.toca("espacio", ESPERA_APUESTA)


def a_la_carrera(m, n):
    """La carrera n (0 a 47) de la temporada."""
    while (m.mem[0xE005] - 0x31) * 16 + (m.mem[0xE004] - 0x31) * 8 + m.mem[0xE006] - 0x31 < n:
        pasa_carrera(m)


def rueda(c, tope=20000):
    """Con las apuestas hechas: la entrada, la carrera y el resultado oficial."""
    m = c.m
    c.ap = P.apostantes(m)
    c.modo, c.cajones, c.puestos, c.rotulo = "carrera", True, [0] * 5, None
    assert m.hasta(0x5C86)
    m.cuadros(1)
    for _ in range(tope):
        c.cuadro()
        if c.rotulo == 0x5DFF:
            c.cuadros(150)
            return
    raise AssertionError


def mueve_letra(c, codigo):
    """El cursor de las letras hasta `codigo`, por el camino corto."""
    m = c.m
    while m.mem[0xE00E] >> 4 != codigo >> 4:
        d = ((codigo >> 4) - (m.mem[0xE00E] >> 4)) % 8
        c.toca("derecha" if d <= 4 else "izquierda", ESPERA_LETRA, 4)
    while m.mem[0xE00E] & 15 != codigo & 15:
        d = ((codigo & 15) - (m.mem[0xE00E] & 15)) % 11
        c.toca("abajo" if d <= 5 else "arriba", ESPERA_LETRA, 4)


def apunta(c, par, *cifras):
    """El cursor hasta la pareja `par` y un disparo por cada elemento de `cifras`: 0 un boleto, 1 diez, 2 cien."""
    m = c.m
    while m.mem[0xE010] != par:
        c.toca("abajo", ESPERA_APUESTA, 4)
    for v in cifras:
        while m.mem[0xE013] != v:
            c.toca("izquierda" if v > m.mem[0xE013] else "derecha", ESPERA_APUESTA, 4)
        c.toca("espacio", ESPERA_APUESTA, 8)


# ------------------------------------------------------------ las escenas
def titulo(d):
    m = Maquina()
    m.enciende()
    c = Camara(m)
    m.cuadros(2)
    png(os.path.join(d, "titulo.png"), P.titulo().indices())
    c.cuadros(60)
    for _ in range(8):
        c.toca("derecha", ESPERA_TITULO, 14)
    c.toca("izquierda", ESPERA_TITULO, 20)
    c.toca("derecha", ESPERA_TITULO, 40)
    c.guarda(os.path.join(d, "titulo_cuantos_juegan.gif"))


def nombre(d):
    m = Maquina()
    m.enciende()
    m.jugadores(2)
    c = Camara(m)
    c.modo = "nombres"
    m.cuadros(2)
    c.cuadros(50)
    for v in (0xD0, 0xA1, 0xD5):                                       # HA, SHI, BA
        mueve_letra(c, v)
        c.toca("espacio", ESPERA_LETRA, 12)
    mueve_letra(c, 0xFA)
    a, _ = c.compara()
    png(os.path.join(d, "nombres.png"), a)
    c.toca("espacio", ESPERA_LETRA, 40)
    c.guarda(os.path.join(d, "escribir_el_nombre.gif"))


def apuestas(d):
    m = a_las_apuestas(espera=40)
    c = Camara(m)
    c.modo = "apuestas"
    m.cuadros(2)
    a, _ = c.compara()
    c.cuadros(60)
    apunta(c, 0x13, 0, 0)
    apunta(c, 0x24, 1, 1, 0)
    a, _ = c.compara()
    png(os.path.join(d, "apuestas.png"), a)
    c.cuadros(40)
    c.guarda(os.path.join(d, "apostar.gif"))


def carrera(d):
    m = a_las_apuestas(espera=40, jugadores=2)
    c = Camara(m)
    c.modo = "apuestas"
    m.cuadros(2)
    apunta(c, 0x13, 0, 0)
    apunta(c, 0x24, 1)
    acaba(m)
    m.cuadros(2)
    apunta(c, 0x12, 0)
    assert acaba(m) == 0x5BB1
    c.ims, c.dura = [], []
    rueda(c)
    k = len(c.ims) // 2
    png(os.path.join(d, "carrera.png"), c.ims[k])
    c.guarda(os.path.join(d, "carrera_1200.gif"), 90)
    assert m.hasta(ESPERA_RESULTADOS)
    m.cuadros(2)
    c.modo = "resultados"
    a, n = c.compara()
    png(os.path.join(d, "resultados.png"), a)
    print("resultados.png", n, "distintos")


def derby(d):
    m = a_las_apuestas(espera=25)
    a_la_carrera(m, 47)
    c = Camara(m)
    c.modo = "apuestas"
    m.cuadros(2)
    a, n = c.compara()
    png(os.path.join(d, "derby_apuestas.png"), a)
    print("derby_apuestas.png", n)
    o = sorted(range(8), key=lambda i: -(m.mem[0xE224 + 2 * i] << 8 | m.mem[0xE225 + 2 * i]))[:2]
    apunta(c, (min(o) + 1) << 4 | max(o) + 1, 2)
    acaba(m)
    c.ims, c.dura = [], []
    rueda(c)
    c.guarda(os.path.join(d, "derby_2400.gif"), 90)
    assert m.hasta(ESPERA_RESULTADOS)
    m.cuadros(2)
    c.modo = "resultados"
    a, n = c.compara()
    png(os.path.join(d, "derby_resultados.png"), a)
    print("derby_resultados.png", n)
    m.pulsa("espacio")
    assert m.hasta(0x5F0A)
    m.pulsa()
    m.cuadros(2)
    c.modo = "final"
    a, n = c.compara()
    png(os.path.join(d, "final.png"), a)
    print("final.png", n)


def foto(d):
    """Una llegada por una nariz: se prueban carreras hasta dar con una, y se graba desde la recta."""
    m = a_las_apuestas(espera=60)
    for k in range(20):
        acaba(m)
        c = Camara(m)
        ap = P.apostantes(m)
        assert m.hasta(0x60BA)                                         # la meta en la pantalla
        e = m.guarda()
        m.hasta(0x5DBC)
        si = m.mem[0xE30D] & 0x80
        if si:
            m.recupera(e)
            c.ap, c.modo, c.cajones, c.puestos = ap, "carrera", False, [m.vram[0x3800 + 113 + 3 * i] - 0x30 for i in range(5)]
            m.hasta(0x60D3)                                            # la raya, pintada entera
            m.cuadros(1)
            for _ in range(3000):
                c.cuadro()
                if c.rotulo == 0x5DFF:
                    break
            c.cuadros(120)
            c.guarda(os.path.join(d, "foto.gif"), 60)
            return
        assert m.hasta(ESPERA_RESULTADOS)
        m.toca("espacio", ESPERA_APUESTA)


def fallo_pago(d, espera=3):
    """La tabla de pagos que se guarda en la VRAM se corta a la mitad: lo que se cobra no es lo que se veia. Un boleto a la 1-3."""
    m = a_las_apuestas(espera=8)
    for _ in range(1):
        pasa_carrera(m)
    acaba(m)
    assert m.hasta(ESPERA_RESULTADOS)
    m.pulsa("espacio")
    assert m.hasta(0x58B5)
    m.pulsa()
    buena = bytes(m.mem[0xE234:0xE288])
    assert m.hasta(ESPERA_APUESTA)
    m.cuadros(4)
    m.hasta(ESPERA_APUESTA)
    m.cuadros(espera)                                                  # con otra espera gana otro
    c = Camara(m)
    k = P.PAREJAS.index((1, 3))
    while m.mem[0xE010] != 0x13:
        m.toca("abajo", ESPERA_APUESTA)
    m.toca("espacio", ESPERA_APUESTA)
    m.cuadros(2)
    a = P.apuestas(P.de_apuestas(m, pagos=buena)).indices()
    n = int((a != np.frombuffer(m.indices(), np.uint8).reshape(192, 256)).sum())
    png(os.path.join(d, "fallo_pago_antes.png"), a)
    visto, guardado = int(buena[3 * k + 1:3 * k + 3].hex()), int(bytes(m.vram[0x3B01 + 3 * k:0x3B03 + 3 * k]).hex())
    acaba(m)
    assert m.hasta(ESPERA_RESULTADOS)
    m.cuadros(2)
    c.modo = "resultados"
    b, q = c.compara()
    png(os.path.join(d, "fallo_pago_despues.png"), b)
    llegada = list(m.mem[0xE305:0xE307])
    print("fallo_pago: se veia %d, se guardo %d, llegan %s, dinero %d; %d puntos distintos" % (visto, guardado, llegada, m.dinero(), n + q))
    return visto, guardado, llegada, m.dinero(), n + q


def fallo_letra(d):
    """Al borrar el titulo se queda una letra: la interrupcion cae entre poner la direccion y mandar el espacio."""
    m = Maquina()
    m.enciende()
    m.cuadros(2)
    m.jugadores(1)
    m.cuadros(3)
    p = P.nombres(1, {0: bytes(m.mem[0xE00F:0xE018])})
    p.sprites = [tuple(m.vram[0x1C00:0x1C04])]
    v = bytes(m.vram[0x3800:0x3B00])
    resto = [(i, v[i]) for i in range(768) if v[i] != p.n.reshape(-1)[i]]
    for i, n in resto:
        p.n.reshape(-1)[i] = n
    a = p.indices()
    k = int((a != np.frombuffer(m.indices(), np.uint8).reshape(192, 256)).sum())
    png(os.path.join(d, "fallo_letra.png"), a)
    print("fallo_letra:", resto, k, "puntos distintos")
    return resto, k


ESCENAS = {f.__name__: f for f in (titulo, nombre, apuestas, carrera, derby, foto, fallo_pago, fallo_letra)}

if __name__ == "__main__":
    carpeta = sys.argv[1] if len(sys.argv) > 1 else "work/web"
    os.makedirs(carpeta, exist_ok=True)
    for q in sys.argv[2:] or ESCENAS:
        ESCENAS[q](carpeta)
