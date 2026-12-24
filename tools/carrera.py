#!/usr/bin/env python3
"""La carrera (0x5CC7-0x5DB7) escrita en Python, interrupcion a interrupcion: el azar (0x70B2), el avance de cada caballo (0x6165), la
pista (0x6977), la llegada (0x632E) y el azar que gasta el ruido del galope (0x4694). tests/test_juego.py la coteja con el cartucho.

    corre(caballos, distancia, azar, reloj, turno, pasos) -> Carrera      caballos: [(estilo, empeno, fuerza, forma, remate)]
"""
FUERZA = [0x60, 0x68, 0x70, 0x78, 0x80, 0x88, 0x90, 0x98]
REMATE = [3, 6, 9, 12, 15, 18, 21, 24]
NIGE, SENKOU, JIZAI, OIKOMI = range(4)


class Azar:
    def __init__(self, a, b, reloj):
        self.a, self.b, self.reloj = a, b, reloj

    def tira(self):
        """Devuelve el numero de antes: el juego lee 0xE31C, llama a 0x70B2 y usa lo que habia leido."""
        antes, b = self.a, self.b
        self.b = b = -((b << 2 | b >> 6) + b) & 255
        self.a = (self.a + b) & 255
        if not self.a or not b:
            self.a, self.b = self.reloj & 255, self.reloj >> 8 & 255
        return antes


class Carrera:
    pass


def corre(caballos, distancia, azar, reloj, turno, pasos, sin_galope=False, tirada=None):
    n = len(caballos)
    z = Azar(azar & 255, azar >> 8, reloj)
    tira = tirada or z.tira
    x = [0xDC] * n
    vivo, visto = [True] * n, [True] * n
    paso = list(pasos)
    e002, e312, e313, fase, rec, col, hay, meta = 1, 0, 0, 0, 0, 0x19, 0x0D, False
    llegada, dif, ticks = [], [], 0
    nota, dura, espera = 0, 0, True                  # el galope: 0, el golpe; 1, el silencio
    empieza = True
    llega_meta = 0x78 + 0x28 * (distancia - 1)
    e319, i, pinta = turno, 0, True
    for t in range(60000):
        if t:
            z.reloj = z.reloj + 1 & 0xFFFF
            # ---- el galope
            if not sin_galope:
                if empieza:
                    empieza, nota, dura = False, 0, 1
                else:
                    dura -= 1
                    if not dura:
                        nota ^= 1
                        dura = 2 if nota == 0 else (tira() >> 4 & 3) + 1
                        dura += 0
                        espera = True
            # ---- la tarea 0
            if e002:
                ticks += 1
                if e002 != 2:
                    e313 += 1
                    if e313 >= (4 if e312 else 8):
                        e313 = 0
                        fase += 1
                        if fase == 4:
                            fase = 0
                            rec = rec + 1 & 255
                            if not meta and not hay:
                                d = rec + 0x18 & 255
                                if d in (0x28, 0x50, 0x78, 0xA0, 0xC8, 0xF0):
                                    col, hay = 0xFF, True
                                    meta = d == llega_meta
                        if fase == 0 and hay:
                            col = col + 1 & 255
                        if col == 0x1F:
                            hay = False
                        if meta and col == 1:
                            e002 = 2
        # ---- la tarea 1
        if pinta:
            pinta = False
            e312 = int(any(vivo[c] and visto[c] and x[c] < 0x48 for c in range(n)))
            if not any(vivo):
                break
            i = 0
        if i == 8:                                   # la interrupcion de mas al acabar la vuelta
            pinta = True
            continue
        c = e319
        if c < n:
            est, emp, fue, forma, rem = caballos[c]
            b = FUERZA[fue] + 3 * forma
            d = ((255 - x[c]) >> 4) + rec & 255
            if est == NIGE:
                bono = d < 50 + 10 * emp
            elif est == SENKOU:
                otros = min([x[k] for k in range(n) if k != c and vivo[k] and visto[k]] + [255])
                bono = (c if vivo[c] and visto[c] else 255) <= otros       # compara su numero, no su X (0x625D)
            elif est == JIZAI:
                bono = tira() < 0x20 + 4 * (emp + 1)
            else:
                bono = (llega_meta - d & 255) < 20 + 10 * emp
            if tira() < b + (REMATE[rem] if bono else 0):
                v = 6 if e002 != 1 else 0 if e312 else 3
            else:
                v = 3 if e002 != 1 else 11 if e312 else 0
            p = paso[c] = (paso[c] + 1) % 3
            if v == 11:
                v += p & 1
            elif p == 0:
                v = max(v - 1, 0)
                v = 4 if v == 5 else v
            if vivo[c]:
                x[c] = (x[c] + (v & 7) if v & 8 else x[c] - v) & 255
                if visto[c]:
                    visto[c] = x[c] < 0xEC
                elif 0xE0 <= x[c] < 0xEC:
                    visto[c] = True
                if visto[c]:
                    if x[c] < 6:
                        vivo[c] = False
                        x[c] = 0
                    elif x[c] < 0x13 and c not in llegada:
                        llegada.append(c)
                        if len(llegada) == 1:
                            e002 = 0
                            tiempo = ticks
                        if len(dif) < 4:
                            e = min([(x[k] - x[c]) & 255 for k in range(n) if k != c and vivo[k] and visto[k]] + [255])
                            dif.append(0x80 if e < 3 else 0x40 if e < 5 else 0x20 if e < 16 else 0x10 if e > 127 else e >> 4)
        e319 = e319 + 1 & 7
        i += 1
    r = Carrera()
    r.llegada, r.diferencias, r.ticks, r.interrupciones, r.azar = llegada, dif, tiempo, t, z
    return r
