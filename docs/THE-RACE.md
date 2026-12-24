# The race

## The facts about a horse

There are 64 horses in each season. Four things are drawn for each one and **never change** (`crea_caballos`, 0x4C27):

| | Values | Shown? |
|---|---|---|
| strength | 0 to 7 | no |
| kick | 0 to 7 | no |
| style | four | yes |
| commitment to the style | 0 to 7 | no |

Before each race **the form of the day** is drawn as well, from 0 to 3 (`sortea_forma`, 0x59C5). It is not shown anywhere.

## The four styles

The kick gives more speed, but only at times. The style says when:

| | | Its kick counts |
|---|---|---|
| NIGE | front-runner | at the start |
| SENKOU | stalker | while it is in the lead, in theory |
| JIZAI | versatile | now and then, at random |
| OIKOMI | closer | at the end |

## Step by step

Each horse moves once every nine sixtieths of a second. At each step it draws a random number and, depending on its facts, goes fast or slow (`decide_avance`, 0x6165). The difference is about three pixels, and it adds up.

## What really weighs

Measured in 16,000 races of eight horses drawn at random. If nothing mattered, each would win 12.5%.

| | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| wins by strength, % | 0.1 | 0.2 | 0.5 | 1.6 | 5.0 | 13.0 | 28.6 | **50.6** |
| by kick, % | 6.9 | 8.3 | 9.9 | 11.5 | 12.8 | 14.9 | 17.0 | 18.6 |
| by form of the day, % | 8.4 | 10.8 | 14.2 | 16.7 | | | | |

| Style | Wins |
|---|---|
| **SENKOU** | **19.9%** |
| NIGE | 12.0% |
| JIZAI | 9.4% |
| OIKOMI | 8.6% |

**Strength is almost everything.** The number it wears weighs nothing. And SENKOU wins too much because of a mistake, explained in [SECRETS AND BUGS](SECRETS-AND-BUGS.html).

The program that measures it (`tools/carrera.py`) does the same sums as the cartridge. Just by looking at the memory when the gates open it gets the finish, the time and the distances right: 16 races out of 16.

## Does the player have a say?

**Not in the race.** From the moment the gates open everything is decided, and no key changes anything.

Before that, yes, without knowing it. Chance is stirred every time the program checks whether something is pressed, so waiting a little longer gives another race.

And **the first demo is always the same**: switch on the MSX, touch nothing, and number 1 wins, with number 6 second. It was measured with a single BIOS.

## Who runs

Each horse carries a value, which goes up or down with the place it finishes in. **It only serves to decide which races it enters**; it runs neither faster nor slower.

At the end of the day, the 16 with the lowest value leave and new ones arrive (`cierra_el_dia`, 0x6893).
