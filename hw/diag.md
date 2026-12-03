# The diagnostics: the OO-2's plan #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point.
>
> **Rewritten by the OO-2's spec, batch 5 (2026-12-02; the owner's dispositions the same day,
> [the plan](plans/spec.md#batch-5s-dispositions-2026-12-02)):** this file is now the OO-2's plan for its diagnostics, per stage and per card, at the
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
| 0 | 6 | **Quiet:** SEI, native mode; every DMA channel aborted, STATUS cleared, CONTROL `$70`; every register card's IEN 0; each protocol card's DP_IEN 0 and its CTRL's RESET; the VIA's IER off; TBCTL's MSIE and MIRCTL 0; EMUCTL 0. The lights on (DISPLAY `$00`), COM1 at 19,200 | the CPU, the bridge, the flash | yes |
| 1 | 6 | **The flash:** each programmed page's sum (pages 0-11, 768 KB) against the table in page 7, read through slot 0 page by page; ROMPG0 written and read back; the slots seen to show the pages named | stage 0 | yes |
| 2 | 6 | **Bank 0:** BOOTCTL's SHADOW written 0 and read back 0 (a 1 then ignored); a direct page and stack candidate (`$0000-$01FF`, else the next 512 bytes that pass), and the system area (`BANK0_SYS`), by walking bits and a march; the vectors and the IRQ table copied in and read back | stage 1 | yes |
| 3 | 6 | **The CPU and the data lines:** a W65C816S (XBA, 16-bit registers, emulation and native mode); the bank-byte latch (a long write and read in banks `$00`, `$01`, `$7F` and `$EF`, each seen apart); D0-D7 by walking bits at the first word of each of the RAM card's eight parts (A21-A23) | stage 2 | |
| 4 | 6 | **The address lines:** a tag at each power-of-two address up to `$EFFFFF`, then all read back, so a stuck or shorted line among A0-A23 is named, and a part that doesn't answer is named once ("RAM PART 3, `$600000-$7FFFFF`: NOT ANSWERING") | stage 3 | |
| 5 | 6 | **Address in address** over the 15 MB the CPU sees, by 16-bit accesses | stage 4 | |
| 6 | 6 | **The march:** background `$00` over the first part (2 MB) in a quick run; all 15 MB, four backgrounds, in a full one | stage 5 | |
| 7 | 7 | **The north bridge and the clock** ([below](#the-north-bridge-and-the-clock)) | stage 6 | |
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
| NB1 | the ID byte `$D5`; STATUS's revision 5 |
| NB2 | IVBASE, ROMPG0 written and read back, then put back; ROMCTL reads 0 |
| NB3 | the interrupt poll: with every card quiet, IRQL and IRQH all 1 and IRQWHO's NONE; then channel 3's terminal count with its IEN pulls IRQH's bit 0, IRQWHO reads 8, and one vectored IRQ is taken (the I flag cleared for it alone) at IVBASE + 32; clearing STATUS lets the line go |
| NB4 | emulation mode's controls: in emulation mode with IOVIEW, `$00C6FF` reads the bridge's own ID (`$D5`), the OO-1's layout; with SYSRO, a write to `$00F800` is dropped; with ABORT too, the ABORT vector is taken; EMUCTL 0 after |
| NB5 | the real-time clock: BUSY clears within 1 ms; SEC steps by one a second; LOST clear (a warning: set the time) |
| NB6 | the timebase: MS0-MS3 count about 1,000 a DS3231 second; TBSUB stays within 0-10,227; MSF sets once a tick; the mirror (MIRCTL) writes MS0-MS3 to RAM by channel 7 |
| NB7 | the clock: the native cycles between two changes of SEC, counted by the timebase, against `HZ` within 0.1% |
| NB8 | the random source: RNGST's CHIP and LOCKED; a draw of 32 bytes, not all alike, RNGCNT counting them out |

NB5 to NB7 share their changes of SEC, about 3 s in all. How the core's polling of SEC meets the bridge's own I²C
reads on real hardware is still the OO-1's unknown.

### DMA ###

Stage 8, the controller at `DMA` (`$F88000`), every channel the core's:

| Test | What it checks |
|---|---|
| D1 | the ID byte `$84`; each channel's ADDR (24 bits), ASPACE, COUNT, MODE, DEST, DSPACE and CARD written with two patterns and read back; CONTROL's BURST |
| D2 | channel 3, memory to memory with HOLD: a fill of a tested part checked by the CPU |
| D3 | a copy up, and down with DEC; a WIDE copy of one parity, which checks D8-D15 (the CPU's byte cycles never do) |
| D4 | a copy from a flash page (ASPACE's FLASH) against the CPU's read of it through slot 0 |
| D5 | **the RAM under the top megabyte:** filled by DMA with DSPACE's RAM bit, copied back into tested RAM, checked by the CPU; and seen not to touch the aperture or the CPU's view at the same addresses |
| D6 | STATUS's terminal count; IEN's line (NB3's); ABORT part way through a copy, COUNT reading what was left |
| D7 | a 64 KB WIDE copy timed by the timebase: about 6.4 ms |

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
starting point.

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
| U1 | 13 | the USB card's ID `$B2`; DEVICES and PADS shown: `INFO` |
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

## What is left ##

The plan above is at the level of what each stage checks. Left for later, each with its owner:

1. **Video's and sound's stages in detail** (stages 9 and 10: the order, the limits, the test card's and the tones'
   content): the ROM work's, on batch 4's registers and commands.
2. **The ROM's side:** the entry in the fixed page, the monitor's command for it, the hand-off from OODOS 2.x, the
   pages' layout and the sums' table: the ROM work's (roadmap C6), with the jump table.
3. **`DIAG` at `A>` and SYSINFO:** OODOS 2.x's, including whether SYSINFO keeps the OO-1's exception (a program that
   reads the hardware directly) and what it reads on the OO-2.
4. **The breakpoint test's address,** and the reset's rule that turns off only that breakpoint (the OO-1's answer to
   its LL1): to choose with the ROM work, an address the boot never touches.
5. **The figures:** each wait and measurement derived from `HZ`, and the run's times measured on the emulator once
   the ROM exists.
6. **Ethernet's stage,** with its card.
7. **The emulator's fault injection** for testing the diagnostics (the OO-1 had its own): batch 6's, decided 2026-12-02 in
   [design.md's Emulator](design.md#fault-injection-for-the-diagnostics).

<a id="plan2-card-tests"></a>
<a id="the-rom-bios-021-sound-card-revision-3"></a>

**The OO-1's anchors.** Older links to the OO-1's card tests and to its BIOS 0.21's sound stage land here; the OO-1's
text is in [oo-1 v1.0.1's diag.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/diag.md#plan2-card-tests), and
the OO-2's card stages are [above](#the-protocol-cards).
