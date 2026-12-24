"""El listado, los formatos, las cuotas y lo medido, sin ejecutar el juego y sin numpy ni PIL: lo corre cualquier python3."""
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cuotas as Q  # noqa: E402
import formatos as F  # noqa: E402
import medidas as M  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


ASM = lee("src", "challengederby.asm")


def instrucciones():
    """[(direccion, texto, comentario)] de lo que el listado da como programa."""
    out = []
    for ln in ASM.splitlines():
        m = re.match(r"^\t([^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if m and not m.group(1).startswith("def"):
            out.append((int(m.group(2), 16), re.sub(r"\s+", " ", m.group(1)), m.group(3).strip(" ;")))
    return out


INS = instrucciones()
TXT = {a: t for a, t, _ in INS}


class Rom(unittest.TestCase):
    def test_volcado(self):
        self.assertEqual(len(F.ROM), 0x8000)
        self.assertEqual(hashlib.sha1(F.ROM).hexdigest(), "3abae41cb742b76ff45dd178bd7db346137fe0fa")

    def test_cabecera_e_init(self):
        self.assertEqual(F.B(0x4000, 4), b"AB\x10\x40")

    def test_los_rellenos(self):
        """0x00 y 0xFF alternos, con algun bit cambiado: casi la mitad del cartucho."""
        t = 0
        for a, b in ((0x4099, 0x4100), (0x473B, 0x4800), (0x7224, 0x7800), (0x8200, 0x8800), (0x8D00, 0x9800), (0x9900, 0xC000)):
            v = F.B(a, b - a)
            self.assertGreater(sum(x in (0, 255) for x in v) / len(v), 0.94, hex(a))
            t += b - a
        self.assertEqual(t, 16136)

    def test_solo_mira_la_a(self):
        """La busqueda de ranura compara un byte, 0x41, y no hay otra comparacion."""
        self.assertEqual([t for a, t in TXT.items() if 0x4010 <= a < 0x4054 and t.startswith("cp")], ["cp 080h", "cp 041h", "cp 041h"])


class Listado(unittest.TestCase):
    def test_comentadas(self):
        self.assertGreater(sum(1 for x in INS if x[2]) / len(INS), 0.45)

    def test_todas_las_rutinas_con_nombre(self):
        self.assertEqual(set(re.findall(r"^\w*L_[0-9A-F]{4}\b", ASM, re.M)), set())

    def test_ni_un_byte_sin_explicar(self):
        env = dict(os.environ, JUEGO="challengederby", TAM="0x8000", ESPEJO="0", W="work", PYTHONIOENCODING="utf-8")
        r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "presupuesto.py"), "work", "src"], cwd=RAIZ, env=env, capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_las_cuatro_tareas_en_el_trazado(self):
        self.assertEqual([F.W(0x472B + 2 * i) for i in range(4)], [0x68D1, 0x5BA7, 0x4CAB, 0x4800])
        for i in range(4):
            self.assertIn(F.W(0x472B + 2 * i), TXT)

    def test_nada_de_otros_juegos(self):
        for n in ("butamaru", "pastfinder", "back to the", "hal laboratory", "ichinoseki", "monopatin"):
            for d in ("src", "tools", "tests"):
                for f in os.listdir(os.path.join(RAIZ, d)):
                    if f.endswith((".py", ".asm", ".notes", ".c", ".entries")) and f not in ("test_listado.py", "test_web.py"):
                        self.assertNotIn(n, lee(d, f).lower(), (d, f))


class Textos(unittest.TestCase):
    def test_firmas(self):
        self.assertEqual(F.texto(F.lista(0x6CB9)[0][3]), "©1984 ツクダオリジナル")
        self.assertEqual(F.texto(F.lista(0x6CB9)[1][3]), "©1985 ポニー")
        self.assertEqual(F.texto(F.lista(0x701D)[1][3]), "ハシバキカク 1984ネンドサクヒン")

    def test_nombres(self):
        """Dos partes; 256 numeros, 256 nombres distintos, y entre ellos los de las tres casas."""
        self.assertEqual(len({F.nombre(i) for i in range(256)}), 256)
        for n in ("ツクダ", "ハシバ"):
            self.assertIn(n, F.PREFIJOS)
        self.assertIn("ポニカ", F.SUFIJOS)

    def test_carreras(self):
        c = [F.carrera(r, d, k) for r in (1, 2, 3) for d in (1, 2) for k in range(1, 9)]
        self.assertEqual([c[7], c[15], c[23], c[31], c[39], c[47]], [(1, 0), (2, 5), (3, 4), (3, 6), (0, 4), (4, 7)])
        self.assertEqual(sum(k == 0 for _, k in c), 14)


