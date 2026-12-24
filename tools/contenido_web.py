#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Challenge Derby'
EDITOR = 'Pony Canyon'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/ChallengeDerby-disassembly'
SHA1 = '3abae41cb742b76ff45dd178bd7db346137fe0fa'
TAM = 32768
CODIGO = 10474
DATOS = 22294
RUTINAS = 572
INSTRUCCIONES = 5188
COMENTARIOS = 2456


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Challenge Derby</em> es un juego de Tsukuda Original y Pony de 1985 para MSX. Todos los derechos sobre el juego '
       'siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>Challenge Derby</em> is a 1985 Tsukuda Original and Pony game for the MSX. All rights in the game remain with their '
       'holders. This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Challenge Derby - desensamblado comentado',
        'claim': 'Carreras de caballos con apuestas, para ocho personas. Aqu&iacute; est&aacute; <b>c&oacute;mo se decide cada '
                 'carrera</b>: los datos de los caballos que el juego no ense&ntilde;a y lo que pesa cada uno. Y sus secretos: '
                 '<b>una apuesta que devuelve m&aacute;s del doble</b> de lo que cuesta, un estilo de carrera que gana de '
                 'm&aacute;s por un error, y <b>un cobro que a veces no es el anunciado</b>.',
        'ficha': ['Pony Canyon - <b>(c) 1985</b>',
                  'Tsukuda Original - <b>(c) 1984</b>',
                  'firmado por <b>Hashiba Kikaku</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>3abae41c...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'Challenge Derby - commented disassembly',
        'claim': 'Horse races with betting, for up to eight people. Here is <b>how each race is decided</b>: the facts about the '
                 'horses that the game does not show, and how much each one weighs. And its secrets: <b>a bet that returns more '
                 'than double</b> what it costs, a running style that wins too often because of a mistake, and <b>a payout that '
                 'is sometimes not the one announced</b>.',
        'ficha': ['Pony Canyon - <b>(c) 1985</b>',
                  'Tsukuda Original - <b>(c) 1984</b>',
                  'signed by <b>Hashiba Kikaku</b>',
                  '<b>32 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>3abae41c...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the bets, the race and a season of 48',
   'las apuestas, la carrera y una temporada de 48'),
  ('THE-RACE.html',
   'LA-CARRERA.html',
   'The race',
   'La carrera',
   'what decides who wins, measured in thousands of races',
   'qu&eacute; decide qui&eacute;n gana, medido en miles de carreras'),
  ('THE-BETS.html',
   'LAS-APUESTAS.html',
   'The bets',
   'Las apuestas',
   'where the odds come from, and how to win money',
   'de d&oacute;nde sale lo que se paga, y c&oacute;mo ganar dinero'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the eight horses, the track and the screens',
   'los ocho caballos, la pista y las pantallas'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'with the tune you never get to hear, in MP3',
   'con la melod&iacute;a que no llega a o&iacute;rse, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'all the Japanese, translated, and the names of the horses',
   'todo el japon&eacute;s, traducido, y los nombres de los caballos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the style with an edge, the wrong payouts and the slots',
   'el estilo con ventaja, los cobros equivocados y las ranuras')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, four programs at once and the memory',
   'rehacer la ROM, cuatro programas a la vez y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
