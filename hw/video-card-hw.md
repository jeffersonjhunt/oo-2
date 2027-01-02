# OO-2 Video Card — the Hardware

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point.
>
> **Rewritten for the OO-2 by batch 4 of the spec (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-4s-dispositions-2026-12-02)).** What the card
> does is [design.md's Video](design.md#video); this file is how a card could do it. The OO-1's card it started
> from (2 MB of SRAM, then the SDRAM with the interleave; the 64 KB aperture with four slots; the port; the splash
> ROM in block RAM) is the OO-1's record: oo-1 v1.0.1 keeps it. Marks: **decided** where the owner decided (the
> answers of 2026-11-20 and 2026-11-27, carried, the kickoff and batch 2); **OO-2 (decided
> 2026-12-02, batch 4's dispositions)** where batch 4 chose; **proposed** where the OO-1's proposals for the board
> and the prototype stand, for the hardware work.

Nov 20, 2026, rewritten Dec 2, 2026 · @Jefferson

**Status: decided (batch 4's dispositions, 2026-12-02), but the board and the prototype, still proposed.** The spec says *what* the card does, not which part does it (the owner's rule for the sound card,
2026-11-21, and the kickoff's for the OO-2), and design.md's Video names no part. **The parts named here are the
OO-1's choices of 2026-11-20, carried as an example build, not as the spec:** the Lattice ECP5 LFE5U-25F on Muse
Lab's iCESugar-Pro module, its ISSI IS42S16160B SDRAM, the TI TFP410, the ADV7123, the TPD12S016, the Si5351A and the
74LVC16T245, 74LVC245 and 74LVC07A. Where the owner decided a part on 2026-11-20 (the video DAC, DVI with no audio,
the Si5351A fitted, the ECP5 family shared with the OO-AP, SDRAM for card memory) the decision is carried as a
decision about the example build, and the spec stays free of it. **Decided 2026-12-02 (batch 4's dispositions,
its 14):** that reading, and the LFE5U-45F planned for the OO-2's card ([below](#the-candidates)).

## Summary

| Topic | Example build | What changed for the OO-2 |
| --- | --- | --- |
| FPGA | Lattice ECP5 **LFE5U-25F-6BG256C**, on a Muse Lab **iCESugar-Pro** module (DDR2 SODIMM-200, 106 user I/O) | the protocol's front end, a draw engine and a soft processor added; the splash ROM gone |
| Card | The module in a socket on an **OO carrier**: the 98-contact edge, level shifters, clocks, DVI and VGA. A chip-down card with the same parts is the alternative | /TOPRAM an input; both polls on D9 |
| Toolchain | Yosys, nextpnr-ecp5 and Project Trellis, all open; Verilator checks the RTL against the emulator's golden frames | none |
| Card memory | **SDRAM** (decided, the owner, 2026-11-20): the module's IS42S16160B, 32 MB, 16 bits, at 100.7 MHz. Software sees **all 32 MB** (DP_MEMSIZE 512; the owner, 2026-12-21, oo-2 issue 39; the kickoff's 13d had 8 MB) | named by handles; the OO-1's frozen layout gone |
| CPU access | **The 512 KB aperture** at `$F00000`, one run of card memory from APBASE, through **a read cache in block RAM** (decided 2026-11-27) and **a combining write FIFO** | one built-in wait state on every read (batch 2); the four slots gone |
| Data | **The protocol's transfers** through DP_DATA, by DMA on channel 1, a word a cycle | the port (PADDR, PDATA, PSTEP) gone |
| Bandwidth | About 170 MB/s from the SDRAM: **about 335 fetches of 16 bytes a line** | the interleave's 227 gone |
| On-chip memory | the protocol's registers and rings (3 KB), the read cache, the shadows of the palette, the sprite table and the font, line buffers, the draw engine's buffers | the 32 KB splash ROM gone |
| Pixel clock | A **Si5351A**, fitted (decided, the owner, 2026-11-20), beside the 25.175 MHz oscillator | none |
| Outputs | **VGA** (DE-15) and **DVI over an HDMI connector**, both at 640×480 at 60 Hz | 800×600 too (oo-2 issue 17) |
| Digital transmitter | TI **TFP410** (DVI, video only; decided, the owner, 2026-11-20) | none |
| VGA DAC | The **ADV7123** (decided, the owner, 2026-11-20) | none |

## What the card has to do

These are the demands that size the parts, from design.md's Video and the bus.

- **Answer its registers and the protocol's within the I/O wait state** ([wait states](design.md#wait-states-and-the-read-budget)):
  the card's own 128 bytes, the protocol's `+$080-$0BF` and both rings, from block RAM.
- **Answer the aperture** (`$F00000-$F7FFFF`, /MEM low, /TOPRAM high): a read within its one built-in wait state on a
  cache hit, with /WAIT on a miss; a write posted, with /WAIT only while the write FIFO is full.
- **Serve DP_DATA by DMA:** answer a grant naming module 9 with a byte, or a word with WIDE, every bus cycle (about
  20.5 MB/s at most).
- **Answer both polls on D9** (batch 2: each card on D(ID), the interrupt poll and the DMA request poll alike),
  pulling that bit and no other.
- **Snoop in Apple IIe mode:** every write to banks `$00`-`$01` with /TOPRAM high, and every access to the display
  switches, at the IIe's 1.0205 MHz (978 ns a cycle: the easy case).
- **Scan out 640×480 at 60 Hz** (25.175 MHz): two layers, 64 sprites (32 a line, either size), the palette, read from
  card memory through the handles the registers latched; the Apple modes with NTSC artifact colour.
- **Play the boot splash** from a handle in card memory, with the running-sum blur and the zoom.
- **Run the protocol's commands and the draw commands** (fill, copy, blit, line, text, the rectangle transfers, and
  firmware 1.2's scaled-column list, SCOLS): a small processor for the protocol and a draw engine in logic beside it.
- **Take the pixel ports' writes** (firmware 1.2): a store to PORT or PORTMAP posted like an aperture write, the
  colormap looked up and the address stepped on the card ([design.md, "The pixel ports"](design.md#the-pixel-ports)).
- **Keep the front end answering through a firmware restart** ([below](#the-firmware-on-an-fpga)).

## Card memory: SDRAM

### The choice

**Decided (the owner, 2026-11-20): SDRAM,** which replaced a two-SRAM plan of the same day. The kickoff's 8 MB (13d)
fitted it with room to spare; since the owner's decision of 2026-12-21 (oo-2 issue 39, "just push it to 32mb") the
design uses the whole 32 MB part, the card's own needs included ([design.md, "Card memory and
surfaces"](design.md#card-memory-and-surfaces)). A chip-down card, or any other build, needs at least 32 MB.

| Kind | Example | For | Against | Verdict |
| --- | --- | --- | --- | --- |
| SDR SDRAM | IS42S16160B, W9825G6KH: 32 MB, 16 bits, TSOP-54 | on the iCESugar-Pro, off its edge pins; a few dollars; bursts suit scanout | row opens, CAS latency and refresh; random reads 60 ns or more | **Use** (decided 2026-11-20), with the read cache below |
| Async SRAM | IS61WV102416 / 204816, 10 ns, TSOP-48 | no refresh, fixed 20 ns access | $15–50 for 8 MB, and 58 FPGA pins for 32 bits | No: replaced 2026-11-20 |
| HyperRAM / OPI PSRAM | 8 MB, x8 DDR, BGA-24 | 12 pins, 333–400 MB/s streamed | latency like SDRAM's, BGA | No |
| FPGA block RAM | ECP5-25F: 126 KB | single-cycle, dual-ported | far too small for card memory | for the rings, the cache, the shadows and line buffers |

### The part (example build)

- **The module's SDRAM:** ISSI IS42S16160B, 4 banks × 8,192 rows × 512 columns × 16 bits, 32 MB, wired to the FPGA on
  the module, so it uses none of the edge pins.
- **Clock:** 100.7 MHz (640×480's pixel clock × 4, kept in every screen mode), CAS latency 2, bursts of 8 words.
  The module's speed grade and its routing are to check at 100 MHz on the bench ([the prototype](#the-prototype)); at
  50 MHz the bandwidth below halves, and two direct 640 layers would no longer fit.
- **Refresh:** 8,192 rows every 64 ms, one AUTO REFRESH every 7.8 µs, about four a scan line.
- **What software sees: 32 MB** (DP_MEMSIZE 512; 8 MB, DP_MEMSIZE 128, until oo-2 issue 39), named by handles. The card
  keeps a table from handle to place; a handle is one run of card memory (a surface's rows end to end at its pitch),
  which keeps the scan-out's and the draw engine's address arithmetic to one base and one pitch.
- **The card's own needs come out of the 32 MB** (design.md's rule): the Apple II modes' copy of banks `$00`-`$01`
  and their character set (about 140 KB), and whatever scan-out and the draw engine keep; MEM_INFO reports what is
  left. *Changed (the owner, 2026-12-21, oo-2 issue 39):* until then the chip's other 24 MB was spare, with no part of
  the design counting on it (the owner, 2026-12-10). The bandwidth is the same either way: more memory is more room,
  not more fetches.
- **No fixed layout:** the OO-1's frozen layout (OODOS's `$000000-$03FFFF`, Apple II mode's `$1C0000-$1FFFFF`) goes;
  the card places handles as it likes, and may move one between frames (design.md).

### The aperture: the read cache and the write FIFO

**Decided (the owner, 2026-11-27, for the OO-1's 8.18 MHz, carried):** the aperture is answered from a read cache in
block RAM that pulls /WAIT on a miss, with posted writes combined into bursts and no CPU window in the SDRAM's
schedule. **Decided (batch 2, 2026-12-02):** at 10.23 MHz every aperture read takes one built-in wait state, a hit
answered within it. **OO-2 (decided 2026-12-02, batch 4's dispositions):** the 512 KB run and APBASE. This was clock-8mhz.md's section
"the video card: the aperture cache and /WAIT", moved here by batch 4; the OO-1's interleave it replaced (the
Apple II's way of sharing DRAM by time, in step with PHI2) doesn't fit a 97.8 ns cycle, and is the OO-1's record.

**Why not read the SDRAM directly.** An SDRAM read on an idle bank takes about 60 ns from ACTIVE (ACTIVE, two clocks,
READ, two clocks of CAS latency, the capture); with a scanout burst or a refresh under way, 150-200 ns. The address
reaches the card about 54 ns into the cycle and is captured on its clock by about 60-70 ns, so even an idle bank's
data is at the CPU near 145 ns: past a zero-wait cycle (97.8 ns) and, with a burst in the way, past one wait state
too. So the card answers from block RAM, and goes to the SDRAM only on a miss.

- **The aperture's address.** Aperture offset *o* (A0-A18 of an address in `$F00000-$F7FFFF`) is card address
  APBASE × 64 KB + *o*: one adder on A16-A18, so a hit's path is the address, the adder, the cache's tag compare
  and its data. The card answers only with /MEM low and /TOPRAM high.
- **The read cache:** 32 lines of 16 bytes (512 bytes; one 8-word SDRAM burst a line), tagged by **card address**,
  not CPU address, so moving APBASE needs no flush. A hit is known in about one card clock after the address is
  captured (about 75 ns), and its data is on the bus well inside the read's two cycles (195.6 ns); CPU reads of card
  memory are mostly in order (a copy, a save-under, a scroll), so a line hits about 15 times in 16.
- **A miss pulls /WAIT** (the 74LVC07A already on the card). With the built-in wait state the bridge first samples
  /WAIT at about 167.7 ns (69.9 + 97.8), so the card has about 90 ns from knowing to pulling: easy. The arbiter gives
  a pending miss the next slot after the burst or refresh under way: about two cycles more in the worst case. The line
  is then in the cache, and the card lets /WAIT go.
- **Coherence.** Everything that writes card memory goes through the card: the aperture, DP_DATA's transfers, the
  draw engine, the protocol's MEM_ commands and the Apple mirror. Each write updates a cached line that holds its
  address (write-update), so a hit is never stale. A miss's fetch waits for the posted writes to that line to drain,
  or merges them, so a write and then a read of the same byte returns the write.
- **The write FIFO** (16-32 entries) **combines** writes in order into bursts, so a CPU's run of stores costs one
  burst every 8 words, not a row open each. A full FIFO holds /WAIT low as a level before the next cycle (batch 2's
  rule); with a CPU storing at most a word a cycle and the FIFO draining a burst every few cycles, that is rare.
- **No CPU window.** Scanout, refresh, the cache's fills, the FIFO, DP_DATA and the draw engine share the SDRAM
  through the arbiter, not in step with PHI2. The card samples PHI2 only to find a bus cycle's edges, so **it doesn't
  depend on the CPU's clock.**
- **Ordering** (design.md's rule): a doorbell write to DP_CMDHEAD is taken only after the FIFO's earlier aperture
  writes are applied, so a command never sees memory older than the host's last store.
- **Apple IIe mode:** the aperture is inert; the snoop's writes are posted into the same FIFO.
- **Costs:** about 512 bytes of block RAM and a few hundred LUTs for the cache and the combining FIFO.

**A zero-wait read** is not promised (design.md says what it would need). On this build the tag check lands about
70-75 ns into the cycle, past the bridge's /WAIT sample at 69.9 ns, so a miss could not be signalled in time without
the built-in wait state; a card that wanted it would need its tag compare made straight from the pins, outside the
100.7 MHz clock, and its data out in about 20 ns. That is design.md's question for a later card, not this build's.

### The bandwidth budget

Scanout renders line *n* + 1 into a line buffer while line *n* is shown, so each line's fetches have the whole line
period, 31.78 µs. With no CPU window the SDRAM gives about 170 MB/s, about 5.4 KB a line: **about 335 fetches of 16
bytes a line**. Refresh takes about 3; the CPU's and DMA's traffic, combined into bursts, a few tens at most (a word
DMA through DP_DATA at its fastest, 20.5 MB/s, is about 41 fetches a line). Small scattered fetches (a tile row, a
sprite row) cost a whole fetch, so the budget counts fetches, not bytes.

| What | Fetches a line | Note |
| --- | --- | --- |
| Text 80×30 | 10 | the cells; the font from its block RAM shadow |
| Tile, 8×8, 4 or 8 bpp | 47 | 41 tile rows and 6 bursts of map entries |
| Bitmap 256 or 512 | 16 | |
| Bitmap 256 with WIDE | 20 | 320 bytes a line (design.md's bitmap 256's WIDE) |
| Mono | 5 | |
| Bitmap 640 | 40 | a byte a pixel |
| Direct 640 | 80 | two bytes a pixel |
| 32 sprites, 16 px, 4 bpp | 32 | typical; the table from its shadow |
| 32 sprites, 64 px, 8 bpp | 128 | the worst case; full-resolution sprites fetch the same rows |

- **Fits:** two direct 640 layers (160 of about 300 left after refresh and the bus); direct 640, a tile layer and
  typical sprites (159); the worst-case sprites beside direct 640 and a tile layer (255); every Apple mode. This is
  the owner's assumption of 2026-11-20 for the real board (design.md), met on this build with room to spare.
- **The draw engine** gets what scanout leaves: about 40-280 fetches a line, by the layers shown. A full-screen
  FILL of an I8 640×480 surface (300 KB) takes about 2 ms with one layer shown; a COPY about twice that.

### Shadows in block RAM

Every write to card memory passes through the card, so it keeps exact copies of small, hot structures in block RAM:

- **The palette** (512 bytes, PAL's handle): reloaded when PAL latches at line 480; a write that lands in the
  handle's memory updates the shadow too, so a palette change shows from the next line, as design.md says, without
  32 fetches a line.
- **The sprite table** (512 bytes, SPRTAB's handle): the same.
- **The font** (4 KB, a text layer's TILE handle): the same, reloaded in the vertical blank.

Invisible to software; the emulator reads card memory directly.

## The protocol's front end

**OO-2 (decided 2026-12-02, batch 4's dispositions).** The card's block (`$F89000-$F89FFF`) is answered from block RAM by logic, never
by the processor: the card's own registers (`+$000-$07F`), the protocol's (`+$080-$0BF`), the command ring (`+$400`,
1 KB) and the event ring (`+$800`, 2 KB), with the rest reading `$FF`. The block RAM is dual-ported: the bus on one
port, the card's processor and draw engine on the other.

- **The doorbell.** A write of DP_CMDHEAD's high byte wakes the processor, which parses the records from the ring's
  RAM. It writes events into the event ring and moves DP_EVTHEAD; the front end raises DP_ISR's EVT and /IRQ.
- **DP_DATA** is a FIFO of a few hundred bytes each way between the bus and the SDRAM's arbiter, so a word a bus
  cycle in a transfer never waits on the SDRAM; it raises /DREQ while it has room (or data), as the protocol's
  demand transfers ask.
- **The card's own registers** are logic the scan-out reads directly (CTRL, the layers, the handles' latches); the
  processor turns a latched handle into an SDRAM base and pitch at each vertical blank.
- **The draw engine** is logic: FILL, COPY, BLIT, DRAWLINE and DRAWTEXT, and RECT_WRITE's and RECT_READ's strides
  through DP_DATA, at the SDRAM's bursts. The processor decodes each command and hands it the bases, pitches and
  clip rectangles.

<a id="the-firmware-on-an-fpga"></a>

### The firmware on an FPGA

The protocol's firmware ([design.md](design.md#firmware)) is, on this card, two parts: **the FPGA's configuration**
(the bitstream: the front end, the scan-out, the SDRAM's controller, the draw engine) and **the program** of a small
processor inside it (a RISC-V-class soft core, about 1.5-3 k LUT4 with its 32-64 KB of program and data in block RAM
or the SDRAM's own part). Both are in each of the two images in the card's flash, under one `OOFW` header.

**The problem.** The protocol asks that the front end keep answering while the firmware restarts (DP_STATUS's READY
clear, the rings still readable, never a hung bus). An ECP5's reconfiguration takes its pins away for about 50-100
ms: during it the card's address decode, its /WAIT and its poll bits are gone, and a cycle to the aperture or the
block would read the bus's pull-ups or, worse, find /WAIT floating.

**OO-2 (decided 2026-12-02, batch 4's dispositions): FWRESTART restarts the program, not the bitstream.** The program reloads from the
image in flash into the soft core's memory and starts again, with the bitstream and its front end running throughout
(READY clear until the program is up). A new bitstream is loaded only at power-on, by the FPGA's own configuration
from the flash (which image, by the protocol's on-trial and fallback rule, chosen by a small loader at the start of
the flash, as the ECP5's multi-boot allows). So an update of the bitstream takes effect at the next power cycle; FW_COMMIT
says so (its FWRESULT notes "power cycle needed"), and the program alone can be updated with a restart. The other way,
a small CPLD in front (the address decode, /WAIT held high, the polls answered "not me", every read `$FF`) while the
FPGA reconfigures, costs a part and its pins, and was batch 4's open point 15's alternative, not taken.

## The FPGA (example build)

### The requirements

- **I/O on the module's edge (106):**

  | Group | Pins |
  | --- | --- |
  | Backplane, through the shifters: A0–A23, D0–D15, PS0–PS3, RWB, /OE, /WORD, /MEM, /TOPRAM, PHI2, /RESET, /IACK, /DMA, AMODE, TC | 55 |
  | Open-drain outputs: /IRQ, /DREQ, /WAIT, the D9 poll bit | 4 |
  | Data transceiver direction and enable | 4 |
  | Pixel bus: 24 bits, DE, HSYNC, VSYNC, pixel clock | 28 |
  | I²C (Si5351A) | 2 |
  | Clock inputs: the 25.175 MHz oscillator, the Si5351A's CLK0 | 2 |
  | LEDs | 2 |
  | **Total** | **97, leaving 9** |

  The SDRAM, the configuration flash and the USB debugger are on the module, off the edge pins.
- **Block RAM:** the rings and the protocol's registers 3.1 KB; the read cache 0.5 KB; the font shadow 4 KB; the
  palette and sprite shadows 1 KB; line buffers and the sprite line buffer about 4 KB; DP_DATA's and the write
  FIFO's buffers about 1 KB; the draw engine's buffers about 2 KB; the soft core's program and data 32-64 KB:
  **about 48-80 KB** of 126. The splash's image is in card memory now, not block RAM.
- **Logic (an estimate):** the OO-1's estimate of 9-13 k LUT4 for the renderer, the Apple modes, the splash and the
  SDRAM controller, less the interleave and the port, plus the front end (about 1 k), the soft core (1.5-3 k) and the
  draw engine (2-4 k): **about 14-20 k LUT4** of 24 k. Tight; the LFE5U-45F (44 k) is the same package and pins.
- **Speed:** 100.7 MHz for the memory side, the pixel pipeline and the soft core; 25.175 MHz for pixels.

### The candidates

| Part | LUT4 | Block RAM | Package, user I/O | Tools | Fit |
| --- | --- | --- | --- | --- | --- |
| iCE40UP5K (VERA's) | 5.3 k | 15 KB + 128 KB SPRAM | SG48, 39 | Open | too few pins for external memory |
| iCE40HX8K | 7.7 k | 16 KB | TQ144, about 107 | Open | too little block RAM and logic |
| **ECP5 LFE5U-25F** | 24 k | 126 KB | caBGA-256, 197 (106 on the module's edge) | **Open (Trellis)** | the OO-1's choice; tight with the soft core |
| ECP5 LFE5U-45F | 44 k | 243 KB | caBGA-256, 197 | Open | **the headroom the OO-2 card likely wants**; pin-compatible |
| Gowin GW2A-18 | 20.7 k | 104 KB | EQ144 (QFP) or PG256 | Gowin EDA; Apicula for the PG256 | the best non-BGA choice |
| Xilinx Spartan-7 XC7S25 | 14.6 k LUT6 | about 200 KB | BGA only | Vivado | strong, but a closed toolchain |

**Why the ECP5** (the OO-1's reason, carried): plenty of pins, block RAM and speed, with a mature open toolchain that
runs in the container that builds the emulator. **BGA (decided, the owner, 2026-11-20): acceptable.** **The OO-AP
(decided, the owner, 2026-11-20): the same family.** **The 45F for the OO-2's card (decided 2026-12-02,
batch 4's dispositions, its 14):** the logic estimate above leaves the 25F tight, and the 45F has the same package
and pins, so the module's 25F serves the prototype and the card plans on the 45F.

### The RTL and the emulator

The emulator's `VideoCard` is the reference, and the OO-1's `test_video` compares it with `splashgen.py` pixel for
pixel. The RTL is held to the same: a Verilator build of the FPGA design, driven by bus-cycle traces recorded from
the emulator, with an SDRAM model in the testbench, must give the same frames. The draw commands are checked the same
way, by the CRCs of the surfaces they draw. The RTL also gives the emulator the aperture's real miss pattern
([clock-8mhz.md's question 3](clock-8mhz.md#open-questions)).

## The bus interface (5 V)

The bus is 5 V only (design.md's Backplane Signals); the FPGA's banks are 3.3 V.

| Lines | Direction | Part (example build) |
| --- | --- | --- |
| D0–D15 | Both | 1 × 74LVC16T245, dual supply, a direction pin each byte lane, enabled only for the card's own read cycles |
| A0–A23, PS0–PS3, RWB, /OE, /WORD, /MEM, /TOPRAM, PHI2, /RESET, /IACK, /DMA, AMODE, TC | In | 74LVC245 at 3.3 V (5 V-tolerant inputs): 39 lines, 5 parts (or 3 × 74LVC16245) |
| /IRQ, /DREQ, /WAIT | Out, open drain | 74LVC07A |
| D9 (both polls) | Out, open drain | a fourth gate of the 74LVC07A, wired to the bus line beside the transceivers |

- **The polls need their own driver.** In a poll other cards pull other bits of the same lanes, so the data
  transceivers stay off and only the open-drain gate on D9 pulls. On the OO-1 the interrupt poll was D1 (ID mod 8);
  batch 2 put both polls on D(ID).
- **/TOPRAM** is new: the aperture answers only while it is high, so a DMA cycle meant for the RAM under the top
  megabyte never reaches the card.
- **Through a stretched cycle** (a read's built-in wait state, a miss's /WAIT) the transceivers stay enabled from the
  first PHI2 rise to the final fall.
- **Sampling.** The FPGA samples PHI2 and the bus on its 100.7 MHz clock, about 10 samples a 10.23 MHz cycle; PHI2's
  edges find a cycle's start and end. The OO-1's turbo note is gone: the card doesn't depend on the CPU's clock.

## Display outputs

**Carried (the owner's answers of 2026-11-20).** One timing, 640×480 at 60 Hz (25.175 MHz, 800 × 525), on two
outputs from one 24-bit pixel bus. *Decided (the owner, 2026-12-17, oo-2 issue 17):* the card lists its own modes
and a program chooses one; this card's list adds 800×600 at 60 Hz (40 MHz), from the Si5351A, with the SDRAM kept at
100.7 MHz from the oscillator. [design.md's screen modes](design.md#screen-modes) has the list, each mode's entry and
its bandwidth; 640×480 stays the default.

```
              ┌──────────── 24-bit RGB, DE, HSYNC, VSYNC, pixel clock ───────────┐
  ECP5 ──────▶│                                                                   │
  pipeline    ├──▶ TFP410 (DVI) ──▶ TPD12S016 (ESD, DDC, HPD) ──▶ HDMI connector  │
              └──▶ ADV7123 (triple 10-bit DAC) ──▶ 75 Ω ──▶ DE-15 VGA, H/VSYNC    │
```

- **One pixel bus.** 12-bit colour expanded to 24 bits (each 4-bit value *n* becomes *n* × 17), driving both chips;
  a later 24-bit mode needs no new board.
- **VGA: a video DAC** (decided 2026-11-20), the ADV7123, its top 8 bits a channel driven.
- **DVI** through the TFP410, with no audio (decided 2026-11-20): plain RGB over an HDMI connector, which every HDMI
  display takes at 640×480. Calling a sold product "HDMI" needs the adopter agreement; a one-off machine doesn't.
- **The connector side:** a TPD12S016 protects the lines, shifts DDC and HPD and supplies the display's 5 V.
- **Apple II mode** is the same on both outputs: 560×384 centred.

| Standard | Timing | Pixel clock | On the OO-2 |
| --- | --- | --- | --- |
| VGA, 640×480 at 60 Hz | 800 × 525 | 25.175 MHz | **Yes: the default** |
| VESA, 800×600 at 60 Hz | 1,056 × 628 | 40 MHz | **Yes:** the list's second ([screen modes](design.md#screen-modes)) |
| XGA, 1024×768 at 60 Hz | 1,344 × 806 | 65 MHz | No: the parked LVGL GPU's mode ([future/gpu-lvgl.md](https://github.com/jeffersonjhunt/oo-2/blob/1ff07e24eccccff6f6ce8c5efac0ea2f8c895bbf/hw/future/gpu-lvgl.md)) |
| 720p, 1080p | | 74.25, 148.5 MHz | No |
| DVI-D | TMDS | as above | **Yes** |
| HDMI with audio | DVI plus data islands | as above | No (decided 2026-11-20) |

## Headroom

**Proposed, owner to confirm.** What a later bitstream could do on the same parts.

| Part | Its limit | What that reaches |
| --- | --- | --- |
| TFP410 | 165 MHz pixel clock | 1080p and 1920×1200 at 60 Hz (reduced blanking) |
| ADV7123 | 330 MHz | never the limit |
| ECP5-25F | about 150 MHz in a pixel pipeline; no SERDES | 1080p with a 2-pixel pipeline |
| SDRAM, 16 bits | about 170 MB/s | **the first limit:** 8-bit layers to 1280×1024, 16-bit to 720p |
| SDRAM, size | 32 MB fitted, all of it the design's (oo-2 issue 39) | double-buffered 1080p at 16 bits |
| The bus | about 10.2 MB/s by DMA, 20.5 with words | the CPU can't fill a large screen: higher resolutions need the card to draw for itself |

- **More bandwidth, later:** a chip-down card with two SDRAMs on 32 bits (about 300 MB/s or more).
- **4K:** out of reach: a new card.
- **The timing-mode registers** are SCREEN, the list's MODES, MODESEL and MODEINFO, at `$46-$6F`, with the feature
  bit MODES (oo-2 issue 17, decided 2026-12-17, [design.md](design.md#screen-modes)). A later bitstream's mode is an
  entry more in the list, with its own figures, and software finds it with nothing new.
- **The Si5351A,** fitted, and the TFP410 wired for 24 bits, so higher timings need only a bitstream.

## Discrete chips instead of the FPGA

**Not as a replacement** (carried): the arbiter at 100 MHz, two layers of eight types, 64 sprites with priority and
collisions, the palette, the Apple modes, the splash's blur, the protocol and now the draw engine are custom-chip
work. A cut-down card with 80×30 text and 640×480 mono in two or three 5 V ATF1508 CPLDs, an SRAM and a font would
run OODOS's console, but not the protocol, which needs a processor: it would be a stream project, not the card.

## The board

**Proposed (2026-11-20, carried): an iCESugar-Pro module on an OO carrier.** The module brings the FPGA, the SDRAM,
its 25 MHz oscillator, the 32 MB configuration flash (which holds the protocol's two images as well as the bitstream)
and a USB debugger (iCELink). The carrier brings everything else:

- **Form:** the 98-contact keyed card edge; a DDR2 SODIMM-200 socket for the module; the DE-15 and HDMI connectors on
  the bracket.
- **Bus side:** the 74LVC16T245, five 74LVC245s and the 74LVC07A.
- **Video:** the TFP410, the TPD12S016 and the ADV7123.
- **Power from the bus's 5 V:** a 3.3 V buck for the carrier, the module's own regulators for its core. About
  1.5-2 W.
- **Clock:** a 25.175 MHz oscillator into a clock-capable edge pin; the PLL makes 100.7 MHz from it.
- **The Si5351A (decided 2026-11-20: fitted):** the Si5351A-B-GT with its own 25 MHz crystal, on the FPGA's I²C pins,
  its outputs off until a later bitstream writes it.
- **Updating the firmware:** the protocol's FW_BEGIN and FW_COMMIT, from the OO-2 ([above](#the-firmware-on-an-fpga));
  the module's USB for bring-up and recovery when both images are bad.

**The alternative: a chip-down card** (the LFE5U-25F or 45F, one or two SDRAMs, a 64 Mbit SPI flash, a JTAG header,
the ECP5's supplies, on a 4-layer board), if the module becomes hard to buy or the card wants 32-bit SDRAM. The RTL
is the same.

**Parts cost, an estimate (single quantity, Nov 2026):** about $95-100, plus a 4-layer carrier board (the OO-1's
estimate; the OO-2's changes add no parts).

## The prototype

**Proposed (2026-11-20, carried), its phases updated for the OO-2.** **Design files: [video/](video/README.md):** the
carrier's KiCad project (a netlist, to arrange by hand), the direct board's skeleton, the module's pin map and the
carrier's LPF. They are the OO-1's carrier: **/TOPRAM** needs an edge pin and a 74LVC245 input (one of the 9 spares),
and the D1 poll gate goes (batch 4: to do when the files are next generated).

**Checked in the module's schematic (Muse Lab v1.3, 2026-11-20):** every bank's VCCIO is 3.3 V; the edge has
dedicated clock inputs (SODIMM pins 51 and 118); the module's 5 V comes in on pins 2-12 and is fed through a
Schottky diode; the serial port and the SDRAM are off the edge; bank 8's five edge pins are configuration pins, so
spares; two of the schematic's net labels are misnamed, and the pin map uses the balls. **Still to check:** the
SDRAM's speed grade, for 100 MHz; the SODIMM socket's part and footprint.

| Phase | What runs | Hardware |
| --- | --- | --- |
| P1 | The timing generator and the SDRAM controller at 100.7 MHz, with layers and sprites drawn from SDRAM; a test pattern on both outputs | the module on Muse Lab's breakout, with a DVI PMOD and a 12-bit VGA PMOD |
| P2 | The real outputs and clocks | the OO carrier, not yet in a backplane |
| P3 | The registers, the protocol's front end and soft core, the aperture's cache and the draw engine, driven from the emulator over the iCELink's serial port; frames compared with the golden frames | the OO carrier on the bench |
| P4 | The OO-2 bus itself, through the level shifters | the OO carrier in the backplane: the card |

P1 settles the SDRAM question: if the module's SDRAM won't run at 100 MHz, the bandwidth budget is revisited before
the carrier is laid out.

**Parts to order:** the OO-1's list (2026-11-20) stands: the module with its breakout and a spare, the PMODs, the
Si5351A breakout, two each of the ADV7123, TFP410, TPD12S016, Si5351A, oscillator, SODIMM socket and connectors, two
sets of bus parts and five carrier boards: **about $280-340.**

## The owner's answers (2026-11-20), carried

1. **BGA:** acceptable.
2. **Memory:** the SRAM plans, replaced by 9.
3. **Digital output:** no audio; DVI through the TFP410.
4. **VGA:** a video DAC (the ADV7123).
5. **OO-AP:** the same FPGA family.
6. **Upscaler:** not needed; dropped.
7. **The Si5351A:** fitted.
8. **The prototype:** on the iCESugar-Pro module (the owner's find).
9. **Card memory: SDRAM,** the module's 32 MB. Its interleave was replaced by the read cache (2026-11-27), and
   its zero-wait reads by batch 2's one wait state (2026-12-02).

## Open questions

1. **The card's form:** the module on the OO carrier as the card itself (proposed), or the carrier only for the
   prototype and a chip-down card after?
2. **What software sees:** closed by the kickoff's 13d: 8 MB, DP_MEMSIZE 128; since the owner's decision of
   2026-12-21 (oo-2 issue 39), 32 MB, DP_MEMSIZE 512.
3. **The front end through a reconfiguration:** closed by batch 4's 15 (decided 2026-12-02): FWRESTART restarts only
   the soft core, and a new bitstream loads at power-on.
4. **The part's size:** closed by batch 4's 14 (decided 2026-12-02): the pin-compatible 45F for the OO-2's card.
