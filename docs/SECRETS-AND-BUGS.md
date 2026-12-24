# Secrets and bugs

## The style with an edge

The kick of a **SENKOU** horse should count only while it is in the lead. To know that, the program would have to compare its position with the others'. But it compares the others' position with **its horse number**, from 0 to 7 (0x625D).

So it always believes it is in front, and **runs the whole race with the kick on**. It wins 19.9% of the time. With the comparison done right it would win 12.8%.

## The wrong payout

![announced at 5](imagenes/fallo_pago_antes.png)

![and it pays 55](imagenes/fallo_pago_despues.png)

*The pair 1-3 is announced at 5, comes in, and pays 55. It happened in play.*

The game keeps the table of what each pair pays in the video memory (`guarda_pagos`, 0x58B5). It switches off interrupts so that nobody disturbs it, but **the MSX routine it uses switches them on again**. If one comes in halfway, the rest of the table is lost, and the payout uses the numbers of another race.

In 2,400 races it happened in 175, and in 73 it hit the winning pair. It depends on the exact moment: on another MSX it may happen more or less often.

## A forgotten letter

![the letter](imagenes/fallo_letra.png)

*At the bottom, next to the letters, there is a ナ that should not be there.*

It is from the previous question, and it is left behind for the same reason (0x4328). On another MSX it could be a different one, or none.

## The worst one, favourite

The sums for the odds make odd jumps (0x5642). At 1,600 metres or more, a terrible horse can wrap round the sum and **come out as the big favourite**. It happened twice in 2,400 races.

## It cannot find its own half

At start-up, the cartridge has to find out which slot it is in, and looks for one that begins with the letter "A" (0x4029). It takes the first. But **every cartridge begins with "AB"**, and so do many disk drives.

If there is another in a lower-numbered slot, it takes that one's drawings. In the test, with an empty ROM in front, **the whole screen stayed blank**. With the game in slot 1 it does not happen.

Two versions fixed by fans are going around, **[f slot handling]** and **[f FX]**. Both ask the MSX instead of guessing, touch nothing else and work in that same test.

## The crowd that comes and goes

![the crowd](imagenes/publico.gif)

The rail always runs the same way. The heads take one step forward and three back, because **in one sum a one is added where it should be taken away** (0x6B05).

## Smaller things

- **A hundred million does not fit**: with 100,000,500 yen, the betting screen says 500 (0x5A46). In the final standings it does show.
- **It asks for the touch pad** where it seems it wanted the cursor keys (0x43EF). It does not show.
- **Almost half the cartridge is padding**: 16,136 bytes.
