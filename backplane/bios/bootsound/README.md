# The boot sound

The splash's sound: four MotoGP bikes screaming past, one for each part of the logo, then the stamp coming down with
a push of air and landing with a thunk, all of it gone by about 2.4 s ([hw/design.md, "The splash's
sound"](../../../hw/design.md#the-splashs-sound)). The sound card plays it on its own clock, from an object the BIOS
loads into it at boot by DMA from flash pages 9-10 (`../cards.s`, `../bootsound.s`; [hw/bios.md](../../../hw/bios.md#the-splashs-sound)).

| File | What it is | Where it came from |
|---|---|---|
| `wave.bin` | The samples: the ES5503's wave RAM from address 0, 81,920 bytes (the engine's loop, the wind's, the crack, the push, the thunk's two sides) | **Synthesised, never recorded:** made by the OO-1's own `docsamples.py`, deterministically (fixed seeds). Its engine's harmonics follow measurements of the real thing, which the tool reduced to numbers; no recording is in it |
| `doctables.inc` | The sequence's constants and tables: each bike's start, its pitch and its volumes row by row, the one-shots' frequencies, the tables' registers | Made by the OO-1's own `docgen.py` from the same sequence the OO-1's splash used |
| `mkbootsound.py` | The object, version 1, from the two above (design.md's layout: a 16-byte header, `OOBS`, its lengths and a CRC-32, then the sequence and the samples): 82,426 bytes. Python 3 alone, the same bytes every run | Ported from ooe-6502's `tools/mkbootsound.py` (main `aed4a11`) on 2026-12-03, its object only |

`wave.bin` and `doctables.inc` are committed as data, byte for byte the files the OO-1 made (oo-1's
`tools/sndflash/`, from its sound card work of 2026-11-24, and ooe-6502's copy of them): the OO-1's tools that made
them (`docsamples.py`, `docgen.py`, `soundgen.py`) weren't ported, as the BIOS needs only their output. They are
the repository's, under its licence ([LICENSE](../../../LICENSE)), as the code is; nothing here is the logo's
([LOGO-NOTICE.md](../../../LOGO-NOTICE.md) covers the picture alone).

The BIOS's build runs `mkbootsound.py` into its build folder (`bootsound.bin`), and `bootsound.s` puts the object at
the start of flash page 9, running into page 10; the rest of page 10 is erased. `romcheck.py` holds the two pages to
the object, and the diagnostics' stage 1 sums them.
