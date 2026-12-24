"""El cartucho ejecutado (tools/maquina.c) contra lo que dice el listado. Hace falta el Python con PIL y numpy, y la ROM de una BIOS
japonesa de MSX1 (variable MSX_BIOS): sin ella, falla."""
import collections
import os
import random
import sys
import tempfile
import unittest

import numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import carrera as C  # noqa: E402
import cuotas as Q  # noqa: E402
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
import medidas as D  # noqa: E402
import pinta as P  # noqa: E402
import sonidos as S  # noqa: E402
from maquina import CABALLOS, CORREN, ESPERA_APUESTA, ESPERA_RESULTADOS, ESPERA_TITULO, INSCRITOS, LLEGADA, PUNTUACION, TIPO, Maquina  # noqa: E402


class SinCamara:
    def __init__(self, m):
        self.m = m

    def toca(self, q, en, espera=0):
        self.m.toca(q, en)


def dinero(m):
    return int(bytes(m.mem[0xE00B:0xE010]).hex())


def boletos(m, k):
    return int(bytes(m.mem[0xE235 + 3 * k:0xE237 + 3 * k]).hex())


class Pantallas(unittest.TestCase):
    """Cada escena, dibujada desde la ROM y comparada con lo que pinta el cartucho."""
    def escena(self, nombre):
        vistas = []
        original = E.Camara.compara

        def compara(c):
            a, k = original(c)
            vistas.append(k)
            return a, k
        E.Camara.compara = compara
        try:
            with tempfile.TemporaryDirectory() as d:
                E.ESCENAS[nombre](d)
        finally:
            E.Camara.compara = original
        return vistas

    def test_titulo(self):
        self.assertEqual(sum(self.escena("titulo")), 0)

    def test_nombre(self):
        """Solo la letra que se queda sin borrar, 17 puntos en todas."""
        self.assertEqual(set(self.escena("nombre")), {17})

    def test_apuestas(self):
        self.assertEqual(sum(self.escena("apuestas")), 0)

    def test_carrera_entera_y_resultados(self):
        v = self.escena("carrera")
        self.assertGreater(len(v), 1000)
        self.assertEqual(sum(v), 0)

    def test_foto(self):
        self.assertEqual(sum(self.escena("foto")), 0)

    def test_derby_y_final(self):
        v = self.escena("derby")
        self.assertGreater(len(v), 1500)
        self.assertEqual(sum(v), 0)


class Carrera(unittest.TestCase):
    def test_el_modelo_y_el_cartucho(self):
        """tools/carrera.py acierta el orden de llegada entero, las diferencias, el tiempo y hasta el azar que sobra, sabiendo solo lo que hay
        en la memoria al abrirse los cajones: desde ahi nada cambia el resultado."""
        m = E.a_las_apuestas(33)
        for _ in range(16):
            E.acaba(m)
            self.assertEqual(m.hasta(0x5CC7), 0x5CC7)
            n = m.mem[CORREN] & 15
            cs = [m.caballo(i) for i in range(n)]
            r = C.corre([(c["estilo"], c["empeno"], c["fuerza"], c["forma"], c["remate"]) for c in cs], m.mem[TIPO] >> 4, m.w(0xE31C), m.w(0xE408),
                        m.mem[0xE319], list(m.mem[0xE00A:0xE00A + n]))
            m.hasta(0x5DB7)
            self.assertEqual([v - 1 for v in m.mem[LLEGADA:LLEGADA + n]], r.llegada)
            self.assertEqual(list(m.mem[0xE30E:0xE312]), r.diferencias)
            self.assertEqual((m.mem[0xE302] * 60 + int("%x" % m.mem[0xE303])) * 36 + m.mem[0xE304], r.ticks)
            self.assertEqual(m.w(0xE31C), r.azar.a | r.azar.b << 8)
            m.hasta(ESPERA_RESULTADOS)
            m.toca("espacio", ESPERA_APUESTA)

    def test_las_teclas_no_influyen(self):
        """La misma carrera, sin tocar nada y con todo apretado a ratos."""
        m = E.a_las_apuestas(33)
        E.acaba(m)
        m.hasta(0x5CC7)
        e, o = m.guarda(), []
        for q in (False, True):
            m.recupera(e)
            r = random.Random(1)
            while m.hasta(0x5DB7, tope=20) is None:
                m.pulsa(*(r.sample(["espacio", "izquierda", "derecha", "arriba", "return"], 3) if q else ()))
            m.pulsa()
            o.append(bytes(m.mem[0xE302:0xE312]))
        self.assertEqual(o[0], o[1])

    def test_que_pesa_a_igualdad(self):
        """Ocho caballos a suertes, 3.200 carreras con tools/carrera.py."""
        r = D.iguales(800)
        f, e, k = D.por(r, "fuerza"), D.por(r, "estilo"), D.por(r, "dorsal")
        self.assertGreater(f[7][1], 45)
        self.assertLess(f[2][1], 2)
        self.assertGreater(e[1][1], 1.4 * max(e[v][1] for v in (0, 2, 3)))           # SENKOU
        self.assertTrue(all(9.5 < v[1] < 15.5 for v in k.values()), k)                # el dorsal, nada

    def test_senkou_lleva_el_remate_toda_la_carrera(self):
        """En 0x6268 se compara el numero del caballo, de 0 a 7: con remate aunque vaya por detras."""
        m = E.a_las_apuestas(33)
        E.acaba(m)
        m.hasta(0x5CC7)
        t = collections.Counter()
        while m.hasta(0x6268, 0x5DB7) == 0x6268:
            n = m.mem[CORREN] & 15
            yo = m.mem[0xE319]
            x = {i: m.mem[0xE2BF + 8 * (7 - i)] for i in range(n) if m.mem[0xE2C1 + 8 * (7 - i)]}
            if yo in x and len(x) > 1:
                t[x[yo] > min(x.values()), m.z.f & 0x41 != 0] += 1                      # acarreo o cero: con remate
        self.assertGreater(t[True, True], 20)
        self.assertEqual(t[True, False] + t[False, False], 0)


