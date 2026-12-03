# System Design #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point. It describes the OO-1 until the
> OO-2's spec rewrites it; where it differs from [the kickoff](kickoff.md), the kickoff stands.
>
> **The OO-2's spec, batch 1, "the frame" (2026-12-02, [the plan](plans/spec.md)):** Goals, Overview, CPU and
> clocks and the memory map are rewritten for the OO-2. A rewritten section starts with **OO-2 (decided
> 2026-12-02)** where [the kickoff](kickoff.md) or the owner's dispositions on batch 1
> ([the plan](plans/spec.md#batch-1s-dispositions-2026-12-02)) decided it. A **proposed** mark is left only where a
> detail is still a later batch's, and names the batch. Every other section is still the OO-1's text until its
> batch rewrites it.
>
> **Batch 2, "the machine's core" (2026-12-02; the owner's dispositions the same day,
> [the plan](plans/spec.md#batch-2s-dispositions-2026-12-02)):** the north bridge (its
> registers, mode switching, the boot shadow's register, the ROM's pages, the common hole's fate, the timebase), the
> real-time clock and the random source, module decode, Boot, DMA, Interrupts and Backplane Signals are rewritten
> for the OO-2, and the OO-1's records they replace (the 62-pin bus, DMA revisions 1 and 2, the common hole's remap,
> revision 3's and 4's histories, the bus's steps B1-B7) are deleted: oo-1 v1.0.1 keeps them. Its choices were its
> twenty open points, all decided as recommended; a **proposed** mark is left only where a later batch or design
> still owns a detail, and names it. The register map that goes with the text is
> [backplane.inc](../backplane/bios/backplane.inc), whose head says which of its parts are the OO-2's.
>
> **Batch 3, "the device protocol" (2026-12-02; the owner's dispositions the same day,
> [the plan](plans/spec.md#batch-3s-dispositions-2026-12-02)):** a new section,
> [The device protocol](#the-device-protocol), after DMA: one protocol for the smart cards, laid out in
> `+$080-$FFF` of a card's block, with its `DP_` names in backplane.inc. Its choices were its twenty-two open points,
> all decided as recommended; a **proposed** mark is left only where batch 4, 5 or 6 still owns a detail, and names
> it.

Draft, 2026-10-21. The architecture of the backplane computer as agreed so far. Each section separates what is
**decided** from what is **proposed** (a starting point, open to change); open questions are collected at the end.
Card pin-outs and the module ID list are in [modules.md](modules.md), the front panel in [console.md](console.md).
The diagnostics, all in the ROM, are planned in [diag.md](diag.md).

> **Batch 5, "the other cards and modes" (2026-12-02, a draft for the owner's dispositions, [the
> plan](plans/spec.md)):** Storage (the SD card and the Disk II), Apple IIe mode (the bridge's map and switches,
> [Apple II mode](#apple-ii-mode), and the mode as a whole), Input and Ports (the USB card, and the serial card with
> its parallel port and VIA), the OO-AP, Ethernet's placeholder, the Front Panel, the bus spy and the diagnostics are
> rewritten for the OO-2, with [modules.md](modules.md)'s card list, the OO-AP's two documents and
> [diag.md](diag.md); the OO-1's text they replace is deleted. A choice is marked **OO-2 (decided 2026-12-02)** only
> where the kickoff or an earlier batch's dispositions decided it, and **OO-2 (proposed, for the owner)** otherwise,
> each in [batch 5's open points](#batch-5s-open-points) with a recommendation. Their registers are in backplane.inc,
> each card's part at its OO-2 block.


## Goals ##

**OO-2 (decided 2026-12-02, [the kickoff](kickoff.md)).**

- **A W65C816S in native mode at 10.23 MHz** (10,227,272 Hz), with **16 MB of RAM**. 16 MB is the standard: the
  machine is built and tested with it. Less can be supported, but nothing is designed around less.
- **One flat 24-bit address space, with no banking windows.** The 65C816 reaches every address by its own bank byte.
  The CPU has the lowest 15 MB of RAM directly; the top megabyte holds the ROM, the I/O and the video card's
  aperture, and the RAM under it is reached by DMA only.
- **Three modes:**
  - **native,** the OO-2's own;
  - **Apple IIe,** kept as the Apple IIgs did it: the 65C816 in emulation mode at 1.02 MHz, the IIe's 128 KB and
    its `$C000` I/O page, the Disk II and the video card's Apple II modes. As on the OO-1, it runs unaltered
    software for a stock enhanced IIe with the extended 80-column card, and needs no hardware but the Disk II;
  - **SNES, reserved:** nothing is built, but the clocks, the memory map, the video card's modes and the sound
    card's commands leave room for it.
- **The OO-1's bus as it is:** 24 address lines, memory chosen by its address, DMA by module ID, one backplane, and
  /WAIT for slow cards. Interrupts become vectored.
- **The OO-1's cards carry over:** video (revision 2's register model), sound (revision 3), serial, SD, USB with
  the game port and speaker, the console, the bus spy and the OO-AP. The video and sound cards have 8 MB each and
  share one device protocol.
- **Storage and I/O that support DMA,** as on the OO-1: every card can be driven by the CPU through its registers,
  and can also move data by DMA.
- **OODOS 2.x runs OODOS 1.x's `.COM` programs** in the 65C816's emulation mode, in a 64 KB bank.
- **Emulator first:** the OO-2 boots its own ROM in ooe-6502 before any board is made.

**Room left for later** ([the kickoff, 15-19](kickoff.md#room-left-for-later)). None of it is designed here; each
item says in the kickoff what the design leaves room for now. They are SNES cartridges or ROM images; Amiga MOD
playback; the OO-AP as the math coprocessor; Ethernet with IPv4, on a card with its own network stack; a GUI with
OpenSTEP's look and feel; and two 65816s, on one dual-CPU card that replaces the CPU card, for which the north
bridge reserves `$40-$4F` and the backplane needs nothing.


## Overview ##

**OO-2 (decided 2026-12-02).**

```
  +------------------------------------- CPU card -------------------------------------+
  |  25 MHz   +---------+ 71.59 MHz  +------------------+  PHI2  +-----------+          |
  |  crystal->| Si5351A |----------->|  north bridge    |------->| W65C816S  |          |
  |           |         |--+         |  the divider,    |<-------| A0-A15,   |          |
  |           +---------+  | OSC     |  the bank latch, |  bank  | D0-D7,    |          |
  |                        |         |  the memory map  |  byte  | VDA, VPA, |          |
  |  DS3231 RTC --- I2C ------------>|  and the modes   |        | VPB, E    |          |
  |                        |         +------------------+        +-----------+          |
  |   ROM (flash, 2 MB)    |   DMA controller (8 channels, 24-bit addresses)            |
  +------------------------|----------------|-------------------------------------------+
                           | OSC            |
  ==== backplane: A0-A23, D0-D15, PS0-PS3, /MEM, /DMA, /IACK, /WORD, RWB, /WAIT, BE, OSC ... ====
      |          |          |          |          |          |          |          |        |
   RAM card   video      sound     serial       SD        USB, game  Disk II   console  bus spy
   (16 MB)   (8 MB, the  (8 MB)    COM1/COM2,  storage    port and             (front   (ESP32)
             aperture)             LPT, VIA               speaker              panel)
```

The CPU card carries the CPU, the clock, the north bridge, the real-time clock, the DMA controller and the ROM, as
the OO-1's did; the cards are the OO-1's ([PORTS.md](../PORTS.md)), with the OO-AP as the math coprocessor. What
changes is the CPU and what follows from it:

| Mode | The CPU | Its clock | Its memory | Status |
|---|---|---|---|---|
| Native | native mode | 10.23 MHz | the flat 24-bit map ([the memory map](#memory)) | decided |
| OODOS 1.x programs, under OODOS 2.x | emulation mode | 10.23 MHz | a 64 KB bank: bank 0 ([below](#oodos-1x-programs-bank-0)) | decided (the kickoff's 12); OODOS's to build |
| Apple IIe | emulation mode | 1.02 MHz, with the long cycle | the IIe's, in banks `$00`-`$05` and `$0E` ([below](#apple-iie-modes-memory)) | decided (kept) |
| SNES | native mode | the SNES's own | a cartridge's map ([below](#the-snes-modes-map-reserved)) | reserved |

The rest of the spec comes in batches ([the plan](plans/spec.md)): the bus, the interrupts, the north bridge and
DMA (batch 2); the device protocol (3); the video and sound cards (4); the other cards, Apple IIe mode, the OO-AP
and the diagnostics (5); and the emulator (6).


## CPU and clocks ##

**OO-2 (decided 2026-12-02, the kickoff's 1, 2 and 4, and the owner's dispositions on batch 1),** the SNES
domain's hardware and the machine file's SNES lines included, as reserved. The clock's record, the Si5351A's settings and the read budget's working, is
[clock-8mhz.md](clock-8mhz.md).

### The CPU: the W65C816S ###

**Decided.** The CPU is a W65C816S at 5 V, on the CPU card. It starts in emulation mode at every reset, as every
65C816 does, and the ROM puts it in native mode at once. Native mode is the OO-2's own. Emulation mode has two uses:

- **Apple IIe mode,** at 1.02 MHz, where the 65C816 stands in for the IIe's 65C02 as it did in the IIgs;
- **OODOS 1.x's programs** under OODOS 2.x, at 10.23 MHz, which OODOS 1.x's "rules for programs: the 65C816" were
  written for.

Besides the address, the data and the usual RWB, RDY and interrupts, the north bridge uses these of the CPU's pins:

| Pin | What it says | The OO-2 uses it for |
|---|---|---|
| VDA, VPA | what the cycle is (below) | skipping the cycles that touch nothing |
| VPB | a vector fetch | vectored interrupts ([Interrupts](#vectored-irqs)) |
| E | emulation mode | the bridge knows the mode; the map doesn't depend on it ([the memory map](#memory)), but for EMUCTL's two controls for emulation-mode code, off at reset ([batch 2](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)) |
| MLB | a read-modify-write's lock | reserved for a dual-CPU CPU card (the kickoff's 19): its arbiter keeps the bus for the CPU holding MLB low, and grants it to no other master (the Console card, the bus spy) meanwhile. The lock never leaves the CPU card |
| ABORTB | abort the instruction | the system area's guard ([ABORT](#abort)) |

**Emulation mode's rules shape the map.** In emulation mode the stack is page 1 of bank 0 and the direct page is in
bank 0, whatever the data bank holds; an interrupt clears the program bank and pushes none, and RTI pulls none. So
code in emulation mode that can be interrupted runs in bank 0, which is why OODOS 1.x's programs live there
([the memory map](#oodos-1x-programs-bank-0)). Apple IIe mode's memory is in bank 0 too, for reasons of its own
([below](#apple-iie-modes-memory)): there the bridge, not the bank byte, chooses the bank.

### The bank-byte latch ###

**Decided** (the OO-1's records; the timing, to check on the bench, in [clock-8mhz.md](clock-8mhz.md#the-65c816s-bus-timing)). The
W65C816S puts its bank byte, A16-A23, on D0-D7 while PHI2 is low. A latch on the CPU card holds it, open while
PHI2 is low and closed at its rise, and the north bridge takes A16-A23 from the latch with A0-A15 from the CPU. The
backplane carries what the north bridge drives, never the CPU's own pins, so the cards see a plain 24-bit address
as they did on the OO-1. Two timings follow from the multiplexing:

- the bank byte is valid later than the low address, so the latch's output is the cycle's last address bit to
  settle;
- the CPU drives the bank byte a little way into PHI2's high phase, so the CPU card's read transceiver turns on one
  master tick (14 ns) after PHI2 rises, never at the rise.

### VDA and VPA: no waits on idle cycles ###

**Decided.** The W65C816S says on two pins what each cycle is:

| VDA | VPA | The cycle | On the bus |
|---|---|---|---|
| 0 | 0 | internal: the address isn't valid | **nothing:** no /MEM, no module ID, no wait states |
| 0 | 1 | a program address (an operand) | a memory read |
| 1 | 0 | a data address | a memory or I/O cycle |
| 1 | 1 | an opcode fetch | a memory read |

The north bridge inserts a wait state (the I/O's or the ROM's, [below](#the-read-budget-at-1023-mhz)) only on a
cycle with VDA or VPA set, so an internal cycle always costs one CPU cycle and no more. Since it makes no bus cycle,
no register is read by a cycle the CPU marks as internal; the 65C02 marks none, so on the OO-1 its dummy reads
reached the bus. (Emulation mode's read-modify-write still writes twice, as the 65C02 does: that write is a real
cycle.)
Apple IIe mode gets the same behaviour, as the IIgs did; whether it matters to the Disk II's cycle-counted code is
the kickoff's early check (its 4).

### The clock: 10.23 MHz ###

**Decided.** One Si5351A on the CPU card, ordered NVM-programmed so that nothing writes it at power-on, makes the
master and OSC from one PLL with integer dividers, so the two stay locked:

- **PLL A at 715.909 MHz** (25 MHz × (28 + 7/11), exact);
- **output 0, ÷10: the master, 71.5909 MHz** (5 × 14.31818 MHz), to the north bridge's divider;
- **output 1, ÷50: OSC, 14.31818 MHz,** on the backplane's OSC line, as on the OO-1.

The north bridge divides the master synchronously. Changing mode is a change of divider at a cycle boundary, with no
short pulse and no clock multiplexer:

| Divider of the 71.59 MHz master | PHI2 | Cycle | Used for |
|---|---|---|---|
| ÷7: 4 ticks high, 3 low | **10.2273 MHz** (10,227,272 Hz, `HZ`) | 97.8 ns: 55.9 ns high, 41.9 ns low | native mode, and OODOS 1.x's programs |
| ÷70, every 65th cycle ÷80 | about 1.0205 MHz | 977.8 ns; the long cycle 1,117.5 ns | **Apple IIe mode:** 65 cycles a line, 17,030 a frame, as the IIe |

- **The exact native rate** is 112,500,000 / 11 Hz, 10,227,272.7; `HZ` is its whole part, as the OO-1's 8,181,818
  was. The ROM, OODOS and the emulator count time from `HZ` alone.
- **Apple IIe mode's cycles** are the OO-1's and the IIe's to the nanosecond: 70 and 80 ticks of 71.59 MHz are 56
  and 64 ticks of the OO-1's 57.27 MHz master.
- **OSC stays 14.31818 MHz,** so the Disk II's ÷7 stays locked to Apple IIe mode's PHI2, and the north bridge's
  timebase ([the timebase](#the-timebase)) keeps counting OSC.
- **Write strobes end one master tick (14 ns) early,** from the master clock, as on the OO-1, so the CPU's short
  write hold after PHI2 falls is never raced.
- **The shape:** the 4:3 split is the OO-1's. At 10.23 MHz its 41.9 ns low phase carries the address and the bank
  byte, and its 55.9 ns high phase the data; both are inside the W65C816S's 5 V rating. The bank byte's setup
  within the low phase is to check against the sheet and on the bench ([clock-8mhz.md](clock-8mhz.md#the-65c816s-bus-timing)).
- **Other cards keep their own clocks,** as on the OO-1: the video card's dot clock, the sound card's crystal, the
  UARTs'. None needs to be in step with the CPU.

### The SNES domain, reserved ###

**Reserved (the kickoff's 15); its hardware decided 2026-12-02, as reserved.** The SNES's master clock is 21.477 MHz,
exactly 3/2 of OSC. In the emulator's master tick (20 × OSC, 286.36 MHz) that is 13⅓ ticks: a patterned domain of
13, 13 and 14 ticks. Its CPU takes 6, 8 or 12 of its master cycles for an access, so:

| SNES CPU access | Master ticks | |
|---|---|---|
| 6 cycles (3.58 MHz) | 80 | exact |
| 8 cycles (2.68 MHz) | 106⅔ on average | 106 or 107, by where it falls in the 13-13-14 pattern |
| 12 cycles (1.79 MHz) | 160 | exact |

The kickoff's figures check against ooe-6502's `timebase.h` (`MASTER_HZ` = 6,300,000,000 / 22): none is wrong. One
precision: the 8-cycle speed isn't a domain of its own. The SNES's CPU changes speed access by access, by the
address, so the emulator would count it in the SNES master domain (6, 8 or 12 of its cycles), not as a fixed CPU
domain; 106⅔ is the average of those 8-cycle spans. The sound chip's own crystal (24.576 MHz) is a rational
domain, as the kickoff says.

**Decided, reserved: the hardware's SNES clock** comes from the same Si5351A: PLL B at 859.0909 MHz (25 MHz × (34 + 4/11),
exact) and output 2 ÷40 give 21.47727 MHz. Nothing uses it until there is a SNES mode.

### The machine file's clock lines ###

**Decided** (the kickoff's 2), in ooe-6502's machine-file syntax (`clock <domain> ticks=N [long=L/P] | hz=N[/D]`,
its `machine.h`). `oo-2.machine` (batch 6) states:

```
clock  master  hz=6300000000/22         # the emulator's master tick: 20 x OSC
clock  osc     ticks=20                 # 14.31818 MHz: the north bridge's timebase counts it
clock  cpu     ticks=28                 # native mode's PHI2: 10,227,272 Hz (7 OSC clocks in 5 cycles)
clock  apple   ticks=280  long=320/65   # Apple IIe mode: 64 cycles of 280 and the 65th of 320, 18,240 ticks
clock  disk2   ticks=140                # the Disk II's sequencer: OSC / 7
```

`cpu ticks=28` is already proven, by ooe-6502's `machines/clock-proof`. The other four lines are the OO-1 1.0 kit's
own, unchanged: OSC, Apple IIe mode and the Disk II keep their rates.

**Decided, reserved: the SNES lines.** The syntax already takes both forms: `clock snes ticks=13 long=14/3` (two
cycles of 13 ticks and a third of 14) and `clock spc hz=24576000` (a crystal of its own). The loader knows only the
domains master, cpu, osc, apple and disk2, though, and refuses another name, so the two lines stay comments in
`oo-2.machine` until ooe-6502 adds the domains with a SNES mode:

```
# clock  snes  ticks=13  long=14/3      # reserved: the SNES's 21.477 MHz master, 13, 13 and 14 ticks
# clock  spc   hz=24576000              # reserved: the SNES sound chip's own crystal
```

### The read budget at 10.23 MHz ###

**Decided** (the kickoff's 2: 8 ns SRAM, a 5 ns decode and one I/O wait state), as estimated in
[clock-8mhz.md](clock-8mhz.md#the-read-budget-at-1023-mhz), with the OO-1's assumed delays; each part's sheet and
the bench are to check them.

| Path | At 10.23 MHz | So |
|---|---|---|
| Memory over the backplane: the slowest access time that fits | about 14 ns | **8 ns SRAM** on the RAM card, behind a **5 ns decode**: no wait states, about 6 ns to spare |
| A card's register read (its CPLD): time to spare | about −6 ns | **one I/O wait state,** which the north bridge inserts on every I/O cycle: about 92 ns to spare |
| The ROM: the slowest access time that fits | about 39 ns | 55 ns flash with one wait state; the ROM runs at boot ([the boot shadow](#the-boot-shadow)) and in the modes and from the slots that call it ([the banked ROM](#the-banked-rom)), so its wait state costs little |

The OO-1's estimate gave the register read 3 ns and the ROM 47.8 ns, leaving out the bank byte's latch, which it
counted for memory only. On the OO-2 the I/O and the ROM are in the top megabyte, found by the bank byte too, so
both lose its 9 ns; the wait states it decided cover them still.

- **The video card's aperture** answers from its cache and pulls /WAIT on a miss
  ([clock-8mhz.md](clock-8mhz.md#the-video-card-the-aperture-cache-and-wait); the card is batch 4's). Batch 1 had a
  hit answered with no wait states; batch 2 proposes one wait state on every aperture read, since a miss can't be
  signalled in time on a zero-wait cycle ([wait states and the read budget](#wait-states-and-the-read-budget)).
- **Slow cards** (the RP2350 cards, the serial card) ask for more by **/WAIT**, as on the OO-1; its timing, and the
  per-module wait registers dropped, are [the bus's](#wait-states-and-the-read-budget) (batch 2).

**Real-time clock (decided 2026-10-26, carried over unchanged; [the north bridge](#real-time-clock)): a DS3231 on the CPU card,**
with a CR2032 to keep time with the power off. OODOS's date stamps need it ([oodos.md](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#real-time-clock)). **Decided (2026-10-26): the north bridge owns
it.** The bridge talks I²C to it and keeps the time in its own registers (RTCCTL and SEC–YEAR, below), so software
never drives I²C; the DS3231's SQW, at 1 Hz, tells the bridge when to read the time again and can interrupt as the
north bridge's ID `0xD`.


## Memory ##

<a id="future-a-65c816-and-16-mb"></a>

**OO-2 (decided 2026-12-02, the kickoff's 3 and 14):** 16 MB of RAM in one flat 24-bit map, the top megabyte set
aside for ROM, I/O and the aperture, the RAM under it reached by DMA only, and the vectors in bank 0 from ROM
shadowed into RAM at boot. **OO-2 (decided 2026-12-02, the owner's dispositions on batch 1,
[the plan](plans/spec.md#batch-1s-dispositions-2026-12-02)):** the top megabyte's layout, the banked ROM, bank 0's
system area, the boot shadow's form, and where Apple IIe mode and OODOS 1.x's programs sit. The registers and
lines these need are batch 2's, and each place links to them.

This replaces the OO-1's 1 MB in 16 banks, its four 16 KB windows and the note "Future: a 65C816 and 16 MB", which
this map makes the design. What went is listed [at the end](#what-the-oo-2-drops-the-windows).

<a id="physical-memory-1-mb-in-16-banks"></a>

### Physical memory: 16 MB ###

**Decided.** Addresses are 24 bits, A0-A23, as on the OO-1's new bus. In native mode **the CPU's address is the
physical address:** the bank byte gives A16-A23 and the north bridge doesn't translate it. Only Apple IIe mode (and
a SNES mode, later) maps the CPU's addresses through rules of its own ([below](#apple-iie-modes-memory)).

The machine has **16 MB of RAM** (`RAM_SIZE`), on the RAM card, chosen by its address. It is the standard the OO-2
is built and tested with; a machine with less is possible, and nothing here is designed around one.

```
  $000000 +------------------------------+
          | bank 0: the vectors, direct  |  RAM: the CPU's own, 15 MB
          | page and stack (below)       |
  $010000 +------------------------------+
          | banks $01-$EF                |
          |                              |
  $F00000 +==============================+  TOPMB: the top megabyte, set aside
          | the video aperture   512 KB  |  VIDEO_APERTURE
  $F80000 | I/O                   64 KB  |  IO_BASE: 16 module IDs, 4 KB each
  $F90000 | reserved             192 KB  |  TOPMB_FREE: nothing answers
  $FC0000 | ROM slots 0-2   3 x 64 KB    |  ROM_SLOT0-ROM_SLOT2: any flash page each
  $FF0000 | ROM, fixed: page 0    64 KB  |  ROM_FIXED: the BIOS core
  $FFFFFF +------------------------------+
            (under the top megabyte: 1 MB of the RAM card, reached by DMA only)
```

| Physical | Size | Aligned on | The CPU's cycles go to | Equates |
|---|---|---|---|---|
| `$000000-$00FFFF` | 64 KB | | RAM: bank 0 ([below](#bank-0)) | |
| `$010000-$EFFFFF` | 14.94 MB | | RAM | |
| `$F00000-$F7FFFF` | 512 KB | 512 KB | the video card's aperture | `VIDEO_APERTURE`, `VIDEO_APERTURE_SIZE` |
| `$F80000-$F8FFFF` | 64 KB | 64 KB | I/O: the cards' registers, by module ID | `IO_BASE`, `IO_SIZE` |
| `$F90000-$FBFFFF` | 192 KB | 64 KB | nothing: a read gives `$FF`, a write is lost | `TOPMB_FREE`, `TOPMB_FREE_SIZE` |
| `$FC0000-$FEFFFF` | 192 KB | 64 KB | the ROM's three slots, each any 64 KB page of the flash | `ROM_BASE`, `ROM_SLOT0`-`ROM_SLOT2`, `ROM_SLOT_SIZE` |
| `$FF0000-$FFFFFF` | 64 KB | 64 KB | the ROM's fixed page: flash page 0 | `ROM_FIXED` |

The CPU's RAM ends at `TOPMB` (`$F00000`), whose size is `TOPMB_SIZE`; the RAM card holds `RAM_SIZE` bytes.

### The top megabyte ###

**Decided** (the kickoff's 14 and 13b): `$F00000-$FFFFFF` holds the ROM, the I/O and the video card's 512 KB
aperture, and nothing of the RAM card is seen there by the CPU. **Decided (the owner, 2026-12-02):** the layout above.
Why each piece is where it is:

- **The aperture first, on a 512 KB boundary.** It is half the megabyte, so it decodes on A19-A23 alone
  (`%11110`), and an address's low 19 bits are its offset into the aperture. What the aperture shows of the card's
  8 MB, its base register and the surface contract are the video card's (batch 4).
- **The ROM last, a 256 KB region on a 256 KB boundary** (`ROM_BASE`, `ROM_SIZE`), where the OO-1's flash was,
  and decoded on A18-A23 (all ones). The vectors are in bank 0, not here, so nothing ties the ROM to the top; there
  it stays out of the way of anything that grows below it. A 512 KB aperture beside a 512 KB ROM would fill the
  megabyte with no room for I/O, so the region is 256 KB, and the flash behind it is larger and paged
  ([below](#the-banked-rom)). The ROM runs only at boot and in the modes that call it, so its wait state costs little.
- **64 KB of I/O, 4 KB for each of the 16 module IDs.** The OO-1 gave a card 128 bytes, at `$C000 + ID × $80` in
  bank 0. The device protocol's command area and event queue want more, and 4 KB a card leaves room for them
  ([the device protocol](#the-device-protocol), batch 3, uses 3 KB of it). With the data bank register at `$F8`, code reaches every card's registers by 16-bit
  addresses, `$n000` and up for module *n*. Where each card's registers and its ID byte sit inside its 4 KB is
  [the module decode's](#module-decode) (batch 2: the OO-1's 128 bytes first, the ID byte at `+$7F`) and the device
  protocol's (batch 3: `+$080-$FFF`); until each card's batch, its equates in backplane.inc are the OO-1's.
- **192 KB reserved,** in which nothing answers: room for a later card's memory.
  The OO-1's ROM B, the game cartridge at `$F80000`, is dropped (the owner, 2026-12-02): it isn't among the
  kickoff's cards (decision 7). A SNES or other cartridge card, later, takes this range.

<a id="what-the-rom-holds"></a>

#### The banked ROM ####

**Decided (the owner, 2026-12-02).** The OO-1's ROM A held about 272 KB, and the OO-2's native BIOS is larger than
the OO-1's 16 KB, so 256 KB of fixed ROM wouldn't hold it all. But each of the large pieces is used in one mode
only: the Apple IIe ROM images and their character sets when Apple IIe mode starts (copied into bank `$0E`), the
diagnostics in diagnostics mode, and the boot splash's samples at boot. So the ROM is paged, and nothing is cut.

- **The flash** on the CPU card is **2 MB** (`FLASH_SIZE`): **32 pages of 64 KB** (`FLASH_PAGE_SIZE`).
- **The fixed page:** `$FF0000-$FFFFFF` (`ROM_FIXED`) is always flash page 0, the BIOS's core: the vectors the boot
  shadow shows in bank 0 ([below](#the-boot-shadow)), the jump table, the interrupts' entry while the ROM runs, and
  the routine that switches pages.
- **Three slots:** `$FC0000-$FEFFFF` is three 64 KB slots, `ROM_SLOT0`, `ROM_SLOT1` and `ROM_SLOT2` (`ROM_SLOT_SIZE`
  each), and each
  shows whichever flash page its own page register names. The three page registers are the north bridge's
  ROMPG0-ROMPG2 ([batch 2](#the-roms-page-registers)).
- **DMA reads any flash page directly,** by its page, without a slot: loading the IIe images into bank `$0E`, or the
  splash's samples into the sound card, takes no slot and no CPU time. A DMA channel names a page by a flash address of
  its own, its space set to the flash ([DMA](#dma), batch 2).
- **The rules:**
  - code running in a slot never switches its own slot out: a call from one page to another goes through the fixed
    page;
  - an interrupt handler never lives in a slot: after the boot, handlers run from bank 0's RAM;
  - the flash update and the emulator's flash model learn pages.

How the content is laid out page by page is not decided here: batch 2 proposes a starting point for the ROM work
([the ROM's page registers](#the-roms-page-registers)).

### The RAM under the top megabyte ###

**Decided** (the kickoff's 14): the RAM card's top megabyte, `$F00000-$FFFFFF`, is reached by DMA only. The CPU's
cycles to those addresses go to the aperture, the I/O and the ROM, so the CPU has 15 MB of RAM directly and DMA all
16. A DMA transfer may name that RAM as its source or destination: it suits buffers, a RAM disk's tail, or a copy
kept out of the CPU's way.

**For batch 2 (the bus and DMA):** how a DMA cycle tells the RAM card that a top-megabyte address is its, and the
aperture and the ROM that it isn't theirs. The bus carries over as it is (the kickoff's 5), so it is either an
existing line's use in a memory cycle, or one of the reserved pins. **Decided (the owner, 2026-12-02):** a bit in the
DMA channel's registers sends its top-megabyte addresses to the RAM. **Proposed by batch 2:** a line of its own,
/TOPRAM ([the bus](#the-ram-under-the-top-megabyte-topram)), driven by the channel's space bytes ([DMA](#dma)).

### Bank 0 ###

**Decided** (the kickoff's 14): the 65C816 takes its vectors from bank 0, both modes' direct page and the
emulation-mode stack are in bank 0, and so is a native-mode stack. **In native mode bank 0 is all RAM:** the I/O
is in the top megabyte, so the OO-1's I/O hole at `$C000-$C7FF` is gone from native mode, and `$00C000` is RAM like
any other address.

**Decided (the owner, 2026-12-02): bank 0's top 2 KB, `$00F800-$00FFFF` (`BANK0_SYS`), are the system's.**

| Address | Size | What |
|---|---|---|
| `$000000-$0000FF` | 256 bytes | emulation mode's direct page: a 1.x program's zero page. Native code puts its direct page anywhere in bank 0 |
| `$000100-$0001FF` | 256 bytes | emulation mode's stack |
| `$000200-$00F7FF` | 61.5 KB | free RAM: a 1.x program's memory ([below](#oodos-1x-programs-bank-0)) |
| `$00F800-$00FFDF` | 2 KB less 32 bytes | the system's: the native stack and direct page while a 1.x program runs, and the interrupts' entry code |
| `$00FFE0-$00FFEF` | 16 bytes | native mode's vectors: COP, BRK, ABORT, NMI and IRQ |
| `$00FFF0-$00FFFF` | 16 bytes | emulation mode's vectors: COP, ABORT, NMI, RESET and IRQ (with BRK) |

**Why there.** OODOS 1.0 already tells its programs that `$F800-$FFFF` is common memory, OODOS's, which a program
never writes, so a 1.x program in bank 0 leaves it alone without being told anything new. The vectors must be
there anyway, and the 2 KB beside them hold what OODOS 2.x needs in bank 0 while a 1.x program owns the rest: its
own stack and direct page, and the first instructions of each handler. The kickoff keeps the north bridge's common
hole "in kind" (its 8); batch 2 proposes that it goes as a remap and its read-only bit stays, as a
guard on this area ([the common hole's fate](#the-common-holes-fate)).

### The boot shadow ###

**Decided** (the kickoff's 14): the vectors come from ROM shadowed into RAM at boot, as the OO-1's did. At power-on
bank 0's RAM holds nothing, and the 65C816 fetches its reset vector from `$00FFFC`.

**Decided (the owner, 2026-12-02): at every reset the north bridge's boot shadow is on.** While it is on, the CPU's
reads of bank 0 come from the ROM's fixed page (`ROM_FIXED`, flash page 0), and its writes go to bank 0's RAM. So the reset vector
and the first instructions are the ROM's, and the ROM:

1. jumps to its own address in the top megabyte (a long jump), and runs from the ROM;
2. copies what bank 0 needs (the vectors, the system area's code) into bank 0's RAM: the reads by their ROM
   addresses, the writes by their bank 0 addresses;
3. turns the shadow off. From then on every vector comes from RAM.

The CPU never runs from bank 0 with the shadow on for longer than the jump. With /BOOTSEL held at reset (the bus spy
has loaded RAM, as on the OO-1), the shadow starts off and the CPU starts from the RAM's own vectors.

This is the OO-1's way (the BIOS copies itself into RAM, and the window it runs in turns to RAM) without the windows.
The register that turns the shadow off is BOOTCTL ([batch 2](#the-boot-shadows-register)); the rest of the boot
is [Boot](#boot).

### Apple IIe mode's memory ###

**Decided** (the kickoff's 4): the IIe's 64 KB, and 128 KB with auxiliary memory, mapped as the IIe's, and its
`$C000` I/O page. **Decided (the owner, 2026-12-02): in the same banks as on the OO-1,** with A20-A23 0:

| Bank | Physical | Apple IIe mode |
|---|---|---|
| `$00` | `$000000-$00FFFF` | main memory |
| `$01` | `$010000-$01FFFF` | auxiliary memory |
| `$02` | `$020000-$02FFFF` | the main language card's RAM (`$D000-$FFFF`) |
| `$03` | `$030000-$03FFFF` | the auxiliary language card's RAM |
| `$04` | `$040000-$04FFFF` | the main language card's second `$D000` bank, at `$04D000` |
| `$05` | `$050000-$05FFFF` | the auxiliary language card's second `$D000` bank, at `$05D000` |
| `$0E` | `$0EC000-$0EFFFF` (`APPLE_ROM`) | the IIe ROM image, `$C100-$FFFF` of it used, write-protected |

- **A0-A15 pass straight through,** and the north bridge drives A16-A23 from the IIe's switches (RAMRD, RAMWRT,
  ALTZP, 80STORE, the language card), as the OO-1's drove A16-A19 ([Apple II mode](#apple-ii-mode)). The CPU's
  own bank byte is ignored: IIe software never uses a long address, and a stray one stays inside the IIe's memory.
- **The `$C000` I/O page:** CPU addresses `$C000-$C0FF` are the IIe's soft switches, keyboard, speaker and game
  port, answered by the card whose module ID the bridge puts out (the USB card's, the Disk II's, the bridge's own
  switches); `$C100-$CFFF` are the slot ROMs, from the image in bank `$0E` or the Disk II's ROM at `$C600`. All as
  on the OO-1. In native mode none of this exists: `$00C000` is RAM.
- **Why these banks.** The IIgs ran IIe software in its banks `$00` and `$01` as well; the video card's Apple II
  snoop watches banks 0 and 1 as now; and the emulator's IIe mapping carries over unchanged. The cost: entering
  Apple IIe mode overwrites native bank 0. As on the OO-1, the mode is entered by a /RESET and left only by a hard
  reset, so nothing native would survive anyway.
- **Apple IIe mode as a whole** (its switches, the Disk II, the video modes) is batch 5's.

### OODOS 1.x programs: bank 0 ###

**Decided** (the kickoff's 12): OODOS 2.x runs 1.x's `.COM` programs in emulation mode, in a 64 KB bank.
**Decided (the owner, 2026-12-02): that bank is bank 0.** Emulation mode keeps the stack and direct page in bank 0, and an
interrupt in emulation mode sets the program bank to 0 and RTI never restores it ([the CPU](#the-cpu-the-w65c816s)).
So a 1.x program that takes interrupts runs in bank 0 itself, with OODOS 2.x's native code in other banks and its
entry in bank 0's system area, which 1.x programs already leave alone.

- **One 1.x program at a time,** then. Several at once, each in a bank of its own, would need the north bridge to
  relocate bank 0 for each (as Apple IIe mode's switches already move a cycle's upper bits), with the vectors and
  the system area kept in the true bank 0. **Not in the first OO-2** (the owner, 2026-12-02); later, the north
  bridge's and OODOS's phase E1.
- **A 1.x program that polls the VIA's timer 1** reads it at its OO-1 address in bank 0, which on the OO-2 is RAM.
  Whether OODOS 2.x offers such programs a view of the OO-1's I/O at `$00C000-$00C7FF`, through the bridge, is left
  to OODOS's phase E1 with batch 2 (the owner, 2026-12-02); batch 2 proposes the hardware side, EMUCTL's IOVIEW
  ([the north bridge](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)).

### The SNES mode's map, reserved ###

**Reserved** (the kickoff's 15): nothing is designed. A SNES program addresses the 24-bit space as the console's
own map, not the OO-2's, so a SNES mode would be a translation in the north bridge, as Apple IIe mode is. It would
need:

- **the cartridge's ROM image,** loaded into RAM from the user's file, mapped in either of the two common ways:
  32 KB of ROM in the upper half of each bank (the "LoROM" style), or whole 64 KB banks in the upper banks with
  their upper halves mirrored into the lower banks (the "HiROM" style), each with its mirror in banks `$80` and up;
- **the console's 128 KB of work RAM** in banks `$7E-$7F`, with its first 8 KB mirrored into the low banks;
- **the cartridge's battery-backed RAM,** where each style puts it;
- **the console's I/O** in the low banks, at `$2100-$21FF` (the picture chip and the sound ports) and
  `$4200-$43FF` (the CPU's own registers and its DMA), sent to the video card's SNES mode, the sound card's and a
  DMA model;
- **the CPU's speed chosen by the address** (the fast and slow ROM regions and the I/O's slowest), in the SNES
  clock domain ([above](#the-snes-domain-reserved));
- **the whole 16 MB of the CPU's view, the top megabyte included:** the SNES map has no top-megabyte hole, so the
  OO-2's ROM, I/O and aperture are out of the CPU's sight while it runs, and a way back (a reset, an NMI the bridge
  takes, a register) has room left by batch 2 ([mode switching](#mode-switching));
- **RAM for it all:** the ROM image (up to 4 MB in the two plain styles, and 6 MB in the largest cartridges, which
  extend the second), the work RAM and the battery RAM, well inside the 15 MB.

**Reserved now:** a mode in the north bridge's mode register (MODE's bit 2, [batch 2](#mode-switching)), the SNES clock domain (above) and this list.

### What the OO-2 drops: the windows ###

**Deleted (OO-2, decided 2026-12-02, the plan's question 2).** A 65C816 reaches all 16 MB by its own 24-bit
addresses, so the OO-2 has no banking windows. These are gone, with their equates in backplane.inc; the history and
oo-1 v1.0.1 keep them:

- the four 16 KB windows, WIN0-WIN3, and their format's ROM, RO and BLOCK fields;
- VEC, the mapping of `$C000-$FFFF` for a vector fetch;
- the new bus's A20-A23 for the windows and VEC (WIN0H-WIN3H, VECH), and MAP with its AP8, the aperture's old
  place in bank 8;
- the window shadow on an IRQ's or a BRK's vector fetch (north bridge revision 4: SHCTL, SHBLK, SHW0, SHW1H,
  SHEXIT), which existed for the 6502's windows (the kickoff's 8);
- the note "Future: a 65C816 and 16 MB", which this map makes the design: the bank byte latched on the CPU card,
  the wider bus (already built), a region set aside for ROM and I/O, and no window registers to widen.

What the windows also gave, and where it goes:

- **The ROM in the CPU's view** is at `ROM_BASE`, by its address: the fixed page and three slots.
- **Read-only RAM** (a window's RO bit): the Apple IIe ROM image stays write-protected in Apple IIe mode; batch 2
  adds a guard on bank 0's system area for emulation-mode code, EMUCTL's SYSRO
  ([the north bridge](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)).
- **The I/O hole in every mapping** becomes the I/O region in the top megabyte, reached by long addresses or by the
  data bank.
- **The common hole** (north bridge revision 3's `$F800-$FFFF` whatever W3 held): the kickoff keeps it in kind (its
  8); batch 2 proposes it goes as a remap, its RO kept as SYSRO
  ([the common hole's fate](#the-common-holes-fate)). Bank 0's system area ([above](#bank-0)) is where it acts.

<a id="north-bridge-registers"></a>

### The north bridge ###

**OO-2 (decided 2026-12-02, [the kickoff](kickoff.md)'s 6 and 8, and batch 1's dispositions 3, 5, 7 and 9):** the
north bridge is redesigned for the 65C816. It keeps the timebase, the random number chip and the DS3231 real-time
clock; it gives vectored interrupts (revision 4's stage that waited for a 65816); the window shadow goes with the
windows. It holds the boot shadow, the three ROM slots' page registers and Apple IIe mode's map, as batch 1 placed
them. **OO-2 (decided 2026-12-02, batch 2's dispositions):** everything in this section that names a register, an offset, a bit or a reset value, and the
common hole's fate ([below](#the-common-holes-fate)): batch 2's open points 1, 7, 8, 10, 11, 18 and 19.

It is on the CPU card, beside the CPU, the bank-byte latch, the clock's divider, the DS3231, the random source's
chip, the flash and the DMA controller. It holds:

- the divider of the 71.59 MHz master ([CPU and clocks](#the-clock-1023-mhz)), the bank-byte latch's timing and
  the wait states ([the bus](#wait-states-and-the-read-budget));
- the decode: a CPU cycle's address to a RAM cycle, the aperture, the ROM, an I/O cycle with its module ID, or
  nothing ([module decode](#module-decode));
- the boot shadow, the ROM's page registers and the flash's write enable;
- Apple IIe mode's map and switches ([Apple II mode](#apple-ii-mode)), and the mode register;
- the interrupt poll and the IRQ vector ([Interrupts](#interrupts));
- the emulation-mode controls for OODOS 1.x's programs: the OO-1's I/O view and the system area's guard;
- the real-time clock's I²C engine, the random source's, and the timebase.

**The part** stays open, as on the OO-1: an FPGA with level shifting is the likelier, since the random source's
engine and a divider counting a 71.59 MHz master are already tight in two CPLDs. *To check* with the part: the
divider at 71.59 MHz (the OO-1's ATF1508AS-7 was rated at about twice the OO-1's 57.27 MHz, and this is 25% more).

#### Its registers ####

**OO-2 (decided 2026-12-02, batch 2's dispositions).** The bridge keeps module ID `0xD`, so its registers are the 4 KB block at
`IO_BASE` + `$D000`, `$F8D000` (`NB`). Like every block, its first 128 bytes hold its registers and `+$7F` its ID
byte ([module decode](#module-decode)); the rest of the block reads `$FF` and drops writes. While the CPU reads or
writes it, the bridge puts `0xD` on PS0-PS3, so no card answers, and takes one I/O wait state, as for any card.
Offsets carried from the OO-1 keep their places where nothing forces a move, so the RTC, the random source and the
timebase keep their OO-1 offsets.

| Offset | Name | Access | Purpose | Reset |
|---|---|---|---|---|
| `$00` | IVBASEL | read/write | the IRQ vector table's address in bank 0, low byte; bits 5-0 read 0 (the table is 64 bytes, aligned) ([vectored IRQs](#vectored-irqs)) | `$80` |
| `$01` | IVBASEH | read/write | its high byte | `$FF`: the table at `$00FF80`, in the system area (with the boot shadow on, in the ROM's fixed page) |
| `$02` | IRQWHO | read | **runs the interrupt poll** and gives the ID it would vector to: bits 3-0 the interrupting ID of highest priority; **bit 7 NONE**, no card interrupting (bits 3-0 then read `$F`). For emulation-mode entry code, which gets no vectored IRQ | |
| `$03` | EMUCTL | read/write | for code in emulation mode, OODOS 1.x's programs ([below](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)). **Bit 7 IOVIEW:** CPU cycles to `$00C000-$00C7FF` in emulation mode go to the OO-1's I/O view. **Bit 6 SYSRO:** CPU writes to `$00F800-$00FFFF` (`BANK0_SYS`) in emulation mode are dropped. **Bit 5 ABORT:** a write SYSRO drops also pulls the CPU's ABORTB. Bits 4-0 read 0 | `$00` at every reset |
| `$04` | BOOTCTL | read/write | **bit 0 SHADOW:** the boot shadow is on ([below](#the-boot-shadows-register)); write 0 to turn it off; a write of 1 is ignored, so only a reset turns it on. Bits 7-1 read 0 | 1; 0 with /BOOTSEL held |
| `$05` | MODE | read/write | **bit 0 APPLE:** writing 1 enters Apple IIe mode (its map, the ÷70/÷80 clock, a /RESET pulse); only a hard reset clears it. **Bit 2 SNES:** reserved for a SNES mode; reads 0, a write of 1 is ignored. Bits 1 and 7-3 read 0 (the OO-1's TURBO, bit 1, is gone) | `$00` after a hard reset |
| `$06` | STATUS | read | bit 0 BOOTSEL: the machine started from RAM (/BOOTSEL); bit 1 POWERON: the last reset was the power-on one; bits 7-4 the bridge's revision (5) | |
| `$07` | RTCCTL | read/write | the real-time clock, as the OO-1's ([below](#real-time-clock)): bit 7 TICK, bit 6 TIE (reads 0, writes ignored), bit 5 ALARM, bit 2 LOST, bit 1 SET, bit 0 BUSY | as the OO-1's |
| `$08` | IRQL | read | the interrupt poll, IDs 0-7: bit n 0 while ID n interrupts | |
| `$09` | IRQH | read | IDs 8-F: bit n 0 while ID 8 + n interrupts | |
| `$0A`-`$0C` | ROMPG0-ROMPG2 | read/write | the flash page slot 0, 1 or 2 shows: bits 4-0 the page, 0-31; bits 7-5 read 0 ([below](#the-roms-page-registers)) | 1, 2 and 3 |
| `$0D` | ROMCTL | read/write | **bit 0 FLWE:** CPU writes to the ROM's region reach the flash (0: they are dropped). Bits 7-1 read 0 | `$00` |
| `$10`-`$16` | SEC-YEAR | read/write | the time, BCD, as the DS3231's `$00-$06`; reading SEC latches all seven and MSS | |
| `$17` | RTCREG | read/write | a DS3231 register number, for RTCDATA | `$00` |
| `$18` | RTCDATA | read/write | that DS3231 register, through the bridge; wait for BUSY clear | |
| `$19`-`$1B` | RNGST, RNGCNT, RNGDATA | | the random source ([below](#the-random-sources-registers)) | |
| `$1C`-`$1D` | MSSL, MSSH | read | milliseconds into the DS3231's second, 0-999, from SEC's latch ([the timebase](#the-timebase)) | |
| `$28` | TBCTL | read/write | the tick: MSF, OVR, MSIE, SYNC ([the timebase](#the-tick)) | MSF, OVR, MSIE 0 |
| `$29`-`$2C` | MS0-MS3 | read | the millisecond counter; reading MS0 latches MS1-MS3 and TBSUB | 0 at a hard reset |
| `$2D`-`$2E` | TBSUBL, TBSUBH | read | native cycles since the tick, 0-10,227, from MS0's latch | |
| `$2F` | MIRCTL | read/write | the millisecond mirror on DMA channel 7: bit 7 MIRE, bit 6 MLATE ([below](#the-millisecond-mirror)) | `$00` |
| `$30`-`$31` | TBDIVL, TBDIVH | read/write | the tick hook's divider: MSF every n-th tick ([below](#the-tick-hooks-divider)) | `$0001` |
| `$40`-`$4F` | | | reserved for a dual-CPU CPU card (the kickoff's 19): per-CPU interrupt routing, mailboxes and locks. Read `$FF`, writes ignored | |
| `$7F` | ID | read | **`$D5`**: module D, revision 5, the OO-2's | |

Every other offset in the first 128 bytes is free: it reads `$FF` and drops writes.

**backplane.inc** names each register `NB_` and its name: `NB`, `NB_IVBASEL`, `NB_IVBASEH`, `NB_IRQWHO`, `NB_EMUCTL`,
`NB_BOOTCTL`, `NB_MODE`, `NB_STATUS`, `NB_RTCCTL`, `NB_IRQL`, `NB_IRQH`, `NB_ROMPG0`, `NB_ROMPG1`, `NB_ROMPG2`,
`NB_ROMCTL`, `NB_SEC`, `NB_MIN`, `NB_HOUR`, `NB_DAY`, `NB_DATE`, `NB_MONTH`, `NB_YEAR`, `NB_RTCREG`, `NB_RTCDATA`,
`NB_RNGST`, `NB_RNGCNT`, `NB_RNGDATA`, `NB_MSSL`, `NB_MSSH`, `NB_TBCTL`, `NB_MS0`, `NB_MS1`, `NB_MS2`, `NB_MS3`,
`NB_TBSUBL`, `NB_TBSUBH`, `NB_MIRCTL`, `NB_TBDIVL`, `NB_TBDIVH`, `NB_ID`. The values: `NB_ID_V5`, `NB_IV_ENTRY`,
`NB_IV_SPURIOUS`, `NB_IRQWHO_NONE`, `NB_EMU_IOVIEW`, `NB_EMU_SYSRO`, `NB_EMU_ABORT`, `NB_BOOT_SHADOW`,
`NB_MODE_APPLE`, `NB_STATUS_BOOTSEL`, `NB_STATUS_POWERON`, `NB_ROM_FLWE`, `NB_RTC_TICK`, `NB_RTC_ALARM`,
`NB_RTC_LOST`, `NB_RTC_SET`, `NB_RTC_BUSY`, `NB_RNG_READY`, `NB_RNG_CHIP`, `NB_RNG_LOCKED`, `NB_RNG_FAULT`,
`NB_RNG_BUSY`, `NB_RNG_DRAW`, `NB_TB_MSF`, `NB_TB_OVR`, `NB_TB_MSIE`, `NB_TB_SYNC`, `NB_MIR_MIRE`, `NB_MIR_MLATE`,
`NB_IRQ_VIA`, `NB_IRQ_DMA`, `NB_IRQ_VIDEO`, `NB_IRQ_SOUND`, `NB_IRQ_USB`, `NB_IRQ_NB`. The interrupt poll's bits are
[Interrupts'](#a-cards-interrupt-on-the-bus).

**Read side effects,** as on the OO-1: SEC and MS0 latch, RNGDATA gives up its byte, and IRQWHO, IRQL and IRQH each
make a poll cycle. Read them with a load (LDA, LDX or LDY) with an 8-bit accumulator or index, never a
read-modify-write or a 16-bit read: in native mode a 16-bit load reads two registers, and the second's side effect
happens too.

<a id="the-north-bridge-revision-4"></a>

#### What revision 4 carries, and what goes ####

**OO-2 (decided 2026-12-02, batch 2's dispositions),** within what the kickoff's 8 and batch 1 decided:

| Revision 4's | On the OO-2 | Why |
|---|---|---|
| The windows, VEC, WIN0H-WIN3H, VECH, MAP and AP8 | **gone** (batch 1) | the 65C816 reaches 16 MB by its own addresses |
| The window shadow (SHCTL, SHBLK, SHW0, SHW1H, SHEXIT) | **gone** (the kickoff's 8, batch 1) | it existed for the 6502's windows |
| The common hole (HOLE) | **gone as a remap;** its RO kept in kind as SYSRO | [below](#the-common-holes-fate) |
| WAIT0-WAIT3, the per-module wait states | **gone** | every card asks by /WAIT; the bridge's one I/O wait state is fixed ([the bus](#wait-states-and-the-read-budget)) |
| MODE's TURBO | **gone** | the native clock is the only fast one |
| MODE's APPLE, STATUS, IRQL, IRQH | carried | IRQL and IRQH read a 16-line poll ([Interrupts](#interrupts)) |
| The RTC: RTCCTL, SEC-YEAR, RTCREG, RTCDATA, MSS | carried, unchanged | the kickoff's 8 |
| The random source: RNGST, RNGCNT, RNGDATA | carried, unchanged | the kickoff's 8 |
| The timebase: TBCTL, MS0-MS3, TBSUB | carried; TBSUB counts 10.23 MHz cycles | the kickoff's 8 |
| The millisecond mirror (MIRCTL) and the tick hook's divider (TBDIV) | carried | revision 4's stage 1; cheap, and each saves an interrupt a millisecond |
| Stage 4: vectored IRQs | **new** (IVBASE, IRQWHO) | the kickoff's 6 |
| The boot shadow, the ROM's pages, the flash's write enable | **new** (BOOTCTL, ROMPG0-ROMPG2, ROMCTL) | batch 1's dispositions 3 and 5 |
| The OO-1's I/O view and the system area's guard | **new** (EMUCTL) | batch 1's disposition 7, for OODOS E1 |
| A SNES mode, a dual-CPU CPU card | **reserved** (MODE's bit 2, `$40-$4F`) | the kickoff's 15 and 19 |

#### Mode switching ####

**OO-2 (decided 2026-12-02): native, Apple IIe, and a SNES mode reserved** ([Overview](#overview)). **OO-2
(decided 2026-12-02, batch 2's dispositions):** how the register works.

- **Native** is the mode after every hard reset: MODE `$00`, the CPU starting in emulation mode as every 65C816
  does, and the ROM putting it in native mode at once.
- **Apple IIe mode** is entered as on the OO-1: software writes MODE's APPLE; the bridge switches the map to the
  IIe's ([Apple IIe mode's memory](#apple-iie-modes-memory)), changes the divider to ÷70 with the 65th cycle ÷80 at
  a cycle boundary, drives AMODE on the backplane, and pulses /RESET, so the CPU starts again in emulation mode from
  the IIe ROM image's reset vector. Only a hard reset leaves it (the reset button, the Console card's START, the
  power). While APPLE is set the bridge's registers, the I/O region and the top megabyte are out of the CPU's sight:
  the IIe's map has no long addresses, and its `$C000` page is the IIe's.
- **A SNES mode is reserved** in MODE's bit 2, which reads 0 and ignores a 1 (the way back below stays **proposed,
  for the SNES mode's design**). Room is left for what batch 1 asked:
  the map's translation (a mode of the bridge, as Apple IIe mode is), the SNES clock domain on the divider's input,
  and **a way back.** The SNES map has no top megabyte, so a SNES mode's way back would be a hard reset, as Apple IIe
  mode's is, or an NMI the bridge takes on a key (the USB card's Pause/Break) with the OO-2's map put back for its
  handler. Which, is the SNES mode's own design.

#### The boot shadow's register ####

**OO-2 (decided 2026-12-02, batch 1's 5):** at every reset the shadow is on; while on, the CPU's reads of bank 0 come
from the ROM's fixed page (flash page 0) and its writes go to bank 0's RAM; the ROM turns it off
([the boot shadow](#the-boot-shadow)). **OO-2 (decided 2026-12-02, batch 2's dispositions): BOOTCTL's SHADOW bit.**

- **Reset:** 1 at every reset (power-on, a hard reset), 0 if /BOOTSEL is held (the bus spy has loaded RAM). The
  /RESET pulse that enters Apple IIe mode leaves it 0: Apple IIe mode's map comes first anyway.
- **Turning it off:** a write of 0, which takes effect on the next cycle. A write of 1 is ignored: nothing but a
  reset turns the shadow on again, so a program can't hide bank 0's RAM by a stray write.
- **What it covers:** the CPU's reads of `$000000-$00FFFF`, opcode fetches and vector pulls included. Not DMA (a
  channel always reaches bank 0's RAM) and not the Console card or the bus spy, which drive physical addresses.

#### The ROM's page registers ####

**OO-2 (decided 2026-12-02, batch 1's 3):** a 2 MB flash of 32 pages of 64 KB, page 0 always at `ROM_FIXED`, three
slots at `ROM_SLOT0`-`ROM_SLOT2` each with a page register in the bridge, and DMA reading any page directly.
**OO-2 (decided 2026-12-02, batch 2's dispositions):** the registers.

- **ROMPG0-ROMPG2** name the page each slot shows, 0-31 in bits 4-0. A slot may show any page, page 0 included (a
  second view of the fixed page) or the same page as another slot.
- **At reset** they are 1, 2 and 3, so `$FC0000-$FFFFFF` is pages 1, 2, 3 and 0: the ROM's first 256 KB in one run,
  which is all a small ROM needs to see without switching.
- **A write takes effect on the next cycle.** The fixed page holds the switch routine (batch 1), and code in a slot
  never switches its own slot.
- **The flash is written** only with ROMCTL's FLWE set. With it clear (its reset value), a CPU write anywhere in
  `ROM_BASE`-`$FFFFFF` is dropped, so no stray write can start a command sequence; the flash update sets it for its
  run and clears it after. Each page is written through a slot; the fixed page through `ROM_FIXED`.
- **How DMA names a page:** not through a slot, but by a flash address of its own: a channel's ADDR (or DEST) with
  its space set to the flash ([DMA](#dma)) is a 21-bit offset into the 2 MB, the page in bits 20-16.
- **The flash is 16 bits wide** on the CPU card (as the OO-1's ROM A was, two halves), so a DMA read of it with WIDE
  moves words.

**The pages' layout** is batch 1's "batch 2's or the ROM work's". **Decided 2026-12-02 (batch 2's 11) as a starting
point; proposed in its detail, for the ROM work,** which may move anything inside the BIOS's pages:

| Pages | What |
|---|---|
| 0 | the BIOS's core: the vectors the boot shadow shows, the jump table, the interrupts' entry while the ROM runs, the page switch |
| 1-3 | the rest of the BIOS (the monitor, the drivers), in slots 0-2 at reset |
| 4 | the Apple IIe ROM images 0-3, 16 KB each, written by the flash update from the user's files |
| 5 | their character sets, 8 KB each, and the font |
| 6-7 | the diagnostics |
| 8-11 | the boot splash's samples |
| 12-31 | free, erased: 1.25 MB for later (a SNES mode's support, the network boot, OODOS in ROM) |

#### Emulation mode: the OO-1's I/O view and the system area's guard ####

**OO-2 (decided 2026-12-02, batch 1's 6 and 7):** OODOS 1.x's programs run in bank 0, one at a time; whether OODOS
2.x offers them the OO-1's I/O at `$00C000-$00C7FF` is OODOS E1's, with batch 2. **OO-2 (decided 2026-12-02, batch 2's dispositions):
the hardware side,** EMUCTL. OODOS's side, whether and when it sets the bits, is still OODOS E1's.

- **IOVIEW.** With it set, the CPU's cycles to `$00C000-$00C7FF` **in emulation mode** (the CPU's E pin high) are
  I/O cycles to the OO-1's layout: `$00C000 + n × $80 + r` goes to module *n*'s block at `$F80000 + n × $1000 + r`,
  for *r* below `$80`. Since every card keeps its OO-1 registers in its block's first 128 bytes
  ([module decode](#module-decode)), a 1.x program reads the VIA's timer 1 at `$00C344`, as it did on the OO-1. Each
  such cycle takes the I/O wait state. In native mode `$00C000` stays RAM, IOVIEW or not, and DMA always reaches the
  RAM there.
- **SYSRO** drops the CPU's writes to bank 0's system area, `BANK0_SYS` (`$00F800-$00FFFF`), in emulation mode: the
  OO-1's rule that a program never writes common memory, kept by hardware. Native code, OODOS 2.x's, writes there
  freely; its entry code, which starts in emulation mode, switches to native mode before it writes the system area.
- **ABORT** makes a dropped write also pull the 65C816's ABORTB, so OODOS 2.x can stop the program that wrote
  ([ABORT](#abort)). Without it the write is lost silently.
- **All three are 0 at every reset,** so the ROM and Apple IIe mode never meet them.

**The bank-0 relocation register** (several 1.x programs at once, each in its own bank) is **not in the first
OO-2** (the owner, 2026-12-02, batch 1's 6): nothing here reserves it, and the room at `$40-$4F` is a dual-CPU CPU card's.

<a id="the-common-hole"></a>

#### The common hole's fate ####

**OO-2 (decided 2026-12-02, batch 2's dispositions): the common hole goes as a remap; its read-only bit stays in kind, as SYSRO.** The
kickoff keeps it "in kind" (its 8). What it did on the OO-1, and what is left of each on a flat map:

| The OO-1's hole | On the OO-2 |
|---|---|
| One copy of common memory (`$F800-$FFFF`), whatever block W3 held: no block needed its own | **No job left.** There are no windows: `$00F800-$00FFFF` is always the same RAM, and a far call is a `JSL` to any bank |
| The vectors common memory's, whatever VEC held | **No job left.** The 65C816 takes every vector from bank 0, and bank 0 is always bank 0 |
| RO: the CPU's writes into common memory dropped | **Kept in kind: EMUCTL's SYSRO,** for emulation-mode code ([above](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)) |
| Off at every reset, so the ROM never ran under it | the same: EMUCTL is 0 at every reset |

So HOLE, its BLOCK field and its decode are not carried. Bank 0's system area (`BANK0_SYS`, batch 1's 4) is where the
hole's work now happens, by the address alone.

<a id="the-north-bridge-revision-3"></a>

#### The timebase ####

**OO-2 (decided 2026-12-02, the kickoff's 8):** the timebase is kept. **OO-2 (decided 2026-12-02, batch 2's dispositions):** as revision
4's, with its figures in native cycles at 10.23 MHz.

<a id="the-tick"></a>

**The tick.** The bridge counts OSC, the backplane's 14.31818 MHz (exactly 315/22 MHz), which runs in every mode.
A millisecond is 14,318 2/11 OSC clocks, so in every 11 ms nine periods are 14,318 clocks and two are 14,319:
**the k-th tick comes ⌊157,500 k / 11⌋ OSC clocks after the counter started.** No error builds up in the bridge; its
only drift is the crystal's, which the DS3231's second corrects for the time of day.

- **In native cycles** (seven OSC clocks in five), a millisecond is 10,227 3/11 cycles: a period is 10,227 or
  10,228 cycles, 112,500 in every 11 ms. (On the OO-1, at 8.18 MHz, it was 8,181 or 8,182.)
- **At each tick** the bridge adds 1 to the millisecond counter and sets **MSF**; if MSF was still set it sets
  **OVR** too. **MSIE** with MSF pulls the bridge's interrupt, ID `0xD`.
- **TBCTL** is the OO-1's: bit 7 MSF and bit 6 OVR, each cleared by writing 1; bit 5 MSIE, as written; bit 4 SYNC,
  read-only; a read clears nothing, so a read-modify-write is safe here (unlike RTCCTL).

**The millisecond counter.** MS0-MS3 hold a 32-bit count, low byte first, cleared at a hard reset and started at
/RESET's release; a /RESET pulse (entering Apple IIe mode) leaves it running. It goes round after 2³² ms, 49.7 days.
Reading MS0 latches MS1-MS3 and TBSUB, so the bytes are one moment's: read MS0 first, and don't let another reader
in between.

**TBSUB** (TBSUBL, TBSUBH) is how far into the millisecond the latch was taken, **in native cycles since the tick:
0-10,227** at 10.23 MHz, counted from the master (the OO-1's question 6, [clock-8mhz.md](clock-8mhz.md#open-questions),
answered for the OO-2). It is for timing code to the cycle, as OODOS's debug build did.

<a id="the-time-to-the-millisecond"></a>

**The time to the millisecond.** MSS (MSSL, MSSH) is the milliseconds into the DS3231's current second, 0-999,
counted from SQW's falling edge by a divider of its own, latched with SEC, held at 999 if a second runs long, and
in step (TBCTL's SYNC) from the first edge after power-on until 1.1 s pass without one. As the OO-1's: the time in
SEC-YEAR and MSS change together, so a read is never the old second with the new second's milliseconds.

<a id="the-1-hz-tick"></a>

**The 1 Hz TICK** stays a flag, not an interrupt: RTCCTL's TIE reads 0 and ignores writes, as on the OO-1's
revision 3 on.

<a id="the-millisecond-mirror"></a>

**The millisecond mirror.** With MIRCTL's MIRE set, each tick asks DMA channel 7, by a line of its own on the CPU
card (not /DREQ), to write MS0-MS3 to memory: four fly-by bytes from a latch of the mirror's own, in a take of 5
cycles a millisecond. A tick while a request waits sets MLATE (write 1 to clear). Channel 7 is programmed as any
channel, with CARD's module `0xD` ([DMA](#dma)); with the OO-2's 24-bit ADDR the copy goes anywhere in 16 MB, or to
the hidden RAM.

<a id="the-tick-hooks-divider"></a>

**The tick hook's divider.** TBDIV (TBDIVL, then TBDIVH, which loads it and restarts the count) is a period n: MSF is
set at every n-th tick, never at n = 0; 1 at reset, the plain tick. With the mirror keeping a counter in memory,
software that wants only a hook every n milliseconds takes one interrupt in n.

**Resets and Apple IIe mode.** Any reset, the /RESET pulse included, clears MSF, OVR, MSIE, MIRCTL and sets TBDIV
to 1; the counter runs on through a pulse. Apple IIe mode sees none of it: the counter counts OSC, not PHI2.

**What it costs** is revision 4's: a 14-bit divider with its 2-in-11 step, a 32-bit counter with a 46-bit latch,
MSS's two 10-bit counts, the mirror's latch and request, and a 16-bit down-counter. TBSUB grows to 14 bits, which it
already had room for.

### Apple II mode ###

**OO-2 (decided 2026-12-02, the kickoff's 4 and batch 1's 8):** the north bridge holds Apple IIe mode's map, in banks
`$00`-`$05` and `$0E` with A20-A23 0 ([the memory map](#apple-iie-modes-memory)), and the IIe's soft switches.
**OO-2 (decided 2026-12-02, batch 2's dispositions):** MODE's APPLE enters the mode, with the ÷70/÷80 clock, AMODE
and a /RESET pulse ([mode switching](#mode-switching)). **OO-2 (proposed, for the owner):** the rest of this
subsection, which carries the OO-1's rules with A16-A23 where the OO-1 drove A16-A19. The mode as a whole (entering
it, the CPU in emulation mode, what each card does) is [Apple IIe Mode](#apple-iie-mode).

While APPLE is set, A0-A15 pass straight through and the bridge drives A16-A23 by the IIe's own rules; the CPU's bank
byte is ignored. This is the IIe's design: auxiliary memory is the same addresses in the next bank.

- **RAMRD, RAMWRT** (`$C002-$C005`): bank `$00` or `$01` for `$0200-$BFFF`, separately for reads and writes.
- **ALTZP** (`$C008/$C009`): bank `$00` or `$01` for `$0000-$01FF`, and the main or auxiliary language card for
  `$D000-$FFFF`.
- **80STORE with PAGE2** (`$C000/$C001`, `$C054/$C055`), and **HIRES** (`$C056/$C057`): bank `$00` or `$01` for text
  page 1 and, with HIRES on, hi-res page 1, whatever RAMRD and RAMWRT say.
- **The language card** (`$C080-$C08F`): RAM in bank `$02` (main) or `$03` (auxiliary), or the ROM image in bank
  `$0E`; read and write chosen apart, with the two-read rule for write enable. The second 4 KB `$D000` bank is at
  `$D000` of bank `$04` (main) or `$05` (auxiliary). So every IIe address is A0-A15 passed through, and the bridge
  chooses only the bank.
- **The ROM image** (`APPLE_ROM`, `$0EC000-$0EFFFF`) is read-only in the mode: the bridge drops the CPU's writes to
  bank `$0E`. The ROM loads it before the mode starts ([entering it](#entering-it)).
- **The status reads,** `$C011-$C01F`: the bridge drives bit 7 with a switch's state, and the USB card bits 0-6 with
  its keyboard latch, as on a IIe, where a few programs read those bits. The bridge sets bit 7 as the byte passes the
  CPU card, so the USB card answers the cycle alone.
- **`$C019`, the vertical blank,** reads bit 7 = 0 during lines 192-261 of the IIe's 262, counted by the bridge in
  the mode's own cycles (65 a line, 17,030 a frame): the clock's divider already counts them, so the flag is in step
  with the CPU, as a IIe's is. **Proposed, for the owner:** the bridge counts it, where the OO-1's text had the video
  card drive it; the card's display isn't locked to the CPU (batch 4's [Video](#video)), and the emulator already
  counts it in CPU cycles.

**Who answers the `$C000` page.** In the mode, CPU addresses `$C000-$CFFF` are I/O cycles or the ROM image's, sent by
the bridge:

| IIe address | What | Answered by (PS0-PS3) |
|---|---|---|
| `$C000-$C00F`, read | the keyboard, with its strobe | the USB card (`0xB`) |
| `$C000-$C00F`, write | the memory and display switches | the bridge (`0xD`) |
| `$C010` | clears the strobe; bit 7 a key held | the USB card |
| `$C011-$C01F`, read | the switches' states in bit 7, the keyboard latch in bits 0-6 | the USB card, bit 7 from the bridge |
| `$C020-$C02F` | the cassette output: nothing | none: `$FF` |
| `$C030-$C03F` | the speaker | the USB card |
| `$C050-$C05F` | the display switches (and the annunciators, which the OO-2 doesn't have) | the bridge; the video card watches the cycle |
| `$C060-$C067` | the cassette input (`$FF`), the buttons (`$C061-$C063`), the paddles' timers (`$C064-$C067`), in bit 7 | the USB card |
| `$C070-$C07F` | the paddles' trigger | the USB card |
| `$C080-$C08F` | the language card | the bridge |
| `$C090-$C0DF`, `$C0F0-$C0FF` | slots 1-5 and 7: empty | none: `$FF` |
| `$C0E0-$C0EF` | slot 6: the Disk II's switches | the Disk II (`0xC`) |
| `$C100-$CFFF` | the slots' ROMs: the image's own (INTCXROM, SLOTC3ROM, INTC8ROM) from bank `$0E`, or slot 6's boot ROM at `$C600` | the RAM card (a memory read of bank `$0E`), or the Disk II |

The video card watches the display switches' cycles (`$C050-$C05F`, `$C00C-$C00F`), reads as well as writes, since
those switches change on either.

**Decided (2026-10-24, the OO-1's, carried as the emulator models it),** where the IIe's own manuals leave room:

- The language card enables writing on two *reads* in a row of an odd `$C08x` address; an even address, or a write to
  an odd one, clears it. /RESET leaves it reading ROM and writing RAM bank `$02`, as a IIe's MMU does.
- /RESET also turns off 80STORE, RAMRD, RAMWRT, INTCXROM, ALTZP, SLOTC3ROM, INTC8ROM, 80COL and ALTCHARSET, and
  sets text mode. APPLE survives it.
- Empty slots, the cassette and other unused reads return `$FF` (no floating-bus video data).

**The video side** (the character ROM, the colours, the modes) is the video card's, batch 4's ([Video](#video)).

### Real-time clock ###

**OO-2 (decided 2026-12-02, the kickoff's 8): the DS3231 behind the bridge's I²C, as it is.** The OO-1's design
(decided 2026-10-26) carries unchanged: the registers keep their offsets in the bridge's block
([its registers](#its-registers)), and only the cycle counts below change with the clock.

**Decided (2026-10-26).** The DS3231 on the CPU card belongs to the north bridge:

- **At power-on** the bridge sets the DS3231's square wave to 1 Hz (INTCN 0, RS 00) and reads the time. On every
  falling edge of SQW it reads the seven time registers again into SEC–YEAR and sets TICK. The DS3231 holds its
  RST low for about 250 ms after VCC rises; its RST doesn't gate I²C (the data sheet; an earlier draft of this said
  it did), so it is the bridge that orders power-on: /RESET stays held until the bridge's own set-up is done, the
  DS3231's and the random source's ([the random source on the bridge](#the-random-source-on-the-bridge)).
- **Alarms:** INT and SQW share a pin and the bridge needs SQW, so alarms can't use it. The bridge reads the
  DS3231's status each second instead and sets ALARM and TICK when A1F or A2F is set; software clears the flag
  through RTCREG/RTCDATA. The bridge keeps INTCN, RS2 and RS1 at 0 on RTCDATA writes to the control register, so
  software can't take SQW from it.
- **Setting the time:** write SEC–YEAR, then SET. The bridge writes them to the DS3231 (BUSY meanwhile), which
  restarts its second from the write, and clears OSF, so LOST goes off.
- **Anything else** (the alarms, the control and status registers, the aging offset, the temperature) goes through
  RTCREG and RTCDATA, one register at a time.
- **The emulator** counts the DS3231's time in emulated cycles from the host's clock at power-on, so tests are
  repeatable and the tick keeps the CPU's time. It keeps the time across /RESET, as the battery does. Where the
  emulator can fall behind real time (the WebUI: a slow browser, a background tab, a pause, the power off), it steps
  the count by whole seconds, to the nearest, once it is 2 s out from the host's clock, keeping the second's phase;
  a time someone set is kept as its difference from the host's clock. Not at Max, which runs ahead by design
  (2026-10-27).

**Decided (2026-10-26), as the emulator models it,** where the above leaves room:

- **Timing.** The bridge does one I²C transaction at a time, at 400 kHz: 9 bits a byte and one for each START,
  repeated START and STOP. BUSY is set from the request to the end, and the effect lands at the end. The second's read
  (the seven time registers, then the status) is 132 bits, 330 µs, 3,375 cycles at 10.23 MHz; SET (the seven, then the
  status) 112; an RTCDATA read 39, a write and its read-back 68. An SQW edge while that second's read is still waiting
  is missed.
- **At power-on** the bridge sets the DS3231 up and reads the time while /RESET is still held, so the first
  instruction finds a valid time and BUSY clear. The emulated chip is ready at once: RST's 250 ms isn't modelled. It
  clears only INTCN and RS2–RS1, keeping the rest of the control register. A hard reset that is not a power-on doesn't
  set it up again; any reset clears TICK, TIE and RTCREG, and leaves LOST and ALARM to the DS3231's status.
- **SEC–YEAR writes** go to a holding copy, which SET sends; reads always give the time. SET is a strobe that reads 0;
  BUSY is on from the SET write until the send is done, and SEC–YEAR then hold what it sent. A TICK written back as
  read would still clear it, so software writes RTCCTL with the bits it means. Writing the seconds restarts the
  DS3231's second, so SQW falls if it was high, and a second's read (and TICK) follows the SET.
- **RTCREG and RTCDATA:** writing RTCREG reads that register into RTCDATA; writing RTCDATA writes the register and
  reads it back. No auto-increment. Registers past `$12` read `$FF`. A write to `$0E` goes with INTCN, RS2 and RS1
  cleared, and reads back so; the rest of the control register is software's.
- **ALARM and LOST** are the status register as the bridge last read it (A1F or A2F; OSF), so they clear when software
  clears the flags through RTCDATA, at once.
- **INT and the faster square waves** are in the emulated chip (`ds3231.h`), but on this board only the DS3231's own
  power-on value, before the bridge's set-up, ever selects them.
- **Day of the week** counts 1–7 with 1 for Sunday; the century bit set means 21xx.
- **The chip** in the emulator starts with the host's local time, as far into its second as the host's clock is, and
  OSF clear; its battery never runs flat, and it keeps the time through a power cycle, unless EOSC is set, which stops it there and sets OSF. Its leap-year rule is
  the chip's, every fourth year, so 2100 gets a 29 February. The temperature is always 25.00 °C, the aging register is
  kept but changes nothing, and BSY follows CONV and the chip's own conversion every 64 seconds (125 ms).

### The random source ###

**OO-2 (decided 2026-12-02, the kickoff's 8): the random number chip is kept,** the OO-1's revision 3 design carried
as it is: the same chip on the bridge's I²C bus, the same engine, the same three registers at the same offsets, now
in the bridge's block at `NB` ([its registers](#its-registers)). What follows is the OO-1's record with its OO-1-only
parts (the older bridges, the OODOS 0.16 and ROM 0.20 versions, the emulator's revision options) taken out. How
OODOS 2.x offers it to programs is oodos's.

#### The random source in brief ####

| Area | What | Status |
|---|---|---|
| The source | one: an ATECC608B. No LFSR in the bridge | **Decided** |
| Where | on every CPU card, beside the DS3231, on the north bridge's I²C bus | **Decided** |
| The part | a factory-locked Trust Platform variant. **ATECC608B-TNGTLSS** (Trust&GO TLS), 7-bit address `$35` | **Decided** (the owner, 2026-11-21: [Q1](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions)) |
| Not the 608A | the 608A can disturb a shared bus at low clock rates, and its timing differs; the bill of materials says 608B | Proposed |
| Who drives it | the north bridge: wake, the fixed Random command, polling, the read, the CRC check, sleep | **Decided** (the bridge); the sequence Proposed |
| Software's view | a 32-byte pool behind three registers, RNGST, RNGCNT and RNGDATA at `$19-$1B` | Proposed |
| The lock | the bridge reads the configuration zone's lock byte at power-on and never draws from an unlocked chip | Proposed |
| Writes to the chip | none, ever: the bridge sends only Random, one Read and the wake/sleep sequences | **Decided** |
| Software | the registers are the system's; OODOS 1.0's function 78 offered them to programs, and OODOS 2.x's offer is oodos's | carried |
| Throughput | about 26 ms a draw of 32 bytes at the planning figure, so about 1,200 bytes a second | Proposed |

#### Why a random source ####

Games need a seed that differs every run and a few numbers a frame; programs now and then need a few unpredictable
bytes (a shuffle, a temporary file's name). The owner's direction (2026-11-21): the random number comes from
hardware through the north bridge, as the time does, and the ATECC608 is the one source ("Lets just plan on using
the ATECC608 and skip the LFSR idea"). Nothing cryptographic uses it today, but its bytes would serve one: they come
from a NIST SP 800-90 A/B/C generator, which the summary data sheet says the part is built to meet.

**What it can't do:** at about 1,200 bytes a second it serves seeds and a few numbers a frame. A game that wants
hundreds of numbers a frame, or a sequence it can replay from a seed (a level code, a demo's recording), seeds its
own generator from the source in its own code (the OO-1's decision, 2026-11-21).

GW-BASIC is unaffected: RND stays the manual's generator and `RANDOMIZE TIMER` its reseed.

#### The chip and its fitting ####

**The part.** An ATECC608B in the 8-lead SOIC, a factory-provisioned variant, so it arrives with its configuration
zone locked (**Decided**). Its pins: 4 ground, 5 SDA, 6 SCL, 8 VCC; 1-3 and 7 not connected. Its supply range is
2.0-5.5 V, so it runs from the CPU card's logic supply. A 0.1 µF ceramic capacitor at pin 8 is the board's usual
practice (the documents read don't give a value).

**Which variant (Proposed, [Q1](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions)).** Microchip sells three provisioned flows; each fixes the address:

| Variant | Ordering (SOIC) | 7-bit address | What it takes to buy |
|---|---|---|---|
| **Trust&GO TLS** (recommended) | ATECC608B-TNGTLSS-C (100 a reel), -B (10, bulk), -G (2,000 a reel) | `$35` | nothing: a stock part |
| TrustFLEX TLS | ATECC608B-TFLXTLSS-PROTO (10, bulk); production by a Secure Exchange Package | `$36` | the prototype parts are stock; production goes through Microchip's provisioning flow |
| TrustCUSTOM | ATECC608B-TCSMS | as configured (blank parts default to `$60`) | a full configuration through Microchip's tools |

All three come locked, all are I²C parts, and none collides with the DS3231 at `$68`. Trust&GO is recommended
because it is the only one ordered like any other part. Its I/O levels are fixed to a reference, so the bus side may run at a lower voltage
than the chip's supply. Power-on self test is off in both the Trust&GO and
TrustFLEX configurations, which keeps the chip's power-up time short. The bridge's chip address is a constant of its
build, set to the fitted variant's.

**The address can't move under us.** The provisioned parts allow their I²C address to be changed once, by a command
(UpdateExtra) that the bridge never sends. Nothing in the OO-2 can send the chip any command but the bridge's fixed
ones, so the address is the factory's for the board's life.

**The bus.** One I²C bus, the bridge's, at 400 kHz as now; shared pull-ups; software never drives it. Two rules
follow from the part:

- **The bus runs at 400 kHz except for the wake byte.** The 608B's sheets warn that traffic below roughly 300 kHz
  can wake the chip by accident. At 400 kHz the DS3231's traffic can't; the one slow byte is the bridge's own wake.
- **A 608B, not a 608A.** Microchip lists a fix in the 608B for bus contention when the 608A shares a slow bus with
  other devices; the board's bill of materials names the 608B.

#### The random source on the bridge ####

##### What the bridge does by itself #####

The bridge keeps a **pool of 32 random bytes** filled from the chip, so the CPU only ever reads registers. All the
chip's traffic is the bridge's; RTCCTL's BUSY stays the clock's own.

**A draw** (one try):

1. **Wake.** The bridge sends one address byte of `$00` (the general-call address, a write) at 100 kHz, then STOP.
   That holds SDA low for 80 µs, past the chip's 60 µs minimum. The chip doesn't acknowledge it, and the bridge
   doesn't expect it to. The bridge then leaves the bus idle for the wake delay, 1.5 ms.
2. **Wake check.** A 4-byte read: the chip answers a fresh wake with a status group of `$11`. Any other answer, or
   a NAK of its address, fails the try (a status of `$07` means the chip's self test failed).
3. **The command.** A write to the chip's address with word address `$03`, then the group: count `$07`, opcode
   `$1B` (Random), mode `$00`, param2 `$0000`, CRC `$24 $CD`. The command never changes, so its CRC is a constant
   of the bridge; the bridge needs a CRC checker, not a generator for commands.
4. **Poll.** While the chip works it NAKs its address on a read. The bridge tries a read 1 ms after the command's
   STOP, then every 1 ms, and gives up after 100 ms. Each NAKed poll is 11 bit times and leaves the bus free
   between polls.
5. **The response.** The first acknowledged read is the answer. The bridge reads the count byte, then the rest of
   the group:
   - count 35: 32 bytes and a CRC. The CRC must match; the 32 bytes go into the pool.
   - count 4: a status group (an error: `$FF` CRC or I/O error, `$08` a health test error, `$0F` can't execute,
     `$07` self test, `$EE` the watchdog). The try fails.
   - any other count, a bad CRC or a NAK in the middle: the try fails.
6. **Sleep.** A write with word address `$01`. The chip drops into its low-power sleep and resets its I/O state, so
   every draw starts from the same state.

**Retries and FAULT.** A failed try is repeated, up to three tries in all. Before a retry the bridge sends the I²C
software-reset sequence that the part's sheet gives for lost synchronisation (START, nine SCL pulses with SDA
released, START, STOP), then starts again from the wake. After the third failure FAULT is set and the pool stays
empty. A health test error clears itself on a later command, the sheets say, so the retries cover a passing one.

**Refill.** When software takes the pool's last byte, the bridge starts a draw on its own. After a FAULT it doesn't
draw again on its own, so a broken chip can't keep the bus busy. Software asks for a fresh draw with DRAW.

**Sharing the bus with the clock.** Transactions stay one at a time. A draw is a run of short transactions (the
wake byte, the wake check, the command, each poll, the response, sleep) with the bus free between them, and the
longest is the response, 815 µs. The second's read of the DS3231 goes in the next gap, so it's delayed by at most
one transaction and no square-wave edge is missed. RNGST's BUSY covers a draw from start to end; RTCCTL's BUSY
shows only the clock's transactions, so neither driver's wait grows by the other's work.

**No interrupt.** The bridge doesn't interrupt for the chip; software polls, as it does for SET.

##### Power-on #####

The bridge holds /RESET until its own set-up is done, as for the clock: first the DS3231's, then the
chip's:

1. Wake and wake check (steps 1-2 above). No answer: CHIP clear, and the bridge never addresses the chip again
   until the next power-on.
2. **The lock read:** a Read (opcode `$02`, mode `$00`, 4 bytes from the configuration zone) of word address `$0015`
   (block 2, word 5: bytes 84-87). The group: `$07 $02 $00 $15 $00`, CRC `$17 $5D`. The answer is a 7-byte group:
   count, the four bytes, CRC.
3. **Byte 87 is LockConfig.** `$55` means the configuration zone is unlocked; anything else, locked (Microchip's
   library tests it that way; locked parts read `$00`). Locked: LOCKED set. Unlocked: LOCKED clear, sleep, and no
   draw is ever made from that chip.
4. Locked: the first draw, on the same wake, then sleep.

The whole set-up takes about 31 ms at the planning figures, well inside the chip's watchdog (at least 0.7 s from
the wake). The chip itself is ready 100 µs after its supply comes up (power-on self test is off on the recommended
parts). The first instruction finds RNGST valid and, on a good board, 32 bytes waiting with BUSY clear.

The bridge, not the DS3231's RST, sets the order. The DS3231's data sheet says its RST doesn't affect its I²C
interface, and that RST's 250 ms hold is skipped when its oscillator isn't running. So the bus isn't free because
the clock is in reset; it is ordered because the bridge does one thing at a time
([Q2](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions): the wording in "Real-time clock" needs the same correction).

A hard reset that isn't a power-on doesn't set the chip up again and keeps the pool, as it keeps the clock's state.

##### The random source's registers #####

Offsets from `NB`, after RTCDATA (`$18`).

| Offset | Name | Access | Purpose | Reset |
|---|---|---|---|---|
| `$19` | RNGST | read/write | **Read:** bit 7 READY: the pool holds a byte. Bit 6 CHIP: a chip answered at power-on. Bit 5 LOCKED: its configuration zone is locked, so the bridge draws from it. Bit 4 FAULT: the last draw failed three tries. Bit 0 BUSY: a draw is under way. Bits 3-1 read 0. **Write:** bit 0 DRAW, a strobe. Writing 1 clears FAULT and, unless a draw is under way, empties the pool and draws 32 fresh bytes; writing 0 does nothing. Only DRAW is writable, so a read-modify-write is harmless | READY, CHIP and LOCKED as the power-on set-up found them; FAULT and BUSY 0 |
| `$1A` | RNGCNT | read | the bytes in the pool, 0-32 | 32 on a good board, else 0 |
| `$1B` | RNGDATA | read | the pool's next byte; **reading it removes the byte.** With the pool empty it reads `$00` and removes nothing (check READY first). Taking the last byte starts a refill | |

- **RNGDATA has a read side effect.** A debugger's look (`peek()`) and the WebUI's memory view must not take bytes;
  only CPU reads do. Read it with a load (LDA, LDX or LDY), never a read-modify-write instruction or a 16-bit read,
  each of which can read the address twice. The register's entry says so, as RTCCTL's does.

##### The lock check, and why there are three #####

An unlocked ATECC608 answers Random with a fixed pattern that never changes (Microchip's library says so in its
tests), and locking is a one-time, irreversible write. A board fitted with a blank part would hand every program the
same "random" bytes. Three things stop that:

1. **The bill of materials says a factory-locked variant** (**Decided**). Locking is never the machine's job: the
   bridge has no path to write the chip's configuration, so nothing on the machine can make an irreversible change
   to the board.
2. **The bridge checks LockConfig at power-on** and won't draw from an unlocked chip. A wrongly built board fails
   visibly (in the ROM's diagnostics and to software) instead of quietly.
3. **The diagnostics look at the bytes** (the OO-1's NB9): a draw whose 32 bytes are one value, or a 4-byte group repeated,
   fails. The pattern a third-party driver reports for an unlocked part (`$FF $FF $00 $00` repeated) is such a
   group.

Random needs only the configuration zone locked; the data zone's lock doesn't matter to it. The recommended parts
have both locked.

##### Why an engine, not a raw I²C port #####

The owner's direction, and it suits the OO-2 as it did the OO-1: software never drives I²C or holds the bus; a crashed program can't
stop the clock; the driver is a few polls, not a packet layer; and nothing can write the chip's configuration.
The cost is in the bridge's logic: a sequencer with a 100 kHz byte and 400 kHz bytes, a 32-byte pool, a CRC-16
checker and a few constant command bytes. That is easy in an FPGA and tight in two CPLDs; the bridge's part is still
open ([the north bridge](#the-north-bridge)), and this is one more reason to lean towards the FPGA.

##### Timing #####

At 400 kHz a bit is 2.5 µs (25.6 cycles at 10.23 MHz); at 100 kHz, 10 µs. Bits count 9 a byte and one for each
START and STOP, as the clock's transactions are counted now.

| Step | Bits | Time |
|---|---|---|
| wake: the `$00` byte at 100 kHz, then the wake delay | 11 | 110 µs + 1.5 ms |
| wake check: START, address, 4 bytes, STOP | 47 | 118 µs |
| Random: START, address, word address, 7 bytes, STOP | 83 | 208 µs |
| execution, polled every 1 ms (28 µs a poll) | — | **23 ms planning figure**; 100 ms give-up |
| response: START, address, 35 bytes, STOP | 326 | 815 µs |
| sleep: START, address, word address, STOP | 20 | 50 µs |
| **a draw** | | **≈ 25.8 ms for 32 bytes** at the planning figure |
| power-on lock read: the 7-byte Read on the first draw's wake | 83 + 74 | ≈ 5.5 ms (Read polled; 5 ms planning figure) |

**Microchip publishes no execution time for the 608B's Random; the part is meant to be polled.** Its library warns
that the 608B supports only polling, and the 608B's summary says fixed waits must be re-checked against it. The
23 ms (Random) and 5 ms (Read) figures are the library's fixed-wait figures for the 608 family, used here only to
plan throughput and to choose the give-up. The bridge waits for the chip's answer, however long it takes up to
100 ms; a draw takes as long as the chip does.

The figures are the bridge's build constants; the emulator keeps them in one table.

#### Appendix: the chip's facts, checked ####

Each fact the plan held from memory, against Microchip's documents (read for meaning; nothing copied). "Change"
says whether this spec differs from the plan.

| Fact | The plan's value | Verified value | Source | Change |
|---|---|---|---|---|
| Address, blank / TrustCUSTOM part | `$60` | `$60` (7-bit; the library's `$C0` is the 8-bit form) | [S5](#sources) `atca_cfgs.c`; [S1](#sources) (TrustCUSTOM samples are the blank parts) | no |
| Address, provisioned parts | "other addresses" | Trust&GO TLS `$35`; TrustFLEX TLS `$36`; also, from the library only, Trust&GO LoRa `$59`, TrustFLEX WPC `$38` | [S2](#sources) 2.1; [S3](#sources) 2.1; [S5](#sources) `device_instance.py` | **yes:** `$35`, Trust&GO recommended |
| Ordering codes | — | TNGTLSS-G/-C/-B (SOIC); TFLXTLSS, TFLXTLSS-PROTO; TCSMS | [S1](#sources) table 3-1; [S2](#sources), [S3](#sources) ordering pages | added |
| Address changeable? | — | once, by UpdateExtra (byte 85); the bridge never sends it | [S2](#sources), [S3](#sources) 2.1 | added |
| Wake | SDA low, "tens of µs" | SDA low at least 60 µs (tWLO); the sheets' suggested way is a `$00` byte at 100 kHz; a wake while awake is ignored | [S1](#sources) table 2-2; [S2](#sources) 7.1 | **yes:** the `$00` byte at 100 kHz |
| Wake delay | ≈ 1.5 ms | tWHI at least 1,500 µs (20 ms if self test runs at wake; off on the recommended parts) | [S1](#sources) table 2-2; [S2](#sources) 5.1.7 | no |
| Wake answer | — | status `$11`: group `$04 $11 $33 $43` | [S2](#sources) table 4-3; [S5](#sources) `atca_hal.c` | added (the wake check) |
| Watchdog | ≈ 1.3 s | 0.7 / 1.3 / 1.7 s (min / typ / max) from the wake; 1.3 s on the provisioned parts | [S1](#sources) table 2-2; [S2](#sources), [S3](#sources) 2.1 | no (0.7 s is the bound used) |
| Random opcode, params | — | opcode `$1B`, mode `$00`, param2 `$0000`, no data | [S2](#sources) 5.1.5; [S3](#sources) 5.1.5; [S5](#sources) `calib_command.h` | no |
| Random response | count, 32 bytes, CRC | count 35, 32 bytes, CRC | [S2](#sources) 4.1, table 5-20; [S5](#sources) | no |
| Random execution time | ≈ 23 ms, waited out | **not published for the 608B; poll.** The library's fixed-wait figure: 23 ms | [S5](#sources) `calib_execution.c` (608B "polling only"); [S1](#sources) 4.2 (fixed waits to be re-checked) | **yes:** the bridge polls, 100 ms give-up |
| Busy behaviour | — | NAKs its address on a read while busy, idle or asleep | [S2](#sources) 7.5 | added (polling) |
| Packet layout | word address, count, opcode, params, CRC | word address `$03`, then count (counting itself and the CRC), opcode, param1, param2 (low byte first), data, CRC; group 4-155 bytes | [S2](#sources) 4.1, 4.2, 7.2; [S5](#sources) | no |
| CRC-16 | polynomial, bit order unknown | polynomial `$8005`, register starts at 0, over the count and packet; each byte fed least significant bit first; no final reflection; sent low byte first | [S2](#sources) 4.1; [S5](#sources) `atCRC` | settled; check values in "The emulator" |
| Word addresses | idle | `$00` reset, `$01` sleep, `$02` idle, `$03` command | [S2](#sources) table 7-2; [S5](#sources) `calib_basic.c` | **yes:** sleep after a draw, not idle |
| Status codes | — | `$00` ok, `$03` parse, `$07` self test, `$08` health test, `$0F` execution, `$11` woken, `$EE` watchdog, `$FF` CRC or I/O | [S2](#sources) table 4-3 | added |
| Lost sync | — | the I²C software-reset sequence, then a wake | [S2](#sources) 7.2.2 | **yes:** before each retry |
| Lock byte | "the lock byte" | LockConfig, configuration byte 87, in word `$0015` (block 2, word 5, bytes 84-87); `$55` unlocked; read by a 4-byte Read (opcode `$02`, mode `$00`) | [S2](#sources) 4.4.1, 5.1.6; [S5](#sources) `calib_helpers.c`, `calib_command.h` | settled |
| Unlocked Random | a fixed test pattern | a fixed pattern that never changes (Microchip); its bytes, `$FF $FF $00 $00` repeated, only from a third-party driver | [S5](#sources) `test_atcacert_host_hw.c`; [S7](#sources) | no; the bytes **unverified** by Microchip |
| Which lock Random needs | config only, or data too? | the configuration zone only | [S5](#sources) `test_atcacert_host_hw.c` (gates on the config lock alone) | settled |
| Power-up | ≈ 1 ms, inside 250 ms | tPU at least 100 µs; longer with power-on self test, which is off on Trust&GO and TrustFLEX | [S1](#sources) table 2-2; [S2](#sources), [S3](#sources) 5.1.7 | no |
| DS3231 during RST | ignores I²C | RST doesn't affect its I²C; tREC 250-300 ms, skipped if the oscillator isn't running | [S6](#sources) electrical table, note 13 | **yes:** the bridge orders power-on ([Q2](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions)) |
| Wake disturbing the DS3231 | believed harmless | the wake is a well-formed transaction to address 0 (general call), which the DS3231's sheet doesn't list; it acknowledges only its own address, so it ignores it | [S6](#sources) I²C section; [S2](#sources) 7.1 | settled by inference, not by a statement |
| Slow traffic waking the chip | — | traffic below ≈ 300 kHz can wake the 608B; the sheets advise sleep or idle after | [S2](#sources) 7.1 | **yes:** 400 kHz except the wake byte |
| 608A on a shared bus | — | the 608B fixes bus contention at low clock rates with several devices | [S1](#sources) 4.1 | **yes:** 608B only |
| Supply | ≈ 2.0-5.5 V | 2.0-5.5 V | [S1](#sources) table 2-5 | no |
| I²C clock | 400 kHz | up to 1 MHz (the DS3231 caps the bus at 400 kHz) | [S1](#sources) table 2-4; [S6](#sources) | no |
| Pinout | — | SOIC: 4 GND, 5 SDA, 6 SCL, 8 VCC; others not connected | [S2](#sources) table 1-1 | added |
| EEPROM wear by Random | — | not stated in any document read | — | **unverified** (a risk) |

##### Sources #####

- **S1.** Microchip, *ATECC608B CryptoAuthentication Device Summary Data Sheet*, DS40002239B. Read from a copy at
  <https://cdn.sparkfun.com/assets/a/3/7/1/9/ATECC608B_datasheet.pdf>. The full ATECC608B data sheet is under NDA
  and wasn't read.
- **S2.** Microchip, *ATECC608B-TNGTLS CryptoAuthentication Data Sheet*, DS40002250A, a complete data sheet:
  <https://ww1.microchip.com/downloads/en/DeviceDoc/ATECC608B-TNGTLS-CryptoAuthentication-Data-Sheet-DS40002250A.pdf>;
  its configuration page online:
  <https://onlinedocs.microchip.com/oxy/GUID-59F7F830-64CA-4EE1-A21D-C5745DEC9509-en-US-2/GUID-FED15817-0399-4A58-AE2A-37A7BE3FDADC.html>.
- **S3.** Microchip, *ATECC608B-TFLXTLS CryptoAuthentication Data Sheet*, DS40002249A:
  <https://ww1.microchip.com/downloads/en/DeviceDoc/ATECC608B-TFLXTLS-CryptoAuthentication-Data-Sheet-DS40002249A.pdf>.
- **S4.** Microchip, *ATECC608A-TFLXTLS CryptoAuthentication Data Sheet*, DS40002138A (for comparison):
  <https://ww1.microchip.com/downloads/en/DeviceDoc/ATECC608A-TFLXTLS-CryptoAuthentication-Data-Sheet-DS40002138A.pdf>.
- **S5.** Microchip, *CryptoAuthLib*, <https://github.com/MicrochipTech/cryptoauthlib>, branch main as of
  2026-11-21: `lib/calib/calib_command.h` and `.c`, `calib_basic.c`, `calib_execution.c`, `calib_helpers.c`,
  `lib/atca_cfgs.c`, `lib/hal/atca_hal.c`, `harmony/config/device_instance.py`,
  `test/atcacert/test_atcacert_host_hw.c`.
- **S6.** Maxim Integrated, *DS3231 Extremely Accurate I²C-Integrated RTC/TCXO/Crystal*, 19-5170 rev. 10. Read
  from a copy at <https://courses.physics.illinois.edu/PHYS371/sp2023/code/DS3231.pdf>; Analog Devices' own copy
  (<https://www.analog.com/media/en/technical-documentation/data-sheets/DS3231.pdf>) timed out.
- **S7.** Tock OS, the `atecc508a` capsule's source (third-party, for the unlocked pattern's bytes only):
  <https://docs.tockos.org/src/capsules_extra/atecc508a.rs.html>.
- **Not reached:** Microchip's application note AN8843 on generating random secrets (refused, 403); the ATECC608A
  and ATECC508A complete data sheets (under NDA; only summaries are public).

#### The random source in the emulator ####

**Carried, for batch 6 (the emulator):** ooe-6502's model of the chip (`atecc608`, asleep or awake, the watchdog, the
word addresses, Random and the configuration Read, locked or not) and of the bridge's engine, with an injected source
of bytes (the host's in the app and the browser, a fixed seeded stream in tests), the machine options
`rng_chip=locked|unlocked|none` and the fault injector, and the CRC oracle with its check values (the wake answer's
`$33 $43`, Random's `$24 $CD`, the lock Read's `$17 $5D`, and `$BCDD` for the ASCII string `123456789`). The older
bridges' `revision=` options are the OO-1's and don't carry.

### Module decode ###

**OO-2 (decided 2026-12-02, batch 1's 1):** I/O is the 64 KB at `IO_BASE` (`$F80000`), 4 KB for each of the 16
module IDs, and in native mode the CPU's address is the physical one. **OO-2 (decided 2026-12-02, batch 2's dispositions):** the decode
below and the layout inside a block.

The north bridge sorts every CPU cycle by its address (with the bank byte from the latch), after the boot shadow and
Apple IIe mode's map, which come first:

| CPU address | The cycle on the backplane | PS0-PS3 |
|---|---|---|
| `$000000-$EFFFFF` | a memory cycle, /MEM low: the RAM card answers | `0xD` |
| `$F00000-$F7FFFF` (`VIDEO_APERTURE`) | a memory cycle, /MEM low, /TOPRAM high: the video card answers | `0xD` |
| `$F80000-$F8FFFF` (`IO_BASE`) | an I/O cycle, /MEM high: module A12-A15's registers, at A0-A11 | A12-A15 |
| `$F90000-$FBFFFF` (`TOPMB_FREE`) | none: an idle cycle; a read gives `$FF` | `0xF` |
| `$FC0000-$FFFFFF` (`ROM_BASE`) | the flash, on the CPU card; on the backplane an idle cycle | `0xF` |
| any, VDA and VPA both 0 | none: an idle cycle, no wait state ([CPU and clocks](#vda-and-vpa-no-waits-on-idle-cycles)) | `0xF` |

DMA's cycles carry their own addresses and skip this table ([DMA](#dma)), so DMA always reaches the RAM, the
aperture and the flash by address and space, never through the boot shadow or Apple IIe mode's map.

**A module's 4 KB block** (module *n* at `$F80000 + n × $1000`):

- **`+$000-$07F`: the OO-1's 128-byte register block,** each card's registers where the OO-1 had them at
  `$C000 + n × $80`, and **its ID byte at `+$07F`,** card type and revision, so the ROM probes the 16 blocks for
  fitted cards as before. A card's equates move by `IO_BASE + n × $1000 - $C000 - n × $80` and nothing else, until
  the card's batch rewrites them (4 for video and sound, 5 for the rest; batch 3 wrote the device protocol, which
  every protocol card shares).
- **`+$080-$FFF`: the device protocol's** (**OO-2 (decided 2026-12-02, batch 3's dispositions)**:
  [the device protocol](#the-protocols-registers) lays it out): its registers at `+$080-$0BF`, the command ring
  at `+$400-$7FF` and the event ring at `+$800-$FFF`, the rest reserved. A card that doesn't take the protocol
  answers nothing there, so its `+$080` reads `$FF`, which is how the ROM tells the two kinds apart.
- **A card decodes A0-A11 in full,** with PS0-PS3 its ID, /MEM, /DMA and /IACK high. An address in its block where it
  has no register reads `$FF` (the data lines' pull-ups) and drops writes. No card aliases its 128 bytes across the
  block, so the block's upper part stays free for the protocol.
- **Two IDs are the CPU card's:** `0x8`, the DMA controller (`$F88000`), and `0xD`, the north bridge (`$F8D000`).
  No card answers them: the CPU card serves those cycles itself, and the backplane sees the cycle with no card
  driving data.
- **`0xF` is never a card's:** it is the idle bus's ID, the value PS0-PS3's pull-ups give. So `$F8F000-$F8FFFF` is a
  block no one answers.
- **With the data bank register at `$F8`,** code reaches every card's registers by 16-bit addresses, `$n000` up for
  module *n*, as batch 1 said.

**Bus masters reach I/O.** On the OO-1 the I/O hole was decoded from the CPU's address, so a bus master driving
physical addresses (the Console card, the bus spy) couldn't reach a card's registers (the OO-1's open question 1).
On the OO-2 I/O has physical addresses: a master that drives `$F8xxxx` with /MEM high and PS0-PS3 from A12-A15 makes
the same I/O cycle the bridge would.


## Boot ##

**OO-2 (decided 2026-12-02, batch 1's 3 and 5):** the ROM is a 2 MB flash on the CPU card, the fixed page at
`ROM_FIXED`; at every reset the boot shadow is on and the ROM turns it off. **OO-2 (decided 2026-12-02, carried from
the OO-1):** the ROM is the normal way to boot, and the bus spy can override it with /BOOTSEL. **OO-2 (decided 2026-12-02,
batch 2's dispositions):** the steps' detail. The ROM itself is a new native BIOS, ported card by card (the kickoff's 11); what it
does after the steps below is the ROM work's (roadmap C6).

**From the ROM (normal)**

1. **Reset.** The north bridge holds /RESET until its own set-up is done: the DS3231's, then the random source's
   (about 31 ms at power-on; [the random source](#power-on)). BOOTCTL's SHADOW is 1, ROMPG0-ROMPG2 are 1, 2 and 3,
   MODE is native, and every DMA channel is stopped.
2. **The reset vector.** The CPU starts in emulation mode and reads `$00FFFC`, which the shadow answers from the
   fixed page. The first instructions switch to native mode and jump long to their own address in `ROM_FIXED`
   (`JML`), so from then on the ROM runs from its own addresses, not bank 0's.
3. **The copy.** The ROM copies what bank 0 needs into bank 0's RAM: the vectors at `$00FFE0-$00FFFF`, the IRQ
   vector table at IVBASE, and the system area's entry code. With the shadow on, reads of bank 0 still come from the
   ROM, so it reads by the ROM's addresses and writes by bank 0's. A DMA copy from a flash page does the same with
   no CPU time ([DMA](#dma)).
4. **The shadow off:** BOOTCTL written 0. Every vector now comes from RAM.
5. **The rest,** the ROM work's: the cards found by their ID bytes, the screen, the splash and its sound (their
   samples by DMA from their flash pages), the monitor, and the boot from the SD card, as the OO-1's ROM did them.

The ROM never needs to run from RAM: the system runs from RAM, and the ROM's code runs in place at one wait state a
cycle (the fixed page always; the slots as their pages are switched in). With the RAM card out or failed, the ROM
still runs, so its diagnostics can name a bad RAM card, as on the OO-1.

**From the bus spy (override)**

1. The bus spy holds /RESET low and takes the bus with BE, as on the OO-1, driving its own cycles with /MEM and /OE
   high, RWB a read and PS0-PS3 `0xE` in the cycle it takes it.
2. It writes an image into RAM over the backplane, bank 0's vectors included. The image can come from its flash, an
   SD card, Wi-Fi or USB.
3. It holds **/BOOTSEL** low, so the boot shadow starts off.
4. It drives one idle cycle, releases BE, then /RESET, and the CPU starts from the image's own reset vector in RAM.

What it is for is the OO-1's: firmware development in seconds with no flash programming, recovery from a bad flash,
test images and diagnostics, loading programs straight into RAM, and automated hardware tests that compare the bus
trace with the emulator's. The machine works without it.


## DMA ##

**OO-2 (decided 2026-12-02):** the OO-1's DMA controller, revision 3's eight channels, carried to the OO-2 (the
kickoff's 5 and 7: DMA by module ID, as the bus is), with **24-bit addresses over 16 MB**
([the plan](plans/spec.md)); **a bit in a channel's registers sends its top-megabyte addresses to the RAM under it**
(batch 1's 9); **DMA reads any flash page directly** (batch 1's 3). **OO-2 (decided 2026-12-02, batch 2's dispositions):** the register
map below, the space bytes that carry those two, and the ID.

It stays **on the CPU card,** beside the north bridge (the OO-1's decision of 2026-11-14), with module ID `0x8`, so
its registers are the block at `IO_BASE` + `$8000`, `$F88000` (`DMA`). What carries over from the OO-1's revision 3
unchanged: the eight channels with fixed priority (channel 0 highest); CARD per channel naming the module a channel
serves, and WIDE; the request poll on /DREQ, the grant by the module's ID with /DMA, the fly-by transfer; single,
demand and block transfers, and memory to memory; DEC, HOLD and AUTO; TC with the last transfer; STATUS, ABORT, REQ,
IEN and ACTIVE; BURST; channel 7's millisecond mirror. The OO-1's revisions 1 and 2 are not carried: oo-1 v1.0.1
keeps them.

<a id="the-dma-controller-revision-3"></a>
<a id="the-dma-controller-revision-2"></a>

### DMA registers ###

**OO-2 (decided 2026-12-02, batch 2's dispositions).** Channel n's registers are the 16 bytes at `DMA` + `$10 × n` (`DMA_B0`-`DMA_B7`),
at revision 3's offsets; the shared registers sit in the spare bytes, where revision 3 had them. The two new
registers take two of revision 3's reserved bytes.

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$n0`-`$n2` | ADDR | read/write | channel n's address, 24 bits, low byte first: the memory side of a fly-by, the source of a copy. Reading gives the current address. It counts within its space: 24 bits, or 21 in the flash |
| `$n3` | **ASPACE** | read/write | **new:** ADDR's space. **Bit 0 RAM:** ADDR's addresses in the top megabyte are the RAM card's, by /TOPRAM ([the bus](#the-ram-under-the-top-megabyte-topram)). **Bit 1 FLASH:** ADDR is an offset into the CPU card's 2 MB flash, the page in bits 20-16; reads only. Both set: reserved, as 0. Bits 7-2 read 0. 0 at reset: the CPU's view, the aperture at `$F00000` and the ROM's region as the flash's fixed page and slots |
| `$n4`-`$n5` | COUNT | read/write | bytes to move, low byte first; 0 means 65,536. Reading gives what is left |
| `$n6` | MODE | read/write | bits 1-0 XFER (single, demand, block), 3-2 DIR (card to memory, memory to card, memory to memory), 4 DEC, 5 HOLD, 6 AUTO, as revision 3's; bit 7 reads 0 |
| `$n7` | CTRL | read/write | bit 0 ENABLE (cleared at terminal count unless AUTO), bit 1 REQ (a software request: starts memory to memory, or a block with no card's request) |
| `$n8`-`$nA` | DEST | read/write | the destination of a copy, 24 bits |
| `$nB` | **DSPACE** | read/write | **new:** DEST's space, as ASPACE; FLASH set in DSPACE is reserved (DMA never writes the flash), as 0 |
| `$nC` | CARD | read/write | bits 3-0 MODULE, the module ID the channel serves (`0x8`, the controller's own, is none); bit 4 WIDE, 16-bit transfers; bits 7-5 read 0 |
| `$0D` | STATUS | read; write 1 to clear | bit n: channel n reached terminal count |
| `$0E` | ABORT | write | bit n stops channel n at once; its ADDR and COUNT keep where they stopped |
| `$0F` | REQ | read | bit n: channel n's module was requesting at the last poll |
| `$1D` | IEN | read/write | bit n: channel n's terminal count interrupts; the controller pulls /IRQ while STATUS AND IEN isn't 0. 0 at reset |
| `$1E` | ACTIVE | read | bit n: channel n's ENABLE |
| `$7E` | CONTROL | read/write | bit 0 the master enable; bits 6-4 BURST, the CPU given a cycle every 2^BURST transfers, 7 no limit. Resets to `$70`: no limit, DMA off |
| `$7F` | ID | read | **`$84`**: module 8, revision 4, the OO-2's |
| the rest of `$00-$7F` | | | reserved: read `$FF`, writes ignored |

**CARD's reset values** are revision 3's: channel 0 `$07` (mass storage), 1 `$09` (video), 2 `$0A` (sound), 3-7
`$08` (none; 3 for the memory-to-memory copies, 7 for the mirror). /RESET also clears IEN, ASPACE and DSPACE, and
puts CONTROL at `$70`. **backplane.inc** names channel 0's registers and the shared ones `DMA_` and the name: `DMA`, `DMA_ADDR`,
`DMA_ASPACE`, `DMA_COUNT`, `DMA_MODE`, `DMA_CTRL`, `DMA_DEST`, `DMA_DSPACE`, `DMA_CARD`, `DMA_STATUS`, `DMA_ABORT`,
`DMA_REQ`, `DMA_IEN`, `DMA_ACTIVE`, `DMA_CONTROL`, `DMA_ID`; a channel's block is `DMA_BLOCK`, and channel n's
register is the name plus DMA_Bn: . The values: `DMA_ID_V4`, `DMA_B0`, `DMA_B1`, `DMA_B2`, `DMA_B3`, `DMA_B4`,
`DMA_B5`, `DMA_B6`, `DMA_B7`, `DMA_SP_RAM`, `DMA_SP_FLASH`, `DMA_DEMAND_IN`, `DMA_DEMAND_OUT`, `DMA_BLOCK_IN`,
`DMA_BLOCK_OUT`, `DMA_M2M`, `DMA_MIRROR`, `DMA_DEC`, `DMA_HOLD`, `DMA_ENABLE`, `DMA_GO`, `DMA_ON`, `DMA_MASTER`,
`DMA_CH0`, `DMA_CH1`, `DMA_CH2`, `DMA_CH3`, `DMA_CH4`, `DMA_CH5`, `DMA_CH6`, `DMA_CH7`, `DMA_ALL`, `DMA_NONE`,
`DMA_WIDE`, `DMA_MOD_SD`, `DMA_MOD_VIDEO`, `DMA_MOD_SOUND`, `DMA_MOD_NB`.

<a id="16-bit-transfers"></a>

### Transfers ###

**OO-2 (decided 2026-12-02, carried):** revision 3's transfers, on the OO-2's bus. **OO-2 (decided 2026-12-02, batch 2's dispositions):**
the figures at 10.23 MHz, and how a space reaches the bus.

- **Taking the bus.** The controller pulls RDY low, which stops the W65C816S (on a write cycle too), then BE low,
  which floats the CPU's address, data and RWB; the CPU card drives the bank byte's lines from the controller, not
  the latch. That is the takeover cycle, one a take.
- **The request poll** (a cycle with /DMA and /IACK low, /MEM high, PS0-PS3 `0x8`): each card with a request pulls
  its own data line, D(ID), on D0-D15. The controller grants the armed channel of highest priority whose module's line
  was low. A poll that grants nothing gives the bus back, and the next waits 64 cycles unless /DREQ goes high and low
  again or a CTRL is written.
- **The grant:** the memory address on A0-A23 with /MEM low (or the flash's data driven by the CPU card, /MEM high,
  for a flash source), RWB for the memory's side, the channel's MODULE on PS0-PS3 and /DMA low; the card named puts
  or takes its data register, fly-by. TC comes with the last transfer. In demand mode the card named keeps /DREQ low
  in a grant cycle while it wants another transfer.
- **WIDE:** a word a transfer, at an even address, counting up only; an odd start or a last odd byte goes as a byte;
  COUNT stays in bytes. Each card's documentation says whether its data register takes words.
- **A card with two streams** chooses between them by a register of its own, as the serial card's DMASTREAM does
  (batch 5), or takes two IDs.
- **Memory to memory:** a read into a 16-bit latch and a write, 2 cycles a transfer; with WIDE and the source and
  destination of one parity, 2 cycles for 2 bytes.

**At 10.23 MHz** a cycle is 97.8 ns:

| Transfer | Cycles | Rate, bytes | Rate, words (WIDE) |
|---|---|---|---|
| Fly-by, a card's demand or block take of n transfers | 2 + n (the takeover, the poll, the transfers) | about 10.2 MB/s | about 20.5 MB/s |
| Fly-by, single (one a request) | 3 a transfer | about 3.4 MB/s | about 6.8 MB/s |
| Memory to memory, n transfers | 1 + 2n | about 5.1 MB/s | about 10.2 MB/s |
| 64 KB copied, memory to memory, WIDE | about 65,537 | 6.4 ms | |

- **No built-in wait states** on DMA's cycles but the flash's: the controller drives the address early in the cycle,
  not through the bank-byte latch, so a fly-by with RAM or a card's register fits in one cycle by the estimate
  ([the read budget](#wait-states-and-the-read-budget)). A flash read takes one wait state, as the CPU's does; the
  aperture's read side takes the aperture's. /WAIT stretches any of them, once a transfer.
- **The spaces on the bus.** ASPACE's or DSPACE's RAM bit makes the controller pull /TOPRAM low in that side's cycles
  when the address is in the top megabyte, and the RAM card answers it in place of the aperture. FLASH makes the read
  the CPU card's own: the flash drives the data, /MEM stays high and no memory card answers. Below the top megabyte
  the RAM bit changes nothing: the RAM card answers those addresses anyway.
- **The piece rule** (the OO-1's, kept as guidance for OODOS 2.x): a piece is sized by the cycles it holds the CPU,
  not by its bytes; BURST bounds the CPU's longest wait.
- **Apple IIe mode:** the controller is held idle, its master enable off, as on the OO-1: stolen cycles would break
  code timed to the cycle.

**The OO-1's console card and bus spy** remain bus masters beside it, by BE and RDY (EXAM, DEP, the spy's loads):
[the bus](#taking-and-giving-back-the-bus).


## The device protocol ##

**OO-2 (decided 2026-12-02, [the kickoff](kickoff.md)'s 13a):** one device protocol for the smart cards: the video and
sound cards, and later the Ethernet card and the OO-AP. It has identification, a memory size register, a command area,
an event queue, DMA into and out of card memory, and two firmware images in the card's flash, so OODOS 2.x has one
driver shape for every smart card. **OO-2 (decided 2026-12-02, the kickoff's 13b-13d):** the video card keeps a 512 KB
aperture that is a contract on surfaces, the sound card keeps no aperture, and both have 8 MB. **OO-2 (decided
2026-12-02, batch 3's dispositions):** everything else in this section: the layout in a card's block, the records, the
rings, handles, the firmware's update and fallback, discovery, versioning, and which other cards take it (its open
points 1-22, all as recommended). **Proposed** marks are left where a later batch owns the detail: the video card's
registers and surfaces' formats and the sound card's objects (batch 4), the OO-AP's port (batch 5), the class feature
bits (batch 4) and the emulator's base (batch 6).

The protocol takes its shape from the OO-1's sound card revision 3 ([Sound](#sound)), the one device the OO-1
already drove by commands: a device with features, commands in, events back, data in by DMA, firmware in two flash
images, MEMSIZE, and "a caller never knows what is inside it". What changes is what a second and third card ask of it:
the command and event areas become rings in the card's block rather than byte ports, card memory is named by
handles, data goes out as well as in, and the common commands, events and errors are shared by every card, each
card's own beside them.

### Which cards take it ###

| Card | The protocol | Why |
|---|---|---|
| Video | **yes** (the kickoff's 13a) | draw commands (fill, blit, text, copy, read-back), surfaces, 8 MB of memory, firmware. Its display registers stay registers, in its first 128 bytes; **proposed, for batch 4:** they name surfaces by handle, latched at vertical blank, not card addresses, and the protocol's transfers (with a rectangle write of the card's own) replace the PADDR/PSTEP port |
| Sound | **yes** (13a) | revision 3 was already this shape; its commands and events become the protocol's records. **Proposed, for batch 4:** its typed loads (tunes, samples, music, streams) become handles in the same memory, its command and event numbers kept in the class's ranges, JAM in its own error codes |
| Ethernet | **yes, when it is designed** (13a, the kickoff's 18) | socket-like commands, received data and connections as events, buffers in card memory |
| The OO-AP | **yes** (13a, the kickoff's 17) | **proposed, for batch 5:** its job ring becomes the protocol's command ring and its vector memory handles (HOSTIN and HOSTOUT become MEM_WRITE and MEM_READ, its microcode overlays a command of its own, its memory range in the top megabyte dropped); its scalar registers stay registers, in its first 128 bytes, for speed |
| SD (mass storage) | **no** (batch 3's 1) | an IDE-style card: a sector, a count, a command and a byte stream. One command at a time is what a disk driver wants; the ROM boots from it with a few register writes; a ring would add a step to every sector and buy nothing |
| USB | **no** (batch 3's 1) | keys, the mouse and the game port are a few live registers and a small event FIFO; Apple IIe mode reads its game port and speaker as registers |
| Serial | **no** (batch 3's 1) | two UARTs and a printer port, laid out as a PC's, for software that expects them |
| The console | **no** (batch 3's 1) | a bus master and a front panel: its registers are read by people and the monitor, never queued |
| The Disk II | **no** | the IIe's own card, for Apple IIe mode, whose software drives it by its soft switches |

**The rule** (batch 3's 1): a card takes the protocol when it has memory of its own that the host fills, work that runs
on the card for longer than a bus cycle, and firmware that changes. A card that is a handful of registers stays a
handful of registers. Nothing stops a later revision of a simple card from taking the protocol: the ROM and OODOS
find out by the protocol's magic ([discovery](#identification-and-discovery)).

### The protocol's registers ###

A protocol card's 4 KB block ([module decode](#module-decode)) is laid out as below. Offsets are from the block's
start, `IO_BASE + n × $1000` for module *n*; backplane.inc gives them as offsets (`DP_STATUS` is `$0A1`), so code
adds the block, or, with the data bank register at `$F8` and X at `$n000`, reaches them as `DP_STATUS,X`.

| Offset | Size | What |
|---|---|---|
| `+$000-$07F` | 128 bytes | **the card's own registers,** the OO-1's place for them, with the ID byte at `+$07F` (batch 2). The video card's display registers and the OO-AP's scalar registers stay here; a card with nothing but the protocol has only its ID here |
| `+$080-$0BF` | 64 bytes | **the protocol's registers** (below) |
| `+$0C0-$0FF` | 64 bytes | reserved: a second queue's registers ([multiple clients](#multiple-clients)) |
| `+$100-$3FF` | 768 bytes | reserved for the protocol's growth: reads 0, writes ignored |
| `+$400-$7FF` (`DP_CMDRING`) | 1 KB | **the command ring:** the host writes records, the card reads them. Reads give back what was written |
| `+$800-$FFF` (`DP_EVTRING`) | 2 KB | **the event ring:** the card writes records, the host reads them. Writes are ignored |

The ring sizes are sound revision 3's FIFOs' (1 KB of commands, 2 KB of events), which carried every command and
event the OO-1's sound needed with room to spare.

**The protocol's registers** (`+$080-$0BF`). Multi-byte registers are little-endian. A reserved byte or bit reads 0
and ignores writes.

| Offset | Name | Access | What |
|---|---|---|---|
| `$080-$081` | DP_MAGIC | read | `$44 $50`, "DP": this card takes the protocol. A card without it reads `$FF $FF` here, as every unanswered address does |
| `$082` | DP_VERSION | read | the protocol's version the card implements: 1 |
| `$083` | DP_CLASS | read | what kind of device: 1 video, 2 sound, 3 network, 4 a coprocessor (the OO-AP); 0 none of these |
| `$084-$085` | DP_VENDOR | read | who designed the card: `$4F4F` ("OO") for the OO-2's own |
| `$086-$087` | DP_DEVICE | read | the vendor's number for the card's design, given by its batch |
| `$088` | DP_HWREV | read | the board's revision |
| `$089` | DP_QUEUES | read | the command and event queues the card has, a bit each: `$01` (one) in version 1 |
| `$08A-$08B` | DP_FWVER | read | the running firmware's version, major then minor |
| `$08C-$08D` | DP_FWBUILD | read | its build |
| `$08E` | DP_FWSLOT | read | bit 0 the image running (0 A, 1 B); bit 6 PENDING, the other image is marked to boot next; bit 7 FELLBACK, the image marked to boot failed and this one came up instead |
| `$090-$091` | DP_MEMSIZE | read | card memory, in 64 KB units: 128 for 8 MB (the kickoff's 13d). Software reads it and never assumes a size |
| `$094-$097` | DP_TIME | read | the card's millisecond count, 32 bits, the one events are stamped with. Reading `$094` latches the other three |
| `$098-$09F` | DP_FEATURES | read | 64 feature bits: bytes 0-1 the protocol's, bytes 2-7 the class's ([features](#features)) |
| `$0A0` | DP_CTRL | read/write | bit 0 DRQ: DP_DATA asks for DMA while a transfer is open and it can move a byte. Bit 1 XABORT, a strobe: the open transfer ends at once. Bit 6 FWRESTART, a strobe: the firmware starts again. Bit 7 RESET, a strobe: as /RESET ([reset](#reset-and-apple-iie-mode)). Strobes read 0 |
| `$0A1` | DP_STATUS | read | bit 0 READY: the firmware is up and serving the rings. Bit 1 EVT: an event waits. Bit 2 XFER: a transfer is open. Bit 3 DATA: DP_DATA can move a byte now. Bit 4 EVLOST: events are being dropped. Bit 5 CMDERR: the command ring is stopped, DP_ERROR says why. Bit 6 FWBUSY: the card is writing its flash. Bit 7: the card is interrupting |
| `$0A2` | DP_ERROR | read | why the command ring stopped (CMDERR): an [error code](#the-protocols-errors) |
| `$0A3` | DP_IEN | read/write | the interrupts on, DP_ISR's bits. 0 at reset |
| `$0A4` | DP_ISR | read; write 1 to clear | bit 0 EVT, a level: set while the event ring isn't empty. Bit 1 XDONE: a transfer took or gave its last byte. Bit 2 CMDROOM: the card took a command after the host had found the ring full. Bit 3 READY: the firmware came up. Bit 4 CMDERR: the ring stopped. Bit 7 OWN, a level: the card's own registers (its first 128 bytes) are interrupting. Bits 1-4 are set whether DP_IEN has them or not, and cleared by writing 1; EVT and OWN are cleared at their source |
| `$0A5` | DP_XDIR | read | the open transfer's direction: 0 none, 1 to the card, 2 from the card |
| `$0A6` | DP_XTAG | read | the tag of the command that opened it |
| `$0A8-$0AB` | DP_XLEFT | read | the bytes it still wants or has, 32 bits. Reading `$0A8` latches the rest |
| `$0AC-$0AD` | DP_DATA | read/write | the open transfer's data: a byte at `$0AC`, or a word at `$0AC` and `$0AD` in order, so a 16-bit access moves two bytes. A DMA grant names the card and moves a byte, or a word with WIDE, here. A byte with no transfer open, or no room, is dropped; a read with nothing to give reads `$FF` |
| `$0B0-$0B1` | DP_CMDHEAD | read/write | the host's: where its next command record will go, a byte offset into the command ring. **Writing its high byte is the doorbell:** the records up to it are the card's |
| `$0B2-$0B3` | DP_CMDTAIL | read | the card's: the next record it will take. Reading `$0B2` latches `$0B3` |
| `$0B4-$0B5` | DP_EVTHEAD | read | the card's: where its next event record will go. Reading `$0B4` latches `$0B5` |
| `$0B6-$0B7` | DP_EVTTAIL | read/write | the host's: the next record it will read. Writing its high byte gives the records before it back to the card |
| the rest of `$080-$0BF` | | | reserved |

- **Byte cycles.** The W65C816S reads and writes a byte a cycle, so a 16-bit access is two cycles. The card's
  counters can't tear: reading a live register's low byte latches its high bytes, and a host register takes its new
  value when its high byte is written. A 16-bit store (`STA`, `STX`, `STY`) writes the low byte first and fits.
  **Never use a read-modify-write instruction** on DP_CMDHEAD or DP_EVTTAIL: in 16-bit mode it writes the high byte
  first.
- **Answered at once.** Every register and both rings answer within the I/O wait state, or with /WAIT where the
  card's front end needs it ([wait states](#wait-states-and-the-read-budget)); nothing makes the host wait on the
  firmware in a bus cycle. The rings are memory on the card that both the bus and the firmware reach, which an FPGA's
  block RAM or a small dual-ported SRAM gives.
- **The front end outlives the firmware.** The ID byte and the protocol's registers answer while the firmware
  restarts or is being replaced, with READY clear, so a probe never mistakes a restarting card for an empty slot.
  This is a spec the hardware meets: an FPGA that reloads itself keeps its bus logic, or the bus side is a part of
  its own.

**backplane.inc** gives the protocol's names, every one an offset or a value, never an address, since a block is
any module's: the registers `DP_MAGIC`, `DP_VERSION`, `DP_CLASS`, `DP_VENDOR`, `DP_DEVICE`, `DP_HWREV`, `DP_QUEUES`,
`DP_FWVER`, `DP_FWBUILD`, `DP_FWSLOT`, `DP_MEMSIZE`, `DP_TIME`, `DP_FEATURES`, `DP_CTRL`, `DP_STATUS`, `DP_ERROR`,
`DP_IEN`, `DP_ISR`, `DP_XDIR`, `DP_XTAG`, `DP_XLEFT`, `DP_DATA`, `DP_CMDHEAD`, `DP_CMDTAIL`, `DP_EVTHEAD`,
`DP_EVTTAIL`, and the rings `DP_CMDRING` and `DP_EVTRING`, `DP_CMD_SIZE` and `DP_EVT_SIZE` bytes, with a module's
block `IO_BLOCK` bytes. The values: `DP_MAGIC_V`, `DP_VERSION_1`, `DP_VENDOR_OO`, `DP_CLASS_VIDEO`, `DP_CLASS_SOUND`,
`DP_CLASS_NET`, `DP_CLASS_MATH`, `DP_FW_B`, `DP_FW_PENDING`, `DP_FW_FELLBACK`, `DP_CTRL_DRQ`, `DP_CTRL_XABORT`,
`DP_CTRL_FWRESTART`, `DP_CTRL_RESET`, `DP_ST_READY`, `DP_ST_EVT`, `DP_ST_XFER`, `DP_ST_DATA`, `DP_ST_EVLOST`,
`DP_ST_CMDERR`, `DP_ST_FWBUSY`, `DP_ST_IRQ`, `DP_IRQ_EVT`, `DP_IRQ_XDONE`, `DP_IRQ_CMDROOM`, `DP_IRQ_READY`,
`DP_IRQ_CMDERR`, `DP_IRQ_OWN`, `DP_X_NONE`, `DP_X_IN`, `DP_X_OUT`; the records' fields `DP_CR_OP`, `DP_CR_LEN`,
`DP_CR_TAG`, `DP_CR_FLAGS`, `DP_CR_ARGS` (the command header, `DP_CR_HDR` bytes) and `DP_ER_KIND`, `DP_ER_LEN`,
`DP_ER_TAG`, `DP_ER_STATUS`, `DP_ER_STAMP`, `DP_ER_DATA` (the event header, `DP_ER_HDR` bytes), `DP_ALIGN`,
`DP_REC_MAX`, `DP_WRAP`, `DP_CF_QUIET`, `DP_CF_FENCE`; the commands `DP_NOP`, `DP_IDENTIFY`, `DP_STOP`,
`DP_FREEALL`, `DP_EVENTS`, `DP_SELFTEST`, `DP_CHECKSUM`, `DP_FW_BEGIN`, `DP_FW_COMMIT`, `DP_MEM_ALLOC`, `DP_MEM_FREE`,
`DP_MEM_INFO`, `DP_MEM_WRITE`, `DP_MEM_READ`, `DP_MEM_COPY`, `DP_MEM_FILL`, `DP_MEM_HOST`, `DP_MEM_UNMAP`, with
`DP_MA_CLEAR`, `DP_MA_MAPPABLE` and `DP_IDENT_LEN`; the events `DP_EV_REPLY`, `DP_EV_XFERDONE`, `DP_EV_FWRESULT`,
`DP_EV_LOST`; the errors, each `DP_` and its name below: `DP_E_UNKNOWN`, `DP_E_PARAM`, `DP_E_HANDLE`,
`DP_E_MEMORY`, `DP_E_BUSY`, `DP_E_DATA`, `DP_E_XFER`, `DP_E_STATE`, `DP_E_NOTREADY`, `DP_E_FIRMWARE`, `DP_E_LENGTH`,
`DP_E_RANGE`, `DP_E_APERTURE`, `DP_E_RING`, `DP_E_ABORTED`; the features `DP_F_FWUPDATE`,
`DP_F_READ`, `DP_F_WIDE`, `DP_F_APERTURE`, `DP_F_SELFTEST` (DP_FEATURES's byte 0).

### Commands ###

#### The command record ####

A command is a 4-byte header and its arguments:

| Byte | What |
|---|---|
| +0 | the opcode (`$FF` is never one: it is the ring's [wrap marker](#the-rings)) |
| +1 | LEN, the bytes of arguments after the header, 0-252 |
| +2 | a tag, the host's own, 1-255, given back in the reply and in any event the command causes; 0 means none |
| +3 | flags: bit 0 QUIET, no reply unless the command fails; bit 1 FENCE, the command waits until every command before it has finished, not only started; bits 2-7 reserved, 0 |
| +4… | LEN bytes of arguments, little-endian |

A record takes 4 + LEN bytes rounded up to a multiple of 4, so every record starts on a 4-byte boundary and the
largest is 256 bytes. Bulk data never goes in a record: it goes by a [transfer](#data-transfers-and-dma).

**The opcodes:** `$00-$1F` the protocol's (below, the same on every card), `$20-$EF` the class's (each card's batch
numbers them, grouped by feature in the high nibble, as sound revision 3's were), `$F0-$FE` reserved.

#### The protocol's commands ####

| Op | Name | Arguments | The reply's results |
|---|---|---|---|
| `$00` | NOP | none | none: with FENCE, a marker that every command before it has finished |
| `$01` | IDENTIFY | none | 64 bytes ([below](#identification-and-discovery)) |
| `$02` | STOP | none | none: everything the card is doing stops (sound's STOPALL; video's drawing); memory is kept |
| `$03` | FREEALL | none | none: STOP, then every handle freed |
| `$04` | EVENTS | +0-1 a mask, bit n wanting event kinds `$n0-$nF` | none. Kinds `$00-$1F` are always sent, whatever the mask; the class's left out are counted, not queued |
| `$05` | SELFTEST | +0-3 what to test, the class's bits | +0-3 the bits tested (those asked that the card has), +4-7 those that failed |
| `$06` | CHECKSUM | +0-1 a handle, +2-5 an offset, +6-9 a length (0: to the end) | +0-3 the CRC-32 of those bytes, +4-7 the bytes it covers |
| `$08` | FW_BEGIN | +0-3 the image's length | none; a transfer to the card opens ([firmware](#firmware)) |
| `$09` | FW_COMMIT | none | none; an FWRESULT event follows |
| `$10` | MEM_ALLOC | +0-1 a handle, the host's choice, 1-65,535; +2-5 the size in bytes; +6 flags: bit 0 CLEAR (zeroed), bit 1 MAPPABLE (it may be given an aperture address); +7 reserved, 0 | +0-3 the size given (the request rounded up to the card's unit) |
| `$11` | MEM_FREE | +0-1 a handle | none |
| `$12` | MEM_INFO | none | +0-3 the bytes allocatable in all, +4-7 those free, +8-11 the largest free run, +12-13 the handles in use, +14-15 the most the card can hold |
| `$13` | MEM_WRITE | +0-1 a handle, +2-5 an offset into it, +6-9 a length | none; a transfer to the card opens |
| `$14` | MEM_READ | +0-1 a handle, +2-5 an offset, +6-9 a length | none; a transfer from the card opens |
| `$15` | MEM_COPY | +0-1 the source handle, +2-5 its offset, +6-7 the destination handle, +8-11 its offset, +12-15 the length | none, once copied (overlapping runs copy as if through a buffer) |
| `$16` | MEM_FILL | +0-1 a handle, +2-5 an offset, +6-9 a length, +10 the unit (1 or 2 bytes), +11-12 the value | none, once filled |
| `$17` | MEM_HOST | +0-1 a handle | +0-2 the handle's address in the aperture, +3-6 the bytes it shows ([surfaces](#surfaces-and-the-aperture)) |
| `$18` | MEM_UNMAP | +0-1 a handle | none: the handle no longer has an aperture address |

The numbers in `$07`, `$0A-$0F` and `$19-$1F` are kept for the protocol's later commands. There is no command to
abort a transfer: CTRL's XABORT does it at once, since a command would wait in the ring behind the very transfer it
was sent to end.

#### The rings ####

Both rings work the same way, one side writing and the other reading:

- **The writer** puts a record at its head and then moves the head past it: for commands, the host writes the record
  into DP_CMDRING and then DP_CMDHEAD; for events, the card writes into DP_EVTRING and then moves DP_EVTHEAD. A record
  is never seen half written: the head moves only once the whole record is in.
- **The reader** takes records from its tail up to the head and then moves the tail: the card moves DP_CMDTAIL as it
  takes each command (its bytes copied out, so the room is the host's again at once); the host writes DP_EVTTAIL when
  it has read its events.
- **Empty and full:** the ring is empty when head and tail are equal, so it is never filled completely: the room is
  the ring's size, less head minus tail (modulo the size), less 4.
- **The wrap:** a record never runs past the ring's end. If the next record won't fit before the end, the writer puts
  `$FF` at the head (a wrap marker, 4 bytes, always room since records are 4-aligned) and the record at offset 0.
  The reader that meets `$FF` goes on at offset 0. So a record is always one run of bytes, and the host can copy a
  record in or out with one `MVN`.
- **A ring error.** A command record that runs past DP_CMDHEAD, or a LEN that can't be, stops the card taking
  commands: DP_STATUS's CMDERR and DP_ISR's CMDERR are set, DP_ERROR is `E_RING`, and nothing more is taken until
  CTRL's RESET. That is a host's bug, not a card's state, so it is never quietly skipped.

**The cost.** A 16-byte command copied in by `MVN` is about 130 cycles with the I/O wait state, and the doorbell a
16-bit store: about 14 µs in all. A reply read back and the tail moved is about the same. Bulk data goes by DMA.

#### Completion, ordering and what the host waits on ####

- **Order.** The card takes commands in the ring's order and runs each as if the one before had finished: a command
  sees every effect of the commands before it. A card may overlap work inside itself (draw while it parses the next
  command) only where nothing could tell.
- **Every command gets exactly one REPLY,** in the order the commands were given, when it has run, with its tag and a
  status: 0 done, or an [error](#the-protocols-errors). With QUIET the reply comes only for an error. A command
  that starts something lasting (a transfer opened, a tune played) replies when the thing has started; its end, if
  anything reports it, is an event carrying the command's tag (XFERDONE for a transfer, the class's for the rest).
- **Replies are never lost.** The card takes a command only when the event ring has room for its reply, so a full
  event ring stops the command ring, not the replies. Only the class's own events can be dropped ([events](#events)).
- **How many can be outstanding:** as many as the command ring holds, about 60 of 16 bytes. A host that wants a
  bound waits for replies; the protocol sets none.
- **Transfers in order.** One transfer is open at a time on a card (DP_DATA is one port, and a DMA grant names the
  card, not a stream). A command that would open a second waits until the first has closed, and the commands behind
  it wait with it; a command that names a handle whose transfer is open waits for it too. CTRL's XABORT doesn't wait.
- **What the host waits on:** never a bus cycle. It waits for room in the command ring (DP_CMDTAIL, or DP_ISR's
  CMDROOM), for a reply or an event (DP_EVTHEAD, DP_STATUS's EVT, or the interrupt), for a transfer's end (XDONE, the
  DMA channel's terminal count, then XFERDONE), and for READY after a restart. Each wait has a time-out in the host's
  driver.

### Events ###

#### The event record ####

An event is an 8-byte header and a payload:

| Byte | What |
|---|---|
| +0 | the kind (`$FF` the wrap marker) |
| +1 | LEN, the payload's bytes after the header, 0-248 |
| +2 | the tag of the command it answers or was caused by; 0 for one no command caused |
| +3 | the status: 0, or an [error](#the-protocols-errors) (a REPLY's result; an XFERDONE's) |
| +4-7 | the card's millisecond count when it happened (DP_TIME's) |
| +8… | LEN bytes of payload, little-endian: a REPLY's results, or the event's object (a handle, a stream, a voice) and its data |

A record takes 8 + LEN bytes rounded up to a multiple of 4.

**The kinds:** `$00-$1F` the protocol's, `$20-$EF` the class's (grouped in the high nibble as its commands are, so
that a class's group of commands and its events share a number), `$F0-$FE` reserved. The protocol's:

| Kind | Name | Tag | Status | Payload |
|---|---|---|---|---|
| `$01` | REPLY | the command's | its result | the command's results |
| `$10` | XFERDONE | the command that opened the transfer | 0, `E_DATA` (what came was checked and refused), `E_ABORTED` | +0-3 the bytes moved; then any results the opening command's class defines |
| `$11` | FWRESULT | FW_COMMIT's | 0 (written and marked to boot) or `E_FIRMWARE` | +0-1 the image's version (major, minor), +2-3 its build |
| `$12` | LOST | 0 | 0 | +0-1 the events dropped since the last LOST |

#### The interrupt ####

The card pulls /IRQ while DP_ISR AND DP_IEN is not 0, or while its own registers interrupt with theirs enabled (which
shows as DP_ISR's OWN). In native mode the north bridge's poll finds it and the CPU enters the card's entry at IVBASE
+ 4 × ID ([vectored IRQs](#vectored-irqs)). The handler reads DP_ISR, drains the event ring to its head when EVT is
set, clears the edge bits it has served by writing them back, and turns to the card's own registers when OWN is set.

**EVT is a level,** as sound revision 3's was: set while DP_EVTHEAD and DP_EVTTAIL differ, so an event that arrives
between the handler's last read and its return keeps the line low and is served at once, never lost.

#### Overflow ####

- **Replies never overflow** ([above](#completion-ordering-and-what-the-host-waits-on)).
- **The class's events** are coalesced where a repeat says nothing new (one data request outstanding a stream, one
  count a threshold), and every count in a status reply is exact, so a dropped event is found by asking.
- **When the ring is full** the card drops the class's events, counts them and sets DP_STATUS's EVLOST. When room
  comes back, its next record is a LOST event with the count, and EVLOST clears. So the host learns of the loss in
  order, at the place it happened.

### Data: transfers and DMA ###

**OO-2 (decided 2026-12-02, the kickoff's 13a and batch 2's DMA):** data goes into and out of card memory by DMA, on
the controller at `DMA` ([DMA](#dma)): a channel whose CARD names the card's module, the card asking on /DREQ and
answering its own data line in the poll, fly-by grants on DP_DATA.

- **Opening.** MEM_WRITE, MEM_READ, FW_BEGIN and the class's loads open a transfer of an exact length: DP_STATUS's
  XFER, DP_XDIR, DP_XTAG and DP_XLEFT say so. Its bytes go through DP_DATA, by DMA or by the CPU.
- **By DMA.** The host arms a channel: CARD the card's module (with WIDE if DP_FEATURES says DP_DATA takes words),
  demand mode, memory to card for a write or card to memory for a read, ADDR the host's buffer, COUNT the piece. It
  sets DP_CTRL's DRQ. The card pulls /DREQ only while a transfer is open and DP_DATA can move a byte, so the demand
  transfer pauses by itself when the card is full (or has nothing yet) and nothing asks between transfers. The host
  may arm the channel before the command's reply: no request comes until the transfer is open.
- **Pieces.** COUNT is 16 bits, so a transfer longer than 64 KB goes in pieces, the channel re-armed at each terminal
  count; the card's transfer stays open across them. The piece rule ([transfers](#transfers)) sizes them under
  OODOS.
- **By the CPU.** A loop reads DP_STATUS's DATA and moves bytes or words through DP_DATA: enough for the ROM and the
  monitor.
- **The end.** When DP_XLEFT reaches 0, DP_ISR's XDONE is set; once the card has checked what came (a firmware
  image's CRC, a sound file's header), XFERDONE carries the result with the opening command's tag. CTRL's XABORT
  ends a transfer early: XFERDONE with `E_ABORTED` and the bytes moved; what a class keeps of a part-written object
  is its own rule (sound revision 3's was "the slot is left empty").
- **The channels** are OODOS's to give: the controller's reset CARD values keep channel 1 for the video card and 2
  for the sound card ([DMA registers](#dma-registers)); the OO-AP's is 4 under OODOS 1.x's plan; the Ethernet card's
  is chosen with it.

#### Handles, not addresses ####

A command names card memory by a **handle** and an offset into it, never by a card address. The card allocates
where it likes, can move what it holds, and keeps its layout private: the rule sound revision 3 set ("a caller never
knows what is inside it"), carried to every card.

- **The host names its handles,** 1-65,535, in MEM_ALLOC (or a class's command that makes a typed object), as sound
  revision 3's host named its slots. So the host can queue an allocation, the write that fills it and the command
  that uses it, all at once, without waiting for a reply to learn a name. A name in use is refused with `E_HANDLE`.
- **An offset and a length** are checked against the handle's size: past it is `E_RANGE`.
- **A handle is the card's, not a program's:** OODOS owns the card and its names; how it gives handles to programs
  is OODOS 2.x's.

#### Surfaces and the aperture ####

**OO-2 (decided 2026-12-02, the kickoff's 13b):** the video card's aperture is flat, 512 KB, in the top megabyte
(`VIDEO_APERTURE`), and a contract on surfaces. **OO-2 (decided 2026-12-02, batch 3's dispositions):** how the protocol
carries it (its point 9); the surfaces' formats are **proposed, for batch 4**.

- **A surface is a handle with an aperture address.** The video card makes a surface by a class command that gives
  it a width, a height and a format (batch 4), or by MEM_ALLOC with MAPPABLE; it is a handle like any other, so
  MEM_WRITE, MEM_COPY, MEM_FILL, CHECKSUM and the draw commands all take it.
- **MEM_HOST gives it to the host.** Its reply comes once every command before it that touches the handle has
  finished, and gives the handle's address in the aperture and the bytes it shows. From then the host may read and
  write those bytes through the aperture, and only those.
- **Naming it hands it back.** The first command after that which names the handle hands the surface to the card;
  the host doesn't write it again until another MEM_HOST. So a program draws into a surface by stores, then asks the
  card to blit it, then waits for MEM_HOST before storing into it again.
- **Ordering across the two paths.** The card applies every aperture write it has taken before it takes a command
  whose doorbell came after it: both reach the same card, in the bus's order. So a program needs no fence between its
  stores and its command.
- **The aperture is the card's to map.** Which part of the 8 MB a surface's bytes are, and whether a surface keeps
  its aperture address across MEM_UNMAP and MEM_HOST, is the card's; a program keeps no address past the MEM_HOST
  that gave it. 512 KB of aperture against 8 MB of surfaces means not every surface can be mapped at once:
  `E_APERTURE` says there is no room, and MEM_UNMAP makes some.
- **A card without an aperture** (the sound card, the kickoff's 13c) has DP_FEATURES's APERTURE clear and refuses
  MEM_HOST with `E_UNKNOWN`; MAPPABLE is refused with `E_PARAM`.

### Managing card memory ###

- **The size:** DP_MEMSIZE in 64 KB units, 128 for the video and sound cards' 8 MB (the kickoff's 13d), with no
  smaller versions; software reads it all the same. Part of it is the card's own (scan-out's buffers, a stream's
  decoder, the firmware's tables), so MEM_INFO's free bytes, not MEMSIZE, say what can be allocated.
- **Allocation:** MEM_ALLOC and MEM_FREE, with the class's typed objects drawn from the same memory; the unit, the
  alignment and the placement are the card's. A failed allocation is `E_MEMORY`, whatever the reason (no room, or no
  run large enough).
- **What lasts:** /RESET and CTRL's RESET keep card memory and its handles, as sound revision 3's store and the
  storage card's mounts last; OODOS's cold boot sends FREEALL, so a session starts empty. FWRESTART and power-on
  empty it.

### Firmware ###

**OO-2 (decided 2026-12-02, the kickoff's 13a):** two firmware images in the card's flash. **OO-2 (decided 2026-12-02,
batch 3's dispositions):** how they are used, from sound revision 3's way ([Flash and the
update](#flash-and-the-update)).

- **A and B.** The card's flash holds two images and a small record of which is marked to boot. Power-on and
  FWRESTART boot the marked one. DP_FWSLOT says which is running.
- **The update** goes through the protocol: FW_BEGIN opens a transfer of the image's length, the image goes in by
  DP_DATA (by DMA or the CPU), and FW_COMMIT has the card check it (its header's magic, vendor, device and lengths,
  and both CRCs) and write it into the slot not running. FWRESULT says whether it was written and marked. The next
  FWRESTART or power-on boots it.
- **On trial, then kept.** A newly marked image boots on trial. Once it has come up and passed its own checks it
  sets READY and marks itself good; if it fails to come up (the card's watchdog, or a check failed), the card boots
  the other image, sets DP_FWSLOT's FELLBACK and marks the new one bad. So a bad image never leaves a card that
  doesn't start, and the host learns of it. A card whose images are both bad is recovered by the hardware's own path
  (a programming header), not by software.
- **The image** starts with a 32-byte header, as sound revision 3's did, now with the vendor and device:

  | Bytes | What |
  |---|---|
  | +0-3 | the magic, `OOFW` in ASCII |
  | +4-5 | the vendor (DP_VENDOR's) |
  | +6-7 | the device (DP_DEVICE's) |
  | +8 | the header's version, 1 |
  | +9 | reserved, 0 |
  | +10-11 | the image's version, major then minor, as DP_FWVER will read |
  | +12-13 | its build |
  | +14-15 | reserved, 0 |
  | +16-19 | the body's length |
  | +20-23 | the body's CRC-32 |
  | +24-27 | reserved, 0 |
  | +28-31 | the CRC-32 of +0-27 |

  The CRC-32 is the common one (polynomial `$04C11DB7`, reflected, from `$FFFFFFFF`, inverted at the end), as sound
  revision 3's.
- **What the host may assume during an update.** Until FWRESULT, the card goes on running its image and serving
  every command, the class's work included (a tune plays on); only FW_BEGIN and FW_COMMIT are refused (`E_BUSY`)
  while DP_STATUS's FWBUSY is set. A power cut or FWRESTART before FWRESULT drops the update: the old image stays the
  one that boots, and the host sends it again. After FWRESTART, READY is clear until the image is up (DP_ISR's READY
  then), the rings and card memory are empty and every handle is gone; the front end's registers answer throughout.
- **The version** is in DP_FWVER and DP_FWBUILD, and in IDENTIFY's reply with the other image's, so the ROM,
  SYSINFO and the diagnostics show both.

### Reset and Apple IIe mode ###

- **Power-on:** the firmware boots and sets READY (and DP_ISR's READY) within 250 ms, a spec the hardware meets; the
  ROM waits up to 1 s for it before it calls the card absent.
- **/RESET and CTRL's RESET:** the open transfer is abandoned, both rings are emptied (every head and tail 0),
  DP_CTRL, DP_IEN and DP_ISR are 0, the class's work stops (STOP's), and the event mask is all ones. The firmware
  keeps running (READY stays), and card memory and its handles are kept. A command half written is simply never
  published: no doorbell, no command.
- **FWRESTART:** as /RESET, and the firmware starts again from the image marked to boot, card memory emptied.
- **Apple IIe mode:** the protocol cards are idle and their blocks unreachable, as on the OO-1: entering the mode
  pulses /RESET, and the DMA controller is held idle. The video card's Apple II modes are its own registers' (batch
  4), not the protocol's.

### The protocol's errors ###

One list for a REPLY's status, an XFERDONE's and DP_ERROR: `$01-$3F` the protocol's, `$40-$7F` the class's, `$80-$FF`
reserved. The protocol's keep sound revision 3's numbers where they mean the same:

| Code | Name | Meaning |
|---|---|---|
| 0 | | done |
| 1 | `E_UNKNOWN` | not a command the card knows: the record is skipped by its LEN and nothing is done |
| 2 | `E_PARAM` | an argument out of range |
| 3 | `E_HANDLE` | no such handle, or (MEM_ALLOC) the name is in use |
| 4 | `E_MEMORY` | not enough card memory |
| 5 | `E_BUSY` | what it needs is in use |
| 6 | `E_DATA` | the data isn't what it should be |
| 7 | `E_XFER` | a transfer is open, or none is, where the command needs the other |
| 8 | `E_STATE` | not in the state the command needs |
| 9 | `E_NOTREADY` | the firmware isn't up |
| 11 | `E_FIRMWARE` | an update's image is bad: its magic, vendor, device, a length or a CRC |
| 12 | `E_LENGTH` | LEN is wrong for the command: shorter than its fixed part, or longer than this card's version knows |
| 13 | `E_RANGE` | an offset or a length runs past the handle's end |
| 14 | `E_APERTURE` | no room in the aperture: unmap a surface first |
| 15 | `E_RING` | the command ring is malformed (DP_ERROR only) |
| 16 | `E_ABORTED` | the transfer was ended by XABORT (XFERDONE only) |

Code 10, sound revision 3's JAM, isn't reused: batch 4 moves the 6510's jam into the sound card's own codes.

### Identification and discovery ###

- **The ROM, and OODOS,** probe each module's ID byte at `+$07F` (not `0x8`, `0xD` or `0xF`): `$FF` is an empty
  slot. Then DP_MAGIC: "DP" is a protocol card, `$FF $FF` a register card, driven by its own registers. A protocol
  card's DP_VERSION, DP_CLASS, DP_VENDOR and DP_DEVICE choose its driver; DP_FWVER and DP_MEMSIZE are there to show;
  then the host waits for READY and sends IDENTIFY for the rest.
- **IDENTIFY's reply** (64 bytes): +0-1 the vendor, +2-3 the device, +4 the class, +5 the board's revision, +6 the
  protocol's version, +7 the queues, +8-9 the running image's version, +10-11 its build, +12 DP_FWSLOT, +13 the
  other image's state (0 none, 1 good, 2 bad, 3 on trial), +14-15 the other image's version, +16-17 MEMSIZE, +18-19
  reserved, +20-27 DP_FEATURES, +28-31 the free card memory in bytes, +32-55 the card's name in ASCII, NUL-padded,
  +56-63 its serial number, 8 bytes (0 if it has none). A class's fuller report is a class command (sound revision
  3's own IDENTIFY, for one).

<a id="features"></a>

**The features** (DP_FEATURES, 64 bits): bytes 0-1 the protocol's, the same on every card:

| Bit | Name | Meaning |
|---|---|---|
| 0 | FWUPDATE | FW_BEGIN and FW_COMMIT work |
| 1 | READ | MEM_READ works: data comes out of the card |
| 2 | WIDE | DP_DATA takes words from a WIDE grant |
| 3 | APERTURE | the card has an aperture: MEM_HOST and MAPPABLE work |
| 4 | SELFTEST | SELFTEST tests something |
| 5-15 | | reserved, 0 |

Bytes 2-7 are the class's, each card's batch numbering them. **Room for later additions** is a bit each, 0 until the
firmware has it, so a driver tests the bit, not the version. **Proposed, for batch 4** (batch 3's 19): the sound card's
byte 2 is revision 3's FEATURES byte as it was (two SIDs, the 6510, the ES5503, raw PCM, MP3, the EQ, the vis page), its
byte 3 revision 3's FEATURES2 with **MOD playback** (the kickoff's 16) and **a SNES sound core, reserved** (15) beside
them; the video card's has **the draw commands**, **the Apple II modes** and **a SNES mode, reserved**.

### Versioning ###

DP_VERSION is the protocol's version, 1 now. The protocol grows and never breaks, in the house's way (the OO-1's
"interfaces only grow", which the books held OODOS 1.0 to):

- **Every existing command keeps its opcode, its arguments and its results; every event kind its layout.** An
  addition (a command, an event kind, a feature bit, a meaning given to a reserved byte) raises DP_VERSION, or for a
  class's addition, sets a feature bit.
- **A reserved byte or bit is 0 both ways** until it is given a meaning.
- **An unknown command** is answered `E_UNKNOWN` and skipped by its LEN; the ring goes on.
- **Unknown event kinds** are skipped by their LEN, and feature bits a host doesn't know are ignored.
- **A command may grow at its end.** A card reads missing trailing arguments as 0, and 0 always means the earlier
  behaviour; arguments longer than the card's version knows are refused (`E_LENGTH`), so a newer host's request is
  never half done. A reply may grow at its end, and a host ignores bytes past those it knows.
- **A host detects an addition** by DP_VERSION (`>=`, never `=`) or by a feature bit, never by refusing a card for
  its version.

### Multiple clients ###

**OODOS owns the cards,** as OODOS 1.x owned the sound card: a program asks OODOS, and OODOS keeps the one ring
pair. Inside one CPU that is enough. A program's call and an interrupt handler both send commands: the driver keeps
the reserve, write and doorbell of a record together (interrupts off for those few instructions), and splits the
tags (OODOS 1.x's sound driver gave the program 1-127 and the handler `$80` up), so a record is never interleaved
and a reply always finds its waiter.

**A second CPU** (the kickoff's 19, on a dual-CPU CPU card) would want a ring pair of its own, so that neither CPU has
to lock the other out of the first. **Reserved, not designed:** DP_QUEUES's other bits, `+$0C0-$0FF` for a second pair's
registers and `+$100-$3FF` for its rings. Until a second CPU is designed, every card has one pair, and DP_QUEUES reads
`$01`.

### The emulator's side ###

ooe-6502 implements the protocol once, as a base for the card models: the registers and the rings, the doorbells,
the REPLY and event rules (room kept for replies, LOST), DP_DATA's transfers and /DREQ, the interrupt, the handles
and their allocator, the firmware's two slots and the update's path, and RESET, FWRESTART and READY. A card model
adds its class's commands and events and its own 128 bytes. Sound revision 3's model (`sound_card3`, the front end,
and `sound_fw`, the firmware) is most of it already, split along that line. **Proposed, for batch 6,** which
details it (batch 3's 22).



## Video ##

**Decided**

- **Output:** a single VGA timing, 640×480 at 60 Hz, for every mode. 60 Hz matches the Apple II's frame rate.
- **Snooping:** the card refreshes the screen from its own memory, which it fills by snooping the backplane.
  - Each write to a display region is copied into the card's memory as it happens.
  - The CPU, and DMA, write the screen as ordinary system RAM, and programs can read it back.
  - No CPU cycles are taken, so Apple II timing is undisturbed.
  - The PC never refreshed video by DMA either; a 640×480 refresh would need more than twice what the bus can
    carry.
  - **Proposed (2026-11-10): revision 2 reverses this for native mode.** The card draws from 2 MB of its own
    memory, which the CPU reaches through an aperture and a data port, and it snoops nothing in native mode; banks
    8–B go back to the system. Apple II mode keeps snooping as above.
    [Video card revision 2](#video-card-revision-2) has it, and [video-rev2.md](video-rev2.md) the reasons.
- **Native use is mostly an OS and games,** so the card has tiles and sprites.
- **Bitmaps are 256 or 512 pixels wide,** so each row is one 6502 page: y is the address's high byte and x the low
  byte.

**Proposed: layers.** The card draws two background layers plus sprites. Each layer is one of these types:

| Type | Format | Memory |
|---|---|---|
| Text | 80×30 or 40×30 cells, 8×16 font, one character byte and one attribute byte each (16 foreground and 16 background colours); the 4 KB font is in RAM and can be redefined | 4.8 KB at 80×30 |
| Tile | 8×8 or 16×16 tiles at 4 or 8 bits per pixel; map up to 64×64 entries of 2 bytes (10-bit tile number, 4-bit palette, H and V flip); fine scroll with wrap-around | map up to 8 KB, plus tiles |
| Bitmap 256 | 256×240, 8 bits per pixel, shown doubled at 512×480 | 60 KB, one bank |
| Bitmap 512 | 512×480, 4 bits per pixel | 120 KB, two banks |
| Mono | 640×480, 1 bit per pixel | 37.5 KB |

**Sprites:**

- 64 of them, each 8, 16, 32 or 64 pixels on a side, at 4 or 8 bits per pixel.
- An 8-byte attribute entry each, 512 bytes in all: position, image, palette, flips, and priority against the two
  layers.
- About 32 per scan line.
- A collision flag and interrupt.

**Common to every mode:**

- a 256-entry palette of 12-bit RGB (decided);
- a display base register (one write to flip between buffers);
- fine scroll on each layer;
- a border colour;
- interrupts at vertical blank and at a chosen scan line.

**Where the data lives.** All video data (maps, tiles, sprite tables, bitmaps) is in banks 8–B, 256 KB, which the
card mirrors. A game keeps its sprite table anywhere in RAM and copies it into the video banks with one 512-byte
DMA during vertical blank, about 72 µs, as the NES does. Storage can load tiles and pictures straight into the video
banks. **Proposed, revision 2:** all of it is in card memory instead, 2 MB, and the sprite table goes to the card
through the data port by DMA on channel 1.

**Hardware.** The card needs an FPGA: it must capture an address and data every 140 ns (every 70 ns in turbo),
and draw layers and sprites at the VGA pixel clock (25.175 MHz). The Commander X16's VERA is a useful reference.
The difference is that VERA's memory is reached through I/O ports, while here the screen is ordinary memory.
**Proposed, revision 2:** the card no longer captures native writes; it has an SRAM bus of its own, which scanout,
the aperture, the port and the Apple mirror share.

**Apple II mode.** The card snoops what the IIe's video reads, in banks 0 and 1:

- text and low-res pages 1 and 2 (`$0400–$0BFF`);
- hi-res pages 1 and 2 (`$2000–$5FFF`);
- the display switches `$C050–$C05F` and `$C00C–$C00F`. These change on reads as well as writes, so the card
  watches both.

It draws:

- 40- and 80-column text, low-res, hi-res, double low-res, double hi-res, and mixed mode;
- flashing characters, the alternate character set and MouseText;
- NTSC colour artifacts.

Apple graphics are 280×192, or 560×192 in double modes, and double to 560×384, centred in 640×480. The
Pico-based Apple II VGA cards (AppleII-VGA, A2DVI) work the same way.

**Limit:** the display is not locked to the CPU clock. Effects that switch modes at an exact cycle mid-frame
("vapor lock", raster splits timed by cycle counting) won't display correctly. Ordinary software is unaffected.

### Video registers ###

**Decided.** The card's block is `$C480–$C4FF` (module ID `0x9`). The registers only set up the display; all
display data (text, maps, tiles, bitmaps, sprite table, palette) is in the snooped video banks 8–B. This is revision
1, ID `$91`; revision 2 (proposed) moves the bases and the layers' registers ([below](#video-card-revision-2)).
*Revision 2's layer types 6 and 7, bitmap 640 and direct 640 (proposed 2026-11-20), two 640×480 colour layers in
CONFIG's spare TYPE values, are recorded in [video640.md](video640.md), beside the frozen video-rev2.md.*
*Revision 2's full-resolution sprites (proposed 2026-11-20), SPRCTL at `$C48E` and a sprite entry's byte 3 bit 7,
so a sprite is drawn 1×1 at 640×480 positions, are recorded in [sprites640.md](sprites640.md), beside it too.*

- **Base registers** are one byte in **1 KB units** of video memory: physical address `$80000 + base × 1024`.
  Sprite images use 12-bit addresses in 64-byte units.
- **Latching.** Base and scroll registers take effect at the next vertical blank, so one write flips buffers without
  tearing.
- In Apple mode the block is hidden; the card follows AMODE and draws the Apple modes from banks 0 and 1.

**Global** (offset from `$C480`):

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00` | CTRL | read/write | bit 0 display on; bit 1 layer 0 on; bit 2 layer 1 on; bit 3 sprites on |
| `$01` | BORDER | read/write | border colour (palette index) |
| `$02` | PALBASE | read/write | palette location: 256 entries × 2 bytes |
| `$03` | SPRBASE | read/write | sprite table location: 64 entries × 8 bytes |
| `$04` | IEN | read/write | interrupt enables: bit 0 vertical blank, bit 1 scan line match, bit 2 sprite collision |
| `$05` | ISR | read; write 1 to clear | the same bits, pending; any of them pulls bit 1 of IRQH (ID 9) low |
| `$06`–`$07` | LINE | read/write | write: the 10-bit scan line for the line interrupt. Read: the line being drawn now |
| `$08` | STATUS | read | bit 7 in vertical blank; bits 0–3 COLL, the collision groups in the last collision |
| `$09` | SPLASH | read/write | bit 0: play the boot splash from the card's own ROM ([Boot splash](#boot-splash)); clears itself when it ends |
| `$7F` | ID | read | card type and revision |

**Layers** (layer 0 at `$10`, layer 1 at `$20`):

| Offset | Name | Purpose |
|---|---|---|
| `+$0` | CONFIG | bits 2–0 TYPE: 0 text 80×30, 1 text 40×30, 2 tile, 3 bitmap 256, 4 bitmap 512, 5 mono. Bit 3 tile size 8 or 16. Bit 4 tiles at 4 or 8 bpp. Bits 5–6 map size, 32 or 64 entries each way. Bit 7 text: attribute bit 7 blinks (as on the PC) instead of a bright background |
| `+$1` | MAPBASE | text: character and attribute buffer. Tile: the map. Bitmap or mono: the image |
| `+$2` | TILEBASE | tile: tile images. Text: the font |
| `+$3`–`$4` | HSCROLL | 10 bits, wraps |
| `+$5`–`$6` | VSCROLL | 10 bits, wraps |
| `+$7` | PALOFS | added to the high 4 bits of 4 bpp pixels, text colours and mono pixels: any 16-colour slice of the palette |

**Formats in video memory:**

- **Palette entry:** 2 bytes, `GGGGBBBB` then `0000RRRR`. Colour 0 is transparent in layers and sprites. The palette
  is ordinary snooped memory, so a DMA during vertical blank fades it and a PALBASE write swaps it; the FPGA copies
  the 512 bytes into its own RAM when PALBASE changes.
- **Sprite entry** (8 bytes, the X16 VERA layout, so its tools and ideas carry over):

  | Byte | Contents |
  |---|---|
  | 0–1 | bits 0–11: image address in 64-byte units. Bit 15: 8 bpp |
  | 2–3 | X, 10 bits |
  | 4–5 | Y, 10 bits |
  | 6 | bits 0–1 H and V flip; bits 2–3 depth (0 off, 1 behind both layers, 2 between, 3 in front); bits 4–7 collision group mask |
  | 7 | bits 0–3 palette offset; bits 4–5 width (8, 16, 32, 64); bits 6–7 height |

- **Bitmaps:** bitmap 256 (8 bpp) and bitmap 512 (4 bpp) are both 256 bytes per row, one page each, so y is the high
  byte of the address relative to MAPBASE. Mono is 80 bytes per row, packed.
- **Text:** each cell is a character byte then an attribute byte (foreground in the low 4 bits, background in the
  high 4), 80 or 40 cells a row. The font is 256 characters of 16 bytes at TILEBASE, the leftmost pixel in bit 7.
  40 columns are shown doubled across.

**Decided (2026-10-24), filling in what the tables leave open,** as the emulator draws it:

- **Transparency:** a layer or sprite pixel whose value is 0 *before* PALOFS is added is transparent.
- **What shows through:** where every layer is transparent, the screen shows palette entry 0. Outside the area a
  layer covers (the bitmap modes don't fill 640x480), it shows the BORDER colour.
- **Display off** (CTRL bit 0 clear) is black. The timing, and its interrupts, keep running.
- **Blink:** with CONFIG bit 7, a cell whose attribute has bit 7 set shows only its background for 16 frames in
  every 32 (about 1.9 Hz, the PC's rate), and the background is the low 3 bits.
- **Interrupt flags:** an event sets its ISR bit whether or not IEN enables it; the card's IRQ is ISR AND IEN.
- **Where in the line:** the vertical blank interrupt and the latching are at the start of line 480; the line
  interrupt is at the start of line LINE. Changes to memory and the palette show from the next line drawn.
- **Bitmaps** are centred: bitmap 256 (256x240, doubled both ways) and bitmap 512 both fill x 64-575, with the
  BORDER colour either side. In a 4-bit byte the left pixel is the high 4 bits, as in VERA.
- **Tile layers are 320x240, shown doubled** (as the mockup's native picture), and so are sprites: the games
  resolution. Text, mono and the bitmaps keep their own sizes.
- **Tile CONFIG:** bit 3 16x16 tiles, bit 4 8 bits a pixel, bit 5 a map 64 entries wide (else 32), bit 6 64 high.
- **Map entries** are VERA's: tile number bits 0-7, then a byte of tile bits 8-9 (bits 0-1), H flip (bit 2), V flip
  (bit 3) and a palette offset (bits 4-7). Tile *n* is at TILEBASE + *n* x its size (32, 64, 128 or 256 bytes), row
  by row. A 4-bit tile's colour is ((entry offset + PALOFS) mod 16) x 16 + pixel; an 8-bit tile's is the pixel.
- **Sprites:** X and Y wrap at 1024, so a sprite can start off the left or top. On each 320x240 line the
  lowest-numbered 32 that touch it are drawn, and a lower number is in front of a higher one. Back to front:
  the border or entry 0, depth-1 sprites, layer 0, depth-2 sprites, layer 1, depth-3 sprites. A 4-bit sprite's
  colour is its palette offset x 16 + pixel; an 8-bit sprite's is the pixel. Images are row by row, left pixel high.
- **Collisions:** opaque pixels of two drawn sprites on the same spot whose groups share a bit. At the vertical
  blank after the frame, STATUS COLL holds the shared groups and ISR bit 2 is set.

### Video card revision 2 ###

**Proposed (2026-11-10), owner to confirm:** everything in this section, from [video-rev2.md](video-rev2.md),
whose register map and card memory layout are frozen for the work. The ID becomes `$92`, so software tells the
revisions apart; what isn't said here is as revision 1 has it, above.

- **Card memory.** 2 MB of asynchronous SRAM (1M × 16, about 10 ns) on the card, shared by scanout, the aperture,
  the port and the Apple-mode mirror. Scanout reads only card memory. MEMSIZE reports what is fitted, so OODOS and
  OOLIB allocate from what is there; a later card with more changes only MEMSIZE (and, with SDRAM, the aperture's
  wait states).
- **Addresses** in card memory are 24 bits. Base registers are two bytes in **256-byte units** (card address
  `base × 256`); sprite images are 15 bits in 256-byte units, reaching 8 MB.
- **No native snooping.** Writes to banks 8–B are no longer copied; bank 8 is the aperture and banks 9–B are RAM
  ([Memory](#physical-memory-1-mb-in-16-banks)).
- **The palette** stays in card memory at PALBASE and is read each line, as the emulator does today, rather than
  copied into the card on a PALBASE write.
- **The aperture** is physical bank 8, `$80000–$8FFFF`, four 16 KB slots. Slot *n*, blocks 32 + *n*, shows card
  memory from SLOT*n* × `$4000`, so any window can be pointed at any slot. The card answers there as a memory
  module, with no wait states at ÷2. The machine fits no RAM at bank 8: the north bridge decodes it to the video
  card. *(On the new bus the aperture moves to `$E00000` and bank 8 is RAM again:
  [the video aperture moved out of RAM](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#the-video-aperture-moved-out-of-ram).)*
- **The data port:** PADDR, a 24-bit card address, and PDATA. Each access to PDATA moves PADDR by PSTEP, up or
  down, so a column or a rectangle's rows go as one stream. While PCTL's DRQ enable is set the card raises DRQ on
  channel 1 whenever the port can take or give a byte, so the DMA controller streams to or from system RAM. *(DMA
  revision 2, B2: the card pulls /DREQ by its module, 9, and channel 1 serves it by its reset CARD `$09`.)* Copies
  inside card memory go out and back through the port for now; a copy engine on the card is a later feature.
- **Latching:** the two-byte bases are latched at line 480, as the one-byte ones were.

**Registers** (offset from `$C480`; frozen 2026-11-10):

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00`, `$01` | CTRL, BORDER | read/write | as revision 1 |
| `$02`, `$03` | | read | reserved, read 0: PALBASE and SPRBASE moved to `$0A` and `$0C` |
| `$04`–`$09` | IEN, ISR, LINE, STATUS, SPLASH | | as revision 1 |
| `$0A`–`$0B` | PALBASE | read/write | the palette's card address in 256-byte units, low byte first |
| `$0C`–`$0D` | SPRBASE | read/write | the sprite table's, the same |
| `$0E`–`$0F` | | read | reserved, read 0 |
| `$10`, `$20` | layers 0 and 1 | | below |
| `$30`–`$37` | SLOT0–SLOT3 | read/write | the aperture's page registers, two bytes each, low byte first, in 16 KB pages: slot *n* shows card memory from SLOT*n* × `$4000`. /RESET sets SLOT*n* to *n*, so the aperture shows card memory `$000000–$00FFFF` in order |
| `$38`–`$3A` | PADDR | read/write | the port's card address, 24 bits, low byte first |
| `$3B` | PDATA | read/write | a write stores the byte at PADDR, a read returns it; either then moves PADDR by PSTEP |
| `$3C`–`$3D` | PSTEP | read/write | the step after each PDATA access, 16 bits, low byte first; 0 holds the address. /RESET sets 1 |
| `$3E` | PCTL | read/write | bit 0 DRQ enable. Bit 1 direction: 0 to the card (DMA writes PDATA), 1 from the card (DMA reads it). Bit 2: PADDR steps down. The other bits read 0 |
| `$3F` | MEMSIZE | read | the fitted memory in 64 KB units: 32 for 2 MB |
| `$40`–`$7E` | | read | reserved, read 0 |
| `$7F` | ID | read | `$92` |

**Layers** (layer 0 at `$10`, layer 1 at `$20`):

| Offset | Name | Purpose |
|---|---|---|
| `+$0` | CONFIG | as revision 1 |
| `+$1`–`$2` | MAPBASE | two bytes, 256-byte units, low byte first |
| `+$3`–`$4` | TILEBASE | the same |
| `+$5`–`$6`, `+$7`–`$8` | HSCROLL, VSCROLL | as revision 1, one byte higher |
| `+$9` | PALOFS | as revision 1 |
| `+$A`–`$F` | | reserved, read 0 |

- **Past the end.** Inside the fitted memory PADDR steps modulo its size, up or down. Written at or past the fitted
  end, it reads back as written and steps as a plain 24-bit counter, each PDATA access reading `$FF` or dropping
  its write, until it wraps from `$FFFFFF` to `$000000` (settled by the owner, 2026-11-11). Aperture addresses past
  MEMSIZE read `$FF` and ignore writes.
- **A DMA cycle against PCTL's direction** (/DACK reading the port while bit 1 says to the card (on DMA revision 2, a
  grant naming module 9), or writing it
  while bit 1 says from the card) moves nothing: a read gives `$FF`, a write is dropped, and PADDR doesn't step
  (settled by the owner, 2026-11-11).
- **/RESET** resets the registers and never touches card memory.
- **Sprite entries** keep the 8-byte layout, but the image address is 15 bits in 256-byte units: byte 0 its bits
  7–0, byte 1 bits 6–0 its bits 14–8, byte 1 bit 7 the colour depth as before. Bytes 2–7 are unchanged.
- **Apple II mode:** the card ignores the aperture and its registers can't be reached; DMA is idle, so the port is
  never used there ([Apple II Mode](#apple-ii-mode-1)).

**Card memory layout** (frozen 2026-11-10, owner to confirm). OODOS's region keeps today's layout at the same
offsets: what the BIOS and OODOS call unit *u* (1 KB of banks 8–B) is card address *u* × 1 KB, the base-register
value *u* × 4.

| Range | Owner | Use |
|---|---|---|
| `$000000–$03FFFF` | OODOS (the BIOS before it) | as banks 8–B today: the palette at `$000000`, the font at `$000400`, the console's text at `$002000`, OODOS's video units 0–12; the pointer's sprite table is a program's, in its part, as OODOS's `DM_POINTER` writes it |
| `$040000–$1BFFFF` | programs, through OOLIB | screens, bitmaps, tiles, sprite images |
| `$1C0000–$1DFFFF` | Apple II mode | the banks 0–1 mirror, 128 KB |
| `$1E0000–$1E0FFF` | Apple II mode | the IIe's character ROM, which `C806R` copies there |
| `$1E1000–$1FFFFF` | Apple II mode | spare |

**Open:** the FPGA part, given the SRAM bus and the bus-target timing ([video-rev2.md](video-rev2.md#open-questions),
question 7).

### Boot splash ###

**Proposed (2026-10-31).** The One Off Endeavors logo builds itself in 5 s at power-on. The card draws it from a
ROM of its own (block RAM in the FPGA), not from the video banks, so it runs before the BIOS has put anything in
video memory, costs the CPU one register write, and keeps going while the boot carries on behind it. The sound
card plays its sound alongside ([below](#the-splashs-sound)).

**What it shows.**

- The two Os and the ≡ of the icon scream in from the left as a pack, 8 frames apart, then DIGITAL MANUFACTURING
  from the right. Each comes in at up to 160 pixels a frame, motion-blurred, overshoots home by 9 pixels, holds a
  frame, snaps back with a short blur and flashes white as it lands.
- The logo is whole at 1.4 s. Half a second later VINTAGE FAST is rubber-stamped under it: a bordered imprint set
  in Phillip Cavette's distressed stamp face "4990810", tilted 4°, in red ink with thin patches. It starts as a faint ghost 2.2 times
  its size, as if held above the page towards you, and comes down in 4 frames, darkening. It lands at 1.97 s at
  full ink, squashes 4 %, springs back, and the page jolts.
- A glint crosses the logo (not the ink) from 2.8 s, and the last 8 frames fade it out; the card then shows its
  layers again.

**The register.** SPLASH (`$C489`) bit 0:

- Written 1, the splash starts at the next vertical blank, latched like the base registers, and covers the whole
  screen, whatever CTRL says, for the ROM's 300 frames. Then the card goes back to its layers by itself and bit 0
  reads 0. A program that wants the screen sooner writes 0 (the demo does).
- Written 0, it stops at the next vertical blank. /RESET stops it.
- The vertical blank and line interrupts carry on as usual underneath.

**The ROM** (32 KB, made from the logo by `backplane/bios/splash/splashgen.py`, which also writes the FPGA's
`$readmemh` file and the emulator's copy), version 3:

| Offset | Contents |
|---|---|
| `$0000` | Header, 32 bytes: `OOES`, version, part and curve counts, glint band width, frame count (300), glint start frame and speed, fade length (log2), shake start frame and curve |
| `$0020` | Palette: 48 entries in the card's 12-bit format. 0–15 the logo's ramp (0 the background), 16–31 the bright ramp for the flash and the glint, 32–47 the ink |
| `$0080` | Parts, up to 8 of 12 bytes: image offset, width, height, home X and Y, start frame, flags (mirrored: from the right; zoom: the curve scales it; ink: the ink ramp; which curve) |
| `$00E0` | Curves, up to 4: offset and length |
| `$00F0` | Curve data, 2 bytes a frame since a part's start. A moving part's: an offset from home in x (11 bits, signed), blur (0–6), flash, visible. A zooming part's: 1/scale in 256ths, ink level (0–15), visible. After its end, a part sits at home, sharp and whole. The shake curve moves every part in y |
| then | Images at 2 bits a pixel (coverage 0–3), rows padded to a byte, leftmost pixel in the high bits. The two Os share one image |

**The pixel rule**, per part on each pixel, after the shake:

- **A part moving across:** the image's coverage summed over a box of 2^blur pixels centred on the part's source
  column, times 5, shifted right by blur. In the FPGA the box is a running sum: each part streams its row through
  a 64-pixel delay line, adding the pixel coming in and subtracting the one leaving, so it costs no extra memory
  reads. At most three such parts touch one line.
- **The zooming part (the stamp):** scaled about its centre, the source column and row stepping 1/scale a pixel
  (in the FPGA, two accumulators, one stepped each pixel and one each line: no multiplies, one read a pixel). Its
  coverage times 5 times (level + 1) / 16. The tilt is drawn into its image, so there's no rotation.
- Either gives an intensity of 0–15. With the flash, the part uses the bright ramp; with ink, the ink ramp. The
  brightest part wins (a later one on a tie), so the stamp's faint ghost passes behind the logo.
- Then the glint, a diagonal band 40 pixels wide moving 16 pixels a frame from frame 170, moves the logo's covered
  pixels to the bright ramp. Over the last 8 frames the intensity scales down to 0.

`splashgen.py`'s `Rom.render_frame()` is the reference, and the emulator matches it pixel for pixel
(`test_video`).

#### The splash's sound ####

**Decided (2026-11-23, the owner's answer 12 on the sound device):** the sound card's firmware plays it, from the
card's own flash: the same samples and the same sequence as before, on the firmware's own clock. It sounds the same,
and isn't sample-identical. The BIOS loads nothing: `splash.s` writes the card's CTRL RESET, waits for READY (250 ms
at most, else the splash runs silent), and at the vertical blank the splash's frame 0 begins on sends one record,
BOOTSOUND. Break stops it early, as it stops any sound (QUIET's CTRL RESET).

**The scene.** Four MotoGP bikes scream past, one for each part of the logo, each panning on its own and changing
pitch as it passes (Doppler, with a real engine's rpm climbing and its upshifts, the quickshifter's crack and the
ignition cut); then the stamp comes down with a push of air and lands with a thunk, a rubbery smack and the handle's
wooden knock. All of it is gone by about 2.4 s; the rest of the splash is quiet. The samples are synthesised from
measurements of the real thing, the same bytes every build: `backplane/bios/splash/docsamples.py` and `docgen.py`
make them, `tools/sndflash/` holds the image and the sequence's tables, and `tools/mksndflash.py` turns them into the
emulator's flash (`sound_flash.h`). The 80 KB image left the system flash with BIOS 0.21: blocks 24–28 are erased.

*Earlier:* revision 1's 6510 played a SID version of the scene and revision 2's an ES5503 version, both loaded by the
ROM. Neither card was built; revision 2's record is [sound-rev2.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/sound-rev2.md), and this file's history has the
players.


## Sound ##

**Decided**

- **The card is a device** (revision 3, ID `$A3`; the owner, 2026-11-21): it presents itself as one device with
  features, and a caller never knows what is inside it. Data goes in by DMA; everything is played and controlled by
  commands; events come back (done, markers, counts, underruns, requests for data). There is no raw mode and no
  window into card memory.
- **Revision 3 only** (the owner, 2026-11-23): revisions 1 and 2 never existed as hardware. The ROM, OODOS, OOLIB and
  the emulator drive revision 3 alone; the revision 1 and 2 equates were removed at the end of the system's branch,
  and the emulator's revision 1 and 2 host interface in the cleanup pass (2026-11-25). Revision 2's design is kept
  as a record in [sound-rev2.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/sound-rev2.md).
- **Two SIDs and a 6510** stay, hidden: the 6510 runs `.sid` tune code, PSID and RSID, at a C64's speed, with the
  card managing it. An **ES5503** with 128 KB of wave RAM plays samples, and a **stream decoder** raw PCM and MP3.
- **The SIDs go through the codec's ADC** into the card's digital path, so they are mixed, EQ'd, in the vis page and
  under the master volume with everything else.
- **The part is open** (the owner: "treat it like the Video Card"): a microcontroller, an FPGA, or both. The card's
  logic is called **the firmware**, and lives in the card's own flash, in two images; updating it through OODOS is a
  feature. A bad image leaves the old one booting.
- **A store** of 2, 4 or 8 MB holds what is loaded (tunes, samples, effects, note blocks, streams' rings), its size in
  MEMSIZE.
- **The beep is the card's** tone generator, and the console's bell a sound of its own. No card, no sound, not even a
  beep. The USB card's speaker stays for Apple II mode and the diagnostics' U5.
- **Old software may break:** nothing was placed to keep revision 2's interface working.
- The rest of what was decided, and when, is [Sound card revision 3's decisions](#sound-card-revision-3s-decisions).

**Why a 6510 on the card.** A `.sid` file is 6502 code (the tune's own player), not data, so playing it needs a CPU
running at a C64's speed with the SIDs in its own map. The main CPU can't: the I/O hole collides with tunes loaded
there, the SIDs can't appear at `$D400` inside a window, sample tunes time their `$D418` writes for 1 MHz, and many
players use the NMOS 6510's undocumented opcodes, which are NOPs on the W65C02S. The card's 6510 runs from the SID
clock, PAL 985,248 Hz or NTSC 1,022,727 Hz, a cycle a SID clock. Its player does what a C64 would leave a tune (the
free page, the vectors, the port, CIA 1's timer, a frame interrupt, the KERNAL's interrupt path), as the emulator's
`sid_file.h` stub did.

**In Apple II mode** the card is idle and its block hidden; entering the mode pulses /RESET.

### Sound card revision 3's decisions ###

The owner's decisions on the sound card as a device, moved here from its spec and build plan (hw/future/, removed in
the cleanup pass, 2026-11-25, once their text was home). The question numbers are kept, since the records cite them.

#### Decided on the draft (2026-11-21) ####

The owner's answers to the draft's first questions, in the owner's words where given:

- **No compatibility placement.** "I dont care about old code, there really isnt any, it can break." The registers
  are laid out from the block's start; nothing is placed to keep old software quiet.
- **Card memory:** 2, 4 or 8 MB, "like the video card (a size register), 8 MB max."
- **The part:** not pinned; "possibly an FPGA, like the video card and OO-AP, doing the 6510, the ES5503 and the SIDs
  all in one package. The spec says what the card does, not the part."
- **Hardware:** "treat it like the Video Card here as well, its good to know the specs, but assume the hardware can
  be built to support those specs." So a stream, the ES5503 and the SIDs play at once, and revision 2's mutual
  exclusion goes.
- **The SIDs through the codec and ADC:** "yes." So a one-SID tune plays on SID A alone, heard in both ears.
- **Firmware:** in the card's own flash. "OODOS loads nothing onto the card" only meant OODOS shouldn't have to load
  firmware at every boot when it can live on the device's own storage; updates through OODOS (`SN_FIRMWARE`,
  `SNDFW.COM`) are simply a feature, not a rule against OODOS ever sending the card code.
- **GW-BASIC's voice:** "a tone generator, as long as it doesn't add complexity"
  ([hw/oodos.md, GW-BASIC](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#gw-basic)).
- **No card:** "no sound, not even a beep."
- **Bare metal:** the card's command records documented as its interface; BIOS entry points for BEEP and STOP-ALL
  ([Bare metal](#bare-metal)).
- **RSID:** "played as today at first, fuller C64 support later."
- **The beep** is done by the sound card (a device command), not the USB card; GW-BASIC's BEEP and the console's
  bell go there.
- **The impacts named** (the owner's list): the hardware (a new revision; sound-rev2.md stays revision 2's record),
  the emulator's card model and the WebUI's Play .sid and audio, the BIOS (the sound diagnostics, the splash's card
  check), OODOS's function 82 (the raw `SN_LOAD`, `SN_START`, `SN_SEND`, `SN_HOLD`/`SN_GO`, `SN_WAVE` and
  `SN_DOCHOOK` removed, under AGENTS.md's rule, before 1.0), OOLIB (the music driver and `sid.s`'s stub retired,
  `PB_*` onto the device's status), PLAYSID, SYSINFO, the books, the tests (the SID corpus must still play
  identically), GW-BASIC's SOUND, PLAY and BEEP. OO-Amp's port is its own step, in its own repo.
- **The steps, in order:** the spec (measuring today's driver and the ES5503 first), the emulator's card model,
  OODOS's and OOLIB's device layer, the BIOS, PLAYSID and the books, GW-BASIC's sound, the site. The build took them
  as three branches ([the rulings](#the-owners-rulings-on-the-build-2026-11-23), 1).

**The noise seed** (the owner, 2026-11-21), decided on the way: the SID voice-3 noise seed (BIOS 0.18's `$C818`
`$A2`, OODOS's `SN_NOISE`, OOLIB interface 15's addition, GW-BASIC 7f's RANDOMIZE SOUND) was removed plainly, in a
small branch of its own before this work: "a feature that never saw the light of day." No withdrawn slots and no
compatibility notes; the numbers were simply free again, and only the BIOS's version moved. The random number comes
from hardware instead: the ATECC608 on the north bridge's I²C ([above](#the-random-source)).

#### The draft's questions, decided ####

The owner, 2026-11-21: "recommendations as listed for the sound spec." Each question's recommendation is the
decision; where the build later changed it, the note says so.

- **Q1.** **The ID:** `$A3`, "revision 3". The owner's 2026-11-07 rule ("`$A3` and up keep what `$48–$63` mean")
  lapses with "it can break"; the high nibble stays `$A`, the module, which the BIOS and OODOS use to find the card.
- **Q2.** **One code base for the card's logic and the emulator:** `sound_fw` written as portable C++ with no emulator
  dependencies (as `es5503` is): if the card's part runs C++, it is the card's code; if it is an FPGA, it is the
  design's reference model, and the FPGA is tested against it. Either way its arithmetic (the EQ's precision, the
  resampling, the ADC path's level) is the card's, bit for bit.
- **Q3.** **Typed operations, not a pass-through:** OODOS checks addresses, owns channel 2, keeps the claims and the
  warm boot, and the device's command set may change behind them. A pass-through would make the card's commands
  OODOS's stable interface.
- **Q4.** **Claims:** `SN_CLAIM` kept for exclusivity between a program and an RSX: `SC_TUNE` (bit 0, `SC_6510`'s,
  renamed), `SC_STREAM`, `SC_MUSIC`; `SC_DOC` retired. Effects and the beep need no claim. (The clean table put
  `SC_MUSIC` at `$04`, the bit `SC_DOC` had.)
- **Q5.** **`SN_STOP`** kept as "stop the tune" (TUNE_STOP), the nearest to stopping the 6510 and silencing the SIDs.
  (Operation 7 in the clean table.)
- **Q6.** **The mailbox's leftovers:** `EK_SOUND`'s mailbox meaning, `EV_SMBOX`, `EV_SMMS`, `EV_SMCNT` and
  `ES_NOQUEUE` retired with `SN_SEND` (their bytes reserved, 0), and the tune's and music's status given new bytes
  (+116–123), not the old ones. (+108–112 later took the stream's last NEED: [the event
  area](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#function-82-one-clean-table).)
- **Q7.** **The `MU_` calls** kept, rebuilt on note blocks, so programs and tests that use them carry over; the
  driver itself retired.
- **Q8.** **The note block's units:** lengths and gate times in µs, 32 bits; frequencies as Hz × 16 in 24 bits, or a
  note number; up to 8 logical voices a block.
- **Q9.** **The SID effect format:** our own step table ([below](#the-sound-banks-definitions)), with a Linux
  converter later; tracker formats wait for codec 2 (MOD), as OOLIB's question 5 said. *(Codec 2 retired (the interface audit, M1, the owner 2026-11-29):
  a stream's codec is 0 or 1, 2 up unassigned; a MOD player would be a command group of the card's own, after 1.0.)*
- **Q10.** **A tune's length:** TUNE_PLAY takes an optional length and fade from the program (a `.sid` has no end);
  the card reports ms played and play calls. A song-length list is the program's, not the card's.
- **Q11.** **Gapless MP3 trimming:** yes, the encoder delay and padding taken off when the file's gapless header
  gives them; none otherwise.
- **Q12.** **Older cards:** OODOS and the BIOS drive revision 3 only (as with video revision 2). (The emulator kept
  revisions 1 and 2 for their tests at first; they went under the owner's standing rule of 2026-11-24.)
- **Q13.** **The SIDs' model:** the card sets the chips' model (6581 or 8580) per tune, as the `.sid` header asks,
  and IDENTIFY says it can; with an FPGA's SIDs that is a setting, with drop-in chips a configuration sequence where
  the chip takes one.
- **Q14.** **Loading from a file:** later, an operation that takes an open FCB and a length and sends the records to
  the card through OODOS's own buffer, so a program needs no memory for a 64 KB tune or a large sample set. Not
  built.
- **Q15.** **What /RESET keeps:** the store's objects, as the storage card keeps its mounts; OODOS's cold boot sends
  FREEALL. Power-on and FWRESTART empty it.

The owner also asked where a microcontroller (an RP2350B, say, with 520 KB of SRAM) gets the 2, 4 or 8 MB store:
QSPI PSRAM on its second chip-select ([An example build](#an-example-build)).

#### The interface details, decided (2026-11-23) ####

- The owner: "recommendations as listed, with the clean table". The layouts the draft left open
  ([The records' layouts](#the-records-layouts)) are approved as written, with function 82 laid out afresh as one
  table of 34 operations (`SN_OPS` 34), removed numbers reused and none kept refused; FWRESULT at `$11`; `SC_MUSIC`
  `$04`; a rest entry of 5 bytes.
- Added: `SN_REFUSED`, A = `$FD` and X = the card's error, when the card refuses a command.
- "Notes waiting" leaves out the note sounding; branch C checked GW-BASIC's PLAY(n) against the IBM manual (the
  manual is silent; GW-BASIC counts the one sounding itself: [hw/oodos.md](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#gw-basic)).

#### The owner's rulings on the build (2026-11-23) ####

The owner's answers to the build plan's questions: "recommendations as listed, with the clean table".

1. Three branches: the emulator, the system (the ROM, OODOS, OOLIB, the utilities, the books), GW-BASIC; then the
   release, every catalog card rebuilt on OODOS 0.17.
2. "Plays identically" means the 6510's SID writes and each chip's own output; the mix's hash was re-based once. The
   6510's decode is today's for now, and the sweep counts the tunes the spec's map would change.
3. **Function 82 is one clean table, grouped by job** (operations 0–33, `SN_OPS` 34), renumbered before OODOS 1.0 on
   the owner's word: removed numbers reused, no gaps, nothing kept "refused". `SN_REFUSED` (`$FD`, X the card's
   error) added. The parts: `SC_TUNE` `$01`, `SC_STREAM` `$02`, `SC_MUSIC` `$04`. (The ruling had every rebuilt
   caller check OOLIB interface 18 and refuse an older OODOS; those checks were removed in branch B's review under
   the owner's pre-1.0 rule of 2026-11-24: there is no older OODOS before 1.0. The version is reported, not
   checked.)
4. `SN_BEEP` waits until the beep has ended.
5. Break's QUIET writes CTRL's RESET (one write, no record, so a record half written by a program is dropped, not
   continued); OODOS's cold boot strobes it first for the same reason; `$C818`'s STOPALL still sends the record.
6. The BIOS's entries: `$C818` with X = `$A2` is BEEP, 800 Hz for A × 10 ms (A = 0: 250 ms); X = `$A3` STOPALL.
7. OOLIB's `MU_NOTE` and `MU_TONE` send their note at once; `MU_BLOCK` is added; there is no `MU_FLUSH`. `SID_PLAN`
   stays as a thin call.
8. The revision 1 and 2 equates are removed at the end of the system's branch.
9. The boot sound: the same samples and sequence, played by the firmware ([above](#the-splashs-sound)).
10. The interface details approved as one table ([above](#the-interface-details-decided-2026-11-23)).
11. The build's deviations from the spec approved as one block: the separate classes (`sound_card3`, `sound_fw`,
    `sid_plan`, `sound_flash.h`) and `Machine::sound_device()`, the firmware's port, the reply wait and the handler's
    tags, the frame's status requests, the sound line's options.
12. The expectation changes approved as blocks, exactly as listed in their units; OO-Amp's port scheduled right
    after the system's branch.

### Sound card revision 3 ###

Status: **built in the emulator** (2026-11-24: OODOS 0.17, OOLIB interface 18, ROM BIOS 0.21, the card's firmware
1.0; [hw/oodos.md, "Sound card revision 3, as built"](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#sound-card-revision-3-as-built) has the units); the hardware is
proposed, as a spec the part meets. This section is the design record, moved here from the card's spec
(hw/future/sound-device.md, removed in the cleanup pass, 2026-11-25). OODOS's side is [hw/oodos.md, "OODOS
0.17"](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#oodos-017-sound-card-revision-3), OOLIB's [hw/oolib.md, "Sound"](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oolib.md#sound), the ROM's
[hw/diag.md](diag.md#the-rom-bios-021-sound-card-revision-3), the tests [hw/testing.md](https://github.com/jeffersonjhunt/ooe-6502/blob/v1.0/docs/testing.md#sound-card-revision-3s-tests).
The Technical Reference's [chapter 7](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/docs/oo1-technical-reference/07-sound.md) has the registers, the commands,
the events and the errors; the Programmer's Guide's [function
82](https://github.com/jeffersonjhunt/oodos/blob/v1.0/docs/oodos-programmers-guide/07-function-reference.md#bdos-82) and [chapter
8](https://github.com/jeffersonjhunt/oodos/blob/v1.0/docs/oodos-programmers-guide/08-game-services.md#sound) what a program sees.

#### What revision 3 is ####

| Area | Revision 2 (designed, never built) | Revision 3, the device |
|---|---|---|
| What software sees | the SIDs' registers, the 6510's RAM, a mailbox, a PCM FIFO, the ES5503's port, EQ and vis registers | one device: commands in, data in by DMA, events out. Nothing inside is reachable |
| Who runs the chips | the host, or code the host loads onto the 6510 | the card's own logic, the firmware. The 6510 runs only `.sid` code, PSID and RSID |
| What implements it | an RP2350 | open: a microcontroller, an FPGA (as the video card's), or both, with the 6510, the ES5503 and the SIDs possibly in one package |
| Loading code onto the card | OODOS's `SN_LOAD`, `SN_START`; OOLIB's music driver and `.sid` stub | none at boot: the firmware lives in the card's own flash; an update through OODOS is a feature |
| Window into card memory | RAMADDR/RAMDATA, DOCADDR/DOCDATA | none |
| Sharing | one part, one owner; PCM and the ES5503 exclude each other | the card shares the chips: a tune on one SID while effects play on the other SID or the ES5503 |
| Card memory | 64 KB 6510 RAM, 128 KB wave RAM, 128 KB FIFO | 64 KB and 128 KB as before, plus a store of 2, 4 or 8 MB, its size in a register, as the video card's |
| The SIDs' sound | analog, mixed after the card's digital path | through the codec's ADC into the digital path: mixed, EQ'd, in the vis page, under the master volume |
| Streams | fed through a 128 KB FIFO: 0.74 s of CD audio | gapless chunked streams, the card asking for the next chunk, underruns reported |
| Sound bank | none | SID effects and ES5503 samples loaded once, "play effect X", voices managed across both chips |
| Music | OOLIB's driver on the 6510, a mailbox byte at a time, 16-bit lengths | a block of notes in one transfer, 32-bit lengths, one done signal, note counts |
| Beep | the USB card's speaker, timed by the CPU | a sound card command; GW-BASIC's BEEP and the console's bell go there. No card, no sound |
| ID | `$A2` | `$A3` ([Q1](#the-drafts-questions-decided)) |
| DMA | channel 2, a standing request at DRQSEL 0 and 2 | channel 2, asking only while a transfer is open and the card has room |
| Interrupt | IRQH bit 2: mailbox byte, ES5503 | IRQH bit 2: events waiting |

#### Goals ####

- The card presents itself as one device with features. The caller never knows what is inside it.
- Data goes in by DMA. Everything is played and controlled by commands. Events come back: done, markers, counts,
  underruns, requests for data.
- No raw mode. OODOS loads nothing onto the card at boot (the firmware lives in the card's own flash), and there is
  no host window into card memory. Updating that firmware through OODOS is a feature.
- The 6510 stays, hidden, running `.sid` tune code, RSID as well as PSID, with the card managing it. RSIDs play as
  revision 2's did at first; fuller C64 support comes later.
- Songs bigger than card memory play gaplessly, fed in chunks.
- Every `.sid` tune that played on revision 2's register path plays identically: the 61,201-tune corpus is the
  acceptance test, in the owner's sense of identical ([ruling 2](#the-owners-rulings-on-the-build-2026-11-23)).
- The interface follows the video card's conventions: registers from the start of the card's block, the ID at `$7F`,
  little-endian multi-byte fields, a data port served by DMA, ISR/IEN interrupts on the card's IRQH bit, a size
  register for card memory, sizes in 24 or 32 bits. It follows the storage card where the storage card already
  fronts a controller: commands run on the card, an ERROR code, READY after start-up, a reset strobe, and objects
  that survive /RESET.
- One program's view: function 82's `SN_` operations, OOLIB's `MU_`, `PB_` and `SID_` calls, and GW-BASIC's SOUND,
  PLAY and BEEP all sit on the same device commands. Bare-metal code (WOZMON, the ROM) uses the command records
  directly: they are the card's documented interface.
- Results don't depend on the host's speed or the emulator's audio rate.

**Out of scope:** the real card's schematic and the part that implements it, OO-Amp's port (its own repo), a MOD
player (a later command group of the card's, not a codec: codec 2 retired by the interface audit, M1, the owner 2026-11-29), Apple II mode sound, and the random-number source that replaced the noise seed.

#### The card's logic ####

The spec says what the card does, not the part (the owner, 2026-11-21: "treat it like the Video Card here as well,
its good to know the specs, but assume the hardware can be built to support those specs"). The part is open: a
microcontroller, an FPGA as the video card and OO-AP have, or both, doing the 6510, the ES5503 and the SIDs possibly
all in one package. Here **"the firmware"** means the card's logic, whatever implements it, and a **firmware update**
replaces it.

What the card does, as specs the hardware meets:

- **The backplane:** the registers below, answered within the bus's read budget, with /WAIT where a card may pull it
  ([wait states](#wait-states-and-the-read-budget)); the DATA port taking a byte a cycle (or a word with WIDE) for as
  long as a transfer lasts.
- **The 6510:** cycle-exact at the SID clock (PAL 985,248 Hz or NTSC 1,022,727 Hz) with its C64-like map.
- **The SIDs:** two (6581 or 8580 behaviour), each register write reaching the chip on the 6510's cycle.
- **The ES5503:** 32 oscillators and 128 KB of wave RAM.
- **The digital path at 48 kHz:** the ES5503's output, raw PCM, MP3 decoding, the tone generator, the SIDs from the
  ADC, then the EQ, the vis tap, the volumes and the mix, all at once, out through the codec.
- **The sequencers:** music, effects and the voice manager, stepped each millisecond.
- **Time:** every timed thing on the card's own clock, never the host's.

##### An example build #####

*One way to meet the spec, not a choice: the part stays open. Part names, PSRAM bandwidth and latency are from memory,
to be checked when a card is built.*

- **A microcontroller build.** An RP2350B-class MCU runs the firmware straight from the card's QSPI flash
  (execute-in-place through its cache) and keeps its working state (the FIFOs, the voice and queue tables, the
  decoder's state, the output buffers) in its own on-chip SRAM, about 520 KB.
- **Where an MCU gets the store.** One QSPI PSRAM part on the RP2350's second QMI chip-select, memory-mapped through
  the same cache: 2, 4 or 8 MB parts exist, and the interface addresses up to 16 MB. The part fitted sets MEMSIZE. The
  host's DMA lands in the store through the card's DATA port.
- **Why PSRAM is fast enough for the store.** CD-quality PCM is about 176 KB/s and the host bus's DMA a few MB/s at
  most; a QSPI PSRAM moves tens of MB/s, far above both.
- **Why the 6510's RAM and the wave RAM aren't in it.** The 6510 (64 KB) and the ES5503 (128 KB wave RAM) read their
  memory at their own clock, cycle by cycle, with no room for PSRAM's latency. Each has its own fast SRAM (or an
  FPGA's block RAM or SRAM). The store feeds them: a tune is copied into the 6510's RAM at play, a sample into wave
  RAM when an effect needs it.
- **An FPGA build** (the owner's alternative, as the video card and OO-AP have): the FPGA carries the 6510, the SIDs
  and the ES5503, with the store in SRAM or PSRAM beside it, as the video card carries its 2 MB; a small MCU or a soft
  core may run the command parser, the sequencers and the MP3 decoder.

##### The SIDs and the codec #####

- Two SIDs on the card, driven only by the card (for the 6510's writes and the card's own voices).
- A stereo **codec with an ADC** instead of revision 2's DAC alone (the owner: "SIDs through the codec and ADC:
  yes"): the DAC plays the digital path, and the ADC takes the two SIDs' outputs back in, so the SIDs go through the
  same mix, EQ, vis tap and master volume as everything else. So the vis page shows the SIDs too, a mono tune is
  heard in both ears without writing SID B, and the master volume no longer scales `$D418`'s nibble (which changed a
  6581's samples). The path's delay is the same for every SID sound, so tunes stay in time with themselves.

##### Flash and the update #####

- The firmware is in the card's own flash: two images (A and B), a settings page, and the built-in sounds (the boot
  sound's samples, which left the system flash with BIOS 0.21, the console's bell, and a small default sound bank).
- **The update** is a command set: `FW_BEGIN` opens a transfer of the image through DATA and `FW_COMMIT` ends it. The
  card writes the image into the slot it isn't running from, checks its CRC-32 and its header (the card type and a
  version), and only then marks it the one to boot; the next power-on or `FWRESTART` boots it. A bad image leaves
  the old one booting. `SNDFW.COM` sends the file through function 82 (`SN_FIRMWARE`).
- A recovery path for a card whose images are both bad is the hardware's own (a programming header), not
  software's.
- **The firmware's version** is in IDENTIFY's reply and in FWVER, so the BIOS, SYSINFO and the diagnostics show it.

#### Card memory ####

##### What the card holds #####

| Memory | Size | Holds |
|---|---|---|
| The 6510's RAM | 64 KB | the running tune |
| Wave RAM | 128 KB | the ES5503's samples in use (the chip's bank bit allows 128 KB) |
| Working memory | the card's own | DMA's landing buffer, the decoder's state, the output buffers, the voice and queue tables, the FIFOs |
| **The store** | **2, 4 or 8 MB** (as the video card, a size register; 8 MB the most) | loaded tunes (the files themselves), the sound bank's samples and effect tables, music blocks, and each stream's ring of chunks |

MEMSIZE says what is fitted, in 64 KB units (32, 64 or 128), as the video card's does; software reads it and never
assumes a size. Wave RAM is a cache of the store: a sample in the bank is copied into wave RAM when an effect needs it,
so the bank can be bigger than 128 KB. A tune's file stays in the store, and its image is put into the 6510's RAM at
each play, so a tune can be restarted or a song changed without the host sending it again.

##### The streaming arithmetic #####

| Stream | Bytes a second | 128 KB (rev 2's FIFO) | 2 MB | 4 MB | 8 MB |
|---|---|---|---|---|---|
| PCM 44.1 kHz, 16-bit, stereo | 176,400 | 0.74 s | 11.9 s | 23.8 s | 47.6 s |
| PCM 48 kHz, 16-bit, stereo | 192,000 | 0.68 s | 10.9 s | 21.8 s | 43.7 s |
| PCM 22.05 kHz, 8-bit, mono | 22,050 | 5.9 s | 95 s | 3.2 min | 6.3 min |
| MP3 128 kbit/s | 16,000 | 8.2 s | 2.2 min | 4.4 min | 8.7 min |
| MP3 320 kbit/s | 40,000 | 3.3 s | 52 s | 1.7 min | 3.5 min |

(The store isn't all the stream's: the bank and the tunes share it. The table is the stream alone.)

On the bus a chunk goes in at a byte a cycle by demand DMA: 176,400 bytes a second is about 2.2% of the 8.18 MHz (2.5% of the 7.16 MHz)
bus. Under OODOS a chunk goes in pieces of 4 KB with the CPU free between them, so that no millisecond tick is lost
([chapter 5](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/docs/oo1-technical-reference/05-dma.md#under-oodos)): 43 pieces a second for CD audio. Even 2 MB
holds 12 s of CD audio, sixteen times revision 2's FIFO, so a program that reads its file in 32 KB chunks has
seconds in hand at any size.

#### The host interface ####

##### The registers #####

The card keeps module A and its block, `$C500–$C57F`, laid out from the block's start as the video card's are;
nothing of revisions 1 and 2 is kept. Every offset not named reads 0 and ignores writes.

| Offset | Address | Name | Access | What it is |
|---|---|---|---|---|
| `$00` | `$C500` | CTRL | R/W | bit 0 DRQ: DATA asks for DMA while a transfer is open and there is room. Bit 6 FWRESTART, a strobe: the firmware starts again (READY clear until it is up). Bit 7 RESET, a strobe: see [Boot, reset and Apple II mode](#boot-reset-and-apple-ii-mode). The rest read 0 |
| `$01` | `$C501` | STATUS | R | bit 0 READY: the firmware is up. Bit 1 CMDRDY: the command FIFO has room for a whole record (256 bytes). Bit 2 EVT: an event record is waiting. Bit 3 XFER: a transfer is open. Bit 4 DATA: DATA can take a byte now. Bit 5 EVLOST: events were lost since the last LOSTCLR command. Bit 6 ERR: the last record was refused before it ran (ERROR says why). Bit 7: the card is interrupting (ISR AND IEN) |
| `$02` | `$C502` | ERROR | R | why the last record was refused at the door: 0 none, or a code from [Errors](#errors) |
| `$03` | `$C503` | CMD | W | a command record's bytes, in order. A record runs once its last byte is in |
| `$04` | `$C504` | CMDFREE | R | the command FIFO's room in bytes, 255 meaning 255 or more |
| `$05` | `$C505` | EVT | R | the event FIFO's next byte, which a read takes. With none waiting it reads 0 (kind 0, "none") |
| `$06` | `$C506` | EVTLEN | R | the bytes waiting in the event FIFO, 255 meaning 255 or more |
| `$07` | `$C507` | DATA | W | the open transfer's bytes. DMA channel 2 serves it. A byte with no transfer open, or no room, is dropped |
| `$08–$0A` | `$C508` | XLEFT | R | the bytes the open transfer still wants, 24 bits, low byte first; reading `$08` latches all three |
| `$0B` | `$C50B` | XTAG | R | the tag of the command that opened the transfer |
| `$0C` | `$C50C` | IEN | R/W | the interrupts on, the same bits as ISR |
| `$0D` | `$C50D` | ISR | R; write 1 to clear | bit 0 EVT, a level: set while an event waits (writing it does nothing). Bit 1 XDONE: a transfer took its last byte. Bit 2 CMDROOM: the command FIFO had been full and has room again. Bit 3 READY: the firmware came up. Bits 1–3 are set whether IEN has them or not, and cleared by writing 1 |
| `$0E` | `$C50E` | MEMSIZE | R | the store, in 64 KB units: 32, 64 or 128 |
| `$0F` | `$C50F` | FEATURES | R | bit 0 two SIDs, bit 1 the 6510 (tunes), bit 2 the ES5503, bit 3 raw PCM, bit 4 MP3, bit 5 EQ, bit 6 the vis page, bit 7 more in IDENTIFY |
| `$10–$11` | `$C510` | FWVER | R | the firmware's version, major then minor |
| `$7F` | `$C57F` | ID | R | `$A3` |

- **Why EVT is a level** when the video card's bits are edges: a handler drains the FIFO and an event can arrive
  between its last read and its write to ISR. A level can't be lost that way; it is the same rule a UART's receive
  flag keeps.
- **Reads are answered at once:** STATUS, EVTLEN and EVT's next byte are always ready, so a polling loop or a handler
  draining events never waits on the card.

##### Records #####

**Command records** (host to card, through CMD):

| Byte | What |
|---|---|
| +0 | the command |
| +1 | n, the parameter bytes after +2 (0–253) |
| +2 | a tag, the host's own, given back in the reply |
| +3… | n bytes of parameters, little-endian |

**Event records** (card to host, through EVT): +0 the kind (0 none, 1 REPLY, `$10` up the events), +1 n (the bytes
after +1), then for a REPLY the tag, a status (0, or an [error](#errors)) and the command's results; for an event its
object (a stream, a voice, a music slot), the card's ms stamp and its payload ([the layouts](#event-kinds-and-their-records)).

- **Every command gets exactly one REPLY,** in the order the commands were given. The firmware keeps room in the
  event FIFO for the replies of the commands it has taken, so a reply is never lost; a command waits in the command
  FIFO until there is room for its reply.
- **Results come in the reply,** up to 250 bytes (the vis page, 98, and the SIDs' registers, 50, fit), so DATA is a
  way in only and there is no reading of card memory.
- **Asynchronous events** are coalesced where a repeat says nothing new (one NEED outstanding a stream, one
  COUNT a threshold), and counts in the status replies are exact, so an event lost to a full FIFO (EVLOST) is found
  by asking.
- **The FIFOs:** 1 KB for commands, 2 KB for events.

##### Transfers and DMA #####

A command that takes data (a tune, a sample, an effect table, a music block, a stream chunk, a firmware image)
names a length, and its REPLY says whether the card took it. If it did, the transfer is open: XFER is set, XLEFT is
the length, and DATA takes exactly that many bytes, by the CPU or by DMA. When the last arrives ISR's XDONE is set,
and once the card has checked what came (a `.sid`'s header, a block's layout) an event `XFERDONE` carries the result.
One transfer is open at a time; a second command that wants one is refused with `E_XFER`. `XFERABORT` closes one
early, dropping what came.

- **DMA:** channel 2, its CARD `$0A` from reset, in demand mode, memory to card. With CTRL's DRQ set the card pulls
  /DREQ only while a transfer is open and the landing buffer has room, so the controller's demand transfer stops by
  itself when the card is full and nothing asks between transfers. Revision 2's standing request (always asking at
  DRQSEL 0 and 2, so /DREQ was almost never high) is gone.
- **Words:** DATA takes a word grant (channel 2's CARD with WIDE, `$1A`) as two bytes in order, as the video card's
  port does, halving a load's cycles. Nothing sets WIDE yet.
- **The landing buffer** takes a byte a cycle for as long as a transfer lasts (a spec the hardware meets). The card
  may still let go of /DREQ for a moment, which demand mode allows, so software never assumes a transfer's time.

##### Events and the interrupt #####

The card pulls /IRQ while ISR AND IEN is nonzero, which reads 0 in IRQH's bit 2
([chapter 4](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/docs/oo1-technical-reference/04-interrupts.md#finding-the-source-irql-and-irqh)). Under OODOS the
handler reads EVT until EVTLEN is 0 and turns each event into the program's event area; a function 82 call reads its
own REPLY ([Under OODOS](#under-oodos-oodos-017-oolib-interface-18)). An event record is 7–16 bytes, a REPLY 4
and its results.

##### Errors #####

ERROR (at the door: a record malformed) and each REPLY's status (when it ran) use one list:

| Code | Name | Meaning |
|---|---|---|
| 0 | | done |
| 1 | `E_UNKNOWN` | not a command the firmware knows |
| 2 | `E_PARAM` | a parameter out of range, or n wrong for the command |
| 3 | `E_SLOT` | no such object, or the slot is empty |
| 4 | `E_MEMORY` | not enough room in the store |
| 5 | `E_BUSY` | what it needs is in use: a chip a tune holds, every voice taken by higher priorities |
| 6 | `E_DATA` | the data isn't what it should be: not a `.sid`, a block that doesn't parse, no MP3 sync |
| 7 | `E_XFER` | a transfer is open already, or none is open |
| 8 | `E_STATE` | not in the state the command needs (resume of what isn't paused) |
| 9 | `E_NOTREADY` | the firmware isn't up |
| 10 | `E_JAM` | the 6510 met a JAM opcode; the tune is stopped |
| 11 | `E_FIRMWARE` | an update's image is bad (its CRC, its header) |

#### The command set ####

Numbers are grouped by feature in the high nibble. Objects are named by the host: a kind and a slot, so the host can
send a load and the play after it without waiting for a reply.

##### The device (`$0x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$00` | NOP | none | none: a fence (every command before it has run) |
| `$01` | IDENTIFY | none | 32 bytes ([below](#the-replies-results)): the firmware's version and build, MEMSIZE, FEATURES, the store free, the slots of each kind, the SIDs' models |
| `$02` | STOPALL | none | none. Every sound stops: tunes, music, effects, streams (each flushed), the beep |
| `$03` | FREEALL | none | none. STOPALL, then every object freed: the store empty |
| `$04` | EVENTS | +3 a mask of the event groups wanted | none. The rest are not sent (their counts still kept) |
| `$05` | LOSTCLR | none | the events lost since the last, 2 bytes; EVLOST cleared |
| `$06` | TIME | none | the card's millisecond count, 4 bytes, the one events are stamped with |
| `$07` | SELFTEST | +3 what: bit 0 the store, bit 1 wave RAM, bit 2 the SIDs, bit 3 the codec's loop | a result bit each, for the BIOS's diagnostics |
| `$08` | CHECKSUM | +3 a kind, +4 a slot | the CRC-32 of what the card holds there, so a test sees that DMA delivered |
| `$09` | BOOTSOUND | none | none: the boot sound plays from the card's flash; its end sends nothing |
| `$0D` | FW_BEGIN | +3–6 the image's length | none; a transfer opens |
| `$0E` | FW_COMMIT | none | none; FWRESULT follows |
| `$0F` | XFERABORT | none | the bytes that had come |

##### Tunes (`$2x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$20` | TUNE_LOAD | +3 a slot (0–3), +4–6 the file's length | none; a transfer opens for the `.sid` file, whole. XFERDONE then carries its header's songs, start song, clock, chips, and PSID or RSID |
| `$21` | TUNE_PLAY | +3 the slot, +4 the song (0: the file's start song), +5 flags (bit 0 PAL, bit 1 NTSC, neither: the file's), +6–9 a length in ms (0: until stopped), +10–11 a fade at the end in ms | none. The tune's chips are taken ([sharing](#how-the-firmware-shares-the-chips)); `E_BUSY` if music holds them |
| `$22` | TUNE_STOP | none | none. The tune's chips silenced and given back |
| `$23` | TUNE_PAUSE | none | none. The 6510 held where it is, its chips at volume 0 |
| `$24` | TUNE_RESUME | none | none |
| `$25` | TUNE_STATUS | none | 16 bytes: the state (stopped, starting, playing, paused, stalled, jammed, ended), the slot, the song, ms played (paused time out), play calls, the 6510's cycles last frame |
| `$26` | TUNE_INFO | +3 a slot | 104 bytes: the header's songs, start song, clock, chips and their addresses, and the name, author and released fields, 32 bytes each, as the file has them |
| `$27` | TUNE_FREE | +3 a slot | none |

- **The player is the firmware's.** It does what the emulator's `.sid` stub did on revision 2, inside the card: the
  free page, the vectors, the port, CIA 1's timer, the frame interrupt, the imitated KERNAL paths, the song in A, the
  second SID's address. It is that stub, unchanged (`sid_plan.h`), so the corpus plays identically. Later firmware
  may imitate more of a C64 for RSIDs (the VIC-II's raster interrupt, CIA 2, NMI samples), each such step with a new
  corpus baseline.
- **Events:** `TUNE_STARTED` (init returned and the first play call came), `TUNE_STALL` (no play call for 2 s when
  one was due; 10 s before the first), `TUNE_JAM`, `TUNE_ENDED` (its length ran out, after the fade).

##### The sound bank (`$3x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$30` | SAMPLE_LOAD | +3 a slot (0–255), +4–6 the length, +7 flags (bit 0 8-bit signed, else unsigned as the ES5503 wants; `$00` bytes made `$01` unless bit 1 keeps them as stop markers), +8–9 the rate it was recorded at, +10–12 a loop start, +13–15 a loop end (0: none) | none; a transfer opens |
| `$31` | EFFECT_DEF | +3 an effect (0–255), +4 its kind (0 a SID effect, 1 a sample), +5… its definition ([below](#the-sound-banks-definitions)) | none |
| `$32` | EFFECT_LOAD | +3 the first effect, +4–6 the length | none; a transfer opens for a table of definitions, many at once |
| `$33` | PLAY | +3 the effect, +4 the volume (0–255), +5 the pan (0 left, 128 centre, 255 right), +6 the priority (0–3), +7–8 a pitch offset in cents (signed), +9 the chip: 0 any, 1 a SID, 2 the ES5503 | a voice handle (1–255) |
| `$34` | VOICE_STOP | +3 a voice handle, or 0 for every effect voice | none |
| `$35` | BANK_FREE | +3 what: 0 every effect, 1 every sample, 2 both | none |

- **A SID effect** is a short table of steps: each step a length in ms, the waveform's bits, a frequency, a pulse
  width, AD and SR, a gate, and optional linear sweeps of the frequency and the pulse width over the step. It is our
  own format (OOLIB's [question 5](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oolib.md#open-questions) answered so; [Q9](#the-drafts-questions-decided)).
- **A sample effect** names a sample slot, its pitch (a rate or a note), its loop, an envelope (attack, hold, release
  in ms) and its oscillator mode.
- **Voices** are given by the voice manager ([below](#how-the-firmware-shares-the-chips)). Events: `VOICE_DONE`
  (handle, effect), `VOICE_STOLEN` (handle, by a higher priority).

##### Music (`$4x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$40` | MUSIC_LOAD | +3 a slot (0–31), +4–6 the length | none; a transfer opens for a block |
| `$41` | MUSIC_PLAY | +3 the slot, +4 flags: bit 0 queue it after what plays (PLAY's MB), bit 1 free the slot when done | none |
| `$42` | MUSIC_STOP | none | none: every queued block dropped, the voices released |
| `$43` | MUSIC_PAUSE, `$44` MUSIC_RESUME | none | none |
| `$45` | MUSIC_STATUS | none | 24 bytes: the state, the notes waiting on each voice (8 × 2 bytes), the blocks queued, ms played |
| `$46` | MUSIC_THRESH | +3 n (0 off) | none. A `MUSIC_COUNT` event when the notes waiting fall below n (GW-BASIC's ON PLAY(n)) |

- **A note block** ([its layout](#the-note-block)): a header (a version, the voices used, up to 8), an instrument a
  voice (a SID waveform with AD, SR and pulse width; a sample slot; or the tone generator, with its volume and pan),
  then the entries: a note (0–127) or a frequency (Hz × 16, 24 bits) or a rest, each with a **length in µs, 32
  bits** and a gate time; an instrument change, a volume change, a marker (0–254).
- **One transfer, no splitting:** a whole PLAY statement, or a whole tune of a game's, is one block, however many
  notes; the store holds it.
- **32-bit lengths in µs** reach 71 minutes, so SOUND's longest (65,535 PC ticks, about 3,600 s) is one entry, and
  the 2 min 44 s limit of 7f went. A µs is fine enough for a PC tick (54,925 µs) and for any tempo.
- **Events:** `MUSIC_MARK` (voice, marker), `MUSIC_COUNT` (notes waiting), `MUSIC_DONE` (one, when the last entry of
  the last queued block has finished, not one a note).
- The card has 32 music slots (8 at first: raised in branch B's review so that 32 one-note MB statements all queue).

##### Streams (`$5x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$50` | STREAM_OPEN | +3 a stream (0–1), +4 the codec (0 raw PCM, 1 MP3), +5–6 the rate, +7 the format (bit 0 stereo, bit 1 16-bit), +8–10 the chunk size the host will send (default 32 KB), +11–12 the prebuffer in ms (default 500) | none |
| `$51` | STREAM_DATA | +3 the stream, +4–6 the chunk's length | none; a transfer opens, into the stream's ring. `E_MEMORY` if the ring hasn't room |
| `$52` | STREAM_END | +3 the stream | none: no more data; what is in plays out |
| `$53` | STREAM_NEXT | +3 the stream, +4 the next stream | none: when the first ends, the next starts with no gap |
| `$54` | STREAM_PAUSE, `$55` STREAM_RESUME | +3 the stream | none |
| `$56` | STREAM_FLUSH | +3 the stream | none: a seek. The ring and the decoder emptied; it buffers again |
| `$57` | STREAM_STATUS | +3 the stream | 21 bytes: the state (idle, buffering, playing, paused, underrun, ended, an error), the bytes buffered, the ms buffered, frames played, kbit/s, underruns, the rate and format |
| `$58` | STREAM_CLOSE | +3 the stream | none: stopped and its ring freed |

[Gapless streaming](#gapless-streaming) has the rules. Two streams let a player queue the next track. A stream, the
ES5503 and the SIDs all play at once: revision 2's mutual exclusion (STATE `$82`) is gone.

##### The beep (`$6x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$60` | BEEP | +3–4 the pitch in Hz (20–20,000), +5–6 the length in ms, +7 the volume (0: the default) | none; `BEEP_DONE` when it ends |
| `$61` | BELL | none | none: the console's bell, a sound in the card's flash |

The beep is the firmware's **tone generator** on the digital path, a band-limited square wave, so it takes no SID
voice or oscillator, plays whatever else is playing, and is exact at any pitch. A second BEEP replaces the first.

##### Mixing, EQ and the vis page (`$7x`) #####

| Cmd | Name | Parameters | Reply's results |
|---|---|---|---|
| `$70` | VOLUME | +3 left, +4 right (0–255, 255 unity) | none: the master volumes (`SN_VOLUME`'s) |
| `$71` | MIX | +3 a source (0 tunes, 1 music, 2 effects, 3 streams, 4 the beep), +4 its level (255 unity) | none |
| `$72` | EQ | +3 a band (0 the preamp, 1–10), +4 a gain in signed half-dB (±24) | none |
| `$73` | EQ_ALL | +3–13 the preamp's gain and the ten bands' | none; each checked before any is set |
| `$74` | EQ_ON | +3 0 off, 1 on | none |
| `$75` | VIS | none | the vis page, 98 bytes, revision 2's layout, taken at this moment |
| `$76` | SIDREGS | none | both SIDs' 25 registers as last written, 50 bytes, `SID_VOICES`'s layout |
| `$77` | LEVELS | none | ten bytes: eight bands and the VU pair, `PB_LEVELS`'s layout, for every source |

The EQ's bands, the vis page's layout and the volume's meaning are revision 2's ([sound-rev2.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/sound-rev2.md)).
With the SIDs in the digital path the EQ, the vis page and the volumes cover them too.

#### The records' layouts ####

The layouts the draft left open, approved on 2026-11-23 ([the decision](#the-interface-details-decided-2026-11-23)).
Every multi-byte field is little-endian. "ms" is the card's own millisecond count (TIME's); "µs" lengths are 32 bits.

##### Event kinds and their records #####

Every event record is the kind (+0), n (+1: the bytes after +1), the object (+2), the card's ms stamp when it
happened (+3-6, 4 bytes), then the payload (+7 on). A REPLY has no object or stamp: +2 the tag, +3 the status (0 or
an [error](#errors)), +4 on the results. The kind's high nibble is the group, as the commands' is; group 1 is the
transfers and the flash, which no one command group owns.

| Kind | Name | Object (+2) | Payload (+7 on) | n |
|---|---|---|---|---|
| `$00` | none | | (EVT reads 0 with nothing waiting) | |
| `$01` | REPLY | the tag | +3 status, +4 on the command's results | 2 + results |
| `$10` | XFERDONE | the tag of the command that opened the transfer | +7 that command, +8 the status (0, `E_DATA`, `E_MEMORY`), +9 on its results (below) | 7 + results |
| `$11` | FWRESULT | 0 | +7 the status (0: written and marked to boot; `E_FIRMWARE`), +8-9 the image's version (major, minor) | 8 |
| `$20` | TUNE_STARTED | the tune slot | +7-8 the song (1-based) | 7 |
| `$21` | TUNE_STALL | the tune slot | +7-10 ms since the last play call | 9 |
| `$22` | TUNE_JAM | the tune slot | +7-8 the 6510's address of the JAM opcode | 7 |
| `$23` | TUNE_ENDED | the tune slot | +7-10 ms played (its length and fade ran out) | 9 |
| `$30` | VOICE_DONE | the voice handle | +7 the effect | 6 |
| `$31` | VOICE_STOLEN | the voice handle | +7 the effect, +8 the priority that took it | 7 |
| `$40` | MUSIC_MARK | the logical voice (0-7) | +7 the marker (0-254), +8 the music slot | 7 |
| `$41` | MUSIC_COUNT | 0 | +7-8 the notes waiting (all voices), +9 the threshold | 8 |
| `$42` | MUSIC_DONE | the last block's slot | +7-10 ms played since MUSIC_PLAY began the queue | 9 |
| `$50` | NEED | the stream | +7-10 the room in bytes, +11-14 ms buffered, +15 bit 0 urgent (under 1 s buffered) | 14 |
| `$51` | UNDERRUN | the stream | +7-10 the frame position, +11-12 the underruns so far | 11 |
| `$52` | UNDERRUN_END | the stream | +7-10 the frame position sound came back at, +11-14 the frames missed in that underrun | 13 |
| `$53` | TRACK | the stream now playing | +7 the stream that ended (now closed) | 6 |
| `$54` | STREAM_ENDED | the stream | +7-10 the frames played | 9 |
| `$60` | BEEP_DONE | 0 | none (BEEP's or BELL's sound ended, or a second BEEP replaced it) | 5 |

- **XFERDONE's results** by the command that opened the transfer: TUNE_LOAD +9-10 the songs, +11-12 the start song,
  +13 the clock (0 unknown, 1 PAL, 2 NTSC, 3 either), +14 the SIDs (1 or 2), +15 bit 0 RSID, bit 1 the start song
  CIA-timed; SAMPLE_LOAD none; EFFECT_LOAD +9 the definitions taken; MUSIC_LOAD +9-12 the entries; STREAM_DATA and
  FW_BEGIN none.
- **EVENTS' mask** (+3) is by group: bit n wants kinds `$n0-$nF` (bit 1 the transfers and the flash, 2 tunes, 3
  voices, 4 music, 5 streams, 6 the beep). REPLY is always sent. After power-on, FWRESTART, CTRL's RESET and
  /RESET the mask is `$FF`.

##### The replies' results #####

| Command | Results (after the reply's +3 status), by offset from the first |
|---|---|
| IDENTIFY (32) | +0 the card type (`$A3`), +1-2 the firmware version (major, minor), +3-4 its build, +5 MEMSIZE, +6 FEATURES, +7 FEATURES2 (bit 0 the tone generator, bit 1 the SIDs' model set per tune, bit 2 the firmware update), +8-11 the store free, +12-15 the store's size (bytes), +16 tune slots (4), +17 music slots (32), +18 streams (2), +19 sample slots less 1 (255), +20 effects less 1 (255), +21 the SID voices, +22 the oscillators, +23 SID A's model, +24 SID B's (0 not known, 1 6581, 2 8580), +25 the image running (0 A, 1 B), +26-31 reserved, 0 |
| LOSTCLR | +0-1 the events lost since the last |
| TIME | +0-3 ms |
| SELFTEST | +0 the parts tested (the request's bits that the card has), +1 those that failed |
| CHECKSUM | +0-3 the CRC-32, +4-7 the bytes it covers |
| XFERABORT | +0-2 the bytes that had come; of a stream's chunk, the bytes kept (those already played: the rest is dropped, and the host resends from there) |
| TUNE_STATUS (16) | +0 the state (0 stopped, 1 starting, 2 playing, 3 paused, 4 stalled, 5 jammed, 6 ended), +1 the slot, +2-3 the song, +4-7 ms played (paused time out), +8-11 play calls, +12-13 the 6510's cycles in the last frame, +14-15 ms since the last play call (held at 65,535) |
| TUNE_INFO (104) | +0-1 the songs, +2-3 the start song, +4 the clock (as XFERDONE's), +5 bit 0 RSID, bit 1 two SIDs, bit 2 written for the 8580, bit 3 the start song CIA-timed, +6-7 the second SID's address (0 none), +8-39 the name, +40-71 the author, +72-103 the released field, 32 bytes each as the file has them |
| PLAY | +0 the voice handle (1-255) |
| MUSIC_STATUS (24) | +0 the state (0 stopped, 1 playing, 2 paused), +1 the blocks queued, +2-17 the notes waiting on each logical voice (8 × 2), +18-21 ms played, +22-23 the notes waiting on all (held at 65,535) |
| STREAM_STATUS (21) | +0 the state (revision 2's: 0 idle, 1 buffering, 2 playing, 3 paused, 4 underrun, 5 ended, `$80` up an error), +1 the codec, +2-3 the rate, +4 the format, +5-8 the bytes buffered, +9-12 ms buffered, +13-16 frames played, +17-18 kbit/s, +19-20 underruns |
| VIS (98), SIDREGS (50), LEVELS (10) | as the command set says |

- **CHECKSUM's kind** (+3) is the command that loaded the object (`$20` a tune, `$30` a sample, `$32` the effect
  table last loaded, `$40` a music block, `$51` a stream's last chunk, `$0D` the firmware image last received), +4 its
  slot (the stream, for `$51`; ignored for `$32` and `$0D`). The CRC is of the bytes as they came through DATA,
  before any conversion (a sample's sign, its `$00` bytes).
- **The CRC-32** everywhere (CHECKSUM, the firmware image) is the common one: polynomial `$04C11DB7` reflected
  (`$EDB88320`), starting at `$FFFFFFFF`, the result inverted.
- **"Notes waiting"** are a block's note, frequency and rest entries not yet begun; the one sounding isn't counted.
  MUSIC_COUNT comes when the total falls from the threshold n to n − 1.

##### The note block #####

A block is a header, an instrument table and its entries, in one transfer (MUSIC_LOAD).

| Part | Bytes | What |
|---|---|---|
| Header | 8 | +0 the version (1), +1 the logical voices used (bit n voice n), +2-3 reserved (0), +4-7 the entries that follow the instruments |
| Instruments | 8 each | one for each voice in +1's mask, in voice order: the voice's sound until an instrument entry changes it |
| Entries | 2-12 each | in time order per voice; the voices' entries may be interleaved, and each voice keeps its own time |

**An instrument** (8 bytes): +0 the source (0 a SID voice, 1 an ES5503 sample, 2 the tone generator); for a SID voice
+1 the control register's waveform, ring and sync bits (the gate is the entries'), +2 AD, +3 SR, +4-5 the pulse width
(12 bits); for a sample +1 the sample slot, +2 the note it plays at its recorded rate, +3 0 one-shot or 1 looped at
the sample's loop points; +6 the volume (0-255, 255 unity: the sample's or the tone generator's; for a SID voice its
chip's volume while music holds the chip), +7 the pan (0 left, 128 centre, 255 right; a SID voice takes its chip's
place in the mix, so it is ignored). Unused bytes are 0.

**An entry:** +0 the kind in the high nibble, the logical voice (0-7) in the low.

| Kind | Bytes | After +0 |
|---|---|---|
| 0 note | 10 | +1 the note (0-127, 69 the A at 440 Hz), +2-5 the length in µs, +6-9 the gate in µs (at most the length; equal is legato) |
| 1 frequency | 12 | +1-3 Hz × 16 (24 bits), +4-7 the length in µs, +8-11 the gate in µs |
| 2 rest | 5 | +1-4 the length in µs |
| 3 instrument | 9 | +1-8 an instrument, as the table's, for this voice's notes from here |
| 4 volume | 2 | +1 the voice's volume (0-255) from here |
| 5 marker | 2 | +1 the marker (0-254): MUSIC_MARK when the voice reaches it |

On the tone generator's voice a note or frequency entry above 20,000 Hz, BEEP's top, is a rest: the voice is silent
(released, if it was gated) for the entry's length and its next entry begins on time, so the square never aliases.
The block is not refused for it. (SID and sample voices take any pitch the entry gives.)

A block whose header, counts or entries don't parse is refused at XFERDONE with `E_DATA` (a voice outside the mask,
an entry past the transfer's end, a gate longer than its length, a kind above 5).

##### The sound bank's definitions #####

**A SID effect** (EFFECT_DEF kind 0): +0 the steps (1-16), +1 the step to loop back to after the last (`$FF` none:
the effect ends), then 13 bytes a step:

| Step | What |
|---|---|
| +0-1 | its length in ms (1-65,535) |
| +2 | the control register: waveform, ring, sync and gate bits as the chip's (the test bit kept 0) |
| +3-5 | the frequency, Hz × 16 (24 bits) |
| +6-7 | the pulse width (12 bits) |
| +8 | AD |
| +9 | SR |
| +10-11 | a frequency sweep, signed Hz × 16 a ms, over the step |
| +12 | a pulse-width sweep, signed, a ms, over the step |

**A sample effect** (EFFECT_DEF kind 1), 11 bytes: +0 the sample slot, +1-2 the rate to play it at in Hz (0: the rate
it was recorded at), +3 0 one-shot or 1 looped at the sample's loop points, +4-5 the attack in ms, +6-7 the hold in ms
(0: to the sample's end, or to VOICE_STOP when looped), +8-9 the release in ms, +10 reserved (0). PLAY's pitch offset
in cents applies to both kinds.

**EFFECT_LOAD's table** is a run of definitions, each +0 its length (the bytes after it), +1 the kind, +2 on the
definition, numbered from the command's first effect on.

##### The firmware image #####

A 32-byte header, then the body:

| Bytes | What |
|---|---|
| +0-3 | the magic, `OOSD` in ASCII |
| +4 | the card type, `$A3` |
| +5 | the header's version, 1 |
| +6-7 | the image's version (major, minor), as FWVER will read |
| +8-9 | its build |
| +10-11 | reserved, 0 |
| +12-15 | the body's length |
| +16-19 | the body's CRC-32 |
| +20-27 | reserved, 0 |
| +28-31 | the CRC-32 of +0-27 |

FW_BEGIN's length is the header's and the body's. FW_COMMIT's reply comes at once (the image is taken for checking);
FWRESULT says, once the image is checked and written into the slot not running, whether it will boot. A wrong magic,
card type, length or either CRC is `E_FIRMWARE`, and the old image stays the one that boots. `tools/mksndfw.py` makes
images for the tests.

#### How the firmware shares the chips ####

A tune can play while effects run on the other SID or the ES5503 (decided). The rules:

- **The resources:** SID A (three voices, a filter, a volume), SID B (the same), the ES5503 (32 oscillators, in
  pairs where a mode needs two), and the digital path (streams, the tone generator). A chip's filter and volume are
  shared by its voices, so **a tune takes whole chips:** a one-SID tune takes SID A, a two-SID tune both. The 6510 is
  the tune's alone; nothing else runs on it.
- **The 6510's map** is revision 2's decode for now (the owner's ruling 2): a second SID at `$D420`, or `$D500` when
  the header names it, and every other `$D400-$D7FF` address SID A; a one-SID tune's reads of `$D420-$D43F` answer
  SID A, its mirror, as a C64's do. The spec's map (SID A mirrored over `$D400-$D7FF` for a one-SID tune, the second
  SID where the header says) comes as a later firmware step with its own corpus baseline. The ES5503 isn't in the
  6510's map.
- **A one-SID tune** plays on SID A alone, mixed into both ears through the ADC, so SID B is always free for effects
  and music while it plays. Revision 2's BOTH, writing SID B as well, isn't needed.
- **Music** takes the voices its block names, given at MUSIC_PLAY: SID voices from the chips no tune holds, sample
  voices from the ES5503, the tone generator. If they aren't free it is refused with `E_BUSY`; music is never stolen.
- **Effects** take a free voice of the chip asked for (any: a SID first for a SID effect, the ES5503 for a sample),
  else the lowest-priority, oldest effect voice at or below their priority, which gets `VOICE_STOLEN`. Never a
  tune's chip, never music's voice.
- **The ES5503 is the card's:** its oscillators are voices for effects and music, and its interrupt is the
  firmware's, never the host's.
- **The register shadows** of both SIDs are kept for every write, by the 6510 or by the firmware, so SIDREGS answers
  at any time and nothing reads the chips' write-only registers.
- **MIX's sources reach every chip by its holder.** Each SID is mixed at its holder's level: a tune's chip at the
  tunes' (with the tune's fade), else music's while a music voice is on it, else the effects'. The ES5503's music
  voices play on its channels 2 and 3, mixed at music's level; its effects and the boot sound on channels 0 and 1, at
  the effects'. So muting one source leaves the others heard, whichever chips they share.

#### Gapless streaming ####

A song that doesn't fit card memory is fed in chunks without skips, the card asking for the next chunk while enough
is buffered, underruns reported (decided). The rules:

- **The ring.** A stream's chunks go into a ring in the store, as big as the store allows after the bank and the
  tunes. The decoder reads the ring as one byte stream: chunk boundaries mean nothing to it, so a frame split across
  two chunks plays.
- **Who asks.** The card. It sends `NEED` (the stream, the bytes it has room for, the ms buffered) whenever it has room
  for a whole chunk of the size STREAM_OPEN named, and no NEED is outstanding. A STREAM_DATA answers it; the next NEED
  comes once there is room again. So the host never polls, and never sends what the card can't hold.
- **When it plays.** After the prebuffer (500 ms of audio by default, by the stream's byte rate; for MP3 by the first
  frames' bitrate), or at STREAM_END, whichever comes first.
- **The low-water mark.** Below 1 s buffered, NEED carries an urgent flag, which OODOS passes on, so a player can put
  its disk reads ahead of its drawing (the event area's `EV_SNEED` and `EV_SBUFMS`, `SN_STATUS`'s +15 and +16-19:
  the stream playing's last NEED; [function 82](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#function-82-one-clean-table)).
- **Underrun.** The ring empty with no STREAM_END: silence, and an `UNDERRUN` event (the stream, the frame position,
  the count). Data again plays from the next frame due, with no new prebuffer. An `UNDERRUN_END` event says when
  sound came back, and the count is in STREAM_STATUS.
- **Between songs.** STREAM_NEXT queues a second stream behind the first: when the first's data ends, the second's
  first frame follows the first's last with no gap and no silence, at its own rate (the mix follows the rate). An
  MP3 with an encoder's gapless header has its leading delay and trailing padding taken off
  ([Q11](#the-drafts-questions-decided)). A `TRACK` event says the second has started, and the first is then closed;
  the player opens the third and queues it.
- **An MP3 stream is read as a file would be:** an ID3v2 tag is skipped by its size; a frame in step with the stream
  is decoded once its end and the next header have come (or the data has ended); one out of step only once
  minimp3's own sync rule has decided on it; until a decision can be made, the stream waits for more. So a stream fed
  as it plays decodes as the whole file would. An ID3v1 record ("TAG", 128 bytes) at a frame in step's end is
  skipped as a tag is, the frame before it taken by its own length: files joined with their records between play
  as if back to back, the decoder run on from one into the next (cleanup review 1, 2026-11-26). A frame in step
  followed by a valid header of another format (MPEG version, layer or sample rate: the next file) is taken by its
  own length too, where minimp3 on the whole data drops it as out of step; the next file is then found by a search
  and the decoder starts afresh on it. So no audio is lost at a join: files that change format play as each
  decodes on its own, end to end, with or without a record or a tag between (the owner, 2026-11-26).
- **STREAM_END waits for the chunk coming.** Sent while the stream's own STREAM_DATA transfer is open, it takes effect
  when that transfer ends: what is in plays out, the chunk in flight included.
- **Arithmetic for the rule.** At CD quality with 32 KB chunks the card asks about five times a second; at 128 kbit/s
  MP3, once every two seconds. With 8 MB a whole CD-quality minute can be buffered, so a host that falls behind by
  seconds loses nothing.

#### Boot, reset and Apple II mode ####

- **Power-on:** the firmware starts from the card's flash, tests the store briefly, and sets READY and ISR's bit 3,
  within 100 ms (a spec; the emulator's model takes 20 ms). The BIOS waits up to 250 ms for READY.
- **The boot sound:** the BIOS's splash sends one command, `BOOTSOUND`, at the vertical blank the splash's frame 0
  begins on. The sound is in the card's flash and plays in the firmware, so the BIOS loads nothing ([The splash's
  sound](#the-splashs-sound)). With no READY in time, the splash runs silent.
- **The ROM's 6510 programs** went: both splash players, the ES5503's 80 KB wave image in flash blocks 24–28, and the
  diagnostics' own 6510 program; stage 10 drives the card by its records ([hw/diag.md](diag.md#the-rom-bios-021-sound-card-revision-3)).
- **The USB card's speaker stays** (USB_SPKR): Apple II mode's speaker is it, and the diagnostics' U5 tests it. Only
  `SN_BEEP` and the bell stopped using it.
- **/RESET (as the storage card):** abandons an open transfer, empties both FIFOs, stops every sound, sets CTRL, IEN
  and ISR to 0 and the volumes to 255 and the EQ off. The firmware keeps running (READY stays) and the store keeps
  what is loaded, as the storage card keeps its mounts. OODOS's cold boot sends FREEALL, so a new session starts
  empty.
- **CTRL's RESET** does what /RESET does to the sound and the FIFOs, from software (Break's QUIET writes it: a record
  half written is dropped, not continued). **FWRESTART** starts the firmware over, READY clear until it is up, the
  store emptied. A watchdog in the firmware does the same if it stops answering.
- **Apple II mode:** the card is idle and its block hidden. Entering the mode pulses /RESET, which stops everything;
  Apple software never addresses the card. Nothing here plans an Apple sound card.
- **The north bridge's I²C** isn't used by the card: nothing of it is on the bus beside the DS3231 and the ATECC608B.

#### Bare metal ####

The card's command records are its documented interface, and the BIOS has entry points for BEEP and STOP-ALL
(decided):

- **The Technical Reference's chapter 7** documents the registers, the records, every command, event and error, as
  chapter 10 documents the storage card's commands: a program with no OODOS (WOZMON, a ROM program, the diagnostics)
  writes records to CMD and reads EVT as OODOS does.
- **Two BIOS functions** on `$C818`: X = `$A2` BEEP (800 Hz for A × 10 ms, A = 0 250 ms: any other pitch is the BEEP
  record itself) and X = `$A3` STOPALL. Each waits for READY and for its REPLY, with a time-out, and returns carry set
  with no card. QUIET writes CTRL's RESET. The ROM's console has no bell to send (it handles no BEL).
- **Under OODOS** a program goes through function 82 alone; the bare-metal interface is for code that runs without
  OODOS.

#### The firmware's port ####

The firmware talks to the chips through one interface (`SoundFwPort`), so the same code can drive the emulator's
chips, a microcontroller's pins or an FPGA's cores: the 6510 (write its RAM, reset, run, hold, stop; its play-call
signal, the stub's `$DE00` write, which reaches the firmware and not the host; its JAM; its cycle count); the SIDs (a
register write by chip, register and value; the model; the ADC's samples); the ES5503 (a register write, wave RAM, its
output and interrupt); the codec's DAC; and the card's clock, in SID clocks and 48 kHz samples.

What the firmware promises beyond the tables, each a rule of the model the real card keeps:

- **A refused load leaves the slot as it was.** A command that loads (TUNE_LOAD, SAMPLE_LOAD, MUSIC_LOAD,
  EFFECT_LOAD, FW_BEGIN) checks everything first: a transfer already open (`E_XFER`) and room for its length, counting
  the slot's own object as free (`E_MEMORY`); refused, it changes nothing. Taken, it frees the slot's old object at
  once and opens the transfer into the room: a transfer that then fails (XFERABORT, CTRL's RESET, or `E_DATA` at
  XFERDONE) leaves the slot empty. The card keeps no second copy of the old object.
- **A sample PLAY checks wave RAM first.** A sample effect needing room in wave RAM that voices playing hold is
  refused `E_BUSY` before a voice is taken: no voice is stolen for it.
- **A paused sample note starts again.** MUSIC_PAUSE halts a music voice's ES5503 note; MUSIC_RESUME starts it
  again, from the sample's start, for the rest of its length (the ES5503 starts a halted oscillator from the top).
- **An update is written at the end of its flash write.** FW_COMMIT's image is written into the slot not running,
  and marked to boot, only when the write's 50 ms end, just before FWRESULT. A power-on or FWRESTART before then
  drops the update: the old image boots, FWVER is unchanged and no FWRESULT comes; the host sends the update again.
- **XFERABORT runs at once.** A command naming an object whose transfer is still open waits for it, in order, with
  everything behind it; XFERABORT alone doesn't wait behind such a command: it runs as soon as it is due, ends the
  transfer, and its reply comes before the waiting command's (which then finds the object gone: `E_SLOT`). So a host
  can always end a load it can't finish.

#### Removed with revision 2's interface ####

Named for the owner under AGENTS.md's rule, decided: function 82's `SN_LOAD`, `SN_START`, `SN_SEND`, `SN_WAVE`,
`SN_DOCHOOK`, `SN_HOLD` and `SN_GO`, `SC_6510` and `SC_DOC`; the event area's mailbox stamp and `EV_SFLAGS` (+108–115,
then reserved); `EK_SOUND`'s mailbox byte (it is now the card's event: the kind in its code, the object in its value);
OOLIB's music driver for the 6510 (`mudrv/`) and the `.sid` stub; the ROM's two splash players, the WAVE image and
the diagnostics' 6510 program (`card6510.s`).

#### Under OODOS (OODOS 0.17, OOLIB interface 18) ####

OODOS drives the card itself (`oodos/sys/sound.s`, in block 61; [hw/oodos.md](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#oodos-017-sound-card-revision-3)):

- **Records** go to CMD whole with interrupts off, so a program's and the interrupt handler's never mix. A function
  82 call waits for its own REPLY (its tag, 1–127) by reading EVT itself, with the card's interrupt off meanwhile,
  and handles any other record it meets as the handler would; the wait is 100 ms (a beep's its length more), then
  `SN_BUSY`. The handler's own records (a stream's data, the frame's status requests, the bell) carry tags of `$80`
  up. This keeps the reply's results out of SYSBSS: the call copies them straight into the program's block.
- **Loads** go by channel 2 into DATA in 4 KB pieces, each under a tick of the millisecond counter, each address
  checked as function 51 checks a segment.
- **The stream:** two buffers of the program's, sent in turn when the card asks (NEED), each from the handler as
  pieces at each terminal count.
- **The frame's status:** with a part claimed and a layout-2 event area open, the frame sends that part's status
  request and the reply, when it comes, writes the event area's sound part: one frame late, since a handler can't
  wait for a reply.
- **Events** the program cares for (a tune's start, stall, jam and end; an effect done or stolen; music's marks,
  counts and end; underruns, tracks, a stream's end; a beep done) become `EK_SOUND` events in the queue.
- **The cold boot** strobes CTRL's RESET, waits up to 250 ms for READY, sets DRQ and empties the store (FREEALL).
  **The warm boot**, at every program's end: CTRL's RESET, DRQ, FREEALL, channel 2 aborted, every claim released.
- **The console's BEL** sends BELL and doesn't wait.

**In the ROM (BIOS 0.21):** QUIET's one write, the splash's BOOTSOUND, `$C818`'s BEEP and STOPALL, and stage 10 of
the diagnostics, which drives the card by its records ([diag.md](diag.md#plan2-card-tests)).

#### Sound card revision 3: in the emulator ####

- **The card** (`sound_card3.{h,cpp}`, the front end; the machine file's sound line, `memsize=2|4|8` in MB, 8 the
  default, and no `rev=`: revision 3 is the only card): the registers at `$C500-$C57F`, the command and event FIFOs
  (1 KB and 2 KB), DATA and its landing buffer, channel 2's request, the interrupt (ISR and IEN, EVT a level), CTRL's
  strobes, /RESET and READY. `Machine::sound_device()` returns it. It implements the firmware's port over the card's
  parts.
- **The firmware** (`sound_fw.{h,cpp}`, portable C++ with no knowledge of the bus, [Q2](#the-drafts-questions-decided)):
  the command parser, the store (a byte array of MEMSIZE × 64 KB, first fit, each object one run), the object slots,
  the voice manager, the tune player, the music sequencer, the effect players, the stream rings and decoders
  (minimp3, and our own parser of an encoder's gapless header), the tone generator, the digital path (the ADC
  input, the mix, `sound_dsp`'s EQ and vis, the volumes) and the event FIFO. Its version is 1.0.
- **The chips** are revision 2's models used as parts: `sound_card.h`'s `SoundCard` (the 6510, `cpu6502`, with its
  C64-like map, CIA 1 and the frame interrupt, both SIDs, `sid.h`, and the 64 KB the 6510 sees), the ES5503
  (`es5503.h`); nothing on the bus reaches them. The `.sid` parser and planner are `sid_plan.{h,cpp}` (split out of
  `sid_file.cpp` unchanged); `sid_file.h` keeps playing a tune on the chips through their registers, for `sidcheck`
  and the tests.
- **The card's flash** (`sound_flash.h`, made by `tools/mksndflash.py` from `tools/sndflash/`): the boot sound's
  samples and sequence, re-expressed as a built-in bank and note block played by the firmware's own sequencer (heard
  the same, not sample-identical), and the bell.
- **Time:** every timed thing derives from the host's cycle count by exact integer ratios: the firmware's 48 kHz
  sample k falls at the first host cycle at or past k × host Hz / 48,000, and its millisecond steps on exact counts.
  A command runs at the first 48 kHz sample at least 20 µs after its record's last byte came (the byte's card time,
  its place within a sample included); the start-up after power-on or FWRESTART takes 20 ms (inside the spec's
  100 ms). Both are constants with test hooks (`set_latency_us`, `set_startup_ms`). So results are the same at any
  audio rate and however the card is ticked. The ADC path's float arithmetic is built `-ffp-contract=off`, and a
  cross-target case holds the mix to the same bits natively and in WebAssembly.
- **DMA:** DRQ only while CTRL's DRQ is set, a transfer is open and the landing buffer has room; the buffer drains
  into the store at a rate that is never the limit, so a load runs at a byte a cycle. WIDE is modelled (two bytes a
  word grant) but nothing sets it.
- **The firmware's slots** live in the card object, so they last a FWRESTART and a /RESET; a session power cycle that
  rebuilds the machine starts from the built-in image (a `fwslots=` file option is possible later). The model can't
  change its own C++, so an update changes FWVER and nothing else: what is tested is the update's path.
- **Fault hooks for the diagnostics' tests:** a card that never comes READY, a SELFTEST bit, a dropped or corrupted
  DMA byte, a dead interrupt (`fault_devices.h`).
- **The WebUI:** Play .sid hands the file to the firmware model's tune player directly, outside the bus, and the
  tune bar reads TUNE_STATUS; `soundRunning` is "a tune is playing"; `soundCpu` and `soundVoice` read the firmware
  model's 6510 and the SIDs' shadows, as a debugger may (nothing on the OO-1's bus can). The debugger's sound pane
  shows the device's registers, its FIFOs and the firmware's objects, voices and streams. `apps/sidcheck` plays on
  `sid_plan`. The USB card's speaker model stays; the session's mix keeps its audio for Apple II mode.
  `e2e/sound.spec.ts` tests the bare-metal interface: a BEEP record typed at WOZMON into CMD (`$C503`), the event
  read back from EVT (`$C505`).


## Storage ##

**OO-2 (decided 2026-12-02, the kickoff's 4 and 7, and batch 3's 1):** two storage cards are carried. The **SD card**
(module 7, "mass storage") is the native machine's storage, a register card, not on the device protocol: an
IDE-style card whose sectors move by DMA, as on the OO-1. The **Disk II** (module `0xC`) is kept for Apple IIe mode.
**OO-2 (decided 2026-12-02, batch 1's 1 and batch 2's dispositions):** each card's registers are its block's first
128 bytes, at `IO_BASE + ID × $1000`, its ID byte at `+$7F`, and DMA is the eight-channel controller with 24-bit
addresses. **OO-2 (proposed, for the owner):** the rest of this section: the blocks' contents, the word port, the
figures at 10.23 MHz.

The two stay apart, as the owner kept them on the OO-1 (2026-11-14): the Disk II is a clone of Apple's slot 6
controller, at Apple's addresses, with the owner's PROMs, a 2 MHz sequencer and no DMA; the SD card is a
microcontroller behind IDE-style registers, with DMA. A module ID is logical, so one physical board answering both 7
and `0xC` stays an option for the board design.

### The SD card ###

**Carried from the OO-1** (decided there 2026-10-25, built in its emulator, `sd_card.h`), with the changes below:

- **A microcontroller** (the OO-1's design: an RP2350) speaks the SD protocol in 4-bit mode, starts the card up,
  buffers sectors, and shows IDE-style registers: a sector number, a count, a command, and the data through one
  port, by DMA or by a CPU loop. It answers the bus within the I/O wait state, and pulls /WAIT where its front end
  needs more ([wait states](#wait-states-and-the-read-budget)).
- **FAT, read only as far as it needs:** it mounts image files on a FAT card as units 1-7, so disk images copied
  from a PC become drives and a boot menu can list them; the OS sees plain sectors with any file system it likes.
- **Its own 3.3 V levels** are shifted on the card; the bus is 5 V.
- **Its DMA** is channel 0's, whose reset CARD is `$07` (`DMA_MOD_SD`, [DMA registers](#dma-registers)), by the
  card's /DREQ while CTRL's DMA bit is set and DATA can move a byte.
- **Its interrupt** is ID 7, IRQL bit 7 (`NB_IRQ_SD`), entered at IVBASE + 28 in native mode.
- **In Apple IIe mode** it is hidden and quiet, as every native card is. A ProDOS block driver in a slot ROM, showing
  the card or a mounted `.po` image as a hard disk to IIe software, stays an extra beyond a stock IIe, not a
  requirement.

### Mass storage registers ###

**OO-2 (proposed, for the owner):** module 7's block, `SD` = `IO_BASE` + `$7000` (`$F87000`). The OO-1's registers keep
their offsets; one is new, DATAW, the word port.

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00` | CTRL | read/write | bit 0 DMA: the card pulls /DREQ while DATA has a byte, or room for one. Bit 1 RESET, a strobe: abandon the command and start the SD card up again |
| `$01` | STATUS | read | bit 7 BUSY; bit 6 READY (the card started up); bit 5 PRESENT (card detect); bit 4 WP (the write-protect switch); bit 3 DATA (a byte, or room for one, at DATA); bit 0 ERR |
| `$02` | ERROR | read | the error when ERR is set (below) |
| `$03` | CMD | write | starts a command |
| `$04` | UNIT | read/write | 0 the whole card; 1-7 a mounted image file |
| `$06-$09` | LBA | read/write | the sector number, 32 bits, low byte first: up to 2 TB |
| `$0A-$0B` | COUNT | read/write | sectors; 0 means 65,536. Reading gives how many are left |
| `$0C` | DATA | read/write | the transfer's bytes, one an access; a DMA grant moves a byte here, or a word with WIDE |
| `$0D-$0E` | BUFPTR | read/write | the position in the current 512-byte sector, for a jump into a sector without DMA |
| `$10` | IEN | read/write | bit 0 command done; bit 1 a card put in or taken out |
| `$11` | ISR | read; write 1 to clear | the same bits, pending; any of them, with its IEN bit, pulls /IRQ (ID 7) |
| `$14-$15` | **DATAW** | read/write | **new:** the same port as DATA at two addresses, so a 16-bit access moves two bytes, the even one at `$14` first |
| `$7F` | ID | read | **`$72`**: module 7, revision 2, the OO-2's (the OO-1's was `$71`) |

Every other offset in the 128 bytes reads `$FF` and drops writes, and the card answers nothing at `+$080` and above
([module decode](#module-decode)): it is a register card.

**Commands** (the numbers from ATA where one exists), as the OO-1's:

| CMD | Name | Action |
|---|---|---|
| `$20` | READ | read COUNT sectors from LBA through DATA |
| `$30` | WRITE | write COUNT sectors to LBA from DATA |
| `$E7` | FLUSH | write cached data out to the SD card; use it before the card is taken out |
| `$EC` | IDENTIFY | one sector through DATA: the capacity, the card's type, its name, the units' table |
| `$A0` | MOUNT | DATA takes a sector holding a unit number and a file's path; the file becomes that unit |
| `$A1` | UNMOUNT | detach UNIT |
| `$A2` | LIST | the directory at the path in DATA, as fixed-size entries, for a boot or image menu |

**How it behaves** (decided on the OO-1, 2026-10-25, as its emulator models it; carried):

- **Buffers and DATA.** The card holds two 512-byte buffers, so it fetches (or programs) one sector while the bus
  empties (or fills) the other. STATUS's DATA is set while the whole current sector is there to read, or a whole
  buffer is free to write, so a loop waits for it once a sector and then moves 512 bytes without checking again.
  With CTRL's DMA set, /DREQ follows it. With DATA clear, a read of DATA or DATAW gives `$FF` and a write is
  dropped.
- **LBA and COUNT advance** as each sector passes through DATA: during a transfer COUNT is the sectors left, and
  afterwards LBA names the next sector, so consecutive reads need only a new COUNT and CMD. MOUNT and LIST set COUNT
  to 1 for their parameter sector and don't move LBA; IDENTIFY's sector comes from the firmware and moves neither.
- **Errors.** A failed command sets ERR and ERROR, stops at once and sets ISR's bit 0 as a finished one does; ERR
  stays until the next command. ERROR: 1 no card, or not started up; 2 out of range; 3 CRC; 4 a time-out (or the
  emulator's host error); 5 write-protected; 6 a unit not mounted, or not 1-7; 7 an unknown command; 8 not found
  (MOUNT's file, LIST's directory); 9 no FAT volume on the card, or a damaged one. A command written while BUSY is
  ignored.
- **Starting up** takes about 50 ms, after power-on, a card put in, or CTRL's RESET; READY is set once it has.
- **/RESET** abandons a command (sectors already programmed stay written) and clears the registers. The card stays
  started up and its units mounted, so a boot menu can mount an image and reset into it.
- **IDENTIFY's sector** (everything not listed is 0): `$000-$003` the card's sectors; `$004` its type (0 none, 1 SDSC,
  2 SDHC, 3 SDXC); `$005` flags, bit 0 write-protected, bit 1 a FAT volume found, **bit 2 DATAW and word grants work
  (new; always 1 on the OO-2's card)**; `$006-$007` the firmware's version, major then minor; `$010-$02F` the
  card's name, ASCII, NUL-padded; `$040` a 32-byte entry for each of units 1-7: its sectors (4 bytes), flags (bit 0
  mounted, bit 1 read-only), then from +8 the file's name (24 bytes).
- **MOUNT, UNMOUNT and LIST.** MOUNT's sector holds the unit (1-7) at +0, flags at +1 (bit 0 read-only) and the path
  from +2, NUL-terminated; the unit is the file's sectors, rounded up, read-only if the flag, the file's attribute or
  the card's switch says so; mounting a mounted unit replaces it. UNMOUNT detaches UNIT. LIST's sector holds a
  directory's path; the card sends its entries out through DATA, COUNT set to the sectors they fill, 8 entries of 64
  bytes a sector (+0 the size, 4 bytes; +4 the FAT attributes, bit 0 read-only, bit 4 a directory; +8 the long name,
  56 bytes, NUL-padded), an entry of zeros after the last; `.`, `..` and volume labels left out. Paths are
  `/`-separated from the root, a name matching its long or its 8.3 form, ignoring case. The FAT (FAT12, FAT16 or
  FAT32 with long names, on the whole card or in the MBR's first FAT partition) is read again at each MOUNT and LIST;
  a unit's writes go into the file's own clusters, so the card never writes the FAT. A damaged chain fails with error
  9 rather than hanging; taking the card out unmounts everything.
- **The emulator's timing:** 100 µs to a read's first sector, then 25 µs for each further sector (SD in 4-bit mode,
  about 20 MB/s), 25 µs to program a written sector, 100 µs for FLUSH.

**backplane.inc** names the card's registers `SD` and the name: `SD`, `SD_CTRL`, `SD_STATUS`, `SD_ERROR`, `SD_CMD`,
`SD_UNIT`, `SD_LBA`, `SD_COUNT`, `SD_DATA`, `SD_BUFPTR`, `SD_IEN`, `SD_ISR`, `SD_DATAW`, `SD_ID`. The values:
`SD_BUSY`, `SD_READY`, `SD_PRESENT`, `SD_DATA_READY`, `SD_ERR` (STATUS); `SD_CTRL_DMA`, `SD_CTRL_RESET`; `SD_READ`,
`SD_MOUNT`, `SD_LIST`, `SD_IDENTIFY` (CMD); `SD_NOT_FOUND` (ERROR); `SD_IDENT_WORD` (IDENTIFY's flag); `SD_ID_V2`;
and the interrupt poll's `NB_IRQ_SD`.

### What changes at 10.23 MHz, and with 24-bit DMA ###

**OO-2 (proposed, for the owner).**

- **The bus outruns a byte port now.** A demand take moves a byte a cycle, about 10.2 MB/s
  ([transfers](#transfers)): a sector in about 50 µs, twice the card's 25 µs. With WIDE the grant moves a word, about
  20.5 MB/s, a sector in about 25 µs: the card's own pace. So **the word port** is proposed: a WIDE grant moves two
  bytes through DATA (the card answers D0-D15 when /WORD is low), and DATAW gives the CPU the same two bytes in one
  16-bit access. COUNT is in sectors, so a transfer is always whole words; LBA, COUNT and the commands don't change.
  At the card's pace, 64 KB comes in about 3.3 ms.
- **By the CPU,** a byte loop (DATA read with its I/O wait state, a long indexed store, the index and the branch:
  about 16 cycles a byte) runs at about 640 KB/s; a 16-bit loop through DATAW, about 22 cycles a word, at about
  930 KB/s. Plenty for the ROM and the monitor; OODOS 2.x uses DMA.
- **24-bit DMA.** A channel's ADDR reaches any of the 16 MB, so a read goes straight to its buffer in any bank, and
  ASPACE's RAM bit sends it to the RAM under the top megabyte (a disk cache, the tail of a RAM disk), which the CPU
  never sees. COUNT is still 16 bits, so a transfer of more than 128 sectors re-arms the channel at each terminal
  count (or uses AUTO), and the card's transfer runs on across the pieces, as before.
- **Wait states.** Every register access takes the I/O wait state the bridge inserts; the card asks for more by
  /WAIT only where its front end can't answer within it. A DMA grant has no built-in wait state, so the card's data
  register must be ready a cycle ahead: DATA is set only while the whole sector is in the buffer.
- **The ID byte goes to `$72`,** since DATAW and the word grant are new; nothing else of the OO-1's card changes, so
  the OO-1's driver logic carries with its addresses moved.

### The Disk II ###

**OO-2 (decided 2026-12-02, the kickoff's 4 and 7):** kept, for Apple IIe mode, as a clone of Apple's slot 6
controller with a Floppy Emu for its drive (the OO-1's decisions of 2026-10-24 and 2026-10-25). **OO-2 (proposed, for
the owner):** its native block, and its figures at 10.23 MHz.

- **In Apple IIe mode it is a Disk II:** its sixteen switches at `$C0E0-$C0EF`, its boot ROM at `$C600`, the
  sequencer and shift register driven by its PROM, on its own 2 MHz clock. It fits in a CPLD with sockets for the
  Disk II's two 256-byte PROMs, the boot ROM (Apple's 341-0027) and the sequencer's (341-0028), which the owner fits
  from their own, as with the IIe ROM. The boot ROM is the card's, not the IIe image's: the IIe's internal ROM has a
  `$C600` page of its own, which INTCXROM shows.
- **In native mode** the same sixteen switches, in the same order, are its block's first sixteen bytes, `DISK2` =
  `IO_BASE` + `$C000` (`$F8C000`), with its ID byte, **`$C1`**, at `+$7F`. The rest of its 128 bytes reads `$FF`; the
  boot ROM isn't visible. Any access works a switch; a read of an even one gives the data register, of an odd one
  `$FF`.
- **No DMA and no interrupt:** it is the one card that doesn't support DMA. The sequencer assembles each disk byte
  itself and holds it for about 32 µs, so reading is a polling loop at any CPU speed.
- **Its clock domain is 140 master ticks:** the sequencer steps at OSC ÷ 7, 2.0455 MHz, whatever the CPU's speed
  (`clock disk2 ticks=140`, [the machine file's clock lines](#the-machine-files-clock-lines)). A bit cell is 4 µs,
  eight steps, so a disk byte is 64 steps.
- **In Apple IIe mode** a CPU cycle is two sequencer steps (280 ticks against 140), and the 65th, long cycle 2 2/7; a
  byte is the IIe's 32 cycles. In the emulator the Disk II is a domain of its own, so the long cycle needs no
  approximation (the OO-1's model left it out, 0.2%).
- **In native mode a step is exactly 5 CPU cycles** (140 ticks against 28), **a byte exactly 320 cycles.** So a
  native write loop holds the disk's timing with no drift, as the OO-1's did at 224 cycles a byte; each access to the
  card counts its I/O wait state (2 cycles), and the driver keeps interrupts and DMA off, and touches no card that
  pulls /WAIT, while it writes. A write loads its byte with Q6 on for a whole loop of the sequencer's eight steps, 40
  cycles, before Q6 goes off (the OO-1's finding, scaled). The Apple's own code, which counts 32 cycles a byte at
  1.02 MHz, can't run natively, but a native driver can, for a copier between the Floppy Emu's disks and the SD card,
  or a native utility for DOS 3.3 and ProDOS disks.
- **The drive** is BMOW's Floppy Emu on the Disk II's 20-pin connector: it reads `.woz`, `.dsk`/`.do`, `.po` and
  `.nib` from its own SD card, so the same files boot the emulator and the machine, most copy protection included.
  Its SmartPort mode isn't usable (a stock IIe's controller doesn't speak it). Any drive that behaves like a Disk II
  works; a GoTek, which needs other firmware, an adapter and converted images, stays a fallback.
- **/RESET** clears the card's latch: the phases, Q6 and Q7 off, drive 1, the motor off (running on its second).
- **The emulator's model** (the OO-1's `disk2_card.h`, carried for batch 6): the PROM read as the 341-0028 is wired;
  the drive's bit cells and read pulses, with the read amplifier's noise past three 0 bits; the stepper by quarter
  tracks; the motor's 1 s run-on; `.woz` 1 and 2 bit for bit, and 140 KB `.dsk`/`.do` and `.po` written out as DOS
  3.3 formats them.

**backplane.inc** names the switches as the OO-1's: `DISK2`, `DISK2_PH0OFF`, `DISK2_PH0ON`, `DISK2_PH1OFF`,
`DISK2_PH1ON`, `DISK2_PH2OFF`, `DISK2_PH2ON`, `DISK2_PH3OFF`, `DISK2_PH3ON`, `DISK2_MOTOROFF`, `DISK2_MOTORON`,
`DISK2_DRIVE1`, `DISK2_DRIVE2`, `DISK2_Q6OFF`, `DISK2_Q6ON`, `DISK2_Q7OFF`, `DISK2_Q7ON`, `DISK2_ID`, with
`DISK2_ID_V1`, and the native timings `DISK2_STEP` (5 cycles) and `DISK2_BYTE` (320).


<a id="apple-ii-mode-1"></a>

## Apple IIe Mode ##

**OO-2 (decided 2026-12-02, the kickoff's 4):** Apple IIe mode stays, as the Apple IIgs did it: the 65C816 in
emulation mode at 1.02 MHz, the IIe's 64 KB (128 KB with auxiliary memory) and its `$C000` I/O page, the Disk II
card and the video card's Apple II modes. As on the OO-1, it runs unaltered software for a stock enhanced IIe with
the extended 80-column card. **OO-2 (decided 2026-12-02, batch 1's 8):** its memory is in banks `$00-$05` and `$0E`
([the memory map](#apple-iie-modes-memory)). **OO-2 (decided 2026-12-02, batch 2's and batch 3's dispositions):**
MODE's APPLE, the /RESET pulse and AMODE ([mode switching](#mode-switching)), the DMA controller held idle
([transfers](#transfers)), the protocol cards idle ([reset and Apple IIe mode](#reset-and-apple-iie-mode)), and the
boot shadow off for the mode ([the boot shadow's register](#the-boot-shadows-register)). **OO-2 (proposed, for the
owner):** the rest of this section. The bridge's map and switches are [Apple II mode](#apple-ii-mode), under the north
bridge.

| | |
|---|---|
| The CPU | the W65C816S in emulation mode (E = 1), standing in for the IIe's 65C02, as in the IIgs |
| Its clock | about 1.0205 MHz: ÷70 of the 71.59 MHz master, every 65th cycle ÷80; 65 cycles a line, 17,030 a frame, as the IIe's ([the clock](#the-clock-1023-mhz)) |
| Its memory | banks `$00-$05` and `$0E`, A16-A23 from the IIe's switches, the bank byte ignored |
| Its I/O | the `$C000` page, sent by the bridge to the USB card, the Disk II and its own switches ([who answers](#apple-ii-mode)) |
| The rest of the machine | out of the CPU's sight: the top megabyte (the ROM, the I/O blocks, the aperture) and the RAM above bank `$0E` |

### What a stock enhanced IIe needs, and where it comes from ###

| IIe feature | On the OO-2 |
|---|---|
| The 65C02 | the W65C816S in emulation mode ([below](#the-cpu-in-emulation-mode-the-early-check)) |
| 128 KB with auxiliary memory, the language card, every soft switch | the north bridge's map, banks `$00-$05` |
| The ROMs (Applesoft, the Monitor, the 80-column firmware) | an IIe ROM image the owner supplies, copied into bank `$0E` ([the images](#the-iie-rom-images)) |
| The keyboard (`$C000`, `$C010`), Open and Closed Apple (`$C061`, `$C062`) | the USB card, from the USB keyboard ([Input and Ports](#input-and-ports)) |
| The speaker (`$C030`) | the USB card's speaker |
| The game port: paddles and buttons (`$C061-$C067`, `$C070`) | the USB card's game port, with a real 558, so the paddles' timing is the IIe's |
| The video: every IIe mode, `$C019` | the video card, watching main memory ([Video](#video), batch 4); `$C019` counted by the bridge |
| A disk in slot 6 | the Disk II with a Floppy Emu ([Storage](#the-disk-ii)) |

### Entering it ###

**OO-2 (proposed, for the owner):** the ROM's launcher, carried from the OO-1's `C806R`, does it; OODOS 2.x reaches it
the way OODOS 1.x's `APPLE2` did, through the ROM.

1. **The image.** The launcher chooses one of the four IIe images in flash page 4 (`IIE_PAGE`) and checks its
   signature (`IIE_ID` at `IIE_ID_AT` in the image); an erased or foreign image is refused before anything changes.
2. **The copies, by DMA from the flash** (no ROM slot needed: [the banked ROM](#the-banked-rom)): the image's 16 KB
   into `APPLE_ROM` (`$0EC000-$0EFFFF`), by a channel with ASPACE's FLASH bit; then banks `$00-$05` filled with 0, a
   memory-to-memory fill with HOLD (384 KB, about 38 ms). The IIe's character set, from flash page 5
   (`IIE_CHARS_PAGE`), goes to the video card as its batch says ([Video](#video)).
3. **Quiet.** Every card's interrupt off, every DMA channel stopped and the controller's master enable off; the
   protocol cards are left to the /RESET that follows.
4. **MODE's APPLE written.** The bridge switches the map to the IIe's, changes the divider to ÷70/÷80 at a cycle
   boundary, drives AMODE high and pulses /RESET. BOOTCTL's SHADOW stays 0 and EMUCTL is 0, so neither touches the
   mode.
5. **The IIe's reset.** The CPU starts in emulation mode and fetches its reset vector at `$FFFC`; after /RESET the
   language card reads ROM, so the vector is the image's, in bank `$0E`, as a IIe starts at power-on.

Native bank 0 is overwritten, and nothing native survives the mode: it is left only by a hard reset.

### Leaving it, and its two resets ###

**OO-2 (decided 2026-12-02, carried; batch 2's mode switching):**

- **Leaving:** only by a hard reset: the reset button, the Console card's START, or the power. Each goes through the
  north bridge, which clears APPLE and then pulses /RESET, so the machine starts native, from the ROM. Nothing a IIe
  program does can leave by accident.
- **Ctrl-Reset** (or Ctrl-Delete) on the USB keyboard makes the USB card pulse /RESET. APPLE survives it, as IIe
  software expects: the CPU starts again from the image's reset vector, the switches reset as a IIe's do
  ([Apple II mode](#apple-ii-mode)), and the cards' memories are kept.

### The CPU in emulation mode: the early check ###

The kickoff's 4 asked, early and not as a blocker, whether the places where the 65C816's emulation-mode timing
differs from a 65C02's matter to the Disk II's cycle-counted code. **Measured on ooe-6502's 65C816 core, 2026-12-02:**
the core in emulation mode was run against the emulator's W65C02S core from the same random states, 3,000 of them for
each of the 212 documented 65C02 opcodes, comparing cycle counts, registers, flags and bus cycles.

- **Cycle counts differ in three places only:** an ADC or SBC in decimal mode takes one cycle fewer; `JMP (abs)`
  takes 5 cycles where the 65C02 takes 6; and the shifts and rotates (ASL, ROL, LSR, ROR) with `abs,X` always take 7,
  where the 65C02 takes 6 unless the index crosses a page.
- **Flags:** in decimal mode N, Z and V agree for valid BCD operands, and differ only for operands that aren't BCD.
- **The Rockwell bit instructions** (RMB, SMB, BBR, BBS) are other instructions on the 65C816. The enhanced IIe's
  65C02 hadn't them either, so IIe software doesn't use them.
- **The cycles that carry no access differ:** the 65C816 puts the address before the index's carry on a page
  crossing (as the NMOS 6502 did), makes a read-modify-write's middle cycle a write of the old value where the 65C02
  reads again, and shows its internal cycles at the address of the byte before PC. A IIe decodes nothing of VDA and
  VPA, so on a IIe each of these would be a real access at its address, much like the NMOS 6502's false reads, which
  Disk II code was written to tolerate.

**What it means on the OO-2.** The bridge makes no bus cycle for a cycle with VDA and VPA both 0
([VDA and VPA](#vda-and-vpa-no-waits-on-idle-cycles)), in Apple IIe mode as in native mode, as the IIgs did. So the
page-crossing and internal cycles reach no soft switch at all here. What is left on the bus is the read-modify-write's
middle cycle, a real write.

- **The Disk II's read and write loops keep their cycle counts:** they use none of the three instructions whose
  counts changed. **No blocker.**
- **The risks, all rare:** code timed to the cycle around a decimal ADC or SBC, a `JMP (abs)` or a shift `abs,X`; a
  read-modify-write aimed at a soft switch, which here makes a read and two writes where a 65C02 made two reads and a
  write (a switch that acts on reads, or the language card's two-read rule, sees one read fewer); and software that
  uses the Rockwell instructions, or executes an opcode the 65C02 left undefined (a 65C02 runs it as a NOP; the
  65C816 runs one of its own instructions, `XCE` among them, which would leave emulation mode).
- **What is proposed:** document the differences, and change nothing in the bridge ([batch 5's open points](#batch-5s-open-points)).
  The IIgs ran IIe software on a 65C816 with the same differences.

### What the cards do in it ###

| Card | In Apple IIe mode |
|---|---|
| The north bridge | the IIe's map and switches, the `$C000` page's decode, `$C019`, AMODE; its own registers out of sight; the timebase counts OSC on, and the real-time clock keeps time |
| The DMA controller | held idle, its master enable off: stolen cycles would break code timed to the cycle |
| The RAM card | banks `$00-$05` and `$0E`, A20-A23 0 |
| Video | the Apple II modes, from main memory: the card watches the CPU's writes to banks `$00` and `$01` and the display switches' cycles, and draws 40- and 80-column text, the low-res, hi-res and double modes and mixed mode; its registers, aperture and protocol are out of sight. Batch 4's ([Video](#video)) |
| Sound | idle, its block out of sight (a protocol card: [reset and Apple IIe mode](#reset-and-apple-iie-mode)); the IIe's speaker is the USB card's |
| USB | the keyboard, Open and Closed Apple, the paddles and buttons, the speaker, and Ctrl-Reset; its native block out of sight |
| The Disk II | slot 6: its switches at `$C0E0-$C0EF` and its boot ROM at `$C600` |
| Serial, the SD card, the OO-AP, Ethernet | out of sight and quiet: none pulls /IRQ while AMODE is high ([Interrupts](#a-cards-interrupt-on-the-bus)) |
| The Console card | works: halt, step, EXAM, DEP, the breakpoint and the lights are hardware ([Front Panel](#front-panel)); its registers out of sight; START is the hard reset that leaves the mode |
| The bus spy | traces the mode's cycles as any others ([the bus spy](#the-bus-spy)) |

**What the mode leaves out,** as the OO-1 did: a IIe's other slot cards (a Super Serial Card or a mouse card would be
later extras), the cassette, and floating-bus video data (unused reads give `$FF`). The display isn't locked to the
CPU, so effects that switch modes at an exact cycle mid-frame don't show as on a IIe; ordinary software is unaffected.

### The IIe ROM images ###

**OO-2 (decided 2026-12-02, batch 2's page layout, as a starting point for the ROM work):** flash page 4 holds four
IIe ROM images of 16 KB each, as `$C000-$FFFF`, and page 5 their character sets, 8 KB each. **OO-2 (proposed, for
the owner):** the names below.

- Apple's IIe ROMs are copyrighted: the owner supplies them, and the flash update writes them from the owner's files.
  None is ever shipped.
- `IIE_PAGE` is the images' page, `IIE_IMAGES` their number, `IIE_IMAGE_SIZE` each image's size; image *n* is at
  offset *n* × `IIE_IMAGE_SIZE` in the page. `IIE_CHARS_PAGE` is the character sets' page, set *n* at *n* ×
  `IIE_CHARS_SIZE`. `IIE_ID_AT` is where in an image its machine byte is (`$FBB3` as the CPU sees it), and `IIE_ID`
  the value a IIe's has.


## Interrupts ##

**OO-2 (decided 2026-12-02): interrupts are vectored** (the kickoff's 6, north bridge revision 4's stage that waited
for a 65816), **the native and emulation vectors come from bank 0's system area** (batch 1's 4: `$00FFE0-$00FFFF`),
and **per-CPU routing is reserved** (the kickoff's 19). **OO-2 (decided 2026-12-02, batch 2's dispositions):** how a card's interrupt
looks on the bus, how the vector is made, the priority, and the uses of NMI and ABORT below.

### A card's interrupt on the bus ###

As on the OO-1, cards are chosen by module ID, not by slot, so the north bridge can't see which card pulled /IRQ;
it asks.

- **/IRQ** is one open-drain line, pulled up on the backplane. A card with an interrupt pending and enabled in its
  own registers holds it low until software clears the cause in the card (a level, not an edge). The DMA controller
  and the north bridge, on the CPU card, are sources too, as IDs `0x8` and `0xD`.
- **The poll** is one cycle with /IACK low, /DMA and /MEM high and PS0-PS3 `0xD`. In it each card with an interrupt
  pending pulls **its own data line, D(ID),** on D0-D15, and leaves the rest alone; the weak pull-ups hold every
  other line high. So one cycle reads all 16 IDs, 0 meaning interrupting. **Proposed change from the OO-1,** whose
  cards answered on D(ID mod 8), A0 choosing the half: on a 16-bit bus the interrupt poll answers as the DMA request
  poll already does, which is one rule for both polls and one cycle for both halves.
- **IRQL and IRQH** read the poll's low and high bytes; each read makes a poll cycle. The poll is a card's register
  read, so it takes the I/O wait state.
- **The bits** are the OO-1's: IRQL bit n is ID n, IRQH bit n is ID 8 + n. backplane.inc keeps `NB_IRQ_VIA`,
  `NB_IRQ_VIDEO`, `NB_IRQ_USB`, `NB_IRQ_DMA`, `NB_IRQ_SOUND` and `NB_IRQ_NB` at their values.
- **In Apple IIe mode** /IACK is never used: Apple software polls its own cards, and native-only cards keep quiet
  while AMODE is high.

### Vectored IRQs ###

**In native mode** the 65C816 fetches its IRQ vector from `$00FFEE-$00FFEF`, with VPB low. The north bridge answers
that fetch itself:

1. In the vector fetch's first cycle (`$00FFEE`) it makes the poll cycle on the backplane instead of a memory read,
   and takes the interrupting ID of highest priority.
2. It gives the CPU, as the vector, **IVBASE + 4 × ID**: an entry in a table of 16 four-byte entries in bank 0,
   which IVBASE (IVBASEL, IVBASEH) places on a 64-byte boundary. An entry holds a long jump (`JML`, 4 bytes) to that
   ID's handler anywhere in the 16 MB, or a short jump to a common one.
3. **No card interrupting** (one let go between /IRQ and the fetch) gives **entry 15,** ID `0xF`'s, which no card
   has: the spurious entry, which returns.

- **The priority is fixed, the lowest ID first:** `0x6` (serial), `0x7` (storage), `0x8` (DMA), `0x9` (video),
  `0xA` (sound), `0xB` (USB), `0xC` (Disk II), `0xD` (the north bridge's tick), `0xE` (the Console card). A
  handler that returns with another card still interrupting is entered again at once, for that card.
- **Masking stays in the cards:** each card's IEN turns its interrupt off, as on the OO-1. The bridge has no mask
  register; the processor's I flag masks all.
- **The cost:** one wait state on the vector fetch (the poll is an I/O cycle), and no poll or dispatch in software:
  the dispatcher the OO-1 needed (read IRQL and IRQH, find the bit, jump) is gone.
- **IVBASE's reset value** is `$FF80`, in the system area; with the boot shadow on, the table is the ROM fixed
  page's own. The ROM copies its table into RAM with the vectors.

**In emulation mode** IRQ and BRK share the vector at `$00FFFE`, so the bridge can't tell an IRQ's fetch from a
BRK's and **doesn't substitute it**: the vector comes from RAM as stored. That is OODOS 1.x's programs' case: their
interrupts enter OODOS 2.x's code in the system area in emulation mode, which switches to native mode and reads
**IRQWHO,** the poll's answer as an ID (bit 7 NONE if no card), to reach the same table. Apple IIe mode's IRQ is the
IIe's own and never vectored.

### NMI ###

**/NMI** stays one open-drain line, edge-triggered at the CPU, as on the OO-1. Its sources are the USB card's
Pause/Break and the Console card's breakpoint; software asks each card which (the USB card's KBCFG, the Console
card's ISR), since two sources need no poll. The vectors are bank 0's: `$00FFEA` in native mode, `$00FFFA` in
emulation mode. Room is left for a SNES mode's way back, an NMI the bridge takes itself
([mode switching](#mode-switching)); nothing is defined for it now.

### ABORT ###

The W65C816S's **ABORTB** makes the CPU finish the instruction under way without changing its registers, then take
the ABORT vector (`$00FFE8` native, `$00FFF8` emulation), with the return address pointing at the aborted
instruction (its datasheet's description, read for meaning). **The bridge drives it** (the pin is pulled up on the
CPU card, and no card reaches it), for one use in the first OO-2:

- **A write to the system area from emulation mode,** with EMUCTL's SYSRO and ABORT set
  ([the north bridge](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)): the bridge drops the write's
  strobe and pulls ABORTB, so OODOS 2.x can end the 1.x program that wrote over its entry code.

ABORT can't stop a write by itself (the bus cycle still happens), so the bridge always drops the strobe first. Later
uses, each its own design: write protection in native mode, and a SNES mode's map.

### Two CPUs, reserved ###

**Reserved (the kickoff's 19).** The two 65816s are on one CPU card, a dual-CPU card that replaces the single one
(corrected 2026-12-02, the owner: one card, not two). They would need their interrupts routed to one CPU or the
other, by ID, and mailboxes and locks to signal between them. All of it is the CPU card's: the bridge reserves
`$40-$4F` for those registers, and the backplane carries nothing for them; a card's interrupt still reaches the CPU
card on /IRQ and the poll, which the bridge routes. Nothing else is designed.


## Input and Ports ##

**OO-2 (decided 2026-12-02, the kickoff's 7, and batch 3's 1):** the serial card and the USB card are carried, as
register cards, not on the device protocol; the USB card keeps the game port and the speaker, for Apple IIe mode.
**OO-2 (decided 2026-12-02, batch 1's 1 and batch 2's dispositions):** each card's registers are its block's first
128 bytes at `IO_BASE + ID × $1000`, its ID byte at `+$7F`; every access takes the I/O wait state, and more by /WAIT.
**OO-2 (proposed, for the owner):** the rest of this section.

- **USB** (module `0xB`, `$F8B000`): the keyboard, mice and game controllers; the Apple-style game port with its
  558, and the speaker.
- **Serial** (module 6, `$F86000`): two UARTs (COM1, COM2) and a parallel port in a TL16C552A on its own crystal,
  and a W65C22S VIA with two digital joystick ports and a user port.

### The USB card ###

**Carried from the OO-1** (its registers decided 2026-10-24, built in its emulator), with the gamepads added:

- **A USB host:** a microcontroller with a USB host stack (the OO-1's design: an RP2350 running TinyUSB). Its front
  end answers the bus within the I/O wait state, and pulls /WAIT where it needs more.
- **What it takes:** USB keyboards (cooked ASCII for simple software, raw events for games and an OS); mice, any
  number of them moving one pointer (their movements added, their buttons ORed); and game controllers, up to four,
  each read as a pad with a d-pad and twelve buttons in the layout of the SNES's controller, so a SNES mode, later,
  takes its joypads from them (the kickoff's 15).
- **The game port:** a DE-9 Apple-style joystick port. The paddles use a real 558 timer, so Apple IIe mode's readings
  stay right; the card also measures them itself, for native software. A gamepad mapped onto the paddles stays an
  option for later.
- **The speaker:** a flip-flop that changes on each access, and a small amplifier. It is the IIe's speaker in Apple
  IIe mode, and the diagnostics' U5 in native mode.
- **Its interrupt** is ID `0xB`, IRQH bit 3 (`NB_IRQ_USB`); **Pause/Break** pulls /NMI when KBCFG's bit 7 is set
  ([NMI](#nmi)), to break into the monitor.
- **DMA:** the raw event FIFO asks for DMA by the card's /DREQ while it isn't empty, served by a channel whose CARD
  software sets to `$0B`; no channel's reset value names it, so nothing is moved until one is armed.

**USB card registers** (**OO-2 (proposed, for the owner):** module `0xB`'s block, `USB` = `IO_BASE` + `$B000`,
`$F8B000`; the OO-1's offsets kept, the gamepads new at `$40-$48`).

*The keyboard.*

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00` | KEY | read | cooked: ASCII in the current layout, with key repeat; bit 7 the strobe, as on the Apple |
| `$01` | KEYCLR | read/write | any access clears the strobe; a read gives bit 7 = a key held down |
| `$02` | MODS | read | the modifiers held now, in USB HID bit order (left Ctrl, Shift, Alt, GUI, then the right ones) |
| `$03` | EVCOUNT | read | bytes waiting in the raw event FIFO (stops at 255) |
| `$04` | EVENT | read | raw events, two bytes each: the USB HID usage, then flags (bit 7 a release). The modifiers come as keys too (`$E0-$E7`) |
| `$05` | LEDS | write | bit 0 Num Lock, bit 1 Caps Lock, bit 2 Scroll Lock |
| `$06` | REPEAT | read/write | KEY's repeat: bits 0-3 the rate, bits 4-5 the delay |
| `$07` | KBCFG | read/write | bits 0-3 the layout (0 US); bit 7 Pause/Break pulls /NMI |

*The mouse.*

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$10` | MCTRL | read/write | bit 0 absolute mode |
| `$11` | MBTN | read | the buttons, bits 0-4 |
| `$12-$13` | MX | read | reading `$12` latches MX, MY and MWHEEL together. Relative mode: the signed movement since the last latch. Absolute mode: the position, so an OS's pointer goes straight into a sprite |
| `$14-$15` | MY | read | |
| `$16` | MWHEEL | read | the wheel's signed movement |
| `$17-$18` | MAXX | read/write | absolute mode's limit, 639 at reset |
| `$19-$1A` | MAXY | read/write | absolute mode's limit, 479 at reset |

*The game port and the speaker.*

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$20` | GAME | read | bits 0-3 the four paddle timers' outputs, raw; bits 4-6 buttons 0-2, 1 pressed |
| `$21` | PTRIG | write | starts the 558, as `$C070` does |
| `$22-$25` | PADDLE0-PADDLE3 | read | 0-255, measured by the card timing the 558 itself: no counting loop or calibration |
| `$26` | SPKR | read/write | any access toggles the speaker, as `$C030` does |

*Interrupts and status.*

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$30` | IEN | read/write | bit 0 a key event, bit 1 the mouse changed, bit 2 a game port button changed, bit 3 a device plugged in or out, **bit 4 a gamepad changed (new)** |
| `$31` | ISR | read; write 1 to clear | the same bits, pending; any of them, with its IEN bit, pulls /IRQ (ID `0xB`) |
| `$32` | DEVICES | read | bit 0 a keyboard, bit 1 a mouse, **bit 2 a gamepad** (reserved on the OO-1) |

*The gamepads* (**new, proposed**).

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$40-$41` | PAD0 | read | pad 0's state, 16 bits, low byte first, 1 pressed: bit 0 up, 1 down, 2 left, 3 right, 4 A, 5 B, 6 X, 7 Y, 8 L, 9 R, 10 Select, 11 Start; bits 12-15 0. Reading `$40` latches `$41` |
| `$42-$43` | PAD1 | read | pad 1's |
| `$44-$45` | PAD2 | read | pad 2's |
| `$46-$47` | PAD3 | read | pad 3's |
| `$48` | PADS | read | bit n: pad n is connected. Pads take the lowest free number as they are plugged in, and keep it until they go |
| `$7F` | ID | read | **`$B2`**: module B, revision 2, the OO-2's (the OO-1's was `$B1`) |

A pad that isn't one of these (an analogue stick, more buttons) is read by its d-pad or left stick as the four
directions and its first twelve buttons in this order; a full HID report for it is a later addition.

**Decided on the OO-1 (2026-10-24), carried,** filling in what the tables leave open:

- KEY holds one character, as on the Apple: a new one replaces it, read or not. It follows the Apple keyboard's
  conventions in native mode too: the arrows `$08`, `$15`, `$0A` and `$0B`, Delete `$7F`, Ctrl with `$40-$5F` or a
  letter giving `$00-$1F` (and with `` ` `` `{` `|` `}` `~`, as a terminal cooks them: Ctrl-`` ` `` is NUL, Ctrl-`{`
  ESC). Caps Lock acts on letters only, Shift undoes it, and it is on at power-up, as a IIe is usually left.
- REPEAT: the last character key repeats while held, after (bits 4-5 + 1) × 250 ms, every (bits 0-3 + 1) × 33 ms;
  `$10` at reset, 500 ms then 30 a second.
- The raw event FIFO holds 128 bytes (64 events); when it is full a new event is dropped whole, so pairs never split.
- A paddle's GAME bit stays high about 11 µs a count after PTRIG, in real time, as on the Apple.
- An event sets its ISR bit whether IEN has it or not; the card's interrupt is ISR AND IEN. A key's press or release
  sets the key bit even when the FIFO has no room, and so does a repeat.
- /RESET puts back what the CPU programs (LEDS, REPEAT, KBCFG, MCTRL, MAXX and MAXY, IEN, ISR) and empties the FIFO.
  The keys held, Caps Lock, the mouse's position, the pads and the game port are the host's and carry on.
- Key changes reach the card at the keyboard's USB polling interval, one each 8 ms, so a burst of keys arrives as
  separate presses.

**In Apple IIe mode** the bridge sends these IIe addresses to ID `0xB`, and the native block is out of sight:

| Address | What |
|---|---|
| `$C000-$C00F`, read | the keyboard: Apple ASCII with the strobe (writes there are the bridge's switches) |
| `$C010` | clears the strobe; bit 7 a key held |
| `$C011-$C01F`, read | bits 0-6 the keyboard latch (the bridge drives bit 7) |
| `$C030` | the speaker |
| `$C061-$C063` | buttons 0-2 in bit 7: Open Apple is left GUI or Alt, Closed Apple right GUI or Alt, wired with buttons 0 and 1 as on a IIe |
| `$C064-$C067` | the paddle timers' outputs in bit 7 |
| `$C070` | triggers the 558 |

Ctrl-Reset pulses /RESET, which keeps Apple IIe mode ([its two resets](#leaving-it-and-its-two-resets)). The
gamepads aren't seen by IIe software.

**backplane.inc** names the registers `USB` and the name: `USB`, `USB_KEY`, `USB_KEYCLR`, `USB_MODS`, `USB_EVCOUNT`,
`USB_EVENT`, `USB_LEDS`, `USB_REPEAT`, `USB_KBCFG`, `USB_MCTRL`, `USB_MBTN`, `USB_MX`, `USB_MY`, `USB_MWHEEL`,
`USB_MAXX`, `USB_MAXY`, `USB_GAME`, `USB_PTRIG`, `USB_PADDLE0`, `USB_PADDLE1`, `USB_PADDLE2`, `USB_PADDLE3`,
`USB_SPKR`, `USB_IEN`, `USB_ISR`, `USB_DEVICES`, `USB_PAD0`, `USB_PAD1`, `USB_PAD2`, `USB_PAD3`, `USB_PADS`,
`USB_ID`. The values: `USB_NMI_PAUSE` (KBCFG), `USB_RELEASE` (EVENT's flags), `USB_MOUSE_ABS` (MCTRL),
`USB_REPEAT_DEF`, `USB_MAX_DEF_X`, `USB_MAX_DEF_Y` (the reset values), `USB_IRQ_KEY`, `USB_IRQ_MOUSE`,
`USB_IRQ_GAME`, `USB_IRQ_DEVICE`, `USB_IRQ_PAD`, `USB_IRQ_ALL` (IEN, ISR), `USB_DEV_KEYBOARD`, `USB_DEV_MOUSE`,
`USB_DEV_PAD` (DEVICES), the pads' bits `USB_PAD_UP`, `USB_PAD_DOWN`, `USB_PAD_LEFT`, `USB_PAD_RIGHT`, `USB_PAD_A`,
`USB_PAD_B`, `USB_PAD_X`, `USB_PAD_Y`, `USB_PAD_L`, `USB_PAD_R`, `USB_PAD_SELECT`, `USB_PAD_START`, and `USB_ID_V2`.

### The serial card ###

**Carried from the OO-1** (decided there, the VIA and the joystick ports added 2026-10-30; built in its emulator,
`tl16c552a.h`, `serial_card.h`): module 6, "serial A/B, parallel and VIA".

- **The TL16C552A:** two 16550-class UARTs with 16-byte FIFOs and an IEEE 1284 bidirectional parallel port in one
  chip, the PC's COM1, COM2 and LPT1.
- **Its own crystal,** 1.8432 MHz, so the PC's divisors apply (1 is 115,200 baud, 12 is 9,600), whatever the CPU's
  clock: nothing of the UARTs is in step with PHI2.
- **Glue logic:** a small CPLD turns PHI2 and RWB into the chip's Intel-style /IOR and /IOW, routes its DMA, and sums
  its interrupts with the VIA's.
- **DMA:** the UARTs' TXRDY and RXRDY, and the parallel port's AUTOSTROBE, are the card's two DMA streams. The card
  asks by /DREQ for the stream DMASTREAM chooses, a channel whose CARD is `$06` serving it ([transfers](#transfers):
  a card with two streams chooses between them by a register of its own).
- **Its interrupt** is ID 6, IRQL bit 6 (`NB_IRQ_VIA`), whichever part interrupts; INTSTAT says which.
- **In Apple IIe mode** the block is out of sight and quiet. A stock IIe has no serial card; a Super Serial Card in
  slot 2 would be a later extra.

**Serial card registers** (**OO-2 (proposed, for the owner):** module 6's block, `SER` = `IO_BASE` + `$6000`,
`$F86000`; the OO-1's layout kept). The TL16C552A's own registers sit in the PC's order, so 16550 and LPT driver code
needs only its base addresses changed.

| Offset | Contents |
|---|---|
| `$00-$07` | COM1 (`COM1`): RBR/THR/DLL, IER/DLM, IIR/FCR, LCR, MCR, LSR, MSR, SCR |
| `$08-$0F` | COM2 (`COM2`): the same |
| `$10-$12` | the LPT (`LPT`): data, status, control, as at a PC's LPT base + 0-2 |
| `$20-$24` | the card's own registers (below) |
| `$40-$4F` | the VIA (`VIA`), its 16 registers in WDC's order ([below](#the-via-and-the-joystick-ports)) |
| `$7F` | ID: **`$61`**, module 6, revision 1, as the OO-1's (decided 2026-11-13, the owner, on the OO-1): nothing in the card's registers changes |

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$20` | DMASEL1 | read/write | stream 0's source: 0 none, 1 COM1 receive, 2 COM1 transmit, 3 COM2 receive, 4 COM2 transmit, 5 the LPT's output |
| `$21` | DMASEL3 | read/write | stream 1's source, the same codes |
| `$22` | INTSTAT | read | bit 0 COM1, bit 1 COM2, bit 2 the LPT, bit 3 the VIA: which part is interrupting. The enables stay in the chip's IER, the LPT's control register and the VIA's IER |
| `$23` | LPTCTL | read/write | bit 0 AUTOSTROBE: in DMA mode the card makes STROBE itself |
| `$24` | DMASTREAM | read/write | bit 0: the stream /DREQ follows, 0 DMASEL1's, 1 DMASEL3's |

- **DMA routing.** In a grant naming module 6 the CPLD selects the chosen source's data register (chip select,
  A0-A2 0, /IOR or /IOW by the direction), so the UART needs no address, as a fly-by grant requires. With FCR's bit 3
  (DMA mode 1), receive asks at the FIFO's trigger level or its time-out, and transmit while the FIFO has room; both
  suit demand mode. The classic receive is a channel in AUTO mode as a ring, the OS reading the channel's ADDR to see
  how much has come; with 24-bit ADDR the ring can be in any bank.
- **AUTOSTROBE.** The chip's parallel port has no DMA request and strobes only when software writes its control
  register. With AUTOSTROBE set, the card asks for DMA while the printer isn't BUSY, and after each grant's write
  holds the data, pulses STROBE and waits for ACK, keeping the chip's 1 µs set-up, pulse and hold.
- **Bus timing at 10.23 MHz.** The chip's /IOR and /IOW must be low at least 80 ns, longer than PHI2's 55.9 ns high
  phase, but every I/O cycle now has the bridge's built-in wait state, which stretches the cycle to 195.6 ns: the
  CPLD's strobe fits inside it with room. So, **proposed,** a single access needs no /WAIT (on the OO-1 at 8.18 MHz
  every access pulled one). The chip also wants 80 ns between strobes; the CPLD pulls /WAIT for one cycle when
  accesses come back to back (a DMA demand take, a 16-bit access, a read-modify-write), as before. In FIFO mode the
  chip wants 425 ns between reading the receive FIFO and reading IIR or LSR: the driver's to allow, and at serial
  speeds it costs nothing.
- **/RESET** reaches the chip (decided on the OO-1, 2026-11-28): IER, LCR, MCR and FCR 0, the FIFOs empty, LSR `$60`;
  the divisor latches and SCR keep their values.
- **For the bench** (the OO-1 emulator's assumptions, carried): OUT2 gates each UART's interrupt; the time-out is 4
  characters' time; turning IER's THR-empty bit on while THRE is set interrupts at once; no automatic RTS/CTS; the
  LPT's ACK interrupt latches at ACK's end and a status read clears it.
- **Under OODOS 2.x,** how the lines are driven (the OO-1's OODOS took receive by interrupt into a ring a port, with
  RTS/CTS by software) is OODOS's.

**backplane.inc** names the card `SER` and its parts: `COM1`, `COM2` and `LPT`, each a base for the chip's own
registers, `SER_DMASEL1`, `SER_DMASEL3`, `SER_INTSTAT`, `SER_LPTCTL`, `SER_DMASTREAM`, `SER_ID` with `SER_ID_V1`, and
INTSTAT's `SER_INT_COM1`, `SER_INT_COM2`, `SER_INT_LPT`, `SER_INT_VIA`. The UARTs' registers, as offsets from `COM1`
or `COM2` in the PC's order: `UART_RBR`, `UART_THR`, `UART_DLL`, `UART_IER`, `UART_DLM`, `UART_IIR`, `UART_FCR`,
`UART_LCR`, `UART_MCR`, `UART_LSR`, `UART_MSR`, `UART_SCR`, and their bits `UART_IER_DATA`, `UART_IER_THRE`,
`UART_FCR_ON`, `UART_FCR_RXRST`, `UART_FCR_TXRST`, `UART_FCR_T8`, `UART_LCR_8N1`, `UART_LCR_DLAB`, `UART_LCR_FMT`,
`UART_MCR_DTR`, `UART_MCR_RTS`, `UART_MCR_OUT2`, `UART_MCR_LOOP`, `UART_LSR_DR`, `UART_LSR_OE`, `UART_LSR_PE`,
`UART_LSR_FE`, `UART_LSR_BI`, `UART_LSR_ERR`, `UART_LSR_THRE`, `UART_MSR_CTS`, `UART_MSR_DSR`, with `UART_FIFO` (16)
and `UART_DIV19200`; the LPT's, as offsets from `LPT`: `LPT_DATA`, `LPT_STATUS`, `LPT_CTRL`, `LPT_ST_NBUSY`,
`LPT_ST_SLCT`, `LPT_ST_PE`, `LPT_ST_NERROR`, `LPT_CT_STROBE`, `LPT_CT_INIT`, `LPT_CT_SLIN`. A macro, SERSET, sets
COM1 up as the ROM leaves it (19,200 8-N-1, the FIFOs on), by long stores.

#### The VIA and the joystick ports ####

**Carried from the OO-1** (2026-10-30): a WDC W65C22S on the serial card, for timers that interrupt at any rate, two
digital joystick ports for native games, and a user port. The Apple-style game port stays on the USB card: IIe
software reads it a bit an address, and the paddles are timed by the 558; the VIA's ports are native only.

- **The part:** the W65C22S, rated to 14 MHz at 5 V, so it runs on PHI2 at 10.23 MHz; with the I/O wait state it
  needs no /WAIT. The CPLD selects it with PS0-PS3 6 and A6-A4 `100`, A0-A3 go to RS0-RS3, and its IRQB to the CPLD,
  which shows it in INTSTAT's bit 3 and pulls the card's interrupt. /RESET leaves every port line an input and every
  interrupt off; the timers' counters run on but neither interrupts until a program loads it.
- **Registers** (`VIA` = `SER` + `$40`, `$F86040`, in WDC's order): `$0` ORB/IRB, port B (joystick 2 and the user
  port); `$1` ORA/IRA, port A (joystick 1 and the user port, with handshake); `$2`-`$3` DDRB, DDRA; `$4`-`$7` timer 1's
  counter and latches (T1C-L, T1C-H, T1L-L, T1L-H); `$8`-`$9` timer 2 (T2C-L, T2C-H); `$A` SR, the shift register;
  `$B` ACR; `$C` PCR; `$D`-`$E` IFR, IER; `$F` ORA/IRA without handshake.
- **The ports:** PA0-PA4 joystick 1 (up, down, left, right, fire), PB0-PB4 joystick 2; PA5-PA7 and PB5 the user port's
  general I/O; PB6 the user port, and timer 2's pulse-counting input; PB7 the user port, and timer 1's square wave;
  CA1, CA2, CB1, CB2 the user port's handshake and shift register lines.
- **The joystick ports:** two DE-9 males in the Atari and Commodore pin-out, so the digital joysticks made for the
  2600, the C64 and the Amiga plug straight in: pin 1 up, 2 down, 3 left, 4 right, 6 fire, 8 ground, 7 +5 V (for
  autofire or LEDs, behind a polyfuse). Each switch closes to ground, so a line reads 0 when pressed; 10 kΩ pull-ups
  keep the rest at 1. Pins 5 and 9 aren't connected, and Sega pads, which need a select line, aren't supported (a USB
  gamepad is the way to those). A game reads a stick with one load and a mask: `LDA $6041` with the data bank at
  `$F8`, then `AND #$1F`.
- **The user port:** the other ten lines and the four control lines on a 2×10 header with +5 V and ground, for an
  LCD, a sensor, or anything a hobbyist builds.
- **The timers count PHI2, 10.23 MHz,** so timer 1's longest period is 6.4 ms (65,536 cycles), and a 1 ms period is a
  latch of 10,225 (the count plus two). Which timer is whose under OODOS 2.x is OODOS's; the OO-2's system tick is the
  north bridge's timebase ([the timebase](#the-timebase)), so both timers are free for programs, as timer 1 was under
  OODOS 1.x.
- **A 1.x program** that polls timer 1 at its OO-1 address, `$C344`, reaches it at `$00C344` through EMUCTL's IOVIEW,
  if OODOS 2.x turns it on ([the north bridge](#emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard)): the
  VIA is still at offset `$40` of module 6's first 128 bytes.
- **In Apple IIe mode** the VIA is out of sight with the rest of the card, its interrupts never seen, and the
  joystick ports unused.

**backplane.inc** names the VIA `VIA` and its registers `VIA_ORB`, `VIA_ORA`, `VIA_DDRB`, `VIA_DDRA`, `VIA_T1CL`,
`VIA_T1CH`, `VIA_T1LL`, `VIA_T1LH`, `VIA_T2CL`, `VIA_T2CH`, `VIA_SR`, `VIA_ACR`, `VIA_PCR`, `VIA_IFR`, `VIA_IER` and
`VIA_ORA_NH` (port A without handshake), with `VIA_ACR_T1FREE`, `VIA_IRQ_T1`, `VIA_IRQ_OTHERS` and `VIA_IER_SET`.


## The OO-AP ##

**OO-2 (decided 2026-12-02, the kickoff's 17):** the math coprocessor is the OO-AP, the microcoded floating-point
array processor designed on the OO-1 ([expansion/ooap-design.md](expansion/ooap-design.md)): scalar commands used like
an FPU, vector jobs for FFT and matrix work, GW-BASIC's MBF formats; no second FPU design. **OO-2 (decided
2026-12-02, batch 3's 1, 15 and 21):** it takes the device protocol; its scalar registers stay registers, in its first
128 bytes; its jobs go through the command ring; its vector memory becomes handles; its range in the top megabyte is
dropped; its DMA channel under OODOS is 4. **OO-2 (decided 2026-12-02, batch 2's dispositions, as corrected):** BR0-BR2
are reserved for the bridged expansion bus, so the OO-AP is a card in a slot and uses none of them. **OO-2 (proposed,
for the owner):** the rest of this section, the port's detail; the design document's OO-2 parts and the emulator
spec's host interface follow it.

What doesn't change: the datapath, the microcode and its sequencer, the number formats, the scalar commands, the job
operations and their arguments, and the game workloads. What changes is only how the host reaches the card.

### The card on the OO-2 ###

| | The OO-1's design | The OO-2's |
|---|---|---|
| Where | a slot, or the expansion bus (BR0-BR2) | **a slot**: module 5, its block at `OOAP` = `IO_BASE` + `$5000` (`$F85000`) |
| Identification | ID byte `$51` and "OAP" at `$7C-$7E` | ID byte **`$51`** at `+$7F`; DP_MAGIC, **DP_CLASS 4** (a coprocessor, `DP_CLASS_MATH`), DP_VENDOR `$4F4F`, **DP_DEVICE `$0005`** (`OOAP_DEVICE`); "OAP" dropped |
| Scalar commands | the registers at `$00-$0F` | **the same registers at the same offsets,** in the block's first 128 bytes, and a 32-byte text buffer for FTOA and ATOF |
| Vector jobs | 16-byte descriptors in a ring in vector memory, HEAD, TAIL, DONE_TAG, FAIL_TAG | **the JOB command** in the protocol's command ring; its REPLY is the job's end, with the command's tag and its status |
| Vector memory | 256 KB of slots, addressed by VADDR, VDATA and a memory range at `$E40000` | **256 KB of card memory named by handles** (DP_MEMSIZE 4), allocated by MEM_ALLOC; no address range |
| Moving data | HOSTIN and HOSTOUT jobs, VDATA | **MEM_WRITE and MEM_READ,** through DP_DATA, by DMA (channel 4 under OODOS, WIDE) or the CPU |
| Microcode | UCODE, UADDR, MAPIDX and MAPDATA, loaded from `A:` | the resident microcode is **the protocol's firmware** (two images in the card's flash); an overlay is loaded by **the UCLOAD command** |
| Interrupt | ID 5, its STATUS's bit 4 | ID 5, IRQL bit 5 (`NB_IRQ_OOAP`): DP_ISR's events, and its own registers' through DP_ISR's OWN |

### Its own registers ###

**OO-2 (proposed, for the owner):** the scalar unit keeps its OO-1 registers and offsets, at `OOAP` + `$00-$7F`; the
job ring's, the port's and the control store's registers go (their offsets read `$FF`).

| Offset | Name | Access | What |
|---|---|---|---|
| `$00` | | | reserved, reads `$FF` (the OO-1's `$41`, "A": the protocol's registers identify the card now) |
| `$01` | VER | read | the hardware's revision (high nibble), the resident microcode's (low nibble) |
| `$02` | STATUS | read | bit 7 BUSY, a scalar command runs; bit 6 DONE; bit 5 ERR; bit 4 IRQ, the scalar unit is interrupting; bit 3 JOBS, a job runs; bit 2 IDLE, no job waits; bit 1 HALTED; bit 0 UCODE, the resident microcode is up |
| `$03` | CONTROL | read/write | bit 0 RESET, a strobe: the scalar unit and the sequencer; bit 1 RUN (0 halts); bit 2 STEP, a strobe, one microcycle; bit 3 IEN, the scalar unit's DONE and ERR interrupt (through DP_ISR's OWN); bit 4 ROUND (0 MBF, 1 nearest-even); bit 5 reserved (the OO-1's load mode); bit 6 IACK, a strobe, clears IRQ; bit 7 SINGLE, round every result to 24 bits |
| `$04` | CMD | write | a scalar opcode; writing it starts the routine and sets BUSY in the same cycle |
| `$05` | REGSEL | write | the destination register (high nibble) and the source (low nibble), R0-R7 |
| `$06` | FMT | write | the format of OPBUF's transfers |
| `$07` | ERRCODE | read | bit 0 OVF, 1 UNF, 2 DZ, 3 OPERR, 4 a bad opcode, 6 no microcode, 7 INEXACT (an MBF64 load lost bits); cleared by the next CMD or RESET |
| `$08-$0F` | OPBUF | read/write | the 8-byte operand and result buffer |
| `$1A-$1B` | UPC | read | the microaddress now, 13 bits (debug) |
| `$1C-$1D` | UBRK | read/write | a microcode breakpoint, 13 bits, bit 15 enabling it; a hit halts the card |
| `$40-$5F` | TEXT | read/write | 32 bytes: FTOA's ASCII result, NUL-terminated, and ATOF's input |
| `$7F` | ID | read | **`$51`**: module 5, revision 1 |

**A scalar command** is the OO-1's FPU-style flow, unchanged: OPBUF and REGSEL, then CMD, then STATUS's BUSY polled
(or DONE's interrupt), then OPBUF read. About 22 bus accesses an operation, each with the I/O wait state: about
110 cycles, 11 µs, for `R1 = A + B` (fewer with 16-bit stores into OPBUF), which is why the scalar unit stays registers and never queues behind a job.
FTOA and ATOF, which the OO-1 pointed at vector memory by VADDR, use TEXT; a job's FTOA and ATOF (`$70`, `$71`) still
take vector memory.

### Jobs: the JOB command ###

**OO-2 (proposed, for the owner):** one class command, **JOB** (`$20`), whose arguments are the OO-1's descriptor with
its slot indices made handles and offsets. The job operations keep their numbers (`$01-$82`), so the microcode's
mapping is unchanged; HOSTIN and HOSTOUT (`$F0`, `$F1`) go.

| Bytes | Field | What |
|---|---|---|
| +0 | OP | the job operation, as the OO-1's table (VADD `$10`, SAXPY `$15`, MATMUL `$50`, FFTPASS `$60`, RAYCAST `$80`…) |
| +1 | FLAGS | bit 1 accumulate into the scalar register; bit 2 complex (re, im pairs); bit 4 packed 4-byte elements; the rest 0 (the OO-1's bit 0, an interrupt when done, is the REPLY now; bit 3, stop the queue, is gone: a host that wants to stop sends no more) |
| +2-3 | COUNT | elements, 1-65,535 |
| +4-5 | A | A's handle (0: none) |
| +6-7 | AOFF | A's first element, a slot (8 bytes) into the handle |
| +8-9 | B | B's handle |
| +10-11 | BOFF | its first element |
| +12-13 | D | the result's handle |
| +14-15 | DOFF | its first element |
| +16-18 | STRA, STRB, STRD | the signed strides, in slots (0 repeats one element) |
| +19 | SCALAR | the scalar register used, R0-R7 |
| +20 | PARAM | the operation's own: formats, a degree, an FFT pass, a matrix's size |
| +21-23 | | reserved, 0 |

- **LEN 24.** The card checks each operand's run (its first slot, COUNT, its stride) against its handle's size before
  it starts: past the end is `E_RANGE`, and nothing is written.
- **The REPLY** comes when the job has finished, in the ring's order, with the command's tag: status 0, or a class
  error (below), its results +0-1 the elements done. With QUIET, only a failure replies. So DONE_TAG and FAIL_TAG go:
  the tag is the protocol's.
- **Order:** jobs run one after another in the ring's order, as the OO-1's queue ran them; FENCE needs nothing more.
  A scalar command doesn't wait for jobs and jobs don't wait for it, as on the OO-1, since they share only R0-R7: a
  job that uses a scalar register, and a scalar command that uses the same, are the host's to order.
- **An error** ends that job and replies with its status, and the card goes on with the next command: the protocol
  stops the ring only for a malformed one. The OO-1's stop-on-error (TAIL left on the failing job) was the job ring's,
  and goes with it.

**Its class's numbers** (**proposed**): commands `$20` JOB and `$30` UCLOAD; errors `$40` OVF, `$41` UNF, `$42` DZ,
`$43` OPERR, `$44` BADJOB (an operation the card doesn't know, or bad arguments for it), `$45` NOUCODE (the operation's
routine isn't in the control store); feature bits in DP_FEATURES's byte 2: bit 0 JOBS (JOB works), bit 1 OVERLAYS
(UCLOAD works), bit 2 DOUBLE (reserved: full double precision, the design's open question).

### Vector memory as handles ###

- **256 KB of card memory,** DP_MEMSIZE 4, 32,768 slots of 8 bytes, as the OO-1's; the card's allocation unit is one
  slot, so a handle's size is rounded up to 8 bytes. Nothing of it is the card's own any more (the job ring and the
  text buffers left it), so MEM_INFO's free bytes are all of it.
- **MEM_ALLOC** names a handle for an array, MEM_FREE frees it, FREEALL frees all; a handle holds up to 32,768 slots,
  so AOFF, BOFF and DOFF fit in 16 bits.
- **MEM_WRITE and MEM_READ** move a host buffer in and out through DP_DATA, by DMA on the channel OODOS gives the card
  (4, CARD `$15` with WIDE: a word a cycle, about 20 MB/s) or by the CPU through DP_DATA. MEM_COPY and MEM_FILL work
  inside vector memory, and CHECKSUM checks what came. The OO-1's HOSTIN and HOSTOUT were jobs that moved data; here
  the moves are the protocol's, and the job ring and the transfers keep their order in the one command ring.
- **No aperture** (DP_FEATURES's APERTURE clear): vector memory is reached only by the protocol. The OO-1's range at
  `$E40000-$E7FFFF` is dropped: the OO-2's top megabyte has no room kept for it, and handles make it unneeded.

### Microcode ###

- **The resident microcode** (the OO-1's bank 0, `AP.MC`'s first part) and the card's own logic are **the protocol's
  firmware:** two images in the card's flash, the `OOFW` header with DP_DEVICE `$0005`, updated by FW_BEGIN and
  FW_COMMIT, booted on trial with fallback ([firmware](#firmware)). So the card starts with its microcode, and nothing
  loads it from a disk.
- **An overlay** (a game's, `WOLF.MC`, `DOOM.MC`, or a later library's) is loaded by **UCLOAD** (`$30`): +0 the
  overlay's bank in the control store (1-3; 0, the resident bank, is refused with `E_PARAM`), +1-3 reserved, +4-7 the
  image's length. It opens a transfer to the card like MEM_WRITE; the image carries its control-store words and its
  mapping RAM's entries, and the XFERDONE says whether it was taken (`E_DATA` if its check fails). The OO-1's UCODE,
  UADDR, MAPIDX and MAPDATA registers go.

### What else ###

- **Interrupts:** the card pulls /IRQ, ID 5, while DP_ISR AND DP_IEN isn't 0 (events, a transfer done) or its scalar
  unit interrupts with CONTROL's IEN (DP_ISR's OWN). Under the fixed priority, lowest ID first, it comes before
  every other card.
- **Wait states:** its registers, DP_DATA and the rings answer within the I/O wait state; the card pulls /WAIT only
  where its front end must (a ring's memory shared with the card's processor).
- **Apple IIe mode:** idle and out of sight, as every protocol card ([reset and Apple IIe mode](#reset-and-apple-iie-mode)).
- **The discrete build** (bit-slice, 1970s parts) needs more current and board space than a slot gives; it reached
  its own chassis by the expansion bus on the OO-1. On the OO-2 its control board is the slot card, and the arithmetic
  and memory boards ride its private ribbon, with their own supply: nothing of it uses the backplane's BR0-BR2
  ([batch 5's open points](#batch-5s-open-points)).

**backplane.inc** names the card `OOAP` and its registers `OOAP_VER`, `OOAP_STATUS`, `OOAP_CONTROL`, `OOAP_CMD`,
`OOAP_REGSEL`, `OOAP_FMT`, `OOAP_ERRCODE`, `OOAP_OPBUF`, `OOAP_UPC`, `OOAP_UBRK`, `OOAP_TEXT` (`OOAP_TEXT_SIZE`
bytes) and `OOAP_ID`, with `OOAP_ID_V1`; its protocol values `OOAP_DEVICE`, `OOAP_MEMSIZE` and `OOAP_SLOT` (a slot's
bytes); STATUS's bits `OOAP_ST_BUSY`, `OOAP_ST_DONE`, `OOAP_ST_ERR`, `OOAP_ST_IRQ`, `OOAP_ST_JOBS`, `OOAP_ST_IDLE`,
`OOAP_ST_HALTED`, `OOAP_ST_UCODE`; CONTROL's `OOAP_CT_RESET`, `OOAP_CT_RUN`, `OOAP_CT_STEP`, `OOAP_CT_IEN`,
`OOAP_CT_ROUND`, `OOAP_CT_IACK`, `OOAP_CT_SINGLE`; the class's commands `OOAP_JOB` and `OOAP_UCLOAD`; JOB's
arguments `OOAP_J_OP`, `OOAP_J_FLAGS`, `OOAP_J_COUNT`, `OOAP_J_A`, `OOAP_J_AOFF`, `OOAP_J_B`, `OOAP_J_BOFF`,
`OOAP_J_D`, `OOAP_J_DOFF`, `OOAP_J_STRA`, `OOAP_J_STRB`, `OOAP_J_STRD`, `OOAP_J_SCALAR`, `OOAP_J_PARAM`, its length
`OOAP_J_LEN`, and FLAGS's `OOAP_JF_ACC`, `OOAP_JF_COMPLEX`, `OOAP_JF_PACKED`; the class's errors `OOAP_E_OVF`,
`OOAP_E_UNF`, `OOAP_E_DZ`, `OOAP_E_OPERR`, `OOAP_E_BADJOB`, `OOAP_E_NOUCODE`; its feature bits `OOAP_F_JOBS`,
`OOAP_F_OVERLAYS`, `OOAP_F_DOUBLE`; and the interrupt poll's `NB_IRQ_OOAP`.

## Ethernet ##

**A placeholder. OO-2 (decided 2026-12-02, the kickoff's 18 and batch 3's 1 and 21):** Ethernet with IPv4 is a card
with its own network stack, so the 65C816 never runs TCP; it takes the device protocol, **DP_CLASS 3** (a network
device, `DP_CLASS_NET`), with socket-like commands, received data and connections as events, and its buffers in card
memory. **Its module ID** (one of the free `0x0-0x4`), **its DMA channel** and its DP_DEVICE are chosen with the card.
It comes after the OO-2 boots, and nothing else of it is designed here.

What the kickoff lists for it, for its own design: the card itself (a microcontroller with a hardware TCP/IP chip, or
running a software stack); on top, Telnet and FTP, each as client and server; an NFS client mounted as an OODOS drive
(OODOS 2.x's drive layer); DHCP with BOOTP, and TFTP for booting from the network in the ROM's plan. In the emulator,
native builds use the host's sockets; a browser can't open raw sockets, so the web page needs a WebSocket proxy.


## Backplane Signals ##

**OO-2 (decided 2026-12-02): the OO-1's new bus, as it is** (the kickoff's 5): the 98-contact card edge, 5 V only,
24 address lines, a 16-bit data bus, memory chosen by its address, DMA by module ID, one backplane of 8 slots, and
/WAIT for slow cards, with **the wait-state budget recomputed for 10.23 MHz**; **nothing on the backplane for two
CPUs,** which are on one CPU card (the kickoff's 19, corrected 2026-12-02, the owner: one card, not two); **I/O at `$F80000`, 16 module IDs of 4 KB** (batch 1's 1); **a bus line that
sends DMA to the RAM under the top megabyte** (batch 1's 9, which left the line to this batch). **OO-2 (decided 2026-12-02,
batch 2's dispositions):** which line is which, the cycles' details at 10.23 MHz, and the uses of the spare and reserved
contacts.

The pin-out draft is [modules.md](modules.md)'s; its positions stay the owner's. The OO-1's 62-pin bus and its
assignment, and the steps B1-B7 that built the new bus in the OO-1's emulator, are the OO-1's history: oo-1 v1.0.1
keeps them ([its design.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#backplane-signals)).

<a id="the-physical-map-on-the-new-bus"></a>

### The new bus: memory by address, DMA by module ID, one backplane ###

**OO-2 (decided 2026-12-02, carried).**

- **Memory by address.** The RAM card and the video card's aperture decode their own ranges from A0-A23 and answer
  only while **/MEM** is low. The flash is on the CPU card and never answers the backplane
  ([module decode](#module-decode)).
- **Registers by module ID.** A card with registers answers when PS0-PS3 is its ID with /MEM, /DMA and /IACK high,
  at A0-A11 in its 4 KB block.
- **DMA by module ID.** A card asks by **/DREQ** (one open-drain line); the controller polls (/DMA and /IACK low,
  each requester on D(ID)), then grants a channel by putting its module on PS0-PS3 with **/DMA** low; the card moves
  its data register, fly-by, while the memory answers the address ([DMA](#dma)).
- **One backplane, 8 slots,** any card in any slot: memory is one card selected by address, and DMA is on the CPU
  card.

#### The lines ####

**OO-2 (decided 2026-12-02, carried), with batch 2's changes marked (decided 2026-12-02 too).** Dir is seen from the CPU card, as in
modules.md.

| Line | Dir | What it does |
|---|---|---|
| A0-A23 | out (master) | the address. In native mode the CPU's own, its bank byte from the latch; in Apple IIe mode A16-A23 from the IIe's switches |
| D0-D15 | in/out | data: the byte lane D0-D7, the odd byte of a word D8-D15; weak pull-ups on all 16; both polls answer on D(ID) |
| PS0-PS3 | out (master) | the module ID: the card of an I/O cycle (A12-A15), `0xD` on the CPU's memory cycles, `0x8` on DMA's own, the card's in a grant, `0xE` while the Console card or the bus spy holds the bus, `0xF` when idle |
| /MEM | out (master) | a memory cycle |
| RWB, /OE | out (master) | read or write; the read strobe |
| /WORD | out (master) | a word cycle (both lanes, an even address) |
| PHI2 | out | the CPU's clock, 10.23 MHz in native mode, 4:3 high to low |
| OSC | out | 14.31818 MHz, in every mode |
| /IRQ, /NMI | in | interrupts, open drain ([Interrupts](#interrupts)) |
| /IACK | out | the interrupt poll; with /DMA, the DMA request poll |
| /DMA, /DREQ, TC | out, in, out | DMA's grant and poll, the cards' request, terminal count |
| RDY | in/out | stops the CPU: the DMA controller's and the Console card's only |
| BE | in/out | floats the CPU's address, data and RWB, so another master can drive |
| /WAIT | in | a slow card's wait states ([below](#wait-states-and-the-read-budget)) |
| /RESET, /BOOTSEL | in/out, in | reset; the bus spy's boot from RAM |
| AMODE | out | Apple IIe mode is active |
| SYNC | out | **batch 2:** an opcode fetch, VDA and VPA both high ([below](#vda-and-vpa-on-the-bus)) |
| VPB | out | a vector fetch |
| **/TOPRAM** | out (master) | **batch 2, on spare RSV0:** this memory cycle is for the RAM under the top megabyte ([below](#the-ram-under-the-top-megabyte-topram)) |

<a id="taking-and-giving-back-the-bus"></a>

#### The cycles ####

**OO-2 (decided 2026-12-02: carried, and batch 2's).** The master holding the bus drives /MEM, PS0-PS3,
A0-A23, RWB, /OE, /WORD and /TOPRAM: normally the CPU card (the north bridge, or the DMA controller beside it); the
Console card or the bus spy once it has taken the bus with BE. In a BE handover the backplane's pull-ups hold /MEM,
/DMA, /IACK, /WORD, /OE and /TOPRAM high, PS0-PS3 at `0xF` and RWB high, so the cycle selects nothing; a master taking
the bus enables its drivers in the cycle it pulls BE (with /MEM and /OE high, RWB a read, PS0-PS3 `0xE`) and drives
everything inactive for one cycle before it lets BE go, as on the OO-1.

| Cycle | /MEM | /DMA, /IACK | /TOPRAM | PS0-PS3 | Who answers |
|---|---|---|---|---|---|
| CPU: RAM, `$000000-$EFFFFF` | low | high, high | high | `0xD` | the RAM card |
| CPU: the aperture, `$F00000-$F7FFFF` | low | high, high | high | `0xD` | the video card, by address |
| CPU: I/O, `$F80000-$F8FFFF` | high | high, high | high | A12-A15 | the card with that ID, at A0-A11; nobody for `0x8`, `0xD` (the CPU card's own) and `0xF` |
| CPU: the flash, `$FC0000-$FFFFFF`; the reserved `$F90000-$FBFFFF`; an internal cycle | high | high, high | high | `0xF` | nobody: an idle cycle |
| The interrupt poll (IRQL, IRQH, IRQWHO, the IRQ vector fetch) | high | high, low | high | `0xD` | each interrupting card pulls D(ID) |
| DMA: the takeover (RDY, then BE) | high | high, high | high | `0x8` | nobody |
| DMA: the request poll | high | low, low | high | `0x8` | each requesting card pulls D(ID) |
| DMA: a fly-by grant | low (high for a flash source) | low, high | low for the top megabyte's RAM | the channel's module | the memory by address, and the named card's data register |
| DMA: memory to memory, each side | low (high for a flash read) | high, high | low for the top megabyte's RAM | `0x8` | the memory by address |
| The Console card, the bus spy | low (it drives it) | high, high | as it chooses | `0xE` | the memory by address; or, with /MEM high and PS0-PS3 from A12-A15, a card's registers |
| Apple IIe mode: its memory | low | high, high | high | `0xD` | the RAM card, A16-A23 from the switches (A20-A23 0) |
| Apple IIe mode: `$C000-$C0FF`, a slot's ROM | high | high, high | high | the answering card's | that card; `0xD` for the bridge's own switches |

The video card's Apple II snoop watches the memory writes to banks `$00` and `$01` with A20-A23 0 and /TOPRAM high,
and the display switches' I/O cycles, as on the OO-1.

**Byte and word cycles (carried).** A byte cycle carries its byte on D0-D7 whatever A0 is; a 16-bit memory steers its
odd byte to D0-D7 when A0 is 1. A word cycle carries the even byte on D0-D7 and the odd on D8-D15, at an even
address, and /WORD is low. The CPU's cycles are byte cycles; DMA with WIDE makes word cycles.

#### VDA and VPA on the bus ####

**OO-2 (decided 2026-12-02, batch 1):** the north bridge makes no bus cycle and inserts no wait state on a cycle
with VDA and VPA both 0 ([CPU and clocks](#vda-and-vpa-no-waits-on-idle-cycles)). **OO-2 (decided 2026-12-02, batch 2's
dispositions):** what the backplane sees.

- **An internal cycle is an idle cycle** on the backplane: /MEM and /OE high, RWB a read, PS0-PS3 `0xF`. Nothing
  answers, no strobe is made, and a register with a read side effect is never touched by one (on the OO-1 the
  65C02's dummy reads reached the bus).
- **SYNC carries VDA AND VPA,** an opcode fetch, on the OO-1's SYNC contact: what the Console card's single step and
  the bus spy's trace need. VDA and VPA themselves don't go on the backplane: the other two cases (an operand's
  address, a data address) are both ordinary memory or I/O cycles, and nothing on a card tells them apart. A trace
  that wants them takes them from the CPU card.
- **VPB** stays on the backplane, for the trace and the Console card.

<a id="the-ram-under-the-top-megabyte-topram"></a>

#### The RAM under the top megabyte: /TOPRAM ####

**OO-2 (decided 2026-12-02, batch 1's 9):** a bit in a DMA channel's registers sends its top-megabyte addresses to
the RAM; this batch chooses the line. **OO-2 (decided 2026-12-02, batch 2's dispositions): /TOPRAM, a line of its own, on the draft
pin-out's spare RSV0.**

- **The RAM card** answers a /MEM-low cycle when its address is below `TOPMB`, or when /TOPRAM is low, whatever
  the address. So with /TOPRAM low it is the whole 16 MB.
- **The video card's aperture** answers `$F00000-$F7FFFF` only with /TOPRAM high.
- **The flash and the I/O** never answer a /MEM-low cycle from the backplane, so they need nothing.
- **Who drives it:** the DMA controller, low in a memory cycle of a channel whose ASPACE or DSPACE has the RAM bit,
  when that side's address is in the top megabyte ([DMA](#dma)); the Console card and the bus spy, as they choose,
  so they can examine that RAM too. The CPU never does. It is pulled up on the backplane.

**Considered and not taken:**

- **Sending the aperture's cycles as I/O-style cycles** (/MEM high, PS0-PS3 `0x9`), so that every /MEM-low cycle in
  the top megabyte would be the RAM's, with no new line. It frees the contact, but a fly-by between a card and the
  aperture becomes impossible (PS0-PS3 carry the requesting card's ID in a grant), and the aperture would stop being
  "memory by address".
- **Answering the hidden RAM only to DMA's own ID** (`0x8` on PS0-PS3): no new line either, but a fly-by grant carries
  the card's ID, so a card could never transfer straight to that RAM, only by a copy.

<a id="one-backplane-the-slots-and-the-reserved-pins"></a>

### One backplane: the slots and the reserved pins ###

**OO-2 (decided 2026-12-02, carried):** one backplane of 8 slots, passive; memory is one card, by address; the CPU
card carries the CPU, the north bridge, the clock, the DS3231, the random source's chip, the DMA controller and the
flash; the module IDs (16, `0xF` never a card's) bound the cards with registers, not the slots. **OO-2 (decided 2026-12-02,
batch 2's dispositions):** the contacts below.

**The module IDs:**

| ID | Card | Where |
|---|---|---|
| `0x0`-`0x4` | free | |
| `0x5` | the OO-AP (proposed on the OO-1, 2026-11-27; the kickoff's 17 makes it the math coprocessor) | a slot |
| `0x6` | serial: COM1, COM2, the LPT, the VIA | a slot |
| `0x7` | mass storage (SD) | a slot |
| `0x8` | the DMA controller | the CPU card |
| `0x9` | video | a slot |
| `0xA` | sound | a slot |
| `0xB` | USB, the game port and speaker | a slot |
| `0xC` | Disk II | a slot |
| `0xD` | the north bridge | the CPU card |
| `0xE` | the Console card (the front panel) | a slot |
| `0xF` | never a card's: the idle bus's | |
| none | the RAM card, 16 MB, by address; the bus spy, a master with no registers | slots |

Ethernet (the kickoff's 18), when it comes, takes a free ID. Which cards share a board or which slot holds what is
the owner's board design, as on the OO-1.

**The spare and reserved contacts.** The OO-1's draft left two spares (RSV0, RSV1) and three reserved contacts
(BR0-BR2) for a bridged expansion bus. The OO-2 needs one line more:

| Contact | The OO-1's draft | **The OO-2 (decided 2026-12-02, batch 2's 4; 5 corrected the same day)** |
|---|---|---|
| RSV0 | spare | **/TOPRAM** (above) |
| RSV1 | spare | spare |
| BR0-BR2 | reserved, a bridged expansion bus | reserved, a bridged expansion bus, as on the OO-1 |

- **Two CPUs need no contacts** (the kickoff's 19, corrected 2026-12-02, the owner: one card, not two). A dual-CPU
  CPU card replaces the single one and keeps everything between the two CPUs on itself: the arbitration between
  them, the memory lock (its arbiter grants the bus to no other master, the Console card or the bus spy, while
  either CPU holds MLB low), the per-CPU interrupt routing, and the mailboxes and locks at the north bridge's
  `$40-$4F`. Batch 2's /ML on RSV1 and /BREQ2 and /BGNT2 on BR0 and BR1 were a misreading of a second card, and are
  undone.
- **The bridged expansion bus** keeps its three reserved contacts, as on the OO-1, where it was possible, not
  designed, with the OO-AP its likely only device; the OO-2 makes the OO-AP a card (the kickoff's 17).
- **The Console card and the bus spy** stay bus masters by BE and RDY, as on the OO-1: they halt the CPU and drive
  single cycles.
- **The counts:** 68 lines (BR0-BR2 among them, still reserved), 6 +5V, 23 GND and one spare (RSV1) fill the 98
  contacts; the ground rule (at most four lines between grounds) holds, since the draft already counted the spares as
  lines.

<a id="the-ram-card-33-v-sram"></a>

### The RAM card ###

**OO-2 (decided 2026-12-02): 16 MB of 8 ns SRAM** (the kickoff's 2 and 3), the 3.3 V card the OO-1 laid out, behind
5 V-tolerant decode and translators ([clock-8mhz.md](clock-8mhz.md#the-ram-card-33-v-sram)); **check the 2M × 16
grades, else eight 1M × 16** (batch 1's 14). **OO-2 (decided 2026-12-02, batch 2's dispositions): eight 1M × 16 parts.**

- **The check (2026-12-02).** The 2M × 16 asynchronous SRAMs found (ISSI's IS61WV204816 family, the 3.3 V BLL and
  the 1.8 V ALL) come at 10 ns and 12 ns; no 8 ns grade was found. The 1M × 16 family (ISSI's IS61WV102416, its
  FBLL version) has an 8 ns grade, as the OO-1 chose. Sources: the IS61/64WV204816ALL/BLL datasheet; the
  IS61WV102416FBLL-8TLI listing. A part found later at 8 ns, 2M × 16, would halve the count; nothing else changes.
- **Eight parts of 2 MB,** one chosen by A21-A23: one is active in any cycle and seven are in standby, so the card's
  supply current is about one part's.
- **The decode:** the card answers a /MEM-low cycle when A20-A23 aren't all 1, or when /TOPRAM is low. Within a part,
  A1-A20 are its word address and A0 with /WORD choose the lanes (both, or the even or odd byte, steered to D0-D7).
- **No wait states:** about 6 ns to spare at 10.23 MHz by the estimate ([below](#wait-states-and-the-read-budget)),
  the bench to confirm.

### Wait states and the read budget ###

**OO-2 (decided 2026-12-02):** /WAIT, open drain, pulled up on the backplane, is how any card asks for wait states;
the north bridge turns it into RDY for the CPU and the DMA controller stretches its grant by it; RDY stays the DMA
controller's and the Console card's; 8 ns SRAM with no wait states, one wait state on every I/O cycle and on the ROM
(the kickoff's 2, batch 1's 13). **OO-2 (decided 2026-12-02, batch 2's dispositions):** the per-module wait registers dropped, the
aperture's read wait state, and /WAIT's timing below.

**The budget at 10.23 MHz,** a cycle 97.8 ns, PHI2 low 41.9 ns then high 55.9 ns, with the OO-1's assumed delays
(tADS 30 ns, the bank byte's latch 9 ns, the north bridge 10 ns, a transceiver 5 ns, a card's decode 5-10 ns):

| Cycle | Built in | More by /WAIT | Why |
|---|---|---|---|
| RAM | 0 | no | 8 ns SRAM: about 6 ns to spare ([clock-8mhz.md](clock-8mhz.md#the-read-budget-at-1023-mhz)) |
| I/O: every card's registers, the bridge's and DMA's own, the interrupt poll | **1** | yes | a CPLD's register read is about 6 ns short in one cycle; with one wait state about 92 ns to spare |
| The ROM (the CPU's) | **1** | no | 55 ns flash: about 39 ns fits in one cycle |
| The aperture: a read | **1** | yes, a cache miss | below |
| The aperture: a write | 0 | yes, the card's write FIFO full | the card holds /WAIT low while its FIFO is full, a level known before the cycle |
| An internal cycle (VDA and VPA 0), the reserved range | none | no | no bus cycle |
| DMA: a fly-by, memory to memory, the polls | 0 | yes | the controller drives the address early, not through the latch |
| DMA: a flash read | 1 | no | as the CPU's |

- **The per-module wait registers go** (the OO-1's WAIT0-WAIT3, storage only since its B2): every card that needs more
  pulls /WAIT, and the I/O wait state is fixed. *Considered:* keeping them, for a card too slow to pull /WAIT in
  time; every card the kickoff carries has a CPLD or a microcontroller in front of it that can.
- **When /WAIT is sampled.** The north bridge samples /WAIT on the master clock, two master ticks (28 ns) before the
  PHI2 fall that would end the cycle, and holds RDY low for another cycle if it is low. On a cycle with no built-in
  wait state that is 69.9 ns into the cycle; with one, 167.7 ns into the two.
- **When a card must pull it.** The CPU's address reaches a card about 54 ns into the cycle (tADS, the latch, the
  bridge, a transceiver) and its decode takes 5-10 ns, so a card has about **100 ns** to decide on a cycle with one
  built-in wait state, but only about **6 ns** on one without. So only a cycle with a built-in wait state can be
  stretched by a decision taken on its address; a card that might stretch a zero-wait cycle must hold /WAIT low
  before the cycle, as a level (the aperture's write FIFO). DMA's cycles carry the address about 15 ns in, which
  leaves a card about 45 ns.
- **Letting go.** With about 470 Ω and 80 pF the line rises in about 26 ns ([the backplane at 10.23
  MHz](clock-8mhz.md#the-backplane-at-818-mhz)), so a card lets /WAIT go at least 30 ns before the sample point of
  the last cycle it wants stretched.
- **The aperture's reads (decided 2026-12-02, batch 2's 13, changing batch 1's rule):** batch 1 carried the OO-1's rule that the aperture answers a cache hit
  with no wait states and pulls /WAIT on a miss. At 10.23 MHz a miss can't be signalled in time on a zero-wait cycle
  (by the estimate the card knows about 75 ns in, against the 70 ns sample point). So the bridge inserts one wait
  state on every aperture read, a hit answered within it and a miss stretched by /WAIT, as the kickoff's own table
  for 13b has it ("writes buffered, reads with wait states"); writes stay at none. **Proposed, for batch 4:** the video
  card's batch may win the zero-wait read back with a faster tag check, measured on its RTL.
- **The CPU's RDY pin.** The W65C816S drives RDY low itself while it waits after WAI. The CPU card keeps the CPU's
  pin apart from the backplane's RDY (an open-drain buffer each way), so a WAI never reads as a master's halt and the
  CPU's pin is never driven against.


## Front Panel ##

**OO-2 (decided 2026-12-02, the kickoff's 7 and batch 3's 1):** the Console card is carried, a register card: a
PDP-11-style front panel on its own card, module `0xE`, with a switch register and live lights, which works without
the bus spy. **OO-2 (decided 2026-12-02, batch 2's dispositions):** it is a bus master by RDY and BE, and may drive
/TOPRAM ([the cycles](#the-cycles)); on a dual-CPU card the CPU card's arbiter grants it the bus only outside a CPU's
lock (the kickoff's 19). **OO-2 (proposed, for the owner):** the rest: 24 address switches and lights, the registers'
widths, and how the CPU card grants the bus. This supersedes the switch list in [console.md](console.md).

**The controls,** after the PDP-11/70:

- **The switch register: 24 switches** (the OO-1's had 20, for its 20-bit physical address). LOAD ADRS takes all 24 as
  a physical address; DEP takes the low 8 as data.
- **LOAD ADRS, EXAM, DEP.** Repeated EXAM or DEP presses advance the address, to step through memory.
- **HALT/ENABLE, CONT,** and **START**: the hard reset, through the north bridge as the reset button is, so it clears
  Apple IIe mode.
- **S INST / S BUS CYCLE:** whether CONT, while halted, runs one instruction or one bus cycle.
- **The keyswitch, OFF / RUN / LOCK** (decided on the OO-1): OFF is the power off; RUN is normal; LOCK does what
  CTRL's bit 2 does, so the panel's keys and switches are ignored.
- **CONT after a halt** (decided on the OO-1): CONT clears a breakpoint's halt and CTRL's HALT. With the HALT switch at
  ENABLE the CPU runs on; at HALT, CONT runs one step and stays halted. STATUS's HIT stays set until a 1 is written
  to it, so software or the bus spy can see that a breakpoint fired.

**The lights:**

- **A0-A23:** the 24-bit physical address on the backplane, after the north bridge. It doesn't always match the CPU's
  address (Apple IIe mode's banks, a DMA grant's).
- **D0-D7:** the byte lane (decided on the OO-1: 8 lights). A word cycle's odd byte, on D8-D15, isn't shown: the CPU's
  cycles are byte cycles, and only DMA's WIDE grants carry words.
- **Status:** Power, Run, Halt, SYNC (an opcode fetch: VDA and VPA), RWB, VPB, RDY (a wait), BE (another master),
  IRQ, AMODE, and **TOPRAM** (new: the cycle is for the RAM under the top megabyte).

**How the card works:**

- **A small CPLD** does everything that must be exact to the cycle.
- **Halt and step by RDY.** The W65C816S stops in any cycle while RDY is low, writes included, so a single bus-cycle
  step comes free; releasing RDY until SYNC is high again is a single instruction. What the lights show at each step
  lines up with the emulator's bus trace. An internal cycle (VDA and VPA 0) is an idle cycle on the backplane
  ([VDA and VPA on the bus](#vda-and-vpa-on-the-bus)), so a bus-cycle step over one shows the idle bus.
- **EXAM and DEP** take the bus and make one cycle at a 24-bit physical address, then the idle cycle before the bus is
  given back ([the cycles](#the-cycles)):
  - below `$F00000`, a memory cycle with /MEM low: the RAM card answers;
  - with CTRL's **TOPRAM** set (new), /TOPRAM low too, so `$F00000-$FFFFFF` is the RAM under the top megabyte, which
    the CPU never sees;
  - in `$F00000-$F7FFFF` without TOPRAM, the video card's aperture;
  - in `$F80000-$F8FFFF`, an I/O cycle, /MEM high and PS0-PS3 from A12-A15, so the panel reads and writes a card's
    registers (an EXAM of a register with a read side effect has the effect: the OO-1's panel couldn't reach I/O at
    all, the OO-1's open question 1);
  - the flash and the bridge's and the DMA controller's own registers are the CPU card's and answer no backplane
    cycle, so EXAM there reads `$FF`.
- **EXAM and DEP work only while halted,** as on the PDP-11.
- **Live lights.** The CPLD latches the address, the data and the status on every bus cycle, so the lights glow with
  real bus activity and freeze when halted.
- **Wiring.** Shift-register chains, or LED drivers, keep the card to the panel down to one ribbon cable.
- **In Apple IIe mode** the registers are out of the CPU's sight, but the panel still works: halting, stepping, EXAM,
  DEP and the lights are hardware, so IIe software can be single-stepped.
- **The bus spy** can plug into a small SPI header on the card that shows the same registers, so it can halt, step
  and read the latched cycle even when the bus is hung, and mirror the panel over Wi-Fi ([the bus spy](#the-bus-spy)).

### Taking the bus: the CPU card's grant ###

**OO-2 (proposed, for the owner).** On the OO-1 the Console card and the bus spy took the bus themselves, by RDY and
then BE. On the OO-2 two things make the CPU card the arbiter: a DMA take under way must end before another master
drives, and a dual-CPU card (the kickoff's 19) must never give the bus away inside a CPU's lock (MLB), which never
leaves the CPU card. So:

- **The request:** the Console card or the bus spy pulls **RDY** low, as now. The CPU card already keeps the CPU's own
  RDY pin apart from the backplane's ([wait states](#wait-states-and-the-read-budget)), so it can hold the request
  until the moment is right.
- **The grant:** the CPU card's arbiter, beside the DMA controller, stops the CPU at a cycle boundary when no DMA take
  is under way (and, on a dual-CPU card, no CPU holds MLB), then pulls a new line, **/XGNT, on the spare RSV1,** low.
  Only then does the master pull BE and drive, with its first cycle PS0-PS3 `0xE`, as now. While /XGNT is low the DMA
  controller starts no take.
- **The release:** the master drives its idle cycle, lets BE go, then RDY; the arbiter lets /XGNT go.
- **Halting without the bus** (HALT, a step, a breakpoint's halt) is RDY alone, as now; the arbiter passes it on at
  the same boundary.
- **One external master at a time:** both ask by RDY, so the arbiter can't tell them apart. With a Console card
  fitted, the bus spy reaches the bus through the Console card's SPI header (its EXAM and DEP), and takes it itself
  only while it holds /RESET (its boot override, [Boot](#boot)), when the Console card has nothing to do.
- *Considered:* keeping the OO-1's way (no grant). It works with one CPU and no DMA take under way, but a master
  pulling BE in the middle of a take, or of a dual-CPU card's lock, breaks it; and a later dual-CPU card would need
  the line anyway.

### Console registers ###

**OO-2 (proposed, for the owner):** module `0xE`'s block, `CONSOLE` = `IO_BASE` + `$E000` (`$F8E000`); the OO-1's
offsets kept, the addresses 24 bits wide.

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00-$02` | SWR | read | the switch register, 24 bits, low byte first: programs can read it for boot options, as on the PDP-11 (the diagnostics' switches 16-19 among them) |
| `$03` | PANEL | read | bit 0 the HALT/ENABLE switch; bit 1 S INST (0) or S BUS CYCLE (1) |
| `$04` | KEYS | read; write to press | bit 0 LOAD ADRS, bit 1 EXAM, bit 2 DEP, bit 3 CONT. A read gives the keys pressed since the last read and clears them; writing a bit presses that key (the bus spy's remote panel) |
| `$05` | DISPLAY | write | a byte shown on the data lights while CTRL's bit 3 is set: the PDP-11's display register, for progress or error codes with no screen |
| `$06` | CTRL | read/write | bit 0 HALT: software asks to halt, as the switch does; bit 2 LOCK: the panel's keys and switches ignored; bit 3 SHOW: the data lights show DISPLAY instead of the bus; **bit 4 TOPRAM (new):** EXAM and DEP drive /TOPRAM, for the RAM under the top megabyte |
| `$08-$0A` | BPADDR | read/write | the breakpoint's physical address, **24 bits** (the OO-1's matched only with A20-A23 0) |
| `$0B` | BPCTRL | read/write | bit 0 enable; bit 1 match an opcode fetch (SYNC); bit 2 a read that isn't a fetch; bit 3 a write; bit 4 the action, 0 halt by RDY, 1 pull /NMI; **bit 5 TOPRAM (new):** match only cycles with /TOPRAM low (0: only those with it high) |
| `$0C` | STATUS | read | bit 0 halted; bit 1 HIT, the breakpoint fired (write 1 to clear); bit 2 a panel key pressed |
| `$10-$12` | LADDR | read | the address of the cycle the CPU stopped on (a halt or a breakpoint), **24 bits** |
| `$13` | LDATA | read | that cycle's data, D0-D7 |
| `$14` | LSTAT | read | that cycle's lines: bit 0 SYNC, bit 1 RWB, bit 2 VPB, bit 3 BE, bit 4 AMODE, **bit 5 TOPRAM (new)** |
| `$15-$17` | PADDR | read/write | the panel's address, 24 bits: set by LOAD ADRS, advanced by EXAM and DEP |
| `$18` | IEN | read/write | bit 0: interrupt on a panel key |
| `$19` | ISR | read; write 1 to clear | pending; with IEN, pulls /IRQ (ID `0xE`, IRQH bit 6, `NB_IRQ_CONSOLE`) |
| `$7F` | ID | read | **`$E2`**: module E, revision 2, the OO-2's (the OO-1's was `$E1`) |

The breakpoint's comparator checks every bus cycle at no cost in speed. Halting suits the panel and the bus spy; /NMI
suits a debugger running on the machine itself, which then reads LADDR, LDATA and LSTAT to see the cycle that matched.
A breakpoint at an internal cycle's address never fires, since the bridge makes no bus cycle for one.

**/RESET** leaves BPADDR, BPCTRL and PADDR as they were, so a breakpoint set before START catches an address in the
boot, as on the OO-1; the rest of CTRL, IEN and ISR go to 0.

**backplane.inc** names the registers `CONSOLE` and the name: `CONSOLE`, `CONSOLE_SWR`, `CONSOLE_PANEL`,
`CONSOLE_KEYS`, `CONSOLE_DISPLAY`, `CONSOLE_CTRL`, `CONSOLE_BPADDR`, `CONSOLE_BPCTRL`, `CONSOLE_STATUS`,
`CONSOLE_LADDR`, `CONSOLE_LDATA`, `CONSOLE_LSTAT`, `CONSOLE_PADDR`, `CONSOLE_IEN`, `CONSOLE_ISR`, `CONSOLE_ID`. The
values: `CONSOLE_ID_V2`, CTRL's `CONSOLE_CT_HALT`, `CONSOLE_CT_LOCK`, `CONSOLE_CT_SHOW`, `CONSOLE_CT_TOPRAM`,
BPCTRL's `CONSOLE_BP_TOPRAM`, LSTAT's `CONSOLE_LS_TOPRAM`, and the interrupt poll's `NB_IRQ_CONSOLE`.

## The bus spy ##

**OO-2 (decided 2026-12-02, carried, and batch 2's Boot and the cycles):** the bus spy (the OO-1's design: an ESP32 on
a card of its own) is a bus master with no registers and no module ID. It overrides the ROM's boot by loading RAM and
holding **/BOOTSEL**, so the boot shadow starts off and the CPU starts from RAM's own vectors ([Boot](#boot),
[the boot shadow's register](#the-boot-shadows-register)), and it may drive /TOPRAM. **OO-2 (proposed, for the
owner):** the rest of this section.

**What it is for** (the OO-1's): firmware development in seconds with no flash programming; recovery from a bad
flash; test images and diagnostics; loading programs straight into RAM; and automated hardware tests that compare the
bus's trace with the emulator's. The machine works without it.

**What it does on the OO-2:**

- **The override** is Boot's: it holds /RESET low, takes the bus ([taking the bus](#taking-the-bus-the-cpu-cards-grant):
  with /RESET held, the arbiter grants at once), writes an image into RAM, bank 0's vectors included, holds /BOOTSEL
  low, drives its idle cycle, lets the bus go, then /RESET. The CPU starts in emulation mode from the image's reset
  vector at `$00FFFC`, so the image carries both modes' vectors and the code that puts the CPU in native mode, as the
  ROM's fixed page does. STATUS's BOOTSEL tells the image how it started.
- **Its loads** go anywhere in the 16 MB: memory cycles below the top megabyte, the RAM under it with /TOPRAM low, the
  video card's aperture without, and a card's registers by an I/O cycle at `$F8xxxx` (PS0-PS3 from A12-A15), so it
  can set a card up before the CPU runs.
- **It can't write the flash:** the flash is the CPU card's and answers no backplane cycle. Recovering a bad flash is a
  RAM image that writes it, with ROMCTL's FLWE, as the ROM's flash update does ([the ROM's page
  registers](#the-roms-page-registers)).
- **Its trace** takes the backplane's lines: A0-A23, D0-D15, PS0-PS3, /MEM, RWB, /WORD, /DMA, /IACK, SYNC, VPB, /TOPRAM,
  AMODE, /IRQ, /NMI, RDY, BE and /WAIT. At 10.23 MHz a cycle is 97.8 ns, faster than a microcontroller's own pins can
  sample, so a live trace needs a latch and a FIFO on the spy's card (a small CPLD or FPGA), or the trace is taken
  step by step through the Console card's halt. Which, is the spy's board design ([batch 5's open points](#batch-5s-open-points)).
- **Over the Console card's SPI header,** it is the panel's remote: it reads the switches and the latched cycle, and
  presses the keys, with no bus cycle of its own ([Front Panel](#front-panel)).
- **Its cycles** are the Console card's kind: PS0-PS3 `0xE` in the cycle it takes the bus, everything inactive for one
  cycle before it gives it back, /WORD left to its pull-up (byte cycles only).
- **In Apple IIe mode** its trace sees the mode's cycles, A16-A23 as the bridge drives them; its override, by a hard
  reset, ends the mode.

## The diagnostics ##

**OO-2 (decided 2026-12-02, batch 1's 3 and batch 2's 11):** the diagnostics are in the ROM, in flash pages 6 and 7,
run from a ROM slot, as the OO-1's plan 2 put them all in its ROM (the owner, 2026-11-13). **OO-2 (proposed, for the
owner):** the plan per card, rewritten for the OO-2 in [diag.md](diag.md): what each stage checks, from the CPU and
the flash out to every card, at the level of a plan, not code. The code is the ROM work's (roadmap C6).


## Batch 5's open points ##

**For the owner's dispositions (2026-12-02, a draft).** Each choice batch 5 made, with a recommendation; until the
owner decides, the text marks it **OO-2 (proposed, for the owner)**.

1. **The SD card's block:** `$F87000`, the OO-1's registers at their offsets, still a register card, ID `$72`.
   *Recommended.*
2. **The SD card's word port:** a WIDE grant moves a word through DATA, DATAW (`$14-$15`) gives the CPU two bytes in
   one 16-bit access, and IDENTIFY's flags say so (bit 2). At 10.23 MHz a byte port holds the card to half its pace;
   words match it. *Recommended.*
3. **The Disk II's native block:** `$F8C000`, its sixteen switches and its ID `$C1` unchanged; in native mode a step
   is 5 CPU cycles and a byte 320, exactly. *Recommended.*
4. **The serial card:** `$F86000`, the OO-1's layout and ID `$61` kept; with the bridge's I/O wait state a single
   access needs no /WAIT, and the CPLD pulls /WAIT only for back-to-back accesses. *Recommended,* the strobe's timing
   to check on the bench.
5. **Naming carried parts:** the plan's question 4 names only the W65C816S, the Si5351, the DS3231 and the ES5503,
   but the serial card's TL16C552A and W65C22S are the design (software depends on their register layouts), as are
   the Disk II's PROMs and the Floppy Emu. *Recommended:* add the TL16C552A and the W65C22S to the named parts; the
   Disk II's PROMs and the drive stay named as the IIe's own.
6. **The USB card:** `$F8B000`, the OO-1's registers kept; any number of mice moving one pointer; up to four
   gamepads at PAD0-PAD3 (`$40-$47`) and PADS (`$48`), IEN's bit 4, DEVICES's bit 2; ID `$B2`. *Recommended.*
7. **The gamepads' bit order** is our own (the d-pad, then A, B, X, Y, L, R, Select, Start), not the SNES's serial
   order; a SNES mode translates. *Recommended.*
8. **`$C019` counted by the north bridge** in Apple IIe mode's cycles, where the OO-1's text had the video card drive
   it: the bridge's divider already counts the IIe's lines, and the card isn't locked to the CPU. *Recommended,* batch
   4 to agree for the video side.
9. **Entering Apple IIe mode:** the ROM's launcher checks the image, copies it from flash page 4 by DMA, fills banks
   `$00-$05` with 0, quiets the cards, then writes MODE's APPLE. *Recommended.*
10. **The emulation-mode differences** (the early check: decimal ADC and SBC, `JMP (abs)`, shifts `abs,X`; a
    read-modify-write on a soft switch now a read and two writes; the Rockwell and undefined opcodes): document them,
    and change nothing in the bridge. The Disk II's loops are unaffected, and the IIgs ran IIe software with the same
    differences. *Recommended:* document only.
11. **No guard against `XCE`** or another 65C816 instruction in Apple IIe mode: the bridge ignores the bank byte, so a
    program that leaves emulation mode by accident stays inside the IIe's memory. *Recommended:* none, as the IIgs.
12. **The IIe images' names:** `IIE_PAGE`, `IIE_IMAGE_SIZE`, `IIE_CHARS_PAGE`, `IIE_CHARS_SIZE`, with `IIE_IMAGES`,
    `IIE_ID_AT` and `IIE_ID` kept; the OO-1's `IIE_CHARS_BLOCK` goes. *Recommended.*
13. **The Console card:** `$F8E000`; 24 address switches and lights; BPADDR, LADDR and PADDR 24 bits; CTRL's and
    BPCTRL's TOPRAM bits and LSTAT's; the data lights stay 8; ID `$E2`. *Recommended.*
14. **The bus grant:** the Console card and the bus spy ask by RDY, and the CPU card's arbiter grants by a new line,
    **/XGNT on the spare RSV1,** outside a DMA take and (on a dual-CPU card) a CPU's lock; one external master at a
    time, the bus spy going through the Console card's SPI header when both are fitted. This uses the backplane's
    last spare contact. *Recommended;* the other way is the OO-1's (no grant), until a dual-CPU card needs one.
15. **The bus spy's live trace** at 10.23 MHz needs a latch and a FIFO on its card, or a trace taken step by step;
    which is its board's design. *Recommended:* the spec asks only for both kinds of trace.
16. **The OO-AP's identity:** `$F85000`, ID `$51`, DP_CLASS 4, DP_DEVICE `$0005`, its 256 KB of vector memory kept
    (DP_MEMSIZE 4), not the big cards' 8 MB. *Recommended.*
17. **The OO-AP's JOB command** (`$20`): the OO-1's descriptor with handles and slot offsets, the operations' numbers
    kept; FLAGS's bits 0 and 3 gone, the REPLY its end. *Recommended.*
18. **The OO-AP's microcode:** the resident microcode is the protocol's firmware, in two images in the card's flash;
    an overlay is loaded by UCLOAD (`$30`); UCODE, UADDR, MAPIDX and MAPDATA go. *Recommended:* the card starts
    with its microcode and needs no disk.
19. **The OO-AP's own registers:** the scalar unit's `$01-$0F` and UPC, UBRK kept; a 32-byte TEXT buffer (`$40-$5F`)
    for the scalar FTOA and ATOF; `$00`'s "A" and "OAP" dropped (the protocol identifies the card). *Recommended.*
20. **The OO-AP's class numbers:** errors OVF, UNF, DZ, OPERR, BADJOB and NOUCODE (`$40-$45`); features JOBS,
    OVERLAYS and DOUBLE (reserved) in DP_FEATURES's byte 2. *Recommended.*
21. **The OO-AP's discrete build** is a slot card with its arithmetic and memory boards on its private ribbon and
    their own supply, using none of BR0-BR2. *Recommended.*
22. **DP_DEVICE's numbering:** the OO-2's own cards number their designs by their module IDs (the OO-AP `$0005`), so
    batch 4 would give video `$0009` and sound `$000A`. *Recommended,* a convention only; batch 4's call.
23. **Ethernet:** a placeholder (class 3, the kickoff's services); its ID, channel and DP_DEVICE with the card.
    *Recommended.*
24. **The diagnostics:** [diag.md](diag.md) rewritten as the OO-2's plan, per stage and card; SYSINFO and the `DIAG`
    command are OODOS 2.x's; the OO-1's built record left to oo-1 v1.0.1. What is left is listed there.
    *Recommended.*
25. **The interrupt names:** `NB_IRQ_SD`, `NB_IRQ_OOAP` and `NB_IRQ_CONSOLE` added beside their cards; Interrupts'
    priority list (batch 2's) leaves out ID 5, the OO-AP, which comes first. *Recommended:* add it to the list at the
    merge.
26. **The Emulator section** is left as it is, for batch 6, though it still describes these cards as the OO-1's.
    *Recommended.*


## Emulator ##

The emulator ([emulator/](https://github.com/jeffersonjhunt/ooe-6502/tree/v1.0)) can run this design before any hardware exists. Its device model
(machine files, decoder, timed devices, bus trace) carries over. The additions, roughly in order:

1. **The north bridge:** the registers at `$C680`, the native windows with ROM space and read-only bits, VEC, and
   module decode.
   This is `backplane.machine`, unblocked by this document.
2. **RDY:** wait states per module, and stopping the CPU for DMA. The core is bus-cycle accurate already; this
   adds the stall cycle.
3. **The DMA controller,** as a timed device with DRQ inputs from other devices. *(Revision 2 since B2: the wired
   cards' requests ORed into /DREQ, the poll, and the grant by MODULE.)*
4. **Video:** a snooping video device, starting with the text layer, drawn in a window or the terminal.
5. **Apple II mode:** the IIe switch logic, the mode register and the clock switch. Check it by running real IIe
   software.
6. **The Disk II controller,** with `.woz`, `.dsk`/`.do` and `.po` images (decided 2026-10-24; `.nib`, `.d13` and
   `.2mg` are in the emulator's backlog, [EMULATOR_PLAN.md](https://github.com/jeffersonjhunt/ooe-6502/blob/v1.0/docs/EMULATOR_PLAN.md#backlog)).
7. **The sound card:** the registers and mailbox first, then the card's own 6510 (with the NMOS undocumented
   opcodes) and the SID, with sound later. *(Emulated 2026-10-25: the SIDs' oscillators and envelopes, which
   OSC3 and ENV3 read back, then the output stage (waveform DACs, the filter, the mixer) and sound in the WebUI,
   which also plays `.sid` files on the card. Combined waveforms' real values are in the emulator's backlog.)*
8. **The mass storage card:** the registers, the raw card through DATA by CPU or DMA, then FAT mounting, the BIOS
   and the WebUI. *(Emulated 2026-10-25: the card, raw sectors and IDENTIFY; FAT, MOUNT, UNMOUNT and LIST; the
   BIOS's listing and boot; the card in the WebUI.)*
9. **The serial card's VIA and joysticks** ([above](#the-via-and-the-joystick-ports)). *(Emulated 2026-10-30: the
   W65C22S at `$C340–$C34F`, its IRQ on IRQL bit 6, and the two joysticks on PA0–PA4 and PB0–PB4, 0 when
   pressed, the rest pulled up. Since phase 2, step 5 (2026-11-28) the TL16C552A is modelled
   (`serial_card.h`): COM1 is the terminal, and INTSTAT says which part interrupts, the VIA's bit 3 among them;
   the 6551 that stood in for it is gone from the backplane. In the WebUI gamepads drive the sticks, each keeping its stick until it goes, and keys too once Settings turns them on; the
   terminal app's debugger has `joy`.)*
10. **Video card revision 2** ([above](#video-card-revision-2); proposed, 2026-11-10). *(Built: `VideoCard` owns
    2 MB when it is revision 2 and draws from it with 24-bit bases; the `aperture` line, `E00000-E0FFFF` since B1
    ([as built](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#b1-as-built)), is a bare 64 KB memory device that forwards each access to the card (`$FF` and
    writes lost with no card), whose slot registers are the card's own (`$C4B0–$C4B7`); since B7
    ([as built](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#b7-as-built)) the north bridge sends bank 8 to it while MAP's AP8 is set, from the CPU's windows and
    DMA alike, and bank 8 is RAM with AP8 clear (a `revision=1` bridge keeps B1's rule: with a revision 2 card only);
    the line is inert with a revision 1 card or none; the port (PADDR, PDATA, PSTEP, PCTL) has
    its DRQ on channel 1 (`drq=1`), as the sound card's RAMDATA is on channel 2 (since B2, a bare `drq` on each line
    and channel 1's CARD `$09`: [B2: as built](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#b2-as-built)). The `video` line's `rev=` (1 or 2,
    1 if left out; `backplane.machine` has 2), or `MachineOptions::video_revision` over it, picks the revision,
    fixed once the machine is built. Apple mode still reads banks 0–1 of the RAM, keeping no copy of them, and takes
    the character ROM from card memory; /RESET leaves card memory alone. BIOS 0.13, OODOS (interface 8) and OOLIB
    drive revision 2 alone. The plan's `vram` debugger command, to peek and poke card memory, is its own step.)*

Each step can be checked against real software, the same way the Ben Eater programs checked the 6522 and 6551.


## Open Questions ##

1. **Bus masters and I/O.** The I/O hole is decoded from the CPU's address, before the windows, so a bus master
   driving physical addresses (the ESP32) has no way to reach card registers. The DMA controller doesn't need to
   (cards answer /DACK, or on the new bus their PS match with /DMA low) and the ESP32 reaches the Console card over SPI. If a master ever needs I/O, the simplest
   rule is a physical range the north bridge treats as the I/O hole while BE is low.
2. **The sound card's later steps** (none scheduled; [Sound card revision 3](#sound-card-revision-3)): the spec's
   6510 map (SID A mirrored over `$D400-$D7FF` for a one-SID tune, the second SID where the header says) and fuller
   C64 support for RSIDs (the VIC-II's raster interrupt, CIA 2, NMI samples), each a firmware step with its own corpus
   baseline; a load from an open file through OODOS's own buffer ([Q14](#the-drafts-questions-decided)); WIDE on the
   DATA port, which nothing sets; a `fwslots=` machine option so the firmware's slots outlast a session's power
   cycle.
