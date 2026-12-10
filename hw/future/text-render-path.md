# Study: how the video card renders its text layers

Dec 10, 2026 · a design study for the owner

**Status: decided (the owner, 2026-12-10): (c2), the row glyph cache** ([the answers](#owners-answers)). Nothing here
is built yet, and nothing here changes what a program sees. It compares ways the card could turn a text layer's cells and font into pixels, with numbers, and ends with
numbered questions, each with a recommendation. The owner's answers go at the end before anything is built
([AGENTS.md](../../AGENTS.md)'s rule for a step bigger than a fix).

## Decided (the owner, 2026-12-10)

| | Decision |
| --- | --- |
| 1 | **Text modes get their own render path,** separate from the graphics modes (tile, bitmap, direct, sprites). |
| 2 | **Programs don't care how text is rendered.** The programs' interface (OODOS 2.x's `VID_` calls; the card protocol's layers, the MAP and TILE handles, DRAWTEXT) stays as it is, or only grows. How the card renders is the card's own business, like its block-RAM shadows, which [video-card-hw.md](../video-card-hw.md#shadows-in-block-ram) calls "invisible to software". |

## The owner's idea

**Compose text on change, not on every frame.** When cells, attributes or a font change, the card redraws only the
area that changed into a stored picture, with its draw engine, glyph by glyph, from any font handle. Scan-out then
shows the picture. While a console or an editor sits idle nothing is redrawn and no font is read, and any number of
fonts can show at once, even one per cell.

This study takes the idea seriously as option (b) below, and works out what it costs against what the card does now.

## Three resources, kept apart

"Memory" on this card means two different things, and the options trade one against the other. Every figure below
says which of these three it falls on.

| | Resource | How much | How fast | What shares it |
| --- | --- | --- | --- | --- |
| 1 | **Card memory: the SDRAM**, off the FPGA | **large:** 8 MB in the design ([design.md, "Card memory and surfaces"](../design.md#card-memory-and-surfaces)), the card's own needs included; the example build's 32 MB chip is not counted on | **about 335 fetches of 16 bytes a line** (31.78 µs); a read about 60 ns on an idle bank, 150-200 ns behind a burst or a refresh ([video-card-hw.md, "The aperture: the read cache and the write FIFO"](../video-card-hw.md#the-aperture-the-read-cache-and-the-write-fifo)) | scan-out, refresh (about 3 a line), the CPU's cache misses and write FIFO, DP_DATA's DMA (up to about 41 a line), and the draw engine |
| 2 | **Block RAM**, on the FPGA | **scarce:** 126 KB on the LFE5U-25F, 243 KB on the planned LFE5U-45F, of which about 48-80 KB is already budgeted ([video-card-hw.md, "The requirements"](../video-card-hw.md#the-requirements)) | about one 100.7 MHz clock, several ports at once, no contention with the SDRAM | the rings, the read cache, the shadows, the line buffers, the soft core's program |
| 3 | **Draw-engine time** | what scan-out leaves of resource 1: **about 40-280 fetches a line**, by the layers shown | a full-screen FILL of 300 KB about 2 ms, a COPY about 4 | FILL, COPY, BLIT, DRAWLINE, DRAWTEXT, and in (b) the composer |

So SDRAM capacity is plentiful and SDRAM bandwidth is shared but ample for text; block RAM is fast but the scarce one;
draw-engine time is whatever bandwidth scan-out leaves. In short, by option:

| Option | Spends | Saves | The real limit |
| --- | --- | --- | --- |
| a | block RAM, 4 KB (one shadow); SDRAM bandwidth, 10 fetches a line | SDRAM bandwidth for glyphs | **block RAM:** one shadow, so one font for both text layers |
| a1 | block RAM, 4 KB a text layer (8 KB); SDRAM bandwidth, 10 a line a layer | as (a) | **block RAM, at 4 KB a font:** fine for a font a layer, not for many fonts |
| a2 | SDRAM bandwidth, 90 fetches a line a layer, at idle too | block RAM (no shadow) | **SDRAM bandwidth:** 180 a line for two layers leaves the draw engine little beside a direct 640 layer |
| b | SDRAM capacity, 150 or 300 KB a layer (out of the design's 8 MB); SDRAM bandwidth, 20 or 40 a line at idle; draw-engine time on every change | block RAM: about 3 KB, whatever the number of fonts | **draw-engine time** on large changes (a whole screen about 1.4 or 2.5 ms), and the correctness of the dirty tracking; neither memory is a limit |
| c1 | (a1)'s block RAM, and (b)'s SDRAM capacity and engine time for a many-font layer | block RAM per extra font | two paths to build and verify |
| c2 | block RAM, about 3 KB a layer of row buffers; SDRAM bandwidth, about 6-7 a line | block RAM per font (no shadows), SDRAM bandwidth against (a) | **block RAM** only mildly (fixed, not per font); none at the scale of text |

## What the documents say now

- **The bandwidth** ([video-card-hw.md, "The bandwidth budget"](../video-card-hw.md#the-bandwidth-budget)): the
  SDRAM gives about 170 MB/s, **about 335 fetches of 16 bytes in a line period of 31.78 µs**; refresh takes about 3,
  the CPU and DMA a few tens. A text 80×30 layer costs **10 fetches a line** (its 160 bytes of cells), "the font from
  its block RAM shadow". A bitmap 640 layer (a byte a pixel) costs 40; mono 5; direct 640, 80. The draw engine gets
  what scan-out leaves, **about 40-280 fetches a line**: a full-screen FILL of an I8 640×480 surface (300 KB) takes
  **about 2 ms** with one layer shown, a COPY about twice that.
- **The font shadow** ([video-card-hw.md, "Shadows in block RAM"](../video-card-hw.md#shadows-in-block-ram)): the
  card keeps one 4 KB copy of "a text layer's TILE handle" in block RAM, updated by every write to that handle and
  reloaded in the vertical blank. [The requirements](../video-card-hw.md#the-requirements) count one 4 KB font
  shadow in the block-RAM budget (**about 48-80 KB** of the 25F's 126 KB); the planned 45F has 243 KB
  ([the candidates](../video-card-hw.md#the-candidates)). **Not said:** what happens when both layers are text
  layers whose TILE names different fonts.
- **Card memory** ([design.md, "Card memory and surfaces"](../design.md#card-memory-and-surfaces)): 8 MB that
  software sees, everything by handles. A text layer's MAP is "30 rows of 80 (or 40) cells of 2 bytes" and its TILE
  "the font: 256 characters of 16 bytes", each **any handle**. The example build's SDRAM is 32 MB, and the other 24
  MB is the card's own ([video-card-hw.md, "The part"](../video-card-hw.md#the-part-example-build)).
- **The layer types** ([design.md, "The layers, the sprites and the palette"](../design.md#the-layers-the-sprites-and-the-palette)):
  type 0 text 80×30, 8×16 cells, 640×480; type 1 text 40×30, "doubled across" (OODOS 2.x names them `VLT_TEXT80`
  and `VLT_TEXT40`; backplane.inc `VIDEO_TEXT80` and `VIDEO_TEXT40`). A cell is a character byte and an attribute
  byte, the foreground in the low 4 bits and the background in the high 4. With CONFIG bit 7 a cell whose attribute
  has bit 7 set shows only its background for 16 frames in 32, and the background is then the low 3 bits. PALOFS
  is added to text colours (as `PALOFS × 16 + colour`), and acts from the next line. A text pixel whose colour is 0
  before PALOFS is transparent, as any layer's is.
- **The registers** ([design.md, "Video registers"](../design.md#video-registers)): MAP, TILE, HSCROLL and VSCROLL are
  latched at the vertical blank; CONFIG and PALOFS act from the next line. A write to card memory or the palette
  shows from the next line drawn.
- **DRAWTEXT** ([design.md, "Commands"](../design.md#commands)), `$44`: draws 8-pixel-wide glyphs onto any surface
  from a font handle laid out as a text layer's, with a foreground, a background or none (TRANSP), up to 237 codes
  a record.
- **The consoles scroll by VSCROLL,** not by copying cells: the BIOS's ([bios.md, "The boot"](../bios.md#the-boot),
  the console's list) and OODOS 2.x's (oodos's `oodos2/kernel/console.s`). The BIOS's `getc` shows its cursor as a
  `_` in a cell. So a console's scroll writes one new row of cells, never the whole screen.
- **The emulator** (ooe-6502's `video_raster.cpp`) renders each text layer line by line from its own MAP and TILE in
  card memory, so two text layers with two fonts already show correctly there. It is the reference: the RTL must give
  the same frames ([video-card-hw.md, "The RTL and the emulator"](../video-card-hw.md#the-rtl-and-the-emulator)).

### A fetch is a read, not a pixel

A fetch count is how many 16-byte reads of the SDRAM it takes to make a line, not how many pixels go out. A line
always sends 640 pixels. Text mode is in effect a compression: 160 bytes of cells and a lookup in an on-chip font make
640 pixels, so a text line costs 10 fetches. A stored picture of the same line has to read every byte of it: 640
bytes at 8 bits a pixel (40 fetches) or 320 at 4 (20). **So a stored picture costs more SDRAM bandwidth at idle than
cells, not less;** what it saves is the per-pixel work of the scan-out, not reads.

## The options

| | Option | In short |
| --- | --- | --- |
| a | **Cells and a font shadow, as documented** | one 4 KB shadow; scan-out reads cells and looks glyphs up on chip |
| a1 | **A shadow for each text layer** | (a) with two shadows, 8 KB: two text layers, two fonts |
| a2 | **Fonts from the SDRAM** | no shadow: scan-out fetches each cell's glyph row from card memory |
| b | **Compose on change** (the owner's idea) | a stored picture per text layer, redrawn where cells or glyphs changed; scan-out reads the picture |
| c1 | **(a1), and (b) for a layer of many fonts** | the cheap path for the usual case, the picture only when a layer needs it |
| c2 | **A row glyph cache** | scan-out reads each text row's cells and their glyphs once, into block RAM, during the row before; any font per cell, no picture |

(a1), (a2) and (c2) differ from (a) only inside the scan-out. (b) adds a composer (the draw engine's DRAWTEXT
datapath, fed by the card's firmware), a record of what changed, and a picture per layer.

### How (b) would work

- **The picture** is the layer's 640×480 pixels (320×480 for text 40, doubled at scan-out), holding each pixel's
  colour **before PALOFS**: the attribute's 4-bit foreground or background. The scan-out reads it as an I4 or I8
  layer, adds PALOFS and looks the palette up, so PALOFS and the palette act from the next line as now, and colour
  0 stays transparent. HSCROLL and VSCROLL apply to the picture at scan-out, wrapping at its width and 480, exactly
  as they wrap the cells now. So a console's scroll costs the picture nothing: only the new row's cells are drawn.
- **What changed** is found where every write to card memory already passes, the SDRAM's write port: aperture
  writes, MEM_WRITE and DMA through DP_DATA, MEM_FILL and MEM_COPY, RECT_WRITE, and draw commands whose target is a
  cell surface. A write that lands in a latched MAP marks its cell in a dirty bitmap (2,400 bits, 300 bytes a
  layer). A write that lands in a font in use marks its character code; the composer then redraws the cells that
  show it.
- **The composer** takes dirty cells and draws each glyph with the cell's colours into the picture: a cell at a time
  when few are dirty, a whole text row at a time when many are (row by row, the writes are whole 16-byte bursts).
- **A MAP or TILE latch, or a change of CONFIG's type or blink bit,** makes the whole layer dirty. The card can start
  composing for a new MAP when the register is written, since it latches only at the next vertical blank.

## The numbers

The draw-engine times below take the engine's share as **about 280 fetches a line** (8.8 a µs), the top of
video-card-hw.md's range, which is what a text layer (10, 20 or 40 fetches) leaves. A fetch here means a 16-byte
access, read or write; the SDRAM's byte masks let a write of 4 or 8 bytes inside one burst cost one. A glyph is 16
bytes, so it is one fetch. The vertical blank is 45 lines, about 1.43 ms; a frame 16.7 ms. These are estimates from
the documents, to be measured ([what to measure](#risks-and-what-to-measure)).

### Resource 1, SDRAM bandwidth: fetches a line at idle

| Option | Text 80 | Text 40 | Two text 80 layers |
| --- | --- | --- | --- |
| a, a1 | 10 (160 bytes of cells) | 5 | 20 |
| a2 | 90 (10 of cells, and a fetch for each of 80 glyph rows) | 45 | 180 |
| b, 4 bpp | 20 (320 bytes of picture) | 10 | 40 |
| b, 8 bpp | 40 (640 bytes) | 20 | 80 |
| c1 | 10, or (b)'s on a layer of many fonts | | 20-80 |
| c2 | about 6: 10 of cells and 80 glyphs once a text row, spread over its 16 lines | about 3 | about 12 |

With per-cell fonts (cells of 4 bytes, [question 3](#questions-for-the-owner)) the cells cost twice: (a2) 100, (c2)
about 7. (b)'s idle cost doesn't change with the number of fonts.

### Resource 1, SDRAM capacity: card memory

The cells and fonts are the program's handles in SDRAM in every option (4,800 bytes of cells and 4 KB a font for
text 80). Only (b) and (c1) add SDRAM, a picture a text layer; no option adds block RAM here:

| Picture | Text 80 | Text 40 | Two text 80 layers | The same, two each (see below) |
| --- | --- | --- | --- | --- |
| 4 bpp | 150 KB | 75 KB | 300 KB | 600 KB |
| 8 bpp | 300 KB | 150 KB | 600 KB | 1.2 MB |

The pictures come out of the design's 8 MB of card memory, as everything the card keeps does (design.md, "Card
memory and surfaces"): MEM_INFO reports that much less free. The example build's chip is 32 MB, but the design
doesn't count on more than 8 MB, so neither does this study. (c2), the option chosen, adds no card memory.

**Tearing.** A change of a few cells needs no second picture: today a cell written while the scan-out is drawing its
row can show the old glyph's top and the new one's bottom for one frame, and (b) behaves the same. A second picture
matters only for a whole-layer recompose (a MAP or TILE latch): with one picture the screen shows a part-drawn layer
for a frame; with two, the card keeps showing the old picture until the new one is done, so the change shows whole,
at the latch or a frame later.

### Resource 2: block RAM

| Option | Block RAM | Note |
| --- | --- | --- |
| a | 4 KB | one font shadow, as budgeted |
| a1 | 8 KB | a shadow a text layer |
| a2 | under 1 KB | a line's worth of glyph bytes; no shadow |
| b | about 3 KB, more with shadows | dirty bitmaps 600 B, blink bitmaps 600 B (4 bpp), the composer's glyph and line buffers about 2 KB; a 4 KB font shadow is optional and saves a fetch a glyph |
| c1 | about 11 KB | (a1)'s and (b)'s |
| c2 | about 6 KB | two row buffers a layer (80 glyphs of 16 bytes and the row's cells, about 1.5 KB each); 1 KB more for a table of font bases with per-cell fonts |

All of them fit in the 45F's 243 KB beside the budgeted 48-80 KB; on the 25F's 126 KB, (a1)'s 8 KB is affordable, but
fonts at 4 KB of shadow each would not be for long. Block RAM is where per-font cost hurts, so the options that scale
to many fonts ((a2), (b), (c2)) are the ones whose block RAM does not grow with the number of fonts.

### Resource 3: draw-engine time (b only)

(a), (a1), (a2) and (c2) use no draw-engine time for text: the scan-out does it all, from SDRAM bandwidth and block
RAM. For (b), the fetches below are SDRAM accesses taken from the draw engine's share, at 4 bpp and 8 bpp:

| Change | Fetches, 4 bpp | Time | Fetches, 8 bpp | Time |
| --- | --- | --- | --- | --- |
| A typed character (1 cell: its cell, its glyph, 16 row writes) | 18 | about 2 µs | 18 | about 2 µs |
| A cursor moved (2 cells) | 36 | about 4 µs | 36 | about 4 µs |
| A line (80 cells: 10 of cells, 80 glyphs, 16 rows of 320 or 640 bytes) | 410 | about 47 µs | 730 | about 83 µs |
| A console's scroll (VSCROLL, then a new row) | 410 | about 47 µs | 730 | about 83 µs |
| A whole screen redrawn from cells (EDIT's start, a scroll by rewriting every cell) | 12,300 | **about 1.4 ms** | 21,900 | **about 2.5 ms** |
| A whole screen scrolled by a COPY within the picture, for comparison | 19,200 | about 2.2 ms | 38,400 | about 4.4 ms |

- Each cell also costs the firmware a little to find it and hand it to the engine: an estimate of 1-2 µs on the
  soft core, so a typed character shows within a few µs.
- **Redrawing from the cells beats copying the picture,** because the cells are the compressed form: there is no
  reason for the composer to copy pixels, and none to watch COPYs of cell surfaces.
- **When the engine is busy:** with the worst load scan-out leaves the engine only about 40 a line, and a whole
  screen takes about 9.8 ms at 4 bpp (within a frame) or 17.4 ms at 8 bpp (just over one).
- **The CPU is slower than the composer.** A 65816 at 10.23 MHz writes a cell in about a microsecond at best (an
  estimate), so EDIT's 2,400 cells take it at least 2.4 ms; the composer, falling behind cell by cell, gathers the
  dirty cells into rows and finishes within about a frame of the last write.

### Latency from a cell write to the screen

- **(a), (a1), (a2):** the cell shows from the next line the scan-out draws: within a frame, half a frame on average.
- **(c2):** the same for a cell whose row is not yet fetched; a cell in a row already fetched into the cache shows
  the next frame. So, within about a frame. A font write behaves the same.
- **(b):** the composer's few µs, plus any wait behind the draw command running (up to a few ms for a full-screen
  COPY, unless the composer goes first), then the next pass of the scan-out over that row. Within a frame in normal
  use. A MAP or TILE latch can show a frame late if its recompose isn't done by the vertical blank (about 1.4 ms at
  4 bpp, about the whole 1.43 ms blank, unless the card started when the register was written).

### The cursor, blinking and the palette

- **The cursor** is a cell on the OO-2: the BIOS writes a `_`, and OODOS 1's console marked its cell by a blinking
  attribute. Every option shows it as now; in (b) moving it redraws 2 cells.
- **Blinking** (CONFIG bit 7): (a), (a1), (a2) and (c2) decide it per pixel at scan-out, as now. (b) can't, unless
  the picture keeps what it needs:
  - **At 8 bpp** a pixel can hold it all: bits 3-0 its colour, bits 6-4 the cell's background, bit 7 set where it is
    a blinking cell's foreground. In the off half the scan-out shows bits 6-4 for such pixels. Exact, with no redraw.
  - **At 4 bpp** the composer redraws the blinking cells at each change of phase (every 16 frames), from a blink
    bitmap it keeps. A cursor is 2 µs; a whole screen of blinking cells is a full recompose, about 1.4 ms, which
    only just fits the vertical blank, so a screen full of blinking text could change a frame late.
- **The palette and PALOFS:** (b) stores each pixel's colour before PALOFS, the same 4-bit index scan-out uses now,
  so a palette write and a PALOFS change still act from the next line with no redraw, and colour 0 stays
  transparent. Storing indices keeps palette changes working. (Storing RGB would not: every palette change would mean
  a full recompose.)

### The emulator (ooe-6502)

- **(a1), (a2), (c2):** nothing to model. The emulator already renders each text layer from its own MAP and TILE in
  card memory, which is what these do. Its frames stay pixel-identical. **(a) as documented differs from it** when
  two text layers name two fonts: the emulator shows both, a card with one shadow couldn't.
- **(b):** the picture is invisible to software, so the emulator can keep rendering from cells as the reference, and
  the card's settled frames are pixel-identical to it at 4 or 8 bpp (same colours, PALOFS, transparency, scroll,
  doubling, blinking). What differs is transient: a change the card shows a frame later than the emulator (a recompose
  that misses the blank, a 4-bpp blink of many cells, a composer queued behind a long COPY). The RTL's check, frames
  compared with the emulator's from bus traces, would then need either an emulator that models the composer's timing
  exactly, or a comparison of frames once the composer is idle. The second is simpler, but it is a change to how the
  RTL is judged, and is for the owner to approve, not to slip in.
- **Per-cell fonts,** in any option, grow the emulator as they grow the card: wider cells and a font table.

### What changes for the BIOS, OODOS and D-Flat/EDIT

**None, in every option, while a cell names no font.** The BIOS's console and OODOS 2.x's write cells through the
aperture and scroll by VSCROLL; D-Flat and EDIT write cells; none of them sees how the card draws. Per-cell fonts are
the one change programs would see, an interface growth in every option that offers them: a CONFIG bit or layer form
for wider cells, the constants in backplane.inc and OODOS 2.x's `VCF_`, a font table, and OODOS's calls to fill it.
D-Flat and EDIT would only use it if they chose to.

### An OODOS font table

A font table in OODOS (fonts as shared handles, font 0 the console's, loaded from files, reference-counted) fits
every option, in two steps:

1. **A font a layer, no card change.** A layer's TILE names any font from the table, and DRAWTEXT draws from any of
   them onto a bitmap layer, a sprite image or a cell-sized buffer. OODOS counts a font in use while a layer's TILE
   or a program names it. With (a) as documented, two text layers with two fonts is undefined; (a1), (b) and (c2)
   show both. Mixed fonts on one screen are already possible today by DRAWTEXT onto a bitmap 640 layer, which is
   (b) done by the program.
2. **A font a cell, an interface growth.** The cell's third byte indexes a table that the layer's TILE names (256
   entries of a 2-byte handle, 512 bytes), and OODOS's table can be that very handle. The card's rule that a shown
   handle's memory is kept until no latched register reads it extends to the handles in a latched table. Then:
   - (a2) shows any number of fonts at a fixed 100 fetches a line;
   - (c2) shows any number at about 7 a line, its font table resolved to bases in the vertical blank;
   - **(b) shows any number at its idle cost of 20 or 40**, the number of fonts mattering only when cells change;
   - (a) and (a1) can't, short of a shadow for each font that may show.

So any number of fonts on one screen is not (b)'s alone: (c2) does it too, more cheaply at idle.

## Risks, and what to measure

**(b)'s risks:**

- **A missed write path is a stale screen,** a kind of bug the other options can't have. Every way into card memory
  must pass the dirty check: the aperture's write FIFO, DP_DATA, every draw command, MEM_COPY and MEM_FILL, and the
  card moving a handle between frames.
- **The draw engine is shared.** Composition competes with the programs' FILL, COPY and BLIT. If it waits behind
  them, a long COPY delays a typed character by milliseconds (not visible to a person, but measurable); if it goes
  first, it delays them.
- **Page-flipped text** (a program switching MAP between two cell buffers each frame) means a full recompose a frame:
  about 1.4 ms at 4 bpp, 8% of the engine's time.
- **More logic and firmware:** the dirty tracking, the composer's scheduling and the blink at 8 bpp or its redraw at
  4 bpp. The scan-out's text logic goes, which eases its timing.
- **The RTL's frame comparison** ([above](#the-emulator-ooe-6502)).

**(c2)'s risks:** the prefetch must follow VSCROLL's row boundaries and HSCROLL's wrap, and a font write lands in
the cached row a frame late unless the cache snoops it. **(a2)'s:** 90 to 180 fetches a line at idle, which beside a
direct 640 layer and sprites leaves the draw engine little.

**To measure on the FPGA** (P3, [the prototype](../video-card-hw.md#the-prototype)), for whichever option is chosen:

1. The draw engine's real share of fetches with a text layer shown, and with a direct 640 layer and 32 sprites.
2. (b): the time for one cell, one row and a whole screen, at 4 and 8 bpp, against the estimates here.
3. (b): the latency from an aperture write of a cell to the pixel, idle and behind a full-screen COPY.
4. (b): settled frames against the emulator's after every write path (aperture, DMA, MEM_COPY, MEM_FILL, FILL onto
   the cells, RECT_WRITE) and after font writes.
5. (b) at 4 bpp: whether a whole screen of blinking cells changes in the right frame.
6. (c2): fetches a line with VSCROLL not a multiple of 16, and a font write mid-frame.

## Comparison

| | SDRAM bandwidth at idle (fetches a line, text 80) | Block RAM | SDRAM capacity added | Draw-engine time, whole-screen change | Latency | Fonts on screen | Emulator | Programs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| a | 10 | 4 KB | none | none: scan-out | under a frame | 1 (two layers, two fonts undefined) | differs with two fonts | none |
| a1 | 10 | 8 KB | none | none | under a frame | 1 a layer | identical | none |
| a2 | 90 | under 1 KB | none | none | under a frame | any, per cell with growth | identical | growth for per-cell |
| b, 4 bpp | 20 | about 3 KB | 150 KB a layer (300 with two pictures) | about 1.4 ms | a few µs, then under a frame | any, per cell with growth | settled frames identical | growth for per-cell |
| b, 8 bpp | 40 | about 3 KB | 300 KB a layer (600 with two pictures) | about 2.5 ms | the same | the same | the same | the same |
| c1 | 10, or (b)'s | about 11 KB | only for many-font layers | (b)'s on those | (a1)'s or (b)'s | any | as (b) on those | growth |
| c2 | about 6 | about 6 KB | none | none | about a frame | any, per cell with growth | identical | growth for per-cell |

## The recommendation

**Build (a1) now: a font shadow for each text layer.** It costs 4 KB more of block RAM (the scarce resource, but a
small, fixed amount) and no SDRAM capacity, bandwidth or draw-engine time, closes the case the
documents leave open (two text layers, two fonts), makes the card match the emulator, and changes nothing else: no
picture, no composer, no latency, and nothing for the BIOS, OODOS, D-Flat or EDIT.

**If per-cell fonts are wanted, add them by (c2), the row glyph cache, rather than (b).** (c2) gives any number of
fonts per cell at about 7 SDRAM fetches a line and a fixed 6 KB of block RAM, with no picture, no dirty tracking and no new kind of stale-screen bug, and
the emulator stays the exact reference. The OODOS font table fits it directly.

**Keep (b) on record, for a later step.** It is right about the scarce resource: it spends SDRAM capacity, which is
plentiful, and keeps block RAM flat however many fonts show. But its idle cost in SDRAM bandwidth is higher than
cells', because cells are the compressed form, and it adds draw-engine time and a dirty-tracking path that must never
miss a write; (c2) gets the same flat block RAM without those; what it buys is freedom in what a glyph may be. If text ever
goes past 8-pixel cells with 16 colours (proportional or wider glyphs, smooth fonts, effects per cell), the picture
is the right base, since the scan-out's cost stays fixed whatever the composer draws. Today's text doesn't need it.

## Questions for the owner

1. **Which option?** *Recommendation:* (a1) now, a shadow per text layer; (c2) if and when per-cell fonts are
   taken up; (b) kept on record for richer text later.
2. **If (b): 4 or 8 bits a pixel for the picture?** *Recommendation:* 4. It halves the idle fetches (20 against 40),
   the SDRAM capacity and the draw-engine time; its cost is redrawing blinking cells each 16 frames, which for a cursor is
   2 µs, and only a whole screen of blinking text risks changing a frame late.
3. **May a cell name a font?** That needs a third cell byte (4-byte cells, to keep the rows aligned) and a font
   table that the layer's TILE names: for instance CONFIG bit 3, unused by text layers today, meaning "4-byte cells:
   the character, the attribute, the font, a reserved 0", with TILE then naming a table of up to 256 font handles.
   It is an interface growth (design.md, backplane.inc, OODOS 2.x, the emulator). *Recommendation:* not now. No
   program asks for it (D-Flat and EDIT use one font), and mixed fonts are already possible by DRAWTEXT onto a
   bitmap layer. Decide it when a program needs it, with the layout above as the starting point.
4. **Does text 40 keep its doubling?** *Recommendation:* yes; it is part of the programs' interface (40 cells a
   row, HSCROLL in 320-pixel units) and stays. Under (b) the picture is stored 320 wide and doubled at scan-out,
   which halves its SDRAM capacity and bandwidth and keeps the pixels identical.
5. **The OODOS font table:** build it as a font a layer and DRAWTEXT's fonts, with no card change, when a program
   first wants a second font? *Recommendation:* yes; it is OODOS's to plan, and it fits every option.
6. **If (b): a second picture a text layer,** so a MAP or TILE latch shows the new text whole, at the latch or a
   frame later, never part-drawn? *Recommendation:* yes; it costs SDRAM capacity only, out of the design's 8 MB, and the card starts the
   recompose when the register is written.
7. **If (b): does composing go before the draw commands queued?** *Recommendation:* yes, between the engine's
   bursts, so a typed character never waits behind a program's COPY; its cost to the commands is a few µs a cell.
8. **If (b): how is the RTL judged against the emulator,** by the emulator modelling the composer's timing, or by
   frames compared once the composer is idle? *Recommendation:* frames once the composer is idle, with the latency
   measured and reported on its own; the owner to approve it as a change to the check.
9. **Decision 1 and the fetch hardware:** may (b)'s scan-out share the I4 or I8 bitmap layers' fetch logic, with the
   composer, the dirty tracking and blinking text's own? *Recommendation:* yes; the path from cells to pixels is
   text's own, and duplicating a fetcher buys nothing.

## Owner's answers

Given 2026-12-10.

1. **(c2), the row glyph cache,** in place of the 4 KB font shadow: not (a1) first. Its block RAM is about 6 KB in all
   (two row buffers a text layer, both layers text), the same however many fonts there are, against today's 4 KB for
   one; no SDRAM is added, every font staying in card memory as now; and it reads fewer SDRAM fetches a line than
   today's cells (about 6 against 10). The owner's words: an example of exactly the kind of design wanted, better in
   almost every practical way. (b) stays on record for richer text later, as the recommendation says.
2. Not asked: (b) is not built.
3. As recommended: not now. (c2) leaves room for per-cell fonts (about 1 KB more block RAM for a table of font
   bases); the layout above is the starting point when a program needs it.
4. As recommended: yes, text 40 keeps its doubling.
5. As recommended: yes. The OODOS font table is OODOS's to plan, and fits (c2).
6-9. Not asked: they are (b)'s.

What follows: the card's hardware description (hw/video-card-hw.md: the font shadow replaced by (c2)'s row buffers,
with its bandwidth and block RAM figures) is updated when the card's RTL is planned; the emulator needs no change, as
it already renders each text layer from its own MAP and TILE.