class Cuotas(unittest.TestCase):
    def test_puntuaciones_y_pagos(self):
        """tools/cuotas.py contra 0x5520 y 0x5738, con caballos a suertes."""
        m = Maquina()
        m.enciende()
        r, pagos = random.Random(3), 0
        for _ in range(150):
            n, d = r.randint(5, 8), r.randint(1, 4)
            cs = [(r.randrange(8), r.randrange(8)) for _ in range(n)]
            m.mem[TIPO], m.mem[CORREN] = d << 4 | 1, 0x30 + n
            m.mem[INSCRITOS:INSCRITOS + 24] = [0] * 24
            for i, (f, q) in enumerate(cs):
                a = CABALLOS + 6 * i
                m.mem[a + 1], m.mem[a + 3] = f, q
                m.pw(INSCRITOS + 3 * i + 1, a)
            m.llama(0x5520)
            v = [m.mem[PUNTUACION + 2 * i] << 8 | m.mem[PUNTUACION + 2 * i + 1] for i in range(n)]
            self.assertEqual(v, Q.puntuaciones(cs, d))
            z = C.Azar(r.randrange(1, 256), r.randrange(1, 256), m.w(0xE408))
            m.mem[0xE31C], m.mem[0xE31D] = z.a, z.b
            m.llama(0x5738)
            for k, (i, j) in enumerate(P.PAREJAS):
                if j > n:
                    self.assertEqual(boletos(m, k), 0)
                    continue
                q = {Q.pago(v[i - 1], v[j - 1], x) for x in (None, 0, 3, 15)}
                self.assertEqual(boletos(m, k), Q.pago(v[i - 1], v[j - 1], z.tira() if len(q) > 1 else None))
                pagos += 1
        self.assertGreater(pagos, 2000)

    def test_debutantes(self):
        """En la clase 0, uno de cada cuatro pasa por ser de fuerza 6 o 7."""
        m = Maquina()
        m.enciende()
        m.mem[TIPO], m.mem[CORREN] = 0x10, 0x38
        for i in range(8):
            m.mem[CABALLOS + 6 * i + 1] = m.mem[CABALLOS + 6 * i + 3] = 0
            m.pw(INSCRITOS + 3 * i + 1, CABALLOS + 6 * i)
        r, falsos = random.Random(5), 0
        for _ in range(300):
            m.mem[0xE31C], m.mem[0xE31D] = r.randrange(1, 256), r.randrange(1, 256)
            m.llama(0x5520)
            v = [m.mem[PUNTUACION + 2 * i] << 8 | m.mem[PUNTUACION + 2 * i + 1] for i in range(8)]
            falsos += sum(x > min(v) for x in v)
        self.assertTrue(0.2 < falsos / 2400 < 0.3, falsos / 2400)

    def test_datos_guardados(self):
        """Una temporada jugada otra vez da lo mismo dos veces, con la misma espera."""
        a, b = D.temporada(9, 0, 3), D.temporada(9, 0, 3)
        self.assertEqual(a, b)

    def test_con_los_favoritos_se_gana(self):
        """Diez boletos en cada carrera a los dos primeros del pronostico: 100.000 yenes acaban en casi el doble."""
        m = E.a_las_apuestas(5)
        c = SinCamara(m)
        for k in range(48):
            n = m.mem[CORREN] & 15
            a, b = sorted(sorted(range(n), key=lambda i: -(m.mem[PUNTUACION + 2 * i] << 8 | m.mem[PUNTUACION + 2 * i + 1]))[:2])
            E.apunta(c, (a + 1) << 4 | b + 1, 1)
            E.acaba(m)
            m.hasta(ESPERA_RESULTADOS)
            if k < 47:
                m.toca("espacio", ESPERA_APUESTA)
        self.assertEqual(m.dinero(), 196000)


