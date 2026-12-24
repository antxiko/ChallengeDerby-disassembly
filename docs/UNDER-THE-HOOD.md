# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `challengederby.rom` (32,768 bytes, sha1 `3abae41cb742b76ff45dd178bd7db346137fe0fa`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte-for-byte rebuild and checks
    make test         # the tests (the game ones need gcc and an MSX BIOS)
    make imagenes     # the site's pictures (needs PIL)
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 32,768 |
| of them, code | 10,474 |
| and data, named | 22,294 |
| unidentified bytes | 0 |
| instructions | 5,188 |
| commented instructions | 2,456 (47.3%) |
| routines and labels | 572 |

The screens, drawn from the ROM, are the same as the video memory of the cartridge running, including a whole 1,200 metre race and the whole Derby. The only difference is the forgotten letter on the names screen, which we do not paint. Everything has been measured in our emulator, not on an MSX.

The 2,400 races are in the repository, in `tests/carreras.json.gz`.

## Four programs at once

The game carries **a small multitasking system** inside. The cursor and the landscape, the race, the bets and the title are four separate programs that take turns. At each interrupt the one running stops, and the first with something to do goes on.

To slip in, the cartridge **changes the address the MSX was going to return to** (`gancho_interrupcion`, 0x4100).

## Chance in two bytes

One moves on its own, and the other is added to it (`azar`, 0x70B2). The second repeats every ten draws. When either reaches zero, both are taken again from the clock.

## A clock that runs

The seconds of the race are not seconds: they last 36 sixtieths, a little over half (0x6938). That way a 1,200 metre race gives a believable time, around a minute.

And the track goes twice as fast when a horse gets near the edge (0x5DA2).

## The memory

| Area | What is there |
|---|---|
| 0x4000-0x72FF | the program, the texts and the sounds |
| 0x7800-0x7FFF | the title's lettering, the katakana and the signs |
| 0x8000-0x81FF | the characters of the race |
| 0x8800-0x8CFF | the colours |
| 0x9800-0x98FF | the sprites |
| the rest | padding, 0x00 and 0xFF |
