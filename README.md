# Challenge Derby - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Challenge Derby** (Pony Canyon, 1985) for the MSX, a 32 KB cartridge.

- **100 %** of the binary explained: 10,474 bytes of code and 22,294 of named data; not one byte unassigned.
- **47.3 %** of the instructions commented, 572 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- How a race is decided, with the numbers the game does not show: [THE RACE](docs/THE-RACE.md). The bet that makes money: [THE BETS](docs/THE-BETS.md).
- The style that wins too much, the wrong payouts and the slot bug: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/ChallengeDerby-disassembly/>
(in Spanish: <https://antxiko.github.io/ChallengeDerby-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `challengederby.rom` (sha1 `3abae41c...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
