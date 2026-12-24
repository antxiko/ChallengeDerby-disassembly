#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende()      hasta que el titulo espera a que se pulse algo
    m.jugadores(n); m.nombres()      n jugadores, con los nombres de fabrica
    m.hasta(dir)                     corre hasta esa direccion
"""
import ctypes as ct
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE, DLL = os.path.join(AQUI, "maquina.c"), os.path.join(RAIZ, "work", "maquina.dll")
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"stop": (7, 4), "select": (7, 6), "return": (7, 7), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6),
          "derecha": (8, 7)}

# direcciones donde el programa espera
ESPERA_TITULO, ESPERA_LETRA, ESPERA_APUESTA, ESPERA_RESULTADOS = 0x4861, 0x4984, 0x4D9F, 0x5E4C
FASE, JUGADORES, DIA, REUNION, NUMERO, CORREN, TIPO = 0xE000, 0xE001, 0xE004, 0xE005, 0xE006, 0xE007, 0xE008
FICHAS, CABALLOS, INSCRITOS, PUNTUACION, PAREJAS = 0xE01C, 0xE08C, 0xE20C, 0xE224, 0xE234
SPRITES, LLEGADA, RECORRIDO, AZAR, SEMILLA = 0xE2BE, 0xE305, 0xE318, 0xE31C, 0xE31E


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Maquina:
    def __init__(self, rom=None, ranura=1, otra=None):
        """`ranura`: donde va el juego. `otra`: los bytes de otra ROM, que va en la 1 (y el juego, entonces, en la 2)."""
        if not os.path.exists(DLL) or os.path.getmtime(DLL) < os.path.getmtime(FUENTE):
            subprocess.check_call([GCC, "-O2", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self.palanca = v("palanca", ct.c_uint8)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        ct.memmove(v("cartucho", ct.c_uint8 * 0x8000), rom or F.ROM, 0x8000)
        v("r_juego", ct.c_int).value = 2 if otra else ranura
        v("r_otra", ct.c_int).value = 1 if otra else -1
        if otra:
            ct.memmove(v("otra", ct.c_uint8 * 0x8000), otra, 0x8000)
        d.prepara()
        self.palanca.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def pw(self, a, v):
        self.mem[a], self.mem[a + 1] = v & 255, v >> 8 & 255

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    # ------------------------------------------------------------ el teclado
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        """El mando del puerto 1."""
        self.palanca.value = 0x3F & ~sum(1 << ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2").index(q) for q in que)

    def toca(self, q, en, cuadro=None):
        """Aprieta la tecla `q` hasta que el programa la atiende y la suelta; acaba con el programa esperando otra vez en `en`."""
        self.pulsa(q)
        n = 0
        while not self.mem[0xE400] and n < 60:
            self._paso(cuadro)
            n += 1
        for _ in range(2):
            self._paso(cuadro)
        self.pulsa()
        for _ in range(4):
            self._paso(cuadro)
        self.hasta(en)

    def _paso(self, cuadro):
        self.cuadros(1)
        if cuadro:
            cuadro()

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        assert self.hasta(F.W(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        ct.memset(self.leido, 0, 65536)                                # el arranque del MSX lee toda la memoria: no cuenta
        ct.memset(self.visto, 0, 65536)
        assert self.hasta(ESPERA_TITULO) is not None
        self._ns.value = 0

    def jugadores(self, n):
        for _ in range(n - 1):
            self.toca("derecha", ESPERA_TITULO)
        self.pulsa("espacio")
        assert self.hasta(0x4882) is not None
        self.pulsa()
        assert self.hasta(ESPERA_LETRA) is not None

    def nombres(self):
        """El cursor sale sobre la E: con el disparo se queda el nombre de fabrica."""
        for i in range(self.mem[JUGADORES]):
            self.pulsa("espacio")
            assert self.hasta(0x4B68) is not None
            self.pulsa()
            assert self.hasta(ESPERA_LETRA, ESPERA_APUESTA, tope=2000) is not None

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    def llama(self, dir, **regs):
        """call dir con esos registros, sin interrupciones, desde donde este; no deja rastro en los registros."""
        z = Z.from_buffer_copy(self.z)
        for r, v in regs.items():
            setattr(self.z, r, v)
        self.z.iff, self.z.halt = 0, 0
        self.z.sp = 0xF000
        self.pw(self.z.sp, 0x4000)
        self.z.pc = dir
        assert self.hasta(0x4000, tope=600) == 0x4000
        r = Z.from_buffer_copy(self.z)
        ct.memmove(ct.byref(self.z), ct.byref(z), ct.sizeof(Z))
        return r

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def dinero(self, jugador=0):
        a = FICHAS + 14 * jugador + 8
        return int(bytes(self.mem[a:a + 5]).hex())

    def caballo(self, i):
        """El inscrito i (desde 0): numero, estilo, empeno, fuerza, valor, forma, remate y los demas bits."""
        a = self.w(INSCRITOS + 3 * i + 1)
        r = bytes(self.mem[a:a + 6])
        return {"numero": r[0], "estilo": r[1] >> 6, "empeno": r[1] >> 3 & 7, "fuerza": r[1] & 7, "valor": r[2] & 63, "premios": r[2] >> 6,
                "ha_ganado": r[3] >> 7, "forma": r[3] >> 3 & 3, "remate": r[3] & 7, "resultados": (r[4], r[5]), "dir": a}

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, ancho=256):
    import vdp
    from PIL import Image
    im = Image.frombytes("P", (ancho, len(indices) // ancho), bytes(indices))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
