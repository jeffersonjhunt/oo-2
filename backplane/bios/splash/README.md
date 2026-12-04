# Boot splash

The One Off Endeavors logo, built in 5 s at power-on by the video card: the two
Os and the E of the icon scream in from the left, DIGITAL MANUFACTURING from
the right, then VINTAGE FAST is rubber-stamped under it in red ink. The card
draws it from an image in its own memory, which the BIOS loads from flash page
8 by DMA at boot (`../cards.s`; hw/design.md, "Boot splash"; hw/bios.md). The
sound is in flash pages 9-10, made from its own data in
[`../bootsound/`](../bootsound/README.md).

Ported from the OO-1's `backplane/bios/splash/` (oo-1 v1.0.1) on 2026-12-03,
for the ROM's stage R2a. The image is the OO-1's version 3, byte for byte:
`splashgen.py` here rebuilds the same `splash.bin` from the same logo and font.

| File | What it is | Its licence |
|---|---|---|
| `OOE_Logo_WHT_1920-1080.png` | One Off Endeavors' logo, white on transparent. Everything else comes from it | One Off Endeavors' own mark: **all rights reserved**, not MIT ([LOGO-NOTICE.md](../../../LOGO-NOTICE.md)) |
| `splashgen.py` | The image (version 3, `splash.bin`) from the logo, and the reference model of the card's splash engine (`Rom.render_frame()`) | MIT, as the repository ([LICENSE](../../../LICENSE)) |
| `stamp.py` | The VINTAGE FAST stamp's imprint: a bordered box, the words in Phillip Cavette's freeware stamp face "4990810", tilted, unevenly inked. `--monoline` sets them in a face drawn to match the wordmark instead | MIT |
| `render.py` | The preview: `preview/splash.mp4`, the picture, silent (not committed) | MIT |
| `splash.bin` | The image, 31,795 bytes: the BIOS's build puts it at the start of flash page 8 (`../splash.s`) | made from the logo and the font above; committed as built. The logo's rights are reserved, so the image's are too ([LOGO-NOTICE.md](../../../LOGO-NOTICE.md)) |
| `fonts/4990810_.TTF` | The stamp's face. **Not in git**: freeware, but not ours to pass on; fontsc.com has it, and `stamp.py` stops and says so if it's missing. `splash.bin` holds only its rendered imprint | Phillip Cavette's freeware licence |

The sound's synthesis tools (the OO-1's `soundgen.py`, `docsamples.py`,
`docgen.py`) and the FPGA's `$readmemh` copy were not ported: their output, the
wave data and the sequence's tables, is committed in `../bootsound/` as data, and
`mkbootsound.py` there makes the object the BIOS puts in pages 9-10.

`splash.bin` is committed, so the BIOS builds with cc65 alone. After changing
the logo, the stamp (its ink colour is `INK_RGB` in `splashgen.py`) or the
motion (`START`, `scream_curve()`, `press_curve()`, `shake_curve()`):

    make            # splash.bin  (python3, numpy, Pillow, and the font in fonts/)
    make preview    # also ffmpeg

then `make` in `..` for the BIOS.
