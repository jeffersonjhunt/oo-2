# The diagnostics: the OO-2's plan #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point.
>
> **Rewritten by the OO-2's spec, batch 5 (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02)):** this file is now the OO-2's plan for its diagnostics, per stage and per card, at the
> level of what each stage checks, not of code. The OO-1's record (its plans 1 and 2, the questions and answers, D1-D3
> as built, DIAG.COM, SYSINFO's first build, the notes for BIOS 0.20-0.24) is deleted here: oo-1 v1.0.1 keeps it
> ([its diag.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/diag.md)). The registers batch 2 removed
> (the OO-1's bridge and DMA IDs, its windows and their bits) are no longer named. The plan was batch 5's 24th open
> point, decided as recommended; a **proposed** mark is left only where the ROM work, batch 4's cards, batch 6 or
> OODOS 2.x still owns a detail, and names it ([What is left](#what-is-left)).

## What carries from the OO-1 ##

**OO-2 (decided 2026-12-02, batch 1's 3 and batch 2's 11):** the diagnostics are in the ROM, in flash pages 6 and 7,
and run from the ROM's slots. **Carried, as the OO-1's owner decided them (2026-11-13 and 2026-11-14), and decided
for the OO-2 (2026-12-02, batch 5's dispositions):**

- **All of them in the ROM,** dead-test style: a core that runs with no working RAM assumed, then every memory test
  over all of RAM, then every card. The ROM owns the machine while they run, so nothing is OODOS's and nothing is
  kept: the machine boots again afterwards.
- **Entered three ways,** each confirmed before anything is written: the Console card's switch 19 up at a hard reset,
  confirmed by CONT or `Y` within 5 s; the monitor's command, with its `Y` prompt; and OODOS 2.x's `DIAG` at `A>`,
  which confirms and drops into the ROM and never comes back. Switch 16 asks for the interactive tests, 17 for the
  loop, 18 for the full run; from `A>` the same as options.
- **The rules:** the ROM never writes the SD card (its tests read only); a card that isn't there makes its stage say
  `SKIP` and the run goes on; each card is found by its ID byte, read twice and agreeing (the OO-1's CC5), and a
  protocol card by DP_MAGIC as well ([design.md, identification and discovery](design.md#identification-and-discovery)).
- **The memory tests' algorithms:** walking 1s and 0s, the address tags, address in address, March C− with its
  backgrounds, and a DMA fill checked by the CPU.
- **The output:** a fixed form on the screen, a line a stage, and the same stage lines with a line a test (name, dots,
  `PASS`, `FAIL`, `SKIP` with its reason, `INFO`) on COM1 at 19,200 baud, so a terminal has the whole report; with no
  video card, serial only; with no Console card, no lights.
- **The lights** (the Console card's DISPLAY, with CTRL's SHOW): `$A5` the prompt waiting; `$00`-`$0F` stage n
  running; `$FF` steady, all passed; `$C0` + n steady, n stages failed; `$80` + n, then the failing address's bytes
  and the bits wrong, 0.5 s each, round again: stage n failed so the core can't go on.
- **The end:** with no loop, the core waits for a key (the serial line, the USB keyboard, or CONT or EXAM on the
  panel), puts back what it changed to the values /RESET leaves, and boots (CONT, RETURN, any key) or enters the
  monitor (EXAM, Esc).

**Not this plan's:** SYSINFO and the `DIAG` launcher run under OODOS, so they are OODOS 2.x's; this plan names only the
ROM's side of the hand-off.

## Where they run ##

**OO-2 (decided 2026-12-02, batch 5's dispositions; the ROM work owns the code and may move details).**

- **Pages 6 and 7** of the flash, 128 KB (the OO-1's had 48 KB in three 16 KB blocks), with the BIOS's fixed page 0
  holding only the entry, the switch check and the hand-off.
- **In two slots at once:** the entry puts page 6 in slot 1 and page 7 in slot 2 (`ROM_SLOT1`, `ROM_SLOT2`) and jumps
  into page 6. Code in a slot never switches its own slot out (batch 1's rule), and with both pages in sight, a call
  from one to the other is a plain long call: the OO-1's gate, which switched a window under itself, isn't needed.
  **Slot 0 is the stages' own,** for reading the flash page by page.
- **Stages 0-2 need no RAM:** native mode with no stack and no direct-page variables, written as macros, as the OO-1's
  were. Until stage 2 the boot shadow stays on, so bank 0's reads, the vectors among them, come from the fixed page:
  an NMI (the Break key, the Console card's breakpoint) is caught by the ROM even before any RAM is proven.
- **Interrupts stay off** (the I flag) for the whole run but stage 7's own test of one vectored IRQ, so every
  measurement polls.
- **What the core never does:** write MODE's APPLE (only a hard reset undoes it), touch the Disk II's switches (they
  move its stepper and motor), write the SD card, set ROMCTL's FLWE (no stray write ever starts a flash command), or
  switch slot 1 or 2 while it runs from them.

## Stages and order ##

**OO-2 (decided 2026-12-02, batch 5's dispositions; the ROM work owns the code and may move details).** Each stage needs only what the ones before it proved.

| Stage | Page | What it checks | Needs | No RAM? |
|---|---|---|---|---|
| 0 | 6 | **Quiet:** SEI, native mode; every DMA channel aborted, STATUS cleared, CONTROL `$70`; every register card's IEN 0; each protocol card's DP_IEN 0 and its CTRL's RESET; the VIA's IER off; TBCTL's MSIE and MIRCTL 0; on the dual-816 card, CPU 1 held in reset (CPUCTL 0, BIOS 0.16: `BIOS_DIAG` may come from a system that left it running). The lights on (DISPLAY `$00`), COM1 at 19,200 | the CPU, the bridge, the flash | yes |
| 1 | 6 | **The flash:** each programmed page's sum (pages 0-11, 768 KB) against the table in page 7, read through slot 0 page by page; ROMPG0 written and read back; the slots seen to show the pages named | stage 0 | yes |
| 2 | 6 | **Bank 0:** BOOTCTL's SHADOW written 0 and read back 0 (a 1 then ignored); a direct page and stack candidate (`$0000-$01FF`, else the next 512 bytes that pass), and the system area (`BANK0_SYS`), by walking bits and a march; the vectors and the IRQ table copied in and read back | stage 1 | yes |
| 3 | 6 | **The CPU and the data lines:** a W65C816S (XBA, 16-bit registers, emulation and native mode); the bank-byte latch (a long write and read in banks `$00`, `$01`, `$7F` and `$EF`, each seen apart); D0-D7 by walking bits at the first word of each of the RAM card's eight parts (A21-A23) | stage 2 | |
| 4 | 6 | **The address lines:** a tag at each power-of-two address up to `$EFFFFF`, then all read back, so a stuck or shorted line among A0-A23 is named, and a part that doesn't answer is named once ("RAM PART 3, `$600000-$7FFFFF`: NOT ANSWERING") | stage 3 | |
| 5 | 6 | **Address in address** over the 15 MB the CPU sees, by 16-bit accesses | stage 4 | |
| 6 | 6 | **The march:** background `$00` over the first part (2 MB) in a quick run; all 15 MB, four backgrounds, in a full one | stage 5 | |
| 7 | 7 | **The north bridge and the clock;** on revision 7, the multiplier and divider ([below](#the-north-bridge-and-the-clock)) | stage 6 | |
| 8 | 7 | **DMA,** every channel driven directly; the RAM under the top megabyte ([below](#dma)) | stage 6 | |
| 9 | 7 | **Video,** by the protocol ([below](#the-protocol-cards)) | stages 7, 8 | |
| 10 | 7 | **Sound,** by the protocol | stages 7, 8 | |
| 11 | 7 | **The OO-AP,** by the protocol and its scalar registers | stages 7, 8 | |
| 12 | 7 | **Storage, read only:** the SD card; the Disk II by its ID alone | stages 7, 8 | |
| 13 | 7 | **USB, serial and the panel** | stage 7 | |
| 14 | 7 | **The interactive tests** (switch 16, or `DIAG [ASK]`): `SKIP` otherwise | stages 9, 10, 13 | |
| 15 | 7 | **The summary;** the loop (from stage 3), or the end | | |

An Ethernet card, when it is designed, takes a stage of its own after the OO-AP's: the protocol cards' common checks
and its class's loopback.

### The memory, and its time ###

- **All of the CPU's RAM:** `$000000-$EFFFFF`, 15 MB, the eight parts of the RAM card; **the RAM under the top
  megabyte,** the last 1 MB, by DMA in stage 8. Nothing in RAM is kept.
- **Estimates at 10.23 MHz,** counted from the instructions, with 16-bit accesses where they help:

  | What | Size | Cycles a byte | Time |
  |---|---|---|---|
  | the flash's sums (stage 1) | 768 KB | about 8 | 0.6 s |
  | address in address (stage 5) | 15 MB | about 10 | 15 s |
  | the march, one background (stage 6) | 2 MB, quick | about 30 | 6 s |
  | the march, four backgrounds (stage 6) | 15 MB, full | about 30 each | 3 min |
  | the RAM under the top megabyte (stage 8), by DMA and the CPU's check | 1 MB | about 6 | 0.6 s |

  So a quick run is about 40 s (the clock's measurement adds 3 s; the video and sound cards' own tests a few more),
  a full run about 4 minutes. The emulator measures them when the ROM is built.

### The north bridge and the clock ###

Stage 7, the bridge at `NB` (`$F8D000`):

| Test | What it checks |
|---|---|
| NB1 | the ID byte `$D5`, the dual-816 card's `$D6` (BIOS 0.16), or `$D7`, revision 7 with the multiplier and divider (BIOS 0.17); STATUS's revision the ID's, 5, 6 or 7 |
| NB2 | IVBASE, ROMPG0 written and read back, then put back; ROMCTL reads 0 |
| NB3 | the interrupt poll: with every card quiet, IRQL and IRQH all 1 and IRQWHO's NONE; then channel 3's terminal count with its IEN pulls IRQH's bit 0, IRQWHO reads 8, and one vectored IRQ is taken (the I flag cleared for it alone) at IVBASE + 32; clearing STATUS lets the line go |
| NB4 | **retired, BIOS 0.6** (EMUCTL removed, the owner, 2026-12-04): its number is left unused, so NB5-NB8 keep their names in the reports, the fault table and the emulator's tests |
| NB5 | the real-time clock: BUSY clears within 1 ms; SEC steps by one a second; LOST clear (a warning: set the time) |
| NB6 | the timebase: MS0-MS3 count about 1,000 a DS3231 second; TBSUB stays within 0-10,227; MSF sets once a tick; the mirror (MIRCTL) writes MS0-MS3 to RAM by channel 7 |
| NB7 | the clock: the native cycles between two changes of SEC, counted by the timebase, against `HZ` within 0.1% |
| NB8 | the random source: RNGST's CHIP and LOCKED; a draw of 32 bytes, not all alike, RNGCNT counting them out |
| NB9 | **CPU 1, on the dual-816 card** (BIOS 0.16; revision 5: SKIP): its program copied into bank 0, START1 set, then RUN1; SEEN within 2 ms, or `CPU 1 NOT FITTED` (SKIP: an empty socket and the emulator's switch off look the same), RUN1 cleared and the run going on; then its count seen to move by the timebase's next millisecond (within 1 ms), an IPI it polls for and acknowledges, and both CPUs adding 1 to one word 2,000 times each, each addition three instructions inside LOCK0, the sum both CPUs' (CPU 0's waits for the lock and for CPU 1's end each bounded at 1 s: a FAIL, never a hang); CPU 1 held in reset again at the end |
| NB10 | **the multiplier and divider, on revision 7** (BIOS 0.17; revisions 5 and 6: SKIP; [design.md](design.md#revision-7-the-multiplier-and-divider)): 15 cases, each with interrupts off, MDCTL, A's 16 bytes and B's written (its bytes past the width first, then its low bytes, the high byte at the width last, which starts it), then all 16 result bytes (`$F8D120-$F8D12F`) and MDST read back against the case's, worked out apart from the ROM. In order: multiplies at 64 bits (one all ones by all ones, for the carries), 32 and 16; then at 64, 32 and 16 bits a quotient overflow (all ones and 0, OVF) each followed by an ordinary divide wanting MDST 0, so OVF must clear; a divide by zero at 16 bits (the quotient all ones, the remainder A's low bytes, DZ) followed by a multiply wanting MDST 0; divides by zero at 32 and 64; and last a 16-bit divide after whose start B's other bytes (`$F8D110` and `$F8D112-$F8D117`) are written again with other values, the results and MDST wanted unchanged, so only the high byte at the width starts an operation. A's and B's bytes past the width are not 0 and are ignored, and the result's bytes past the width read 0 after a wider case. A failure names the case, the byte, what it read and what it should have. Then each CPU's own copy, if CPU 1 is fitted (SEEN within 2 ms, as NB9; not fitted, the test says `CPU 1 NOT FITTED: ITS COPY NOT TRIED` and passes on CPU 0's cases): CPU 0 multiplies at 32 bits in its copy, CPU 1 at 32 bits in its own and puts the product in RAM (its end bounded at 1 s), and CPU 1's product is right while CPU 0's product and operand A, read again after it, are still CPU 0's; CPU 1 held in reset again |

NB5 to NB7 share their changes of SEC, about 3 s in all. How the core's polling of SEC meets the bridge's own I²C
reads on real hardware is still the OO-1's unknown.

### DMA ###

Stage 8, the controller at `DMA` (`$F88000`), every channel the core's:

| Test | What it checks |
|---|---|
| D1 | the ID byte `$84`, or the dual-816 card's `$85` (BIOS 0.16); each channel's ADDR (24 bits), ASPACE, COUNT, MODE, DEST, DSPACE and CARD written with two patterns and read back; CONTROL's BURST |
| D2 | channel 3, memory to memory with HOLD: a fill of a tested part checked by the CPU |
| D3 | a copy up, and down with DEC; a WIDE copy of one parity, which checks D8-D15 (the CPU's byte cycles never do) |
| D4 | a copy from a flash page (ASPACE's FLASH) against the CPU's read of it through slot 0 |
| D5 | **the RAM under the top megabyte:** filled by DMA with DSPACE's RAM bit, copied back into tested RAM, checked by the CPU; and seen not to touch the aperture or the CPU's view at the same addresses |
| D6 | STATUS's terminal count; IEN's line (NB3's); ABORT part way through a copy, COUNT reading what was left |
| D7 | a 64 KB WIDE copy timed by the timebase: about 6.4 ms |

**On the dual-816 card** (DMA revision 5, BIOS 0.16), copies run alongside the CPU rather than stopping it
([design.md](design.md#revision-5-alongside-the-cpus)). Every test here already waits for the terminal count before
it reads a copy's result, so none assumed the CPU was stopped: D6's ABORT still lands part way, the copy running on
beside the CPU, and D7's time is the same, a word transfer still two cycles.

### The protocol cards ###

Stages 9-11, and Ethernet's later: one routine for every card that takes the device protocol, then each card's own.

| Test | What it checks |
|---|---|
| P1 | the ID byte; DP_MAGIC "DP"; DP_VERSION 1 or more; DP_CLASS the one the ID byte's module should have; DP_VENDOR |
| P2 | READY within 1 s of the reset; the firmware's slots shown (`INFO`), FELLBACK a warning |
| P3 | IDENTIFY's reply agreeing with the registers (the vendor, the device, the class, MEMSIZE, the features) |
| P4 | MEM_INFO; a handle allocated, 4 KB of a pattern written by MEM_WRITE on the card's channel (by DMA, WIDE where DP_FEATURES says), CHECKSUM's CRC-32 against the host's, read back by MEM_READ where READ is set and compared, freed |
| P5 | SELFTEST, where the card has it: each part it names that fails |
| P6 | the event path: with DP_IEN's EVT on, a NOP's REPLY pulls the card's line (its poll bit 0, IRQWHO its ID); read, the line lets go |
| P7 | FREEALL and CTRL's RESET at the end, so the boot finds the card as a power-on leaves it |

**Video and sound** (stages 9 and 10) add their class's tests, on [design.md's Video](design.md#video) and
[Sound](design.md#sound):

- **Video** (ID byte `$93`, DP_DEVICE `$0093`): SELFTEST with `VIDEO_T_MEMORY`, `VIDEO_T_LINES` and `VIDEO_T_DRAW`;
  the aperture, a surface given by MEM_HOST, written and read through `VIDEO_APERTURE` and checked by CHECKSUM;
  `VIDEO_STATUS`'s VBLANK and `VIDEO_LINE` timed against the timebase for the frame and line rates; and the
  interactive test card.
- **Sound** (ID byte `$A3`, DP_DEVICE `$00A3`): SELFTEST with `SOUND_T_STORE`, `SOUND_T_WAVE`, `SOUND_T_SIDS` and
  `SOUND_T_CODEC`; a short stream's rate; and the interactive tones.

**Proposed, for the ROM work:** the order of these tests and their limits; the OO-1's V1-V8 and S1-S10 are their
starting point. Video's were built at R2b and sound's at BIOS 0.4 ([below](#as-built-bios-04-stage-10)).

**The OO-AP** (stage 11) adds: a scalar FADD and FMUL on known MBF32 and MBF64 values, read back through OPBUF;
division by zero setting ERRCODE's DZ; FTOA through TEXT; a JOB (VADD over 1,000 elements in two handles), its REPLY
and the result read back by MEM_READ and compared.

### Storage, USB, serial and the panel ###

| Test | Stage | What it checks |
|---|---|---|
| SD1 | 12 | the ID byte `$72`; STATUS's PRESENT and READY |
| SD2 | 12 | IDENTIFY: the type 1-3, the size not 0, the FAT flag, the word port's flag |
| SD3 | 12 | LBA 0 of unit 0 read by the CPU through DATA, by channel 0 in bytes, and by channel 0 WIDE: the three agree |
| SD4 | 12 | the read speed, 64 KB by channel 0 WIDE, timed: `INFO`, KB a second |
| DK1 | 12 | the Disk II: the ID byte `$C1`, and nothing else |
| U1 | 13 | the USB card's ID, `$B2` or a later revision (BIOS 0.11; `$B3` in BIOS 0.10 alone); DEVICES and PADS shown: `INFO` |
| U2 | 13 | the paddles settle: PTRIG, then PADDLE0-PADDLE3 read twice, 20 ms apart |
| SR1 | 13 | the serial card's ID `$61` |
| SR2 | 13 | the VIA's timers 1 and 2, each across a known loop, against the timebase's TBSUB |
| SR3 | 13 | COM2 in its internal loopback at 115,200 baud, 256 bytes, then put back; COM1 is the report's own line and is never touched |
| C1 | 13 | the Console card's ID `$E2`; the switches and HALT/ENABLE shown: `INFO` |
| C2 | 13 | a walking bit on DISPLAY, 0.2 s a step: `INFO` |

**The interactive tests** (stage 14): the video card's test card and the sound card's tones (batch 4's); a key on the
USB keyboard; the mouse moved and each button; each gamepad's buttons; the paddles' buttons; the speaker toggled at
1 kHz through SPKR; each joystick's directions and fire on the VIA's ports; and the breakpoint: armed at a tested
address, the read that halts until CONT, STATUS's HIT, LADDR's 24 bits and LDATA checked, BPCTRL 0 after. Each is
answered Y or N.

**Apple IIe mode isn't tested here:** entering it can't be undone but by a hard reset. The IIe image's own
built-in self-test, run inside the mode, covers its memory and switches as on a IIe.

### The report ###

```
OO-2 ROM DIAGNOSTICS 0.1          BIOS 0.1          PASS 1         QUICK
 1  FLASH PAGES 0-11 ....................................... PASS
 2  BANK 0, THE SHADOW OFF ................................. PASS
 3  CPU W65C816S; DATA LINES, 8 PARTS ...................... PASS
 4  ADDRESS LINES A0-A23 ................................... PASS
 5  ADDRESS IN ADDRESS, 15 MB .............................. PASS
 6  MARCH, 2 MB, BACKGROUND 00 ............................. FAIL
      $1A4123: READ 08, WROTE 00, BIT 3
 7  NORTH BRIDGE $D5; CLOCK 10227272 HZ .................... PASS
 8  DMA $84, 8 CHANNELS, TOP 1 MB .......................... PASS
 9  VIDEO $93 ............................................... PASS
10  SOUND $A3 ............................................... PASS
11  OO-AP $51 ............................................... SKIP
12  SD $72 (READ ONLY), DISK II $C1 ........................ PASS
13  USB $B2, SERIAL $61, PANEL $E2 ......................... PASS
14  INTERACTIVE: SWITCH 16 OR DIAG [ASK] ..................... SKIP
RESULT: 1 FAILED                                        LIGHTS C1
CONT OR RETURN: BOOT        EXAM OR ESC: MONITOR
```

## As built: R2b, BIOS 0.3 ##

**R2b (built 2026-12-03, the owner's "start R2b"; BIOS 0.3, the kit `oo2/0.3`).** The plan above, in
[`backplane/bios/`](../backplane/bios/): `diag6.s` (page 6), `diag7.s` (page 7), `diag.inc`, and the entry in
`core.s` and `monitor.s`. What R2b decided is marked here; [bios.md](bios.md#the-diagnostics) has the BIOS's side.

### The entry ###

- **Switch 19 at a reset** (`reset_check`, page 0, before the boot, with no RAM): the Console card's ID is read
  twice; with switch 19 up, COM1 is set up, the lights show `$A5`, and COM1 asks "OO-2: the diagnostics? CONT or Y
  within 5 s; any other key boots". The 5 s are the timebase's ticks (MSF). CONT on the panel, or `Y` on COM1 or the
  USB keyboard, goes on; any other key, or none, boots. Switches 16, 17 and 18 are read with it: ASK, LOOP, FULL.
- **The monitor's `T [F] [L] [A]`:** the full run, the loop, the interactive tests; it asks `(Y/N)` first.
- **`BIOS_DIAG`,** the jump table's ninth entry (`$FF0020`), is the hand-off for OODOS 2.x's `DIAG`: A the options
  (bit 0 ASK, 1 LOOP, 2 FULL), from either mode. It never comes back, but with carry set and the slots as they were
  when pages 6-7 hold no diagnostics.
- **The check before the jump:** pages 6 and 7 each start with "OO2DIAG" and their digit. Without them the switch's
  path says "OO-2: no diagnostics in flash pages 6-7" and boots, so an erased or foreign page 6 is never entered.
- **The hand-off:** SEI, native mode, slot 1 shows page 6 and slot 2 page 7, then a JML to page 6's `$0010`
  (`DG_ENTRY`, `$FD0010`) with the options in A. Nothing in the run switches slot 1 or 2; slot 0 is the stages'.

### The pages ###

| Page | Slot | What | Used |
|---|---|---|---|
| 6 | 1, `$FD0000` | the header and entry; stages 0-2 with no RAM (macros, the run's state in S and D), `dg_fatal`; stages 3-6; the output library (a test's line, its dots and result, the details, the stage lines, the screen's form); the summary and the end; the memory kernels, copied to bank 0's `$FB00` to run | 8,416 bytes (the kernels' 597 among them) |
| 7 | 2, `$FE0000` | stages 7-14; the device protocol's library (open, reset, a command and its reply, a transfer by DMA, the event ring); at `$FEFFC0`, the sums' table. (BIOS 0.6: NB4's 88-byte kernel, copied to `$00E900` to run, is gone) | 17,165 bytes (BIOS 0.6: 431 fewer, NB4 and its kernel gone) |

**RAM** from stage 3 on: the direct page and stack in the 512 bytes stage 2 chose (`$0000-$01FF` unless they
failed), the diagnostics' variables at its `$40-$ED` (the core's console routines keep theirs below `$40`); bank 0's
`$C000-$E8FF` for buffers and `$FB00-$FF7F` for the kernels (the BIOS's line, key ring, sector buffer and stack,
idle while the run goes on); stage 8's `$100000-$12FFFF`. Nothing in RAM is kept, and a loop's next pass tests it
all again.

### The flash's sums ###

**R2b:** a table of twelve 32-bit sums at `$FEFFC0` (page 7's last 64 bytes but 16), one for each of pages 0-11:
each the sum of its page's little-endian 16-bit words, page 7's own over `$0000-$FFBF` (not the table). The build
makes it: ld65 links the table as 48 bytes of `$FF`, then `romsums.py` (the Makefile, before the image is renamed)
sums pages 0-3, 6-7 and 8 and writes theirs. Pages 4-5 (the IIe images) and 9-11 (free) are the user's, written by
the flash update, so their entries stay `$FFFFFFFF`: stage 1 reads them through slot 0 but doesn't sum them
(`INFO`). `romcheck.py` sums the pages again and holds the table to them. **BIOS 0.4:** pages 9-10 are the
splash's sound, the build's, so they are summed too; page 11 alone stays the user's. SUMS says "PAGES 0-3 (THE
BIOS), 6-7 (THESE), 8-10 (THE SPLASH, ITS SOUND)".

### The figures ###

**R2b:** each from `HZ` (backplane.inc, 10,227,272) in the source, so a faster clock changes them all:

| Name | Is | Used by |
|---|---|---|
| `DG_CYC_MS` | `(HZ + 500) / 1000`, 10,227 native cycles a millisecond | NB6's TBSUB range; turning the timebase's ms and TBSUB into cycles (the frame, D7, SD4); the speaker's half period |
| `DG_HZ_TOL` | `HZ / 1000`, 0.1% | NB7: the clock measured against `HZ` |
| `VIDEO_FRAME_CYC` | `HZ` x 800 x 525 / 25.175 MHz, 170,620 cycles; within 0.5% | V2's frame |
| `VIDEO_BLANK_CYC` | `HZ` x 800 x 45 / 25.175 MHz, 14,624 cycles; within 2% | V2's blank, lines 480-524 |
| `D7_CYC` | 65,536 cycles (32,768 words, two cycles each), about 6.4 ms; within 20% | D7 |

NB6's 1,000 ms to a DS3231 second, within 3, counts the timebase against the clock chip, and SR2 holds each VIA
timer to TBSUB's count (both native cycles) within 16 over some 1,300 cycles. Every wait is in the timebase's
milliseconds (the core's 1 s for a device, 5 s for the question, 10 s for an interactive answer), so none depends
on `HZ`.

### The times ###

**Measured on the emulator** (kit `oo2/0.3`, a card in the SD slot, sound and the OO-AP not fitted), in the
machine's seconds:

| Stage | Quick | Full |
|---|---|---|
| 0-2, with no RAM (the flash's sums the most of it) | 2.1 | 2.1 |
| 3, 4 | 0.2 | 0.2 |
| 5, address in address, 15 MB | 19.9 | 19.9 |
| 6, the march | 12.1 (2 MB, one background) | 360.9 (15 MB, four) |
| 7, the bridge and the clock | 1.6-2.4 (it waits for SEC's change) | the same |
| 8, DMA | 3.6 | 3.6 |
| 9, video | 0.9 | 0.9 |
| 10, 11 (SKIP) | 0.2 | 0.2 |
| 12, the SD card (SD4 reads 64 KB) | 0.4 | 0.4 |
| 13 (C2's walking light is 1.6 s of it) | 2.2 | 2.2 |
| 14 (SKIP), 15 | 0.1 | 0.1 |
| **The run** | **44.1 s** | **392.1 s (6.5 minutes)** |

The plan's estimates were 40 s and 4 minutes: the march costs about 54 cycles a byte (six passes, four of them a
read and a write), not 30.

### The breakpoint's address (open point) ###

**Decided at R2b; kept by the owner on 2026-12-03, as recommended:** `DG_BP_ADDR` = `$EF5A10` (bios.inc), in the RAM card's last
part, which the boot never touches (the BIOS uses bank 0, the flash and the I/O; the splash and the font go to the
video card by DMA from the flash). I3 writes `$C3` there, arms a read breakpoint on it (BPCTRL's ENABLE and READ,
no NMI), and reads it: the CPU halts until CONT, then STATUS's HIT, LADDR and LDATA are checked and BPCTRL cleared.

**The reset's rule:** at every reset, page 0's `reset_check` reads BPADDR; when it holds `$EF5A10`, and only then,
it writes BPCTRL 0 and clears STATUS's HIT, so a run reset in the middle of I3 doesn't leave the machine halting on
its next read there. A breakpoint of the user's anywhere else outlasts the reset, as the Console card leaves it.

**Recommendation:** keep both. The one cost is that a user's own breakpoint at exactly `$EF5A10` is turned off by a
reset; the Console card's software, when it has some, can say so.

### What the tests found ###

ooe-6502's `test_oo2_diag` runs the kit on the testhooks build: a clean machine passes every stage, sound and the
OO-AP `SKIP`; the monitor's `T`; the interactive tests (a USB key, the speaker answered `Y`, CONT at the
breakpoint); and each fault of [design.md's table](design.md#fault-injection-for-the-diagnostics) that the test API
applies, run quick by switch 19, the first stage to fail and its test checked:

| Fault | Named by |
|---|---|
| a flash page's byte wrong; ROMPG0's bit stuck | stage 1: SUMS; ROMPG0 |
| SHADOW stuck at 1; a bad cell in the system area | stage 2, fatal: the COM1 report and the lights |
| a bad cell in `$0000-$01FF` | stage 2: the direct page and stack moved up, the line `FAIL` |
| A20 stuck on the RAM card; a data line stuck on part 3 | stage 3: the bank latch; D0-D7 |
| A12 stuck, A8 and A9 shorted (in stage 4's tags' block); part 3 floating | stage 4: the address lines; "RAM PART 3, `$600000-$7FFFFF`: NOT ANSWERING" |
| a stuck bit at `$1A4123` | stage 6: "`$1A4123`: READ 08, WROTE 00, BIT 3" |
| a poll line stuck low; IRQWHO wrong; BUSY stuck; MSF never set; MSF not cleared; MSS not restarted; the clock 28 ticks to 30 | stage 7: NB3; NB3; NB5; NB6; NB6; NB6; NB7 |
| a channel's register bit; /TOPRAM never pulled | stage 8: D1; D5 |
| READY never set; DP_MAGIC; DP_CLASS; IDENTIFY; SELFTEST; a card memory cell; the line dead | stage 9: P2; P1; P1; P3; P5; P4; P6 |
| FELLBACK | stage 9: P2's `WARN`, as the plan says (the stage passes) |
| an SD read error; DATAW swapped | stage 12: SD4; SD3 |
| COM2's loopback; the VIA's timer | stage 13: SR3; SR2 |

**Findings** (each one in the suite where it can be):

1. **A DISPLAY bit stuck can't be caught:** DISPLAY is write only (it reads `$FF`), so C2's walking light is `INFO`,
   for a person to watch.
2. **The bank latch's own bit stuck can't be caught:** it moves every CPU cycle's A16-A23, the ROM's (`$FC-$FF`)
   and the I/O's (`$F8`) too, so no code runs, not even the question. A16-A23 wrong on the RAM card alone is caught
   by stage 3's bank latch test, as are A20 stuck and A21 and A22 shorted across the RAM.
3. **D8-D15 wrong on word cycles only** is caught by stage 8 (D3's WIDE copy, then P4 and SD3), not stage 3, where
   design.md's table puts it: the CPU makes no word cycles.
4. **Channel 3 stalled** fails stage 7 first: NB3 borrows channel 3's terminal count for the interrupt poll, as the
   plan says. D2 fails too.
5. **An ID byte read twice disagreeing** (a floating bus) makes the card `SKIP` as not there, as the rules say: the
   ROM can't tell a floating card from an empty slot.
6. **Stage 4's tags** are at `$003000` and it with each line flipped, so an address line wrong in only one part is
   address in address's to find (stage 5), not stage 4's.

### Decided at R2b, beyond the plan ###

- **Stage 3 or 4 finding the addressing wrong ends the run's tests:** stages 5 and 6 `SKIP`, and so do 7-14 ("NOT
  RUN"), as their buffers and DMA's RAM could alias the direct page, the stack or the system area.
- **The end** waits for any key (COM1, the USB keyboard, CONT or EXAM), puts back what the run changed, and starts
  the BIOS afresh (`BIOS_COLD`); its boot ends in the monitor, as BIOS 0.3 has no OS boot, so the plan's two ways
  (CONT or RETURN to boot, EXAM or Esc to the monitor) are one until it has. *(BIOS 0.7: `BIOS_COLD`'s boot now
  includes [the OS boot](bios.md#the-os-boot), so a card with `BOOT.BIN` boots after the run and a key in its window
  is the way to the monitor; the end itself is unchanged, its key still one way.)*
- **The memory kernels** run from bank 0's RAM at `$FB00`, unrolled (16 words a turn for a write, 8 for a read).
- **Stage 14 as built:** I1 a key on the USB keyboard, I2 the speaker at 1 kHz for 1 s (answered `Y` or `N`), I3 the
  breakpoint. The rest of the plan's list is left (below).
- **Stage 9's video tests:** V1 the aperture (4 KB of a surface given by MEM_HOST, written, read back, CHECKSUM),
  V2 the frame and the blank against the timebase; SELFTEST (P5) asks for every part the card names.
- **Stages 10 and 11** are the protocol's common tests and `SKIP` when the card's ID isn't read twice alike; their
  class tests wait for the models. (Stage 10's were built at BIOS 0.4: [below](#as-built-bios-04-stage-10).)

## As built: BIOS 0.4, stage 10 ##

**BIOS 0.4 (built 2026-12-03, the owner's "start BIOS 0.4"; the kit `oo2/0.4`, whose machine has the sound card).**
Stage 10, the sound card's, in `diag7.s` (page 7), and its tones in stage 14.

**Stage 10's tests,** in order, on module `$A`, ID byte `$A3`, class sound:

| Test | What it checks |
|---|---|
| P1-P4, P6 | the protocol's common checks, as stage 9's ([the protocol cards](#the-protocol-cards)): the registers, READY, IDENTIFY, MEM_INFO and 4 KB written by DMA (channel 4, WIDE where the card says), its CRC-32 and read back, the event line |
| P5 | SELFTEST of every part; a part failing is named (`SOUND_T_STORE` the 8 MB store, `SOUND_T_WAVE` the ES5503's wave RAM, `SOUND_T_SIDS` the SIDs, `SOUND_T_CODEC` the codec's loop); and the card must have tested all four (its tested mask holds them), or P5 fails with the mask |
| S1 | a short stream's rate: 200 ms of 48 kHz 16-bit mono silence (9,600 frames, 19,200 bytes from stage 8's RAM) by STREAM_OPEN (a 64 KB ring), STREAM_DATA fed by DMA channel 4 (WIDE), XFERDONE, then STREAM_END, which starts it. The native cycles from STREAM_END's REPLY to STREAM_ENDED, by the timebase, against 200 ms at `HZ`; and STREAM_ENDED's frames all 9,600. Then STREAM_CLOSE |
| P7 | FREEALL and CTRL's RESET |

A command that fails, or an event that doesn't come within 1 s, fails the test it is in ("A COMMAND FAILED", "NO
STREAM_ENDED", "STREAM_DATA'S TRANSFER DIDN'T END"); a REPLY is waited for past the stream's NEED events.

**S1's figures** (diag7.s), from `HZ` like the rest:

| Name | Is |
|---|---|
| `S_CYC` | `(HZ x 200 + 500) / 1000`, 2,045,454 native cycles: 200 ms |
| `S_TOL` | `(HZ + 100) / 200`, 51,136 cycles: 5 ms, 2.5%, for the card's start and its event's latency (in_range's tolerance is 16 bits, which the build asserts) |

On the emulator a clean card takes 2,044,960 cycles (0.02% short); a codec 25% fast plays it in about 160 ms and
fails with "IT TOOK N CYCLES (THE CODEC'S CLOCK)". A real codec's crystal is within 100 ppm, so the 5 ms is the
start-up's, not the clock's: a wrong clock of more than about 2.5% is what S1 catches.

**Stage 14's I4** (asked for, and only when stage 10 found the card up): "LISTEN", then BEEP at 500 Hz, 1 kHz and
2 kHz, 0.3 s each at the card's default volume, each waited for to its BEEP_DONE, then the card reset and the answer
asked (`Y` or `N`). It comes after I2 (the speaker) and before I3 (the breakpoint).

**Not fitted:** stage 10 is `SKIP` (the ID byte not read twice alike), and I4 isn't run.

**Its time,** measured on the emulator (kit `oo2/0.4`, the card fitted): stage 10 takes 0.8 s (S1's 200 ms, the
card's resets and SELFTEST the most of it), against R2b's 0.1 s for its `SKIP`; a quick run was 44.0 s (stage 7's wait
for SEC's change varies it by most of a second, so R2b's 44.1 s and this are the same within it).

**What the tests found** (ooe-6502's `test_oo2_diag_04`, on the kit `oo2/0.4`): a clean machine passes every stage
but 11 (the OO-AP, `SKIP`); with the card's line taken out of the machine file, stage 10 is `SKIP`; asked, I4's
tones are heard and the answers pass. Each fault is named by stage 10:

| Fault | Named by |
|---|---|
| DP_MAGIC wrong (`fault_dp_register`) | stage 10: P1 |
| SELFTEST failing the codec's loop (`fault_dp_selftest`, part 3) | stage 10: P5, "PART SOUND_T_CODEC (THE CODEC'S LOOP)" |
| the codec's clock 25% fast (`fault_sound_codec(250000)`) | stage 10: S1, "(THE CODEC'S CLOCK)" |

`test_oo2_diag` stays on `oo2/0.3` (no sound card), where stage 10 is `SKIP` as before.

## What is left ##

The plan above is at the level of what each stage checks. Left for later, each with its owner:

1. **Video's and sound's stages in detail** (stages 9 and 10: the order, the limits, the test card's and the tones'
   content): the ROM work's, on batch 4's registers and commands. **R2b** built video's V1 and V2 and the protocol's
   P1-P7; **BIOS 0.4** built sound's (P5's four parts, S1, and stage 14's I4 tones:
   [above](#as-built-bios-04-stage-10)). Left are the video card's test card, the OO-AP's FADD, FMUL, FTOA and JOB
   (not written: stage 11 runs the protocol's common tests and says its class's own are "NOT YET WRITTEN"; the
   emulator's model of the card has been in the machine file since BIOS 0.13), and stage 14's mouse, gamepads, paddles' buttons and joysticks; and for sound, beyond the plan, the
   OO-1's other S-tests (the SIDs' and the ES5503's outputs heard through the card's LEVELS, the store's speed) if
   the owner wants them.
2. **The ROM's side:** **built at R2b** ([above](#the-entry)): the entry in the fixed page, the monitor's `T`, the
   hand-off (`BIOS_DIAG`, for OODOS 2.x), the pages' layout and the sums' table.
3. **`DIAG` at `A>` and SYSINFO:** OODOS 2.x's, including whether SYSINFO keeps the OO-1's exception (a program that
   reads the hardware directly) and what it reads on the OO-2.
4. **The breakpoint test's address,** and the reset's rule that turns off only that breakpoint (the OO-1's answer to
   its LL1): **decided at R2b** ([above](#the-breakpoints-address-open-point)), `$EF5A10`, kept by the owner on
   2026-12-03.
5. **The figures:** **done at R2b** ([the figures](#the-figures), [the times](#the-times)).
6. **Ethernet's stage,** with its card.
7. **The emulator's fault injection** for testing the diagnostics (the OO-1 had its own): batch 6's, decided 2026-12-02 in
   [design.md's Emulator](design.md#fault-injection-for-the-diagnostics). **Used at R2b** ([what the tests
   found](#what-the-tests-found)); its two faults no stage can catch (a DISPLAY bit, the bank latch's own bit) and
   the stage pairings that differ are corrected in [design.md's table](design.md#fault-injection-for-the-diagnostics)
   (the owner, 2026-12-03, as recommended).

<a id="plan2-card-tests"></a>
<a id="the-rom-bios-021-sound-card-revision-3"></a>

**The OO-1's anchors.** Older links to the OO-1's card tests and to its BIOS 0.21's sound stage land here; the OO-1's
text is in [oo-1 v1.0.1's diag.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/diag.md#plan2-card-tests), and
the OO-2's card stages are [above](#the-protocol-cards).