class Apuestas(unittest.TestCase):
    def test_topes(self):
        m = E.a_las_apuestas(40)
        c = SinCamara(m)
        E.apunta(c, 0x12, 2, 2)
        self.assertEqual((dinero(m), boletos(m, 0)), (80000, 200))
        E.apunta(c, 0x01)                                              # la C: todo como estaba
        m.pulsa("espacio")
        self.assertEqual(m.hasta(0x4D55), 0x4D55)
        m.pulsa()
        m.hasta(ESPERA_APUESTA)
        self.assertEqual((dinero(m), boletos(m, 0)), (100000, 0))
        m.mem[0xE00B:0xE010] = bytes([0, 0x50, 0, 0, 0])
        for v, n, hay in ((2, 10, 900), (1, 10, 990), (0, 10, 999)):   # nunca mas de 999
            E.apunta(c, 0x12, *[v] * n)
            self.assertEqual(boletos(m, 0), hay)
        m.mem[0xE00B:0xE010] = bytes([0, 0, 0, 5, 0])                  # 500 yenes
        E.apunta(c, 0x13, 1)
        self.assertEqual(boletos(m, 1), 0)
        E.apunta(c, 0x13, *[0] * 6)
        self.assertEqual((boletos(m, 1), dinero(m)), (5, 0))

    def test_cien_millones_no_caben(self):
        m = E.a_las_apuestas(40)
        E.acaba(m)
        m.hasta(ESPERA_RESULTADOS)
        m.mem[0xE024:0xE029] = bytes([1, 0, 0, 5, 0])
        m.toca("espacio", ESPERA_APUESTA)
        m.cuadros(2)
        self.assertEqual(m.dinero(), 100000500)
        self.assertEqual(F.texto(bytes(m.vram[0x3800 + 22 * 32 + 15:0x3800 + 22 * 32 + 24])), "     500円")


class Fallos(unittest.TestCase):
    def test_se_cobra_otra_cosa(self):
        with tempfile.TemporaryDirectory() as d:
            visto, guardado, llegan, queda, distintos = E.fallo_pago(d)
        self.assertEqual((visto, guardado, sorted(llegan), queda, distintos), (5, 55, [1, 3], 105400, 0))

    def test_la_letra_sin_borrar(self):
        with tempfile.TemporaryDirectory() as d:
            resto, k = E.fallo_letra(d)
        self.assertEqual((resto, k), ([(20 * 32 + 10, 0xC0)], 0))      # NA, la primera de "NANNIN DE"

    def test_otra_rom_en_la_ranura_1(self):
        """Con otra ROM que empiece por "A" en una ranura anterior, la segunda mitad que se ve es la de la otra: ni colores ni sprites."""
        m = Maquina(otra=b"AB" + bytes(14) + b"\xFF" * (0x8000 - 16))
        m.enciende()
        self.assertEqual(bytes(m.vram[0x2000:0x3800]), b"\xFF" * 0x1800)
        self.assertEqual(set(m.indices(False)), {15})                  # todo blanco
        m = Maquina(otra=bytes(16) + b"\xFF" * (0x8000 - 16))
        m.enciende()
        m.cuadros(2)
        self.assertTrue((np.frombuffer(m.indices(), np.uint8).reshape(192, 256) == P.titulo().indices()).all())

    def test_la_salida_se_corta(self):
        """El sonido 5 suena cuatro interrupciones y entra el galope."""
        m = E.a_las_apuestas(40)
        E.acaba(m)
        m.hasta(0x5CBF)
        q = []
        for _ in range(12):
            m.cuadros(1)
            q.append(m.mem[0xE42F])
        self.assertEqual(q.count(5), 4)
        self.assertEqual(q[-1], 4)
        self.assertEqual(len(S.captura(5)[0]), 312)                    # entera, 5,2 segundos

    def test_el_publico_va_y_viene(self):
        """La baranda, siempre dos puntos a la derecha; las cabezas, cuatro a la derecha y doce a la izquierda."""
        q, seq = 0, []
        for p in (0, 1, 2, 3, 0):
            if p in (0, 2):
                q += 1
            b = 0x6B96 if p in (0, 2) else 0x6BA6
            seq.append(np.vstack([I.fila([0x6C + (0, 1, 2, 3)[p]] * 16), I.fila(F.B(b + q % 8, 8) * 2)]))
        d = [[min(range(-15, 16), key=lambda s: ((np.roll(u[t], s, 1) != v[t]).sum(), abs(s))) for t in (slice(0, 8), slice(8, 16))] for u, v in zip(seq, seq[1:])]
        self.assertEqual(d, [[2, 4], [2, -12], [2, 4], [2, -12]])


class Demostracion(unittest.TestCase):
    def test_siempre_la_misma(self):
        """Al encender y sin tocar nada, la misma carrera, haya lo que haya en la memoria: gana el 1 y segundo el 6."""
        for semilla in (0, 1):
            m = Maquina()
            r = random.Random(semilla)
            for i in range(0x8000, 0x10000):
                m.mem[i] = r.randrange(256) if semilla else 0
            m.enciende()
            self.assertEqual(m.hasta(0x5DB7), 0x5DB7)
            self.assertEqual((m.mem[TIPO], list(m.mem[LLEGADA:LLEGADA + 6])), (0x10, [1, 6, 3, 4, 5, 2]))
            self.assertEqual(m.hasta(ESPERA_TITULO), ESPERA_TITULO)


if __name__ == "__main__":
    unittest.main()