class Fallos(unittest.TestCase):
    def test_senkou_compara_su_numero(self):
        """0x6241-0x625D: A lleva el numero del caballo cuando se guarda en C; las X de los demas se leen de (hl)."""
        self.assertEqual([TXT[a] for a in (0x624D, 0x624E, 0x624F, 0x6250, 0x6254, 0x625D)], ["ld a,e", "dec hl", "dec hl", "cp d", "ld a,(hl)", "ld c,a"])

    def test_gtpad(self):
        self.assertEqual((TXT[0x43ED], TXT[0x43EF]), ("ld a,000h", "call 000dbh"))

    def test_lo_que_no_se_ejecuta(self):
        """A 0x5B2D y a 0x5D32 no lleva ningun salto, y delante hay un jr."""
        for a, n, antes in ((0x5B2D, "sin_uso_1", 0x5B2B), (0x5D32, "sin_uso_2", 0x5D30)):
            self.assertFalse([t for t in TXT.values() if n in t])
            self.assertTrue(TXT[antes].startswith("jr ") and "," not in TXT[antes])
            self.assertNotIn(bytes([a & 255, a >> 8]), F.ROM)

    def test_puntuacion_a_saltos(self):
        """La puntuacion deberia crecer con la diferencia respecto a la media. A 1.200 metros baja una vez; a 2.400, muchas."""
        def bcd(d):
            return int("%04d" % (d % 10000), 16)
        # a 2.400 metros, 25 por encima de la media puntua menos que 16 por encima
        self.assertLess(Q.curvas(bcd(50), 4), Q.curvas(bcd(32), 4))
        self.assertEqual((Q.curvas(bcd(48), 4), Q.curvas(bcd(50), 4)), (0x271, 0x143))
        self.assertLess(Q.curvas(bcd(100), 1), Q.curvas(bcd(98), 1))
        # y muy por debajo se dispara
        self.assertGreater(Q.curvas(bcd(-100), 2), 0x7000)
        self.assertEqual(Q.curvas(bcd(-60 + 2), 4), 1)


class Medido(unittest.TestCase):
    """2.400 carreras del cartucho (tests/carreras.json.gz)."""
    @classmethod
    def setUpClass(cls):
        cls.r = M.lee()

    def test_cuantas(self):
        self.assertEqual(len(self.r), 2400)

    def test_las_puntuaciones_salen_de_la_fuerza_y_el_remate(self):
        """Con los debutantes no: uno de cada cuatro pasa por ser de 6 o de 7."""
        for r in self.r:
            if r["tipo"] & 15:
                self.assertEqual(Q.puntuaciones([(c["fuerza"], c["remate"]) for c in r["c"]], r["tipo"] >> 4), r["p"])

    def test_que_pesa(self):
        f = M.por(self.r, "fuerza")
        self.assertLess(f[0][1], 1)
        self.assertAlmostEqual(f[7][1], 38.2, 1)
        self.assertEqual([round(v[1], 1) for v in M.por(self.r, "forma").values()], [9.1, 13.0, 16.9, 20.9])
        self.assertEqual([round(v[1], 1) for v in M.por(self.r, "estilo").values()], [14.7, 20.2, 11.5, 12.9])

    def test_apostar(self):
        """Lo que vuelve por cada boleto: a todas, a los dos primeros del pronostico y a dos SENKOU."""
        self.assertEqual([round(M.apuesta(self.r, f)[2], 2) for f in (M.todas, M.favoritos, M.dos_senkou)], [0.84, 2.41, 1.93])
        self.assertAlmostEqual(M.apuesta(self.r, M.favoritos)[1], 33.6, 1)

    def test_tablas_mal_guardadas(self):
        self.assertEqual(sum(r["mal"] for r in self.r), 175)

    def test_retirados(self):
        """Un caballo con valor cero no vuelve a correr."""
        self.assertFalse([1 for r in self.r for c in r["c"] if not c["valor"]])


if __name__ == "__main__":
    unittest.main()
