# OO-1 Video Card Rev 2 — Private Memory (retired)

> **Ported from oo-1 v1.0.1 on 2026-12-02,** and **retired by batch 4 of the OO-2's spec (2026-12-02; the owner's
> dispositions the same day, its 22).**

This was the OO-1's record of its video card revision 2 (2026-11-10): 2 MB of card memory, a 64 KB aperture in four
16 KB slots, a data port (PADDR, PDATA, PSTEP, PCTL) with DMA, and a frozen card-memory layout. Its two additions of
2026-11-20, video640.md (layer types 6 and 7) and sprites640.md (full-resolution sprites), are retired with it.

**On the OO-2** the card is [design.md's Video](design.md#video): what carries from revision 2 (the layers and their
eight types, the sprites, the palette, the latching, the interrupts, the Apple II modes, the splash) is written
there with handles where revision 2 named card addresses, and what doesn't (the 2 MB, the slots, the port, the frozen
layout) is gone. The card's hardware is [video-card-hw.md](video-card-hw.md). The full text of this file, and of the
two additions, is in oo-1 v1.0.1
([video-rev2.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/video-rev2.md),
[video640.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/video640.md),
[sprites640.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/sprites640.md)) and in this repository's
history.
