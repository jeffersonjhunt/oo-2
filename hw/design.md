# System Design #

> **History:** ported from oo-1 v1.0.1 on 2026-12-02 (the OO-1's draft of 2026-10-21) and rewritten in place as the
> OO-2's design spec by six batches, all decided by the owner on 2026-12-02 ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md)); oo-1
> v1.0.1 keeps the OO-1's text. Where this differs from [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md), the kickoff stands.
>
> **The OO-2's spec, batch 1, "the frame" (2026-12-02, [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md)):** Goals, Overview, CPU and
> clocks and the memory map are rewritten for the OO-2. A rewritten section starts with **OO-2 (decided
> 2026-12-02)** where [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md) or the owner's dispositions on batch 1
> ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-1s-dispositions-2026-12-02)) decided it. A **proposed** mark is left only where a
> detail is still a later batch's, and names the batch. The other sections were the OO-1's text until batches 2-6,
> below, rewrote them.
>
> **Batch 2, "the machine's core" (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-2s-dispositions-2026-12-02)):** the north bridge (its
> registers, mode switching, the boot shadow's register, the ROM's pages, the common hole's fate, the timebase), the
> real-time clock and the random source, module decode, Boot, DMA, Interrupts and Backplane Signals are rewritten
> for the OO-2, and the OO-1's records they replace (the 62-pin bus, DMA revisions 1 and 2, the common hole's remap,
> revision 3's and 4's histories, the bus's steps B1-B7) are deleted: oo-1 v1.0.1 keeps them. Its choices were its
> twenty open points, all decided as recommended; a **proposed** mark is left only where a later batch or design
> still owns a detail, and names it. The register map that goes with the text is
> [backplane.inc](../backplane/bios/backplane.inc), whose head says which of its parts are the OO-2's.
>
> **Batch 3, "the device protocol" (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-3s-dispositions-2026-12-02)):** a new section,
> [The device protocol](#the-device-protocol), after DMA: one protocol for the smart cards, laid out in
> `+$080-$FFF` of a card's block, with its `DP_` names in backplane.inc. Its choices were its twenty-two open points,
> all decided as recommended; a **proposed** mark is left only where batch 4, 5 or 6 still owns a detail, and names
> it.
>
> **Batch 4, "the big cards" (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-4s-dispositions-2026-12-02)):** [Video](#video) and [Sound](#sound) are rewritten for
> the OO-2: the video card on the device protocol (8 MB, 32 MB since 2027-01-01's spec, surfaces as handles, the
> 512 KB aperture's contract, its registers naming handles, its draw and rectangle commands, the Apple II modes, a
> SNES mode reserved, the splash loaded from the system flash) and the sound card, revision 3, on the protocol (typed
> loads as handles, MOD playback by the firmware's mixer, an SNES sound core reserved).
> The OO-1's records they replace (video revisions 1 and 2's layouts, the slots and
> the port, sound revision 3's register map, its device group, its decisions' history and OODOS 0.17's driver) are
> deleted: oo-1 v1.0.1 keeps them. Its choices were its twenty-four open points, all decided as recommended; a
> **proposed** mark is left only where a later batch or the ROM work still owns a detail, and names it. The ROM's page
> table and Boot's step 5 change with it (the splash's samples).

Each section separates what is **decided** from what is **proposed** (a detail a named owner still holds: the ROM
work, OODOS 2.x, the hardware, or a reserved design); open questions are collected at the end. The spec names what a
part does, not which part, except the W65C816S, Si5351, DS3231, ES5503, ATECC608B, TL16C552A and W65C22S, and (the
owner's D5, 2026-12-26) the dual-816 card's LFE5U-45F.
Card pin-outs and the module ID list are in [modules.md](modules.md), the front panel in [console.md](console.md).
The diagnostics, all in the ROM, are planned in [diag.md](diag.md).

> **Batch 5, "the other cards and modes" (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02)):** Storage (the SD card and the Disk II), Apple IIe mode (the bridge's map and switches,
> [Apple II mode](#apple-ii-mode), and the mode as a whole), Input and Ports (the USB card, and the serial card with
> its parallel port and VIA), the OO-AP, Ethernet's placeholder, the Front Panel, the bus spy and the diagnostics are
> rewritten for the OO-2, with [modules.md](modules.md)'s card list, the OO-AP's two documents and
> [diag.md](diag.md); the OO-1's text they replace is deleted. Its choices were its twenty-six open points, all decided
> as recommended (the bus grant by a grant cycle on the existing lines, not a new contact); a **proposed** mark is
> left only where batch 6, the ROM work, OODOS 2.x or a card's own design still owns a detail, and names it. Their registers are in backplane.inc,
> each card's part at its OO-2 block.
>
> **Batch 6, "into the emulator" (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-6s-dispositions-2026-12-02)):**
> [Emulator](#emulator) is rewritten for the OO-2 (`oo-2.machine` and its kit, the 65C816 core's remaining work, the
> device models, the order of work to the kickoff's "done", the test API, fault injection for the diagnostics, the
> SNES domains reserved), and [Open Questions](#open-questions) is closed: the OO-1's are answered, carried or
> dropped, and the OO-2's own few listed. Its choices were its twenty open points, all decided as recommended. **The
> spec's six batches are complete:** every section of this document is the OO-2's.
>
> **The dual-816 CPU card (2026-12-26, oo-2 issue 55; the design is the oocs wiki's page "Dual-816 CPU card", from the
> owner's design session the same day):** the OO-2's only CPU card has two W65C816S at 10.23 MHz and 5 V sharing
> time-sliced RAM, the RAM moved onto it, and one Lattice LFE5U-45F FPGA as its whole chipset: the north bridge's
> revision 6 (`$D6`) and the DMA controller's revision 5 (`$85`). The owner's decisions D1-D7 and answers Q1-Q7 ("as
> recommended") are cited where each is used, and the sections it changes say **Dual-816 (2026-12-26)**. It
> supersedes three decisions, each marked where it stands: the RAM card (batch 2), DMA stopping the CPU (batch 2,
> carried from the OO-1), and [two CPUs, reserved](#two-cpus-reserved) (the kickoff's 19). **The frozen kits `oo2/0.1`
> to `oo2/0.15` don't change:** they keep the north bridge's revision 5, the DMA controller's revision 4 and the RAM
> card, so the text they depend on stays, marked. *New* marks what the design itself calls new, worked out with it and
> not yet reviewed by the owner; **proposed (S1)** marks a point the design left open, settled here for the owner to
> confirm. **Review round 1** (the owner's triage, 2026-12-26: "I want to make sure we are getting the most out of new
> design"): the chip keeps the interrupt poll live; the backplane has one write queue in issue order, which I/O writes
> are posted through, with a CPU's /IRQ held off for a while after them; the mirror's back-to-back rule is dropped,
> software reading the bridge's MS0-MS3; the chip does the front panel's step, and MONSEL is exact; and the locks' edge
> rules. Each is marked "the owner, review round 1" where it stands. **Review round 2** (the owner, the same day, as
> recommended): an I/O read makes a poll due as a write does; the /IRQ hold covers only the backplane's cards, until
> the poll after the CPU's last I/O access; DMA keeps the design's BURST rule; MONSEL copies the flash's cycles too, its
> copies taking queue entries; and clearing RUN1 waits for CPU 1's cycle boundary. Each is marked "review round 2".
>
> **The poll only while /IRQ is low** (the owner, 2026-12-26, from the emulator's E2 measurement, where a poll after
> every I/O access made an I/O read cost 4 cycles, revision 5's 2): the poll after an I/O access is made only while the
> backplane's /IRQ is low, in one backplane cycle with no wait state, and the /IRQ hold with it. Marked "the poll only
> while /IRQ is low" where it stands. **The E2 review** (the owner, the same day, as recommended): a poll still due
> counts as /IRQ low; IRQL, IRQH, IRQWHO and the vector fetch wait for what is queued, as a backplane read does, and
> so read as revision 5's fresh poll; the queue's bound counts the polls; and MONSEL survives the /RESET pulse into
> Apple IIe mode. Each is marked "the E2 review".
>
> **The multiplier and divider (2026-12-31, oo-2 issue 74; the design is the oocs wiki's page "NorthBridge multiply
> and divide", the owner's "go" the same day):** the dual-816 card's north bridge becomes revision 7 (`$D7`), adding
> an unsigned multiplier and an exact divider at `NB` + `$100`, a copy for each CPU
> ([revision 7](#revision-7-the-multiplier-and-divider)). The frozen kits `oo2/0.1` to `oo2/0.16` keep revision 5 or
> 6; revision 7 comes with kit `oo2/0.17`.
>
> **The cards' 32 MB and the video firmware 1.2 (2027-01-01; the oocs wiki's page "Next train: the game ports'
> blockers", agreed by the owner the same day, from the OOGS work packet, oocs issue 33):** the video and sound cards
> have **32 MB** of card memory, DP_MEMSIZE 512 (oo-2 issues 39 and 51: the owner, 2026-12-21, "just push it to
> 32mb", and 2026-12-23, "sound card to 32 MB"); DMA is the stated bulk path to the video card
> ([which path for what](#which-path-for-what), oo-2 issue 40); the video card's firmware 1.2 adds **the pixel
> port and the colormap port** ([the pixel ports](#the-pixel-ports), oo-2 issue 41) and **SCOLS, the scaled-column
> list** ([scaled columns](#scaled-columns), oo-2 issue 42, in the shape the owner decided on 2026-12-25), each with a
> bit in DP_FEATURES's byte 3; and the sound card's firmware 1.1 plays **a sample of any length whole**
> ([long samples](#long-samples), oo-2 issue 67). Nothing existing changes: every command, register and value keeps
> its meaning, and the additions sit in reserved space. The details the issues left open (the registers' offsets,
> the records' layouts, the feature bits, the clipping rules) are **proposed**, marked so, for the owner to confirm.
> The frozen kits `oo2/0.1` to `oo2/0.17` keep 8 MB, the video firmware 1.1 and the sound firmware 1.0; the
> additions come with kit `oo2/0.18`.


## Goals ##

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)).**

- **A W65C816S in native mode at 10.23 MHz** (10,227,272 Hz), with **16 MB of RAM**. 16 MB is the standard: the
  machine is built and tested with it. Less can be supported, but nothing is designed around less.
- **Dual-816 (decided 2026-12-26, the owner's D1 and D3):** the OO-2's only CPU card carries **two** W65C816S at
  10.23 MHz and 5 V, sharing time-sliced RAM; CPU 1 is optional ([the dual-816 CPU card](#the-dual-816-cpu-card)).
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
  the game port and speaker, the console, the bus spy and the OO-AP. The video and sound cards have 32 MB each (8 MB
  until oo-2 issues 39 and 51) and share one device protocol.
- **Storage and I/O that support DMA,** as on the OO-1: every card can be driven by the CPU through its registers,
  and can also move data by DMA.
- **No OO-1 software.** **Removed 2026-12-04** (the owner, reversing [the kickoff's 12](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md#how-the-work-goes)):
  OODOS 2.x doesn't run OODOS 1.x's programs; what the OO-1 has (GW-BASIC, the tools, OO-Amp) is ported to run
  natively. Apple IIe mode stays.
- **Emulator first:** the OO-2 boots its own ROM in ooe-6502 before any board is made.

**Room left for later** ([the kickoff, 15-19](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md#room-left-for-later)). None of it is designed here; each
item says in the kickoff what the design leaves room for now. They are SNES cartridges or ROM images; Amiga MOD
playback; the OO-AP as the math coprocessor; Ethernet with IPv4, on a card with its own network stack; a GUI with
OpenSTEP's look and feel; and two 65816s, on one dual-CPU card that replaces the CPU card, for which the north
bridge reserves `$40-$4F` and the backplane needs nothing. *(The two 65816s: **superseded 2026-12-26,** designed as
[the dual-816 CPU card](#the-dual-816-cpu-card); the backplane still needs nothing.)*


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
  ==== backplane: A0-A23, D0-D15, PS0-PS3, /MEM, /DMA, /IACK, /WORD, RWB, /WAIT, BE, OSC ... ==============
      |          |          |          |          |          |          |          |        |          |
   RAM card   video      sound     serial       SD        USB, game  Disk II   console  bus spy    OO-AP
   (16 MB)   (32 MB, the (32 MB)   COM1/COM2,  storage    port and             (front   (loads,    (math,
             aperture)             LPT, VIA               speaker              panel)   traces)    256 KB)
```

The CPU card carries the CPU, the clock, the north bridge, the real-time clock, the DMA controller and the ROM, as
the OO-1's did; the cards are the OO-1's ([PORTS.md](../PORTS.md)), with the OO-AP as the math coprocessor. What
changes is the CPU and what follows from it:

| Mode | The CPU | Its clock | Its memory | Status |
|---|---|---|---|---|
| Native | native mode | 10.23 MHz | the flat 24-bit map ([the memory map](#memory)) | decided |
| Apple IIe | emulation mode | 1.02 MHz, with the long cycle | the IIe's, in banks `$00`-`$05` and `$0E` ([below](#apple-iie-modes-memory)) | decided (kept) |
| SNES | native mode | the SNES's own | a cartridge's map ([below](#the-snes-modes-map-reserved)) | reserved |

The rest of the spec came in batches ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md)): the bus, the interrupts, the north bridge and
DMA (batch 2); the device protocol (3); the video and sound cards (4); the other cards, Apple IIe mode, the OO-AP
and the diagnostics (5); and the emulator (6).

**Dual-816 (decided 2026-12-26, the owner's D1, D2, D3 and D5).** The diagram above is the machine the frozen kits
`oo2/0.1` to `oo2/0.15` model: one CPU, and the RAM card in a slot. The OO-2's CPU card is the dual-816 card, with the
RAM on it ([the dual-816 CPU card](#the-dual-816-cpu-card)):

```
 +-------------------------------- CPU card --------------------------------+
 |  CPU 0  W65C816S --- level shifters ---+                                 |
 |  5 V, 10.23 MHz                        |                                 |
 |                                 +------+-------+     16 MB SRAM, 3.3 V   |
 |                                 | chipset FPGA |===  eight 1M x 16, 8 ns |
 |                                 | LFE5U-45F    |                         |
 |                                 | 3.3 V        |---  Si5351A, 71.59 MHz  |
 |                                 |              |---  DS3231, ATECC608B   |
 |  CPU 1  W65C816S --- level shifters ---+-------+                         |
 |  optional socket                           |  local bus, 3.3 V           |
 |                                            +---- 2 MB flash              |
 |                                            +---- 5 V transceivers        |
 +--------------------------------------------|-----------------------------+
                                              |
      backplane: video, sound, SD, serial, USB, Disk II, Console, OO-AP
```


## CPU and clocks ##

**OO-2 (decided 2026-12-02, the kickoff's 1, 2 and 4, and the owner's dispositions on batch 1),** the SNES
domain's hardware and the machine file's SNES lines included, as reserved. The clock's record, the Si5351A's settings and the read budget's working, is
[clock-8mhz.md](clock-8mhz.md).

### The CPU: the W65C816S ###

**Decided.** The CPU is a W65C816S at 5 V, on the CPU card. It starts in emulation mode at every reset, as every
65C816 does, and the ROM puts it in native mode at once. Native mode is the OO-2's own. Emulation mode has one use:
**Apple IIe mode,** at 1.02 MHz, where the 65C816 stands in for the IIe's 65C02 as it did in the IIgs. (**Removed
2026-12-04** (the owner): OODOS 1.x's programs under OODOS 2.x, the other use; the OO-2 runs no OO-1 software.)

Besides the address, the data and the usual RWB, RDY and interrupts, the north bridge uses these of the CPU's pins:

| Pin | What it says | The OO-2 uses it for |
|---|---|---|
| VDA, VPA | what the cycle is (below) | skipping the cycles that touch nothing |
| VPB | a vector fetch | vectored interrupts ([Interrupts](#vectored-irqs)) |
| E | emulation mode | the bridge knows the mode; the map doesn't depend on it ([the memory map](#memory)) |
| MLB | a read-modify-write's lock | reserved for a dual-CPU CPU card (the kickoff's 19): its arbiter keeps the bus for the CPU holding MLB low, and grants it to no other master (the Console card, the bus spy) meanwhile. The lock never leaves the CPU card. **Dual-816 (2026-12-26):** used on both CPUs: MLB low marks a locked cycle ([the lock](#the-lock)) |
| ABORTB | abort the instruction | nothing: unused and reserved ([ABORT](#abort)) |

**Emulation mode's rules shape the map.** In emulation mode the stack is page 1 of bank 0 and the direct page is in
bank 0, whatever the data bank holds; an interrupt clears the program bank and pushes none, and RTI pulls none. So
code in emulation mode that can be interrupted runs in bank 0. Apple IIe mode's memory is in bank 0 for that reason
and its own ([below](#apple-iie-modes-memory)): there the bridge, not the bank byte, chooses the bank.

### The dual-816 CPU card ###

**Dual-816 (decided 2026-12-26):** two W65C816S at 10.23 MHz and 5 V, sharing time-sliced RAM, with one FPGA as the
whole chipset (the owner's D1); the RAM moves from its own card onto the CPU card (D2); this is the OO-2's only CPU
card, and CPU 1 is optional (D3); the chipset is a Lattice LFE5U-45F (D5). The card is [the Overview's](#overview)
second diagram.

- **Each CPU has its own pins into the FPGA,** at 5 V through level shifters. The two never share a wire, and neither
  gives up its bus. CPU 1's socket may be empty.
- **The RAM hangs off the FPGA alone:** 16 MB of 3.3 V SRAM, eight 1M × 16 parts at 8 ns, the RAM card's parts
  ([the RAM on the dual-816 card](#the-ram-on-the-dual-816-card)). There is no cache: both CPUs and DMA use one copy
  of memory.
- **The FPGA holds everything** the single-CPU card's north bridge and DMA controller hold, at the same addresses and
  module IDs (`0xD`, `0x8`): the north bridge's [revision 6](#revision-6-the-dual-816-cards-registers) (or
  [revision 7](#revision-7-the-multiplier-and-divider), with the multiplier and divider) and the DMA
  controller's [revision 5](#revision-5-alongside-the-cpus). Beside it are the Si5351A, the DS3231 and the ATECC608B;
  on its 3.3 V local bus, the 2 MB flash and the 5 V transceivers to the backplane.
- **The backplane is a separate, slower bus,** and its contacts don't change
  ([the backplane on the dual-816 card](#the-backplane-on-the-dual-816-card)).
- **Both CPUs see one map** ([Memory](#memory)), but for each CPU's [private page](#the-private-page).
- **Elsewhere in this document,** "the north bridge" and "the DMA controller" are the FPGA's on this card, and "the
  RAM card" is the frozen kits' (`oo2/0.1` to `oo2/0.15`): on this card the RAM is the CPU card's.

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
| ÷7: 4 ticks high, 3 low | **10.2273 MHz** (10,227,272 Hz, `HZ`) | 97.8 ns: 55.9 ns high, 41.9 ns low | native mode |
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
- **Dual-816 (decided 2026-12-26, the design): CPU 1's PHI2** is made the same way, ÷7 and 4:3, and starts 8
  half-ticks (55.9 ns: 4 ticks of the card's 71.59 MHz master, 16 of ooe-6502's 286.36 MHz master ticks) after
  CPU 0's. The FPGA works in half-ticks of 6.98 ns, 14
  a CPU cycle ([clock-8mhz.md](clock-8mhz.md#the-dual-816-card-ram-slots)). The backplane's PHI2 is CPU 0's.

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

**Dual-816 (2026-12-26).** The memory row is the RAM card's, the frozen kits' machine. On the dual-816 card the RAM is
the CPU card's, answered in the FPGA's slots with no wait state for either CPU
([clock-8mhz.md](clock-8mhz.md#the-dual-816-card-ram-slots)); what a cycle costs there is
[the backplane on the dual-816 card](#the-backplane-on-the-dual-816-card)'s.

- **The video card's aperture** answers from its cache and pulls /WAIT on a miss
  ([clock-8mhz.md](clock-8mhz.md#the-video-card-the-aperture-cache-and-wait); the card is batch 4's). Batch 1 had a
  hit answered with no wait states; batch 2 decided one wait state on every aperture read (its 13, kept by batch 4's
  13), since a miss can't be signalled in time on a zero-wait cycle ([wait states and the read budget](#wait-states-and-the-read-budget)).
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
[the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-1s-dispositions-2026-12-02)):** the top megabyte's layout, the banked ROM, bank 0's
system area, the boot shadow's form, and where Apple IIe mode sits. The registers and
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

**Dual-816 (decided 2026-12-26, the owner's D2):** the 16 MB is on the CPU card, behind the FPGA. The map doesn't
change, the RAM under the top megabyte included, which DMA still reaches by its space bits. In this section "the RAM
card" is the frozen kits' (`oo2/0.1` to `oo2/0.15`); on the dual-816 card read the CPU card's RAM.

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
  memory, its base register and the surface contract are the video card's (batch 4).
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
  protocol's (batch 3: `+$080-$FFF`); each card's equates in backplane.inc are at its OO-2 block (batches 4 and 5).
- **192 KB reserved,** in which nothing answers: room for a later card's memory.
  The OO-1's ROM B, the game cartridge at `$F80000`, is dropped (the owner, 2026-12-02): it isn't among the
  kickoff's cards (decision 7). A SNES or other cartridge card, later, takes this range.

<a id="what-the-rom-holds"></a>

#### The banked ROM ####

**Decided (the owner, 2026-12-02).** The OO-1's ROM A held about 272 KB, and the OO-2's native BIOS is larger than
the OO-1's 16 KB, so 256 KB of fixed ROM wouldn't hold it all. But each of the large pieces is used in one mode
only: the Apple IIe ROM images and their character sets when Apple IIe mode starts (copied into bank `$0E`), the
diagnostics in diagnostics mode, and the boot splash's image at boot. So the ROM is paged, and nothing is cut.
*(OO-2: the splash's image (batch 4's dispositions) and, since the owner's option A of 2026-12-03, its sound too, page 9:
[the splash's sound](#the-splashs-sound).)*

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

How the content is laid out page by page: batch 2 decided a starting point (its 11), which the ROM work may move
inside the BIOS's pages ([the ROM's page registers](#the-roms-page-registers)).

### The RAM under the top megabyte ###

**Decided** (the kickoff's 14): the RAM card's top megabyte, `$F00000-$FFFFFF`, is reached by DMA only. The CPU's
cycles to those addresses go to the aperture, the I/O and the ROM, so the CPU has 15 MB of RAM directly and DMA all
16. A DMA transfer may name that RAM as its source or destination: it suits buffers, a RAM disk's tail, or a copy
kept out of the CPU's way.

**How a DMA cycle tells the RAM card that a top-megabyte address is its, and the
aperture and the ROM that it isn't theirs** (batch 2's). The bus carries over as it is (the kickoff's 5), so it is either an
existing line's use in a memory cycle, or one of the reserved pins. **Decided (the owner, 2026-12-02):** a bit in the
DMA channel's registers sends its top-megabyte addresses to the RAM. **Decided (batch 2's 4):** a line of its own,
/TOPRAM ([the bus](#the-ram-under-the-top-megabyte-topram)), driven by the channel's space bytes ([DMA](#dma)).

### Bank 0 ###

**Decided** (the kickoff's 14): the 65C816 takes its vectors from bank 0, and a native-mode direct page and stack
are in bank 0. **In native mode bank 0 is all RAM:** the I/O
is in the top megabyte, so the OO-1's I/O hole at `$C000-$C7FF` is gone from native mode, and `$00C000` is RAM like
any other address.

**Decided (the owner, 2026-12-02): bank 0's top 2 KB, `$00F800-$00FFFF` (`BANK0_SYS`), are the system's.**

| Address | Size | What |
|---|---|---|
| `$000000-$00F7FF` | 62 KB | free RAM: native code puts its direct page and stack anywhere in it |
| `$00F800-$00FFDF` | 2 KB less 32 bytes | the system's: the interrupts' entry code and what the system keeps in bank 0 |
| `$00FFE0-$00FFEF` | 16 bytes | native mode's vectors: COP, BRK, ABORT, NMI and IRQ |
| `$00FFF0-$00FFFF` | 16 bytes | emulation mode's vectors: COP, ABORT, NMI, RESET and IRQ (with BRK) |

**Why there.** The vectors must be there anyway, and the 2 KB beside them hold the first instructions of each
handler and whatever else the system needs in bank 0. Apple IIe mode has a map of its own, which takes bank 0
over when the mode is entered ([below](#apple-iie-modes-memory)). The kickoff keeps the north bridge's common hole "in kind" (its
8); batch 2 decided that it goes as a remap ([the common hole's fate](#the-common-holes-fate)). **Removed
2026-12-04** (the owner): the low 62 KB as a 1.x program's memory, and the system area's guard.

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
- **Apple IIe mode as a whole** (its switches, the Disk II, the video modes) is [Apple IIe Mode](#apple-iie-mode).

<a id="oodos-1x-programs-bank-0"></a>

### OODOS 1.x programs: removed ###

**Removed 2026-12-04** (the owner, reversing the kickoff's 12): the OO-2 runs no OO-1 software, so no bank is kept
for OODOS 1.x's programs, and the bridge has no view of the OO-1's I/O for them.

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
- **Read-only RAM** (a window's RO bit): the Apple IIe ROM image stays write-protected in Apple IIe mode.
- **The I/O hole in every mapping** becomes the I/O region in the top megabyte, reached by long addresses or by the
  data bank.
- **The common hole** (north bridge revision 3's `$F800-$FFFF` whatever W3 held): the kickoff keeps it in kind (its
  8); batch 2 decided it goes as a remap (its 8) ([the common hole's fate](#the-common-holes-fate)). Bank 0's
  system area ([above](#bank-0)) is where it was.

<a id="north-bridge-registers"></a>

### The north bridge ###

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)'s 6 and 8, and batch 1's dispositions 3, 5, 7 and 9):** the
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
- the real-time clock's I²C engine, the random source's, and the timebase.
- **on the dual-816 card (revision 6, 2026-12-26):** CPU 1's start and park, the routing of interrupts to either CPU,
  the IPI, the locks, the RAM's slots and their lock, MONSEL and the private page
  ([revision 6](#revision-6-the-dual-816-cards-registers));
- **on revision 7 (2026-12-31):** an unsigned multiplier and divider, a copy for each CPU
  ([revision 7](#revision-7-the-multiplier-and-divider)).

**The part** stays open, as on the OO-1: an FPGA with level shifting is the likelier, since the random source's
engine and a divider counting a 71.59 MHz master are already tight in two CPLDs. *To check* with the part: the
divider at 71.59 MHz (the OO-1's ATF1508AS-7 was rated at about twice the OO-1's 57.27 MHz, and this is 25% more).
**Dual-816 (decided 2026-12-26, the owner's D5):** on the dual-816 card the part is a Lattice LFE5U-45F, which holds
the north bridge, the DMA controller and the RAM's slots.

#### Its registers ####

**OO-2 (decided 2026-12-02, batch 2's dispositions).** The bridge keeps module ID `0xD`, so its registers are the 4 KB block at
`IO_BASE` + `$D000`, `$F8D000` (`NB`). Like every block, its first 128 bytes hold its registers and `+$7F` its ID
byte ([module decode](#module-decode)); the rest of the block reads `$FF` and drops writes (but for revision 7's
multiplier and divider at `+$100`: [revision 7](#revision-7-the-multiplier-and-divider)). While the CPU reads or
writes it, the bridge puts `0xD` on PS0-PS3, so no card answers, and takes one I/O wait state, as for any card
(revision 5; revision 6's registers take none and never reach the backplane:
[revision 6](#revision-6-the-dual-816-cards-registers)).
Offsets carried from the OO-1 keep their places where nothing forces a move, so the RTC, the random source and the
timebase keep their OO-1 offsets.

| Offset | Name | Access | Purpose | Reset |
|---|---|---|---|---|
| `$00` | IVBASEL | read/write | the IRQ vector table's address in bank 0, low byte; bits 5-0 read 0 (the table is 64 bytes, aligned) ([vectored IRQs](#vectored-irqs)) | `$80` |
| `$01` | IVBASEH | read/write | its high byte | `$FF`: the table at `$00FF80`, in the system area (with the boot shadow on, in the ROM's fixed page) |
| `$02` | IRQWHO | read | **runs the interrupt poll** and gives the ID it would vector to: bits 3-0 the interrupting ID of highest priority; **bit 7 NONE**, no card interrupting (bits 3-0 then read `$F`). For code that polls, which takes no vectored IRQ | |
| `$03` | | | free: reads `$FF`, drops writes. **Removed 2026-12-04** (the owner): EMUCTL, the emulation-mode controls for OODOS 1.x's programs | |
| `$04` | BOOTCTL | read/write | **bit 0 SHADOW:** the boot shadow is on ([below](#the-boot-shadows-register)); write 0 to turn it off; a write of 1 is ignored, so only a reset turns it on. Bits 7-1 read 0 | 1; 0 with /BOOTSEL held |
| `$05` | MODE | read/write | **bit 0 APPLE:** writing 1 enters Apple IIe mode (its map, the ÷70/÷80 clock, a /RESET pulse); only a hard reset clears it. **Bit 2 SNES:** reserved for a SNES mode; reads 0, a write of 1 is ignored. Bits 1 and 7-3 read 0 (the OO-1's TURBO, bit 1, is gone) | `$00` after a hard reset |
| `$06` | STATUS | read | bit 0 BOOTSEL: the machine started from RAM (/BOOTSEL); bit 1 POWERON: the last reset was the power-on one; bits 7-4 the bridge's revision (5; 6 on revision 6, 7 on revision 7) | |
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
| `$40`-`$4F` | | | reserved for a dual-CPU CPU card (the kickoff's 19): per-CPU interrupt routing, mailboxes and locks. Read `$FF`, writes ignored. **Revision 6 (2026-12-26):** the dual-816 card's registers ([below](#revision-6-the-dual-816-cards-registers)) | |
| `$7F` | ID | read | **`$D5`**: module D, revision 5, the OO-2's; **`$D6`** on revision 6, the dual-816 card's; **`$D7`** on revision 7, with the multiplier and divider | |

Every other offset in the first 128 bytes is free: it reads `$FF` and drops writes.

**backplane.inc** names each register `NB_` and its name: `NB`, `NB_IVBASEL`, `NB_IVBASEH`, `NB_IRQWHO`,
`NB_BOOTCTL`, `NB_MODE`, `NB_STATUS`, `NB_RTCCTL`, `NB_IRQL`, `NB_IRQH`, `NB_ROMPG0`, `NB_ROMPG1`, `NB_ROMPG2`,
`NB_ROMCTL`, `NB_SEC`, `NB_MIN`, `NB_HOUR`, `NB_DAY`, `NB_DATE`, `NB_MONTH`, `NB_YEAR`, `NB_RTCREG`, `NB_RTCDATA`,
`NB_RNGST`, `NB_RNGCNT`, `NB_RNGDATA`, `NB_MSSL`, `NB_MSSH`, `NB_TBCTL`, `NB_MS0`, `NB_MS1`, `NB_MS2`, `NB_MS3`,
`NB_TBSUBL`, `NB_TBSUBH`, `NB_MIRCTL`, `NB_TBDIVL`, `NB_TBDIVH`, `NB_ID`. The values: `NB_ID_V5`, `NB_IV_ENTRY`,
`NB_IV_SPURIOUS`, `NB_IRQWHO_NONE`, `NB_BOOT_SHADOW`,
`NB_MODE_APPLE`, `NB_STATUS_BOOTSEL`, `NB_STATUS_POWERON`, `NB_ROM_FLWE`, `NB_RTC_TICK`, `NB_RTC_ALARM`,
`NB_RTC_LOST`, `NB_RTC_SET`, `NB_RTC_BUSY`, `NB_RNG_READY`, `NB_RNG_CHIP`, `NB_RNG_LOCKED`, `NB_RNG_FAULT`,
`NB_RNG_BUSY`, `NB_RNG_DRAW`, `NB_TB_MSF`, `NB_TB_OVR`, `NB_TB_MSIE`, `NB_TB_SYNC`, `NB_MIR_MIRE`, `NB_MIR_MLATE`,
`NB_IRQ_OOAP`, `NB_IRQ_VIA`, `NB_IRQ_SD`, `NB_IRQ_DMA`, `NB_IRQ_VIDEO`, `NB_IRQ_SOUND`, `NB_IRQ_USB`, `NB_IRQ_NB`,
`NB_IRQ_CONSOLE`. The interrupt poll's bits are
[Interrupts'](#a-cards-interrupt-on-the-bus). Revision 6's names are [below](#revision-6-the-dual-816-cards-registers).

**Read side effects,** as on the OO-1: SEC and MS0 latch, RNGDATA gives up its byte, and IRQWHO, IRQL and IRQH each
make a poll cycle. Read them with a load (LDA, LDX or LDY) with an 8-bit accumulator or index, never a
read-modify-write or a 16-bit read: in native mode a 16-bit load reads two registers, and the second's side effect
happens too.

#### Revision 6: the dual-816 card's registers ####

**Dual-816 (decided 2026-12-26, the owner's D1, D6 and Q1 (a); the registers are the design's section 7).** The
north bridge becomes **revision 6,** ID **`$D6`**, STATUS's bits 7-4 reading 6, in the dual-816 card's FPGA.
Revision 5 (`$D5`) stays as above for the frozen kits, and reads `$FF` at `$40`, so software tells the two apart by
NB_ID. Revision 6 keeps every register of revision 5 with its meaning (IRQL, IRQH and IRQWHO read as revision 5's
fresh poll, but make no poll cycle of their own: [interrupts](#interrupts-on-the-dual-816-card)), and adds these,
offsets from `NB` (`$F8D000`):

| Offset | Name | Access | Purpose | Reset |
|---|---|---|---|---|
| `$40` | CPUID | read | the reading CPU's number, 0 or 1; no side effect | |
| `$41` | CPUCTL | read/write | **bit 0 RUN1:** CPU 1 out of reset. **Bit 1 PARK1:** stop CPU 1 at a cycle boundary, outside a lock. **Bit 6 SEEN** (read): CPU 1 has fetched its reset vector since RUN1 was set. **Bit 7 PARKED** (read): it has stopped. Bits 5-2 read 0. Clearing RUN1 frees CPU 1's memory lock and any LOCKn it holds ([below](#cpu-1s-stop-and-the-locks)) | `$00` |
| `$42`-`$43` | START1L, START1H | read/write | CPU 1's start address in bank 0, given as its reset vector ([starting CPU 1](#starting-cpu-1)) | `$0000` |
| `$44` | IPI | read/write | write: bit n interrupts CPU n. Read: bit 0 is the reader's own pending IPI ([interrupts](#interrupts-on-the-dual-816-card)) | `$00` |
| `$45` | IPIACK | write | any write clears the reader's own IPI | |
| `$46`-`$47` | ROUTEL, ROUTEH | read/write | bit n sends module ID n's interrupt to CPU 1 instead of CPU 0. Bits 0 and 13 do nothing | `$0000` |
| `$48`-`$4B` | LOCK0-LOCK3 | read/write | a read takes the lock: 0 means the reader now has it, 1 that it was held (by the other CPU, or by the reader: a holder's second read returns 1 and the lock stays held). Any write, by either CPU, drops it | free |
| `$4C` | MEMMODEL | read | 1: one uncached store, coherent, no flush or barrier ([the RAM's order](#the-ram-on-the-dual-816-card)) | 1 |
| `$4D` | MONSEL | read/write | whose RAM and flash cycles the backplane shows as copies: 0 nothing, 1 CPU 0, 2 CPU 1; exact, the watched CPU waiting for each copy (the owner, review round 1: [the copies](#monsel-the-copies-on-the-backplane)) | 0 after a hard reset; the Apple IIe pulse keeps it |
| `$4E`-`$4F` | PRIVPGL, PRIVPGH | read/write | the private page: bit 0 ON; bits 15-1 the page ([below](#the-private-page)) | `$0000`: off |

**A copy for each CPU at the same address.** These existing registers have one for each CPU, and each CPU reads and
writes its own:

- IVBASE (IVBASEL, IVBASEH), so each has its own vector table;
- the tick's flags in TBCTL (MSF, OVR, MSIE), so each gets and acknowledges its own tick;
- the read latches behind MS0 and SEC, so one CPU can't spoil the other's reading: MS0's latch with MS1-MS3 and TBSUB,
  SEC's with SEC-YEAR and MSS.

Both copies reset to the register's value. Every other register is one that both CPUs share.

**Read side effects,** as above: SEC and MS0 latch the reader's own copy, and each of LOCK0-LOCK3 takes its lock when
read. Read them with an 8-bit load, never a read-modify-write or a 16-bit read. CPUID has none. IRQL, IRQH and
IRQWHO no longer make a poll cycle when read: they read the chip's live poll
([interrupts](#interrupts-on-the-dual-816-card)).

<a id="cpu-1s-stop-and-the-locks"></a>**CPU 1's stop and the locks** (the owner, review rounds 1 and 2). Clearing RUN1
takes effect at CPU 1's next cycle boundary, after its pending RAM write and its queued writes land; CPU 1 is then in
reset, and the memory lock (MLB's) and any of LOCK0-LOCK3 it holds are freed, so CPU 0 and DMA never wait on a CPU
that has stopped. The ROM going to the monitor (R1) and OODOS's fault path (K2) can stop CPU 1 by clearing RUN1 at
any moment. A 16-bit store can still be cut between its two bytes, so code that needs whole values parks CPU 1 first
(PARK1); PARK1 is also for stopping it to start again. A LOCKn read by the CPU already holding it returns 1 and
leaves it held, and a write by either CPU drops it, as the design says: the lock is software's to keep, the chip
doesn't check who drops it.

**No wait states** on the bridge's registers or the DMA controller's: on revision 6 they never reach the backplane
([the backplane on the dual-816 card](#the-backplane-on-the-dual-816-card)). How IRQL, IRQH and IRQWHO answer is
[Interrupts'](#interrupts-on-the-dual-816-card).

<a id="the-private-page"></a>**The private page** (**decided 2026-12-26, the owner's Q1 (a):** the chipset gives each
CPU a private 256-byte page, named by `$4E`-`$4F`; when CPU 1 uses it the FPGA switches it to the next page; DMA uses
real addresses. **Proposed (S1),** for the owner to confirm: the register's layout and its reset.)

- **PRIVPG names one 256-byte page, P:** PRIVPGH holds A16-A23 of its first address and PRIVPGL A8-A15, but A8's
  place, bit 0, is **ON,** which turns the switch on; so P is always even.
- **CPU 0's cycles are never switched:** it reaches page P as any other page.
- **CPU 1's cycles to page P,** of every kind (an opcode fetch, an operand, data, the stack, the direct page), go to
  **page P + 1:** the FPGA sets A8. So each CPU has its own page at the same addresses, and code that names them runs
  unchanged on either. CPU 1's cycles to page P + 1 go there too.
- **Real addresses everywhere else:** DMA, the Console card, the bus spy, MONSEL's copies and the emulator's debugger
  see page P and page P + 1 at their real addresses. CPU 0 sets up CPU 1's page at P + 1.
- **Only RAM is switched:** with P at or above `TOPMB`'s first page (`$F000`), nothing is, so the aperture, the I/O
  and the ROM are never moved.
- **At reset** PRIVPG is `$0000`, off. CPU 1 is held in reset then, so CPU 0 sets PRIVPG before it starts CPU 1.
- **Why an even page:** CPU 1's address then differs from the real one in A8 alone, one gate in the FPGA's address
  path with no carry, and the pair never crosses a bank, so a direct page or an absolute address in it stays in its
  bank.

**backplane.inc** names revision 6's registers `NB_` and their name: `NB_CPUID`, `NB_CPUCTL`, `NB_START1L`,
`NB_START1H`, `NB_IPI`, `NB_IPIACK`, `NB_ROUTEL`, `NB_ROUTEH`, `NB_LOCK0`, `NB_LOCK1`, `NB_LOCK2`, `NB_LOCK3`,
`NB_MEMMODEL`, `NB_MONSEL`, `NB_PRIVPGL`, `NB_PRIVPGH`. The values: `NB_ID_V6`, `NB_CPU_RUN1`, `NB_CPU_PARK1`,
`NB_CPU_SEEN`, `NB_CPU_PARKED`, `NB_IPI_CPU0`, `NB_IPI_CPU1` (IPI's bits 0 and 1, written to interrupt CPU 0 or
CPU 1), `NB_LOCK_TAKEN`, `NB_LOCK_HELD`, `NB_MEMMODEL_COHERENT`, `NB_MONSEL_NONE`,
`NB_MONSEL_CPU0`, `NB_MONSEL_CPU1`, `NB_PRIVPG_ON`, and the interrupt poll's `NB_IRQ_IPI`.

#### Revision 7: the multiplier and divider ####

**Decided 2026-12-31 (oo-2 issue 74; the owner's eight decisions, "go", on the oocs wiki's page "NorthBridge multiply
and divide").** The dual-816 card's north bridge becomes **revision 7,** ID **`$D7`**, STATUS's bits 7-4 reading 7. It
keeps every register of revision 6 with its meaning and adds one unit: an unsigned multiplier and an exact divider,
memory-mapped, one copy for each CPU. Software writes two operands and reads back the exact product, or the exact
quotient and remainder; unpacking, signs, alignment and rounding stay in the software that does them today, so a
result equal to the integer today's loops compute gives the same bits in every number format in use. **Decided
2026-12-31 too** (the owner, on the details the decisions left open): the layout below, the start byte, the results
after a flag, RDY holding writes as well as reads, the divider's speed and the block's answer to DMA.

- **Only revision 7 has it.** Revisions 5 and 6 read `$FF` at `NB` + `$100` up and drop writes, as every free offset
  does. Software finds the unit by NB_ID: `$D7` or later (the ID rule: [module decode](#module-decode)), never by
  probing the block.
- **The frozen kits keep their bridges:** `oo2/0.1` to `oo2/0.15` revision 5, `oo2/0.16` revision 6. Revision 7 comes
  with a kit of its own, `oo2/0.17`.
- **No switch for the unit** (the owner, 2026-12-31, after ooe-6502 pull request 168: "I don't think reverting the
  version of the NorthBridge is a good idea... I think it's harder and more confusing to toggle it and would just
  leave it on"). A machine with `rev=7` always has it; a machine without it is `rev=6`, as kit `oo2/0.16` and the
  kits before it are. This replaces the eight decisions' seventh, an emulator switch that made the chipset revision
  6.

**Its block** is at `NB` + `$100` (`$F8D100`), outside the first 128 bytes. The bridge is no protocol card, so
`+$080-$0BF` keep reading `$FF` and DP_MAGIC there tells the ROM so ([module decode](#module-decode)); `$100` up is
clear of that range. Offsets from `NB`, multi-byte values little-endian (the lowest byte at the lowest address):

| Offset | Name | Access | Purpose | Reset |
|---|---|---|---|---|
| `$100`-`$10F` | MDA | read/write | **operand A,** 128 bits: a multiply's multiplicand is its low *N* bits, a divide's dividend its low 2*N* bits (*N* the width, below) | 0 |
| `$110`-`$117` | MDB | read/write | **operand B,** 64 bits: the multiplier, or the divisor, its low *N* bits. **Writing its high byte at the width, `$110` + *N*/8 - 1, starts the operation:** `$111` at 16 bits, `$113` at 32, `$117` at 64 | 0 |
| `$118`-`$11F` | | | free: reads `$FF`, drops writes | |
| `$120`-`$12F` | MDP | read | **the product,** 2*N* bits from `$120` | 0 |
| `$120`-`$127` | MDQ | read | **the quotient,** *N* bits from `$120` (the same bytes as the product's low half) | 0 |
| `$128`-`$12F` | MDREM | read | **the remainder,** *N* bits from `$128` (at 64 bits, the same bytes as the product's high half) | 0 |
| `$130` | MDCTL | read/write | **bits 1-0 WIDTH:** 0 16 bits, 1 32 bits, 2 64 bits; 3 is reserved, and a write of it leaves WIDTH as it was. **Bit 7 DIV:** 0 a multiply, 1 a divide. Bits 6-2 read 0. Read by the next start; writing it starts nothing | `$00`: multiply, 16 bits |
| `$131` | MDST | read | **bit 0 DZ:** the last operation was a divide by 0. **Bit 1 OVF:** the last operation was a divide whose quotient doesn't fit in *N* bits. Bits 7-2 read 0. Each start clears both; writes are ignored | `$00` |
| `$132`-`$17F` | | | reserved for the unit: reads `$FF`, drops writes | |

The rest of the block, `$180-$FFF`, stays free, reading `$FF`.

**The operations,** at width *N* (16, 32 or 64), all unsigned:

- **Multiply** (DIV 0): MDP = A's low *N* bits × B's low *N* bits, exact, 2*N* bits. MDST reads 0.
- **Divide** (DIV 1): the dividend is A's low 2*N* bits, the divisor B's low *N* bits; MDQ the quotient and MDREM the
  remainder, exact: dividend = quotient × divisor + remainder, remainder < divisor. So a 2*N*-by-*N* divide gives an
  *N*-bit quotient, as a fraction's mantissa needs: a 128-by-64 divide at 64 bits for the 53- and 56-bit mantissas,
  64-by-32 at 32 bits for 16.16 fixed point and the 24-bit ones.
- **Divide by zero** (B's low *N* bits 0): DZ is set, OVF clear; the quotient reads all ones in its *N* bits and the
  remainder the dividend's low *N* bits (A's), as oocc's software divide answers (the owner, 2026-12-31).
- **Quotient overflow** (B not 0, the dividend's high *N* bits B or more, so the quotient would need more than *N*
  bits): OVF is set, DZ clear; the quotient reads all ones in its *N* bits, the largest it holds, and the remainder 0.
  A dividend whose high *N* bits are 0 never overflows, so a plain *N*-by-*N* divide writes those bytes 0 and needs no
  check.
- **At a narrower width,** the unit uses only the bytes the width names. A's and B's other bytes keep what was last
  written and read it back; the result's bytes past its width read 0: at 16 bits a product is `$120-$123` and
  `$124-$12F` read 0, a quotient is `$120-$121` and a remainder `$128-$129`. So a 32-bit operation costs what it would
  on a 32-bit unit: 4 bytes of each operand written, 4 or 8 read back.
- **The operands stay:** a start reads A, B and MDCTL as they are and changes none of them, so an operation repeated
  with a new B alone (one multiplier, many values) rewrites only B. The results and MDST hold until the next start.

**How an operation starts.** The write of B's high byte at the width, the last operand's last byte, starts it, with
MDCTL and A as they are then: write MDCTL (when it changes), then A, then B, its high byte last. A 16-bit store writes
its low byte first and its high byte second, as the 65C816 does for every store, so a word store to B's top two bytes
starts the operation with both of them in. A 16-bit read-modify-write writes its high byte first, so it is never used
on B. A write to any other byte, a byte of B's past the width (`$113` at 16 bits) included, starts nothing.

**No side effects on read:** every register reads what it holds, and reading a result twice gives it twice. So 8- and
16-bit loads and stores both work, and a 16-bit load of MDST reads `$132`'s `$FF` as its high byte.

**A result read before it is ready waits.** While an operation runs, any cycle of the CPU's to its own copy's block, a
read or a write, is held by RDY until the operation ends; nothing in the block changes under a reader, and an operand
written for the next operation lands after this one has read the old. There is no busy bit to poll. The cost is
*estimated, not built,* at the 71.59 MHz master's ticks, 7 to a CPU cycle (97.8 ns), counting from the end of the
cycle that writes B's high byte:

| Operation | Done after | The CPU waits, at most |
|---|---|---|
| multiply, any width | about 4 ticks: under one CPU cycle | never: an absolute load's data cycle is the 4th cycle after the store, 28 ticks on |
| divide, 16 bits | 17 ticks, 2.4 cycles | never |
| divide, 32 bits | 33 ticks, 4.7 cycles | 1 cycle, for a load straight after the start |
| divide, 64 bits | 65 ticks, 9.3 cycles | 6 cycles, likewise; fewer with any work between |

- **The multiplier works in parallel:** the part's 18 × 18 multipliers and an adder tree, registered over about 4
  ticks, so its answer is ready before the CPU can ask for it.
- **The divider is radix 2, one quotient bit a tick:** one tick to check for divide by zero and overflow (one compare
  of B with the dividend's high half), then *N* ticks of shift and subtract on a 65-bit adder, with no correction step
  (restoring). **Why radix 2, not radix 4:** radix 4 would halve the ticks and save at most 5 CPU cycles on a 64-bit
  divide, about 1% of the few hundred cycles a double's divide still spends in software around it; it costs two to
  three times the divider's logic (three compares a tick, or a digit-selection table) and puts three 66-bit carry chains
  in one 14 ns tick, where radix 2 has one. At 32 bits and under, the case of C, 16.16 fixed point and singles, radix 2
  costs a cycle at most.

**One copy for each CPU, at the same address** (the revision 6 pattern: [a copy for each
CPU](#revision-6-the-dual-816-cards-registers)). The whole unit has two copies, registers, results and the operation
running, and each CPU reads and writes its own; CPU 0's divide and CPU 1's run at once and never wait for each other.
Only the CPUs reach it: DMA's cycles, the Console card's and the bus spy's to `$F8D100-$F8D17F` read `$FF` and drop
writes, as no copy is theirs. Both copies reset to the table's values.

**Software's part.** Nothing saves or restores the unit: no kernel, no interrupt handler. A use of it runs with
interrupts off on its CPU, from its first operand's write to its last result's read (PHP and SEI, then PLP: 9 cycles),
so no interrupt or task switch on that CPU can come between, and an NMI or ABORT handler doesn't use it. A program
built to use the unit checks NB_ID once at its start and stops with a plain message on a bridge before `$D7`. With the
data bank register at `$F8`, the block is 16-bit absolute addresses `$D100` up. A 32-bit multiply, with MDCTL already
`NB_MD_W32` and the operands in the direct page:

```
        php
        sei                     ; this CPU's copy is ours until PLP
        rep #$20                ; a 16-bit accumulator
        lda opa                 ; opa, opa+2: A's 32 bits
        sta f:NB_MDA
        lda opa+2
        sta f:NB_MDA+2
        lda opb                 ; opb, opb+2: B's
        sta f:NB_MDB
        lda opb+2
        sta f:NB_MDB+2          ; $113 last, B's high byte at 32 bits: the multiply starts
        lda f:NB_MDP            ; the product's 64 bits
        sta prod
        lda f:NB_MDP+2
        sta prod+2
        lda f:NB_MDP+4
        sta prod+4
        lda f:NB_MDP+6
        sta prod+6
        plp
```

**In the FPGA** (*estimated, not built,* as the lock's figures are; what the rest of the chipset has in use isn't known
until its design is built). For each CPU's copy: the 64 × 64 multiplier is 16 of the part's 18 × 18 multipliers (four
by four limbs) and an adder tree of about 600-900 LUTs; the divider about 300-500 LUTs (the 65-bit subtractor, the
shift and the compare); the registers about 450 flip-flops (A 128, B 64, the result 128, the divider's working 128,
MDCTL and MDST); and the block's decode and RDY hold a few dozen LUTs. **Added,** both copies: **32 of the
LFE5U-45F's 72 18 × 18 multipliers** (about 44%; the chipset uses none of them today) and **about 2,000-3,000 LUTs**
of its about 44,000 (about 5-7%), with about 900 flip-flops. A multiplier half the speed from half the multipliers
(four limbs in two ticks) would still answer within a CPU cycle, and is the fallback if the multipliers are wanted
elsewhere.

**backplane.inc** names revision 7's registers `NB_` and their name: `NB_MDA`, `NB_MDB`, `NB_MDP`, `NB_MDQ`,
`NB_MDREM`, `NB_MDCTL`, `NB_MDST`. The values: `NB_ID_V7`, `NB_MD_WIDTH` (MDCTL's bits 1-0), `NB_MD_W16`,
`NB_MD_W32`, `NB_MD_W64`, `NB_MD_MUL`, `NB_MD_DIV`, `NB_MD_DZ`, `NB_MD_OVF`.

<a id="the-north-bridge-revision-4"></a>

#### What revision 4 carries, and what goes ####

**OO-2 (decided 2026-12-02, batch 2's dispositions),** within what the kickoff's 8 and batch 1 decided:

| Revision 4's | On the OO-2 | Why |
|---|---|---|
| The windows, VEC, WIN0H-WIN3H, VECH, MAP and AP8 | **gone** (batch 1) | the 65C816 reaches 16 MB by its own addresses |
| The window shadow (SHCTL, SHBLK, SHW0, SHW1H, SHEXIT) | **gone** (the kickoff's 8, batch 1) | it existed for the 6502's windows |
| The common hole (HOLE) | **gone** | [below](#the-common-holes-fate) |
| WAIT0-WAIT3, the per-module wait states | **gone** | every card asks by /WAIT; the bridge's one I/O wait state is fixed ([the bus](#wait-states-and-the-read-budget)) |
| MODE's TURBO | **gone** | the native clock is the only fast one |
| MODE's APPLE, STATUS, IRQL, IRQH | carried | IRQL and IRQH read a 16-line poll ([Interrupts](#interrupts)) |
| The RTC: RTCCTL, SEC-YEAR, RTCREG, RTCDATA, MSS | carried, unchanged | the kickoff's 8 |
| The random source: RNGST, RNGCNT, RNGDATA | carried, unchanged | the kickoff's 8 |
| The timebase: TBCTL, MS0-MS3, TBSUB | carried; TBSUB counts 10.23 MHz cycles | the kickoff's 8 |
| The millisecond mirror (MIRCTL) and the tick hook's divider (TBDIV) | carried | revision 4's stage 1; cheap, and each saves an interrupt a millisecond |
| Stage 4: vectored IRQs | **new** (IVBASE, IRQWHO) | the kickoff's 6 |
| The boot shadow, the ROM's pages, the flash's write enable | **new** (BOOTCTL, ROMPG0-ROMPG2, ROMCTL) | batch 1's dispositions 3 and 5 |
| The OO-1's I/O view and the system area's guard | **removed 2026-12-04** (the owner): EMUCTL was new, for OODOS 1.x's programs, which the OO-2 doesn't run | |
| A SNES mode, a dual-CPU CPU card | **reserved** (MODE's bit 2, `$40-$4F`) | the kickoff's 15 and 19. *The dual-CPU card's part superseded 2026-12-26: [revision 6](#revision-6-the-dual-816-cards-registers)* |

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
| 8 | the boot splash's image (32 KB), loaded into the video card by DMA ([the splash](#boot-splash)). *OO-2 (decided 2026-12-02, batch 4's dispositions): was "8-11, the boot splash's samples", which stay in the sound card's own flash* |
| 9-10 | the boot splash's sound: its samples and sequence (about 80 KB), loaded into the sound card by DMA ([the splash's sound](#the-splashs-sound)). *Decided by the owner, 2026-12-03 (option A); 9-10, not 9, decided as recommended the same day: the object is 82,426 bytes, more than a page (the emulator's sound work's open point 4)* |
| 11 | free, erased (batch 4's dispositions) |
| 12-31 | free, erased: 1.25 MB for later (a SNES mode's support, the network boot, OODOS in ROM) |

<a id="emulation-mode-the-oo-1s-io-view-and-the-system-areas-guard"></a>

#### Emulation mode's controls: removed ####

**Removed 2026-12-04** (the owner, reversing the kickoff's 12): EMUCTL (IOVIEW, the OO-1's I/O view at
`$00C000-$00C7FF`; SYSRO, the system area's guard; ABORT, pulling ABORTB on a guarded write) and the bank-0
relocation register it left for later. They existed for OODOS 1.x's programs, which the OO-2 doesn't run. Offset
`$03` is free.

<a id="the-common-hole"></a>

#### The common hole's fate ####

**OO-2 (decided 2026-12-02, batch 2's dispositions): the common hole goes as a remap.** The
kickoff keeps it "in kind" (its 8). What it did on the OO-1, and what is left of each on a flat map:

| The OO-1's hole | On the OO-2 |
|---|---|
| One copy of common memory (`$F800-$FFFF`), whatever block W3 held: no block needed its own | **No job left.** There are no windows: `$00F800-$00FFFF` is always the same RAM, and a far call is a `JSL` to any bank |
| The vectors common memory's, whatever VEC held | **No job left.** The 65C816 takes every vector from bank 0, and bank 0 is always bank 0 |
| RO: the CPU's writes into common memory dropped | **Gone.** It was kept in kind as EMUCTL's SYSRO, for OODOS 1.x's programs; **removed 2026-12-04** (the owner) with them |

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
- **Dual-816 (2026-12-26):** on revision 6 MSF, OVR and MSIE are each CPU's own, so each CPU takes and acknowledges
  its own tick as ID `0xD`. SYNC, the counter, TBSUB's count, TBDIV and MIRCTL are shared.

**The millisecond counter.** MS0-MS3 hold a 32-bit count, low byte first, cleared at a hard reset and started at
/RESET's release; a /RESET pulse (entering Apple IIe mode) leaves it running. It goes round after 2³² ms, 49.7 days.
Reading MS0 latches MS1-MS3 and TBSUB, so the bytes are one moment's: read MS0 first, and don't let another reader
in between. (On revision 6 each CPU has its own latch, so the other CPU is never such a reader.)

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
the hidden RAM. On DMA's revision 5 the four bytes go as two word writes that may not land together, so software on
the dual-816 card reads MS0-MS3 instead (the owner, review round 1: [revision 5](#revision-5-alongside-the-cpus)).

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
and a /RESET pulse ([mode switching](#mode-switching)). **OO-2 (decided 2026-12-02, batch 5's dispositions):** the rest of this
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
  with the CPU, as a IIe's is. **Decided 2026-12-02 (batch 5's dispositions):** the bridge counts it, where the OO-1's
  text had the video card drive it; the card's display isn't locked to the CPU ([Video's Apple II
  modes](#apple-ii-modes)), and the emulator already counts it in CPU cycles.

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

**The video side** (the character set by APPLE_CHARS, the colours, the modes) is the video card's
([Video's Apple II modes](#apple-ii-modes)).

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
| Not the 608A | the 608A can disturb a shared bus at low clock rates, and its timing differs; the bill of materials says 608B | **Decided** (with the part) |
| Who drives it | the north bridge: wake, the fixed Random command, polling, the read, the CRC check, sleep | **Decided** (the bridge); the sequence the OO-1's, **carried** (its timing the bench's) |
| Software's view | a 32-byte pool behind three registers, RNGST, RNGCNT and RNGDATA at `$19-$1B` | **Decided** (batch 2's 1) |
| The lock | the bridge reads the configuration zone's lock byte at power-on and never draws from an unlocked chip | **Decided** (carried) |
| Writes to the chip | none, ever: the bridge sends only Random, one Read and the wake/sleep sequences | **Decided** |
| Software | the registers are the system's; OODOS 1.0's function 78 offered them to programs, and OODOS 2.x's offer is oodos's | carried |
| Throughput | about 26 ms a draw of 32 bytes at the planning figure, so about 1,200 bytes a second | an estimate, **the bench's** to measure |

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

**Which variant (decided, [Q1](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions)).** Microchip sells three provisioned flows; each fixes the address:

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
([Q2](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/oodos.md#the-random-sources-questions); "Real-time clock" says the same).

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
3. **The diagnostics look at the bytes** ([diag.md's NB8](diag.md#the-north-bridge-and-the-clock)): a draw whose 32 bytes are one value, or a 4-byte group repeated,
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
| CRC-16 | polynomial, bit order unknown | polynomial `$8005`, register starts at 0, over the count and packet; each byte fed least significant bit first; no final reflection; sent low byte first | [S2](#sources) 4.1; [S5](#sources) `atCRC` | settled; check values in "The random source in the emulator" |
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

**Carried (decided 2026-12-02, batch 6's dispositions: [the emulator](#the-device-models)):** ooe-6502's model of the chip (`atecc608`, asleep or awake, the watchdog, the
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

**Dual-816 (2026-12-26).** On the dual-816 card the CPUs' RAM cycles (`$000000-$EFFFFF`) and their flash cycles are the
CPU card's own and make no backplane cycle; the backplane shows them only as MONSEL's copies
([the copies](#monsel-the-copies-on-the-backplane)). The aperture's and the cards' I/O cycles go to the backplane as
above; the bridge's and the DMA controller's own blocks (`0xD`, `0x8`) never do.

**A module's 4 KB block** (module *n* at `$F80000 + n × $1000`):

- **`+$000-$07F`: the OO-1's 128-byte register block,** each card's registers where the OO-1 had them at
  `$C000 + n × $80`, and **its ID byte at `+$07F`** (`IO_ID`), card type and revision, so the ROM probes the 16 blocks for
  fitted cards as before. A card's OO-1 registers kept their offsets, moved by `IO_BASE + n × $1000 - $C000 - n ×
  $80`; batches 4 and 5 set each card's equates, and batch 3 the device protocol's, which every protocol card shares.
  *The layout's history:* the OO-1's offsets were kept so that an OO-1 view of the I/O could serve OODOS 1.x's
  programs. That use was **removed 2026-12-04** (the owner); no card keeps its OO-1 registers here for compatibility
  now, and the cards' layouts stay as they are.
- **The ID byte is the hardware** (the owner, 2026-12-05): its high nibble is the card's type, its low nibble the
  board's revision, raised only when the board changes (a part, the logic in a CPLD or an FPGA that ships with the
  board, a connector). A change to a card's firmware never raises it: the firmware reports its own version and
  features ([the firmware's version and features](#a-cards-firmware-version-and-features), below it). **A board
  revision only adds:** a later revision keeps every register, bit and value of the one before with its meaning,
  adding only in what was reserved or behind a bit software sets. So software accepts "revision *N* or later"
  (`>=`, never `=`), drives a later revision as the one it knows, and says so. A change that can't keep a meaning is
  a new card type, or goes to the owner first.
  *(The USB card's Caps Lock was first made revision 3, `$B3`, on 2026-12-05, and withdrawn the same day before any
  release: a firmware feature shouldn't spend one of a card's sixteen revisions, and the change left OODOS 2.0
  without a keyboard on the new card. It is the USB firmware's 1.1 feature; the card is `$B2`
  ([plans/firmware-versions.md](https://github.com/jeffersonjhunt/oo-2/blob/1cc53a5dc7d252a232af5ccad74060defad900c2/hw/plans/firmware-versions.md)).)*
- **A register card with firmware reports its version and features** under the ID byte, at `+$07C-$07E`
  ([below](#a-cards-firmware-version-and-features)); a card with no firmware reads `$FF` there.
- **`+$080-$FFF`: the device protocol's** (**OO-2 (decided 2026-12-02, batch 3's dispositions)**:
  [the device protocol](#the-protocols-registers) lays it out): its registers at `+$080-$0BF`, the command ring
  at `+$400-$7FF` and the event ring at `+$800-$FFF`, the rest reserved. A card that doesn't take the protocol
  answers nothing there, so its `+$080` reads `$FF`, which is how the ROM tells the two kinds apart.
- **A card decodes A0-A11 in full,** with PS0-PS3 its ID, /MEM, /DMA and /IACK high. An address in its block where it
  has no register reads `$FF` (the data lines' pull-ups) and drops writes. No card aliases its 128 bytes across the
  block, so the block's upper part stays free for the protocol.
- **Two IDs are the CPU card's:** `0x8`, the DMA controller (`$F88000`), and `0xD`, the north bridge (`$F8D000`).
  No card answers them: the CPU card serves those cycles itself, and the backplane sees the cycle with no card
  driving data (revision 5; on revision 6 and DMA's revision 5 the backplane doesn't see them at all).
- **`0xF` is never a card's:** it is the idle bus's ID, the value PS0-PS3's pull-ups give. So `$F8F000-$F8FFFF` is a
  block no one answers.
- **With the data bank register at `$F8`,** code reaches every card's registers by 16-bit addresses, `$n000` up for
  module *n*, as batch 1 said.

**Bus masters reach I/O.** On the OO-1 the I/O hole was decoded from the CPU's address, so a bus master driving
physical addresses (the Console card, the bus spy) couldn't reach a card's registers (the OO-1's open question 1).
On the OO-2 I/O has physical addresses: a master that drives `$F8xxxx` with /MEM high and PS0-PS3 from A12-A15 makes
the same I/O cycle the bridge would.

<a id="a-cards-firmware-version-and-features"></a>**A card's firmware version and features** (**OO-2 (decided
2026-12-05,** the owner's "as recommended": [plans/firmware-versions.md](https://github.com/jeffersonjhunt/oo-2/blob/1cc53a5dc7d252a232af5ccad74060defad900c2/hw/plans/firmware-versions.md))). "Firmware"
is the card's program that can change without changing the board: the card's logic, whatever implements it, when
that logic is a program in the card's own flash. The protocol cards report theirs in `DP_FWVER` and `DP_FEATURES`.
A register card with firmware reports it in the three bytes under its ID byte:

| Offset | Name (backplane.inc) | Access | What |
|---|---|---|---|
| `+$07C` | `IO_FWMAJ` | read | the running firmware's major version, 0-254. **`$FF`: the card has no version registers** (its firmware predates them, or it has no firmware) |
| `+$07D` | `IO_FWMIN` | read | its minor version, 0-255; meaningful only when `IO_FWMAJ` isn't `$FF` |
| `+$07E` | `IO_FWFEAT` | read | bits 0-6: the firmware's features, numbered by each card type (1: it has it); bit 7 `IO_FWF_MORE`, reserved, 0. Meaningful only when `IO_FWMAJ` isn't `$FF` |
| `+$07F` | `IO_ID` | read | the card's type and **board** revision |

Writes to the first three are ignored. `IO_FW_NONE` is `$FF`.

| Card | ID | Firmware? | Where its version is |
|---|---|---|---|
| USB | `$B2` | yes: an RP2350 running TinyUSB, its front end answering the bus | `+$07C-$07E` (firmware 1.0 on; [the USB card's firmware](#the-usb-cards-firmware)) |
| SD | `$72` | yes: an RP2350, IDE-style registers | IDENTIFY's sector, `$006-$007`; `+$07C-$07E` with its next firmware (deferred) |
| Video, sound, the OO-AP | `$93`, `$A3`, `$51` | yes: the device protocol's front end | `DP_FWVER`, `DP_FEATURES` |
| Serial, the Console card, the Disk II | `$61`, `$E2`, `$C1` | no: fixed logic in a CPLD | the ID byte only |
| DMA, the north bridge | `$84`, `$D5`; on the dual-816 card `$85`, `$D6` (`$D7` with the multiplier) | no: the CPU card's logic, with no field update designed | the ID byte only. DMA's `+$07C-$07E` aren't the firmware's: they are channel 7's CARD, a reserved byte and CONTROL ([DMA registers](#dma-registers)), so software reads no firmware version from these two IDs |

A CPLD's or an FPGA's configuration that goes out only with the board is part of the board: changing it is a board
revision.

**How software reads them:**

1. The ID byte at `+$07F`: `$FF` is an empty slot. Its high nibble is the card's type, its low nibble the board's
   revision.
2. `DP_MAGIC` at `+$080`: "DP" is a protocol card, whose firmware is `DP_FWVER`'s and `DP_FEATURES`'s. `$FF $FF`
   is a register card: go on.
3. `IO_FWMAJ`: `$FF` means no version and no features (take the features as 0). Otherwise `IO_FWMAJ.IO_FWMIN` is the
   version and `IO_FWFEAT` the features.
4. Use a feature only when its bit is set. Show the version; don't make decisions by it.

`$FF` means "none", not 0, because on every card an offset with no register reads `$FF` (the data lines' pull-ups),
so firmware written before this convention, and cards with no firmware, already read as "none"; and 0 is a real
major version (the SD card's firmware is 0.2). A major version therefore stops at 254. Bit 7 of `IO_FWFEAT` is kept
back: a firmware that needs an eighth feature sets it and gives `+$07B` a meaning as `IO_FWFEAT2`, with the same
rule; without bit 7 to say so, `+$07B`'s `$FF` on older firmware would read as "every feature".

**The rules that go with them:**

- **The firmware only adds,** as the protocol's versioning does. A later firmware keeps every register, bit and value
  of the one before with its meaning. It adds only in reserved space (a register at an offset that read `$FF`, a bit
  that read 0), and **every addition has a feature bit**. A new register is present only when its feature bit is
  set; otherwise it reads `$FF` and drops writes, as before. Software checks the bit, never the register.
- **A firmware never needs a new board revision,** and a new board revision may need a new firmware: the ID byte
  changes only with the board.
- **On a card whose front end is its firmware's** (the USB and SD cards: the RP2350 answers the bus), the firmware
  can add registers. On a card whose registers are a CPLD's, only the board can.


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
5. **The rest,** the ROM work's: the cards found by their ID bytes, the screen, the splash (its image by DMA from its
   flash page into the video card; its sound by DMA from page 9 into the sound card: the owner, 2026-12-03,
   option A), the monitor, and the boot from the SD card, as the OO-1's ROM did them. **OO-2 (decided 2026-12-04,
   OODOS 2.x's D7):** the OS boot loads `BOOT.BIN` from the SD card's FAT volume through the card's MOUNT and LIST,
   after the banner, a key skipping it to the monitor, and calls it with a pointer to a versioned boot record (the
   BIOS's version, the RAM, the card table, the boot device, the Console card's switches, the screen), which the
   booted system takes as advice. Its form, the call and the record's bytes: [bios.md, "The OS
   boot"](bios.md#the-os-boot). The booted system leaves by the ROM's frozen entries whatever it did with bank 0 (BIOS 0.8):
   [bios.md, "Leaving to the ROM"](bios.md#leaving-to-the-rom).

The ROM never needs to run from RAM: the system runs from RAM, and the ROM's code runs in place at one wait state a
cycle (the fixed page always; the slots as their pages are switched in). With the RAM card out or failed, the ROM
still runs, so its diagnostics can name a bad RAM card, as on the OO-1 (on the dual-816 card, a bad RAM part on the CPU
card).

<a id="starting-cpu-1"></a>**On the dual-816 card: starting CPU 1** (**decided 2026-12-26,** the design's section 7;
the registers are [revision 6's](#revision-6-the-dual-816-cards-registers)):

1. A reset clears CPUCTL, so CPU 1 is held in reset. CPU 0 boots as above.
2. CPU 0 turns the boot shadow off, writes START1, then sets RUN1.
3. CPU 1 fetches its reset vector. The FPGA answers with START1 and sets SEEN.
4. CPU 1 runs from START1 in emulation mode, bank 0. It enters native mode, then sets its stack and IVBASE.

**With no CPU 1:** SEEN stays 0, and PARKED reads 1 whenever RUN1 and PARK1 are both set, as it does when CPU 1 has
stopped, so PARKED alone doesn't say a CPU 1 is there. After about 1 ms, OODOS clears RUN1 and carries on with one CPU. An empty socket and
the emulator's switch look the same to software ([the dual-816 card in the
emulator](#the-dual-816-card-in-the-emulator)).

**From the bus spy (override)**

1. The bus spy holds /RESET low and asks for the bus by RDY; the CPU card's arbiter grants it by the external grant
   cycle ([taking the bus](#taking-the-bus-the-cpu-cards-grant)), and the spy pulls BE, driving its own cycles with
   /MEM and /OE high, RWB a read and PS0-PS3 `0xE` in the cycle it takes it.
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
([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md)); **a bit in a channel's registers sends its top-megabyte addresses to the RAM under it**
(batch 1's 9); **DMA reads any flash page directly** (batch 1's 3). **OO-2 (decided 2026-12-02, batch 2's dispositions):** the register
map below, the space bytes that carry those two, and the ID.

It stays **on the CPU card,** beside the north bridge (the OO-1's decision of 2026-11-14), with module ID `0x8`, so
its registers are the block at `IO_BASE` + `$8000`, `$F88000` (`DMA`). What carries over from the OO-1's revision 3
unchanged: the eight channels with fixed priority (channel 0 highest); CARD per channel naming the module a channel
serves, and WIDE; the request poll on /DREQ, the grant by the module's ID with /DMA, the fly-by transfer; single,
demand and block transfers, and memory to memory; DEC, HOLD and AUTO; TC with the last transfer; STATUS, ABORT, REQ,
IEN and ACTIVE; BURST; channel 7's millisecond mirror. The OO-1's revisions 1 and 2 are not carried: oo-1 v1.0.1
keeps them.

**Dual-816 (decided 2026-12-26):** on the dual-816 card the controller is **revision 5** (`$85`), in the FPGA, and runs
alongside the CPUs ([below](#revision-5-alongside-the-cpus)). Revision 4 stays as this section describes it, for the
frozen kits `oo2/0.1` to `oo2/0.15`.

<a id="the-dma-controller-revision-3"></a>
<a id="the-dma-controller-revision-2"></a>

### DMA registers ###

**OO-2 (decided 2026-12-02, batch 2's dispositions).** Channel n's registers are the 16 bytes at `DMA` + `$10 × n` (`DMA_B0`-`DMA_B7`),
at revision 3's offsets; the shared registers sit in the spare bytes, where revision 3 had them. The two new
registers take two of revision 3's reserved bytes.

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$n0`-`$n2` | ADDR | read/write | channel n's address, 24 bits, low byte first: the memory side of a fly-by, the source of a copy. Reading gives the current address. It counts within its space: 24 bits, or 21 in the flash |
| `$n3` | **ASPACE** | read/write | **new:** ADDR's space. **Bit 0 RAM:** ADDR's addresses in the top megabyte are the RAM card's, by /TOPRAM ([the bus](#the-ram-under-the-top-megabyte-topram)). **Bit 1 FLASH:** ADDR is an offset into the CPU card's 2 MB flash, the page in bits 20-16; reads only. Both set: reserved, as 0; a reserved value reads back as written (decided 2026-12-03, the emulator's M3, point 1). Bits 7-2 read 0. 0 at reset: the CPU's view, the aperture at `$F00000` and the ROM's region as the flash's fixed page and slots |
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
| `$7E` | CONTROL | read/write | bit 0 the master enable; bits 6-4 BURST, the CPU given a cycle every 2^BURST transfers, 7 no limit. Resets to `$70`: no limit, DMA off. On revision 5, BURST limits how long a CPU waits for the backplane ([below](#revision-5-alongside-the-cpus)) |
| `$7F` | ID | read | **`$84`**: module 8, revision 4, the OO-2's; **`$85`** on revision 5, the dual-816 card's |
| the rest of `$00-$7F` | | | reserved: read `$FF`, writes ignored |

**CARD's reset values** are revision 3's: channel 0 `$07` (mass storage), 1 `$09` (video), 2 `$0A` (sound), 3-7
`$08` (none; 3 for the memory-to-memory copies, 7 for the mirror). /RESET also clears IEN, ASPACE and DSPACE, and
puts CONTROL at `$70`. **backplane.inc** names channel 0's registers and the shared ones `DMA_` and the name: `DMA`, `DMA_ADDR`,
`DMA_ASPACE`, `DMA_COUNT`, `DMA_MODE`, `DMA_CTRL`, `DMA_DEST`, `DMA_DSPACE`, `DMA_CARD`, `DMA_STATUS`, `DMA_ABORT`,
`DMA_REQ`, `DMA_IEN`, `DMA_ACTIVE`, `DMA_CONTROL`, `DMA_ID`; a channel's block is `DMA_BLOCK`, and channel n's
register is the name plus DMA_Bn: . The values: `DMA_ID_V4`, `DMA_ID_V5` (revision 5's), `DMA_B0`, `DMA_B1`, `DMA_B2`, `DMA_B3`, `DMA_B4`,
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
  the latch. That is the takeover cycle, one a take. *(**Superseded 2026-12-26** on the dual-816 card, the owner's
  D7: revision 5 stops neither CPU ([below](#revision-5-alongside-the-cpus)). Kept for the frozen kits `oo2/0.1` to
  `oo2/0.15`, whose revision 4 does it.)*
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

**The Console card and the bus spy** remain bus masters beside it (EXAM, DEP, the spy's loads): each asks by RDY,
and the CPU card's arbiter grants by a cycle on the bus, the external grant, before it pulls BE
([the cycles](#taking-and-giving-back-the-bus), [taking the bus](#taking-the-bus-the-cpu-cards-grant)). While an
external master holds the grant, the controller starts no take.

### Revision 5: alongside the CPUs ###

**Dual-816 (decided 2026-12-26, the owner's D7, confirmed by Q4):** RAM-to-RAM copies always run alongside the CPUs,
with no compatibility bit (only OODOS and the BIOS drive the controller: searched 2026-12-26). *New* in the design:
the controller becomes **revision 5, ID `$85`,** because its behaviour changes. Revision
5 keeps every register and value of revision 4; its change of behaviour is the owner's decision, which the ID byte's
rule leaves to the owner ([module decode](#module-decode)). Revision 4 stays for the frozen kits.

| Transfer | Words | What it holds up |
|---|---|---|
| Card to or from RAM (fly-by) | up to 20.5 MB/s | the backplane |
| RAM to RAM | about 10.2 MB/s: two accesses, so two cycles, a transfer | nothing |
| Card or RAM to the aperture | up to 20.5 MB/s | the backplane |

- **The CPUs no longer stop** for a take. RDY and BE stay high.
- **Cards see no difference:** the request poll, the grant, fly-by and TC are as now, and take the same cycles. The
  RAM's side of a fly-by is the CPU card's, answered in a DMA slot.
- **The RAM's side of every transfer** takes DMA's slots by the credit rule
  ([the RAM on the dual-816 card](#the-ram-on-the-dual-816-card)): exactly one access per CPU cycle on average, so a
  copy takes as long as it does today. DMA's writes to RAM wait only for a byte a CPU's locked instruction holds
  ([the lock](#the-lock)); its reads never wait.
- **BURST** now limits how long a CPU waits for the **backplane.**
- **Software must wait for terminal count** (STATUS or its interrupt) before using a RAM-to-RAM copy's result.
  OODOS's `k_copy` (`oodos2/kernel/blk.s`) and the BIOS's copies (`backplane/bios/cards.s`) already poll STATUS.
- **The millisecond mirror** (channel 7) is written as two word writes, with no promise that they land together
  (the owner, review round 1, dropping the design's back-to-back rule). Software on the dual-816 card reads the
  bridge's MS0-MS3 instead, which answer with no wait and have a read latch for each CPU: read MS0 first
  ([the timebase](#the-timebase)). The frozen kits keep the mirror as now. **Proposed (S1):** with channel 7's ADDR
  odd, the bytes go as WIDE's rule has it, a byte, a word and a byte. **Proposed (S1, round 1), for OODOS's K1:**
  `k_ms_read` reads MS0-MS3 when NB_ID is revision 6 or later, and the mirror with the bridge's revision 5 (the
  frozen kits, with DMA revision 4).
- **A take** goes in the backplane's one order, after what is queued when it asks (the owner, review round 1:
  [the queue](#the-backplanes-write-queue)), so a channel started after a CPU's aperture or I/O writes sees them. It
  then runs up to its BURST limit before the CPUs get the backplane in turn, and a gap inside a take makes no new
  takeover or request poll (the owner, review round 2, keeping the design's rule).
- **Apple IIe mode** holds the controller idle, as now.


## The device protocol ##

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)'s 13a):** one device protocol for the smart cards: the video and
sound cards, and later the Ethernet card and the OO-AP. It has identification, a memory size register, a command area,
an event queue, DMA into and out of card memory, and two firmware images in the card's flash, so OODOS 2.x has one
driver shape for every smart card. **OO-2 (decided 2026-12-02, the kickoff's 13b-13d):** the video card keeps a 512 KB
aperture that is a contract on surfaces, the sound card keeps no aperture, and both have 8 MB (32 MB since oo-2
issues 39 and 51: [managing card memory](#managing-card-memory)). **OO-2 (decided
2026-12-02, batch 3's dispositions):** everything else in this section: the layout in a card's block, the records, the
rings, handles, the firmware's update and fallback, discovery, versioning, and which other cards take it (its open
points 1-22, all as recommended). The emulator's base is batch 6's ([Emulator](#the-device-models)), decided 2026-12-02 (batch 6's dispositions). The OO-AP's port was batch 5's, decided 2026-12-02 (batch 5's dispositions: [The OO-AP](#the-oo-ap)). The video card's registers and surfaces' formats, the sound card's
objects and the class feature bits were batch 4's, decided 2026-12-02 (batch 4's dispositions).

The protocol takes its shape from the OO-1's sound card revision 3 ([Sound](#sound)), the one device the OO-1
already drove by commands: a device with features, commands in, events back, data in by DMA, firmware in two flash
images, MEMSIZE, and "a caller never knows what is inside it". What changes is what a second and third card ask of it:
the command and event areas become rings in the card's block rather than byte ports, card memory is named by
handles, data goes out as well as in, and the common commands, events and errors are shared by every card, each
card's own beside them.

### Which cards take it ###

| Card | The protocol | Why |
|---|---|---|
| Video | **yes** (the kickoff's 13a) | draw commands (fill, blit, text, copy, read-back), surfaces, 32 MB of memory, firmware. Its display registers stay registers, in its first 128 bytes; **decided 2026-12-02 (batch 4's dispositions, [Video](#video)):** they name surfaces by handle, latched at vertical blank, not card addresses, and the protocol's transfers (with a rectangle write of the card's own) replace the PADDR/PSTEP port |
| Sound | **yes** (13a) | revision 3 was already this shape; its commands and events become the protocol's records. **Decided 2026-12-02 (batch 4's dispositions, [Sound](#sound)):** its typed loads (tunes, samples, music, streams) become handles in the same memory, its command and event numbers kept in the class's ranges, JAM in its own error codes |
| Ethernet | **yes, when it is designed** (13a, the kickoff's 18) | socket-like commands, received data and connections as events, buffers in card memory |
| The OO-AP | **yes** (13a, the kickoff's 17) | **decided 2026-12-02 (batch 5's dispositions, [The OO-AP](#the-oo-ap)):** its job ring becomes the protocol's command ring and its vector memory handles (HOSTIN and HOSTOUT become MEM_WRITE and MEM_READ, its microcode overlays a command of its own, its memory range in the top megabyte dropped); its scalar registers stay registers, in its first 128 bytes, for speed |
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
| `$090-$091` | DP_MEMSIZE | read | card memory, in 64 KB units: 512 for the video and sound cards' 32 MB (oo-2 issues 39 and 51; 128 for the kickoff's 8 MB, 13d, until then). Software reads it and never assumes a size |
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
`DP_MA_CLEAR`, `DP_MA_MAPPABLE`, `DP_MA_BANK` and `DP_IDENT_LEN`; the events `DP_EV_REPLY`, `DP_EV_XFERDONE`, `DP_EV_FWRESULT`,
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
| `$10` | MEM_ALLOC | +0-1 a handle, the host's choice, 1-65,535; +2-5 the size in bytes; +6 flags: bit 0 CLEAR (zeroed), bit 1 MAPPABLE (it may be given an aperture address), bit 2 BANK on a card whose class has it (the video card's firmware 1.1, [BANK](#bank-surfaces); elsewhere reserved, 0); +7 reserved, 0 | +0-3 the size given (the request rounded up to the card's unit) |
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
  for the sound card ([DMA registers](#dma-registers)); the OO-AP's is 4 under OODOS; the Ethernet card's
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
carries it (its point 9); the surfaces' formats are **decided 2026-12-02, batch 4's dispositions** ([the video
card's](#card-memory-and-surfaces)).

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
- **The aperture is the card's to map.** Which part of the card's 32 MB a surface's bytes are, and whether a surface
  keeps its aperture address across MEM_UNMAP and MEM_HOST, is the card's; a program keeps no address past the
  MEM_HOST that gave it. 512 KB of aperture against 32 MB of surfaces means not every surface can be mapped at once:
  `E_APERTURE` says there is no room, and MEM_UNMAP makes some.
- **A card without an aperture** (the sound card, the kickoff's 13c) has DP_FEATURES's APERTURE clear and refuses
  MEM_HOST with `E_UNKNOWN`; MAPPABLE is refused with `E_PARAM`.

### Managing card memory ###

- **The size:** DP_MEMSIZE in 64 KB units, **512 for the video and sound cards' 32 MB**, with no smaller versions;
  software reads it all the same. *Changed (the owner, 2026-12-21 and 2026-12-23, oo-2 issues 39 and 51):* the
  kickoff's 13d gave both 8 MB, DP_MEMSIZE 128, which the frozen kits `oo2/0.1` to `oo2/0.17` keep; a program that
  reads DP_MEMSIZE and MEM_INFO, as the protocol asks, runs on either. Nothing in the protocol is bounded by 8 MB: a
  handle's size, an offset and a length are 32 bits, and MEM_INFO's counts and IDENTIFY's free memory are bytes in 32
  bits. Part of card memory is the card's own (scan-out's buffers, a stream's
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
firmware has it, so a driver tests the bit, not the version. **Decided 2026-12-02, batch 4's dispositions** (batch 3's
19; [sound](#features-and-errors), [video](#video)): the sound card's byte 2 is revision 3's FEATURES byte as it was
(two SIDs, the 6510, the ES5503, raw PCM, MP3, the EQ, the vis page), its byte 3 revision 3's FEATURES2 with **MOD
playback** (the kickoff's 16) and **a SNES sound core, reserved** (15) beside them; the video card's has **the draw
commands**, **the Apple II modes** and **a SNES mode, reserved**.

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
and `sound_fw`, the firmware) is most of it already, split along that line. Batch 6 details it
([the device models](#the-device-models), decided 2026-12-02, batch 6's dispositions).



## Video ##

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)'s 7, 13a, 13b, 13d and 15):** the video card carries over with
revision 2's register model; it takes [the device protocol](#the-device-protocol) for its draw commands (fill, blit,
text, copy, read-back), its memory and its firmware; it has **8 MB** of card memory, with no smaller version (**32 MB**
since the owner's decision of 2026-12-21, oo-2 issue 39: [card memory](#card-memory-and-surfaces)); it keeps a
flat **512 KB aperture**, `VIDEO_APERTURE`, which is a contract on surfaces, not on the card's layout; its Apple II
modes stay, watching main RAM; and a SNES mode is reserved in its mode registers. **OO-2 (decided 2026-12-02, batch 2's
13 and batch 3's 9, 13 and 21):** an aperture read takes one built-in wait state and a write none; a surface is a handle
with an aperture address, given to the host by MEM_HOST; the display registers name surfaces by handle, not by card
address; the protocol's transfers replace revision 2's port; DMA channel 1 is the card's. **OO-2 (decided 2026-12-02,
batch 4's dispositions):** everything else in this section. Batch 4's open points were those choices, all decided as
recommended.

**What carries, and what changes.** Kept from the OO-1's card: the one VGA timing; two layers of eight types, 64
sprites, a 256-entry palette and a border, with every rule the OO-1 decided for drawing them; the latching at vertical
blank; the interrupts at vertical blank, at a chosen line and on a collision; bitmap 640, direct 640 and the
full-resolution sprites (the OO-1's video640.md and sprites640.md, now part of the card's definition); the Apple II
modes; the boot splash. Changed: the registers name surfaces by handle where they named card addresses; the aperture
is 512 KB and flat, its four slots gone; the port (PADDR, PDATA, PSTEP, PCTL) gives way to the protocol's transfers
and a rectangle transfer of the card's own; the card draws for itself, by commands; MEMSIZE moves to the protocol's
DP_MEMSIZE; the splash's image comes from the system flash. Revision 1 (the snooped banks 8-B) and revision 2's 2 MB,
slots, port and frozen memory layout are the OO-1's, and oo-1 v1.0.1 keeps them.

### The card at a glance ###

| | |
|---|---|
| Module | `0x9`; its block at `IO_BASE` + `$9000`, `$F89000` (`VIDEO`) |
| ID byte (`+$07F`) | **`$93`**: module 9, revision 3, the OO-2's register model (revision 2's in kind, [below](#video-registers)) |
| The protocol | DP_CLASS 1, video; DP_VENDOR `$4F4F`; **DP_DEVICE `$0093`** (`VIDEO_DEVICE`); DP_HWREV 1; DP_MEMSIZE 512, 32 MB (128, 8 MB, on the kits `oo2/0.1`-`oo2/0.17`); DP_QUEUES `$01` |
| Card memory | 32 MB, named by handles; surfaces are handles with a shape ([below](#card-memory-and-surfaces)) |
| The aperture | `$F00000-$F7FFFF`, 512 KB, flat: the surfaces the host holds ([below](#the-aperture)) |
| DMA | channel 1, CARD `$09` from reset; DP_DATA takes words (WIDE) |
| Interrupts | vectored, its entry at IVBASE + 4 × 9; the card's own vertical blank, line and collision show as DP_ISR's OWN |
| Output | 640×480 at 60 Hz from reset, as on the OO-1; the card's other modes by [SCREEN](#screen-modes) |
| Firmware | two images in the card's flash, [the protocol's](#firmware); 1.2 the current, [its versions](#the-video-cards-firmware) |

The output is the OO-1's decision, kept as the default: 640×480 at 60 Hz, which matches the Apple II's frame rate,
and native use mostly an OS and games, so the card has tiles and sprites. *Decided (the owner, 2026-12-17, oo-2
issue 17):* the card lists the modes it has, 640×480 and 800×600 at 60 Hz on this one, and a program chooses one
([screen modes](#screen-modes)); reset, the splash and the Apple II modes stay at 640×480. The card's hardware (the
part, card memory, the outputs) is [video-card-hw.md](video-card-hw.md).

### Card memory and surfaces ###

**Card memory** is 32 MB (DP_MEMSIZE 512). *Changed (the owner, 2026-12-21, oo-2 issue 39: "just push it to 32mb"):* the
kickoff's 13d gave 8 MB (DP_MEMSIZE 128), which the kits `oo2/0.1` to `oo2/0.17` keep, and the card's part has had 32 MB
all along ([video-card-hw.md](video-card-hw.md#card-memory-sdram)). The bandwidth doesn't change, and nothing a program
does changes but what MEM_INFO reports free: handles, offsets and lengths are 32 bits, APBASE's 64 KB units reach all of
it, and the aperture and BANK are as they were. Part of the 32 MB is the card's own: the Apple II modes' copy of banks
`$00` and `$01` and their character set ([below](#apple-ii-modes)), and whatever the card keeps for scan-out and its
draw engine. MEM_INFO says what is free. Everything else is named by handles, the protocol's rule: OODOS, the ROM and
the monitor ask for what they need, the console's palette, font and text included, and nothing is at a fixed
card address. The OO-1's frozen layout (OODOS's region at `$000000`, Apple II mode's at `$1C0000`) goes with it.

**A surface** is a handle with a shape: a width, a height and a pixel format. SURF_ALLOC makes one; MEM_ALLOC makes a
plain handle, bytes with no shape. Both are handles like any other, so MEM_WRITE, MEM_READ, MEM_COPY, MEM_FILL,
CHECKSUM, MEM_HOST and the card's own commands take them, and the display registers name them.

**The surface formats:**

| Code | Name | A pixel | Where in a row |
|---|---|---|---|
| 0 | | none: a plain handle (MEM_ALLOC's), bytes with no shape. SURF_ALLOC refuses 0 (`E_PARAM`) | |
| 1 | I1 | 1 bit: a choice of two palette entries, as mono's | 8 to a byte, the leftmost pixel in bit 7 |
| 2 | I4 | 4 bits: a palette index, or with an offset 16 colours of it | 2 to a byte, the left pixel in the high 4 bits, as VERA's |
| 3 | I8 | a byte: a palette index | a byte each |
| 4 | RGB444 | a word, `$0RGB`, low byte first: byte 0 `GGGGBBBB`, byte 1 `0000RRRR`, the palette entry's layout. Bit 15 set (`$8000`) is transparent; bits 14-12 are ignored when read and written 0 | 2 bytes each, little-endian |
| `$80-$8F` | | reserved for [the SNES mode](#the-snes-mode-reserved): its planar tiles of 2, 4 and 8 bits and its 15-bit colour | |
| others | | reserved: `E_PARAM` | |

- **The pitch,** the bytes from one row to the next, is fixed by the width and the format, so a host knows it without
  asking: **the width × the format's bits, rounded up to a multiple of 16 bits**, in bytes. A pixel (x, y) is at
  y × pitch, plus its place in the row. A surface's bytes are its rows, top first, with nothing between them: its
  size is pitch × height. So an I8 surface 256 wide has the OO-1's 256-byte rows, an I1 640 wide its 80, an RGB444 640
  wide its 1,280, and text's 80 cells of 2 bytes (kept as bytes, below) its 160.
- **Sizes:** a width and a height of 1-65,535 each, as card memory allows, and the display shows any of them (its
  scroll registers are 16 bits). *Changed (oo-2 issue 17, 2026-12-17):* until then 1-4,096, and the display showed up
  to 1,024 each way ([positions of 16 bits](#positions-of-16-bits)).
- **Transparency** is the OO-1's: a layer's or sprite's pixel whose value is 0 before PALOFS is added; on RGB444,
  bit 15.

**What the display reads.** A register that names a handle reads it as bytes from its start, except a bitmap or mono
layer's MAP, which is read row by row at its pitch and so must be a surface of the layer type's format:

| Register | Reads | Its handle |
|---|---|---|
| PAL | 256 entries of 2 bytes, `$0RGB` (512 bytes) | any handle of at least 512 bytes (an RGB444 surface 256 × 1 is one) |
| SPRTAB | 64 entries of 8 bytes (512) | any handle of at least 512 bytes |
| SPRIMG | each sprite's image, at its entry's offset × 256 | any handle |
| A text layer's MAP | its cells, 2 bytes each: by default 30 rows of 80 (40), 4,800 (2,400) bytes | any handle |
| A text layer's TILE | the font: 256 characters, by default of 16 bytes (4,096) | any handle |
| A tile layer's MAP | the map, 32 or 64 entries each way of 2 bytes | any handle |
| A tile layer's TILE | tile *n* at *n* × its size (32, 64, 128 or 256 bytes) | any handle |
| A bitmap or mono layer's MAP | the image, at its pitch | a surface of the type's format, at least the size shown ([the layers](#the-layers-the-sprites-and-the-palette)) |
| PTRIMG | the pointer's shape, at its pitch | an I4, I8 or RGB444 surface, 1-64 pixels each way ([the pointer](#the-mouse-pointer)) |

A handle that doesn't exist, is too small for what its register reads, or isn't a surface of the right format where
one is needed, shows nothing (as if the layer, the sprites or the palette were transparent), and STATUS's SURFBAD is
set at the vertical blank that latched it. PTRIMG's is the one exception: the pointer shows the card's default arrow
instead, and SURFBAD is set ([the pointer](#the-mouse-pointer)).

**Freeing what is shown.** MEM_FREE of a handle that a latched register names is done at once for commands (the name
is free again), but the card keeps its memory until the vertical blank after which no latched register reads it, so a
frame never shows memory that was reused under it. Until a register names another handle, its layer shows nothing
(SURFBAD). The card may also move what a handle holds between frames: a register names a handle, and the card looks
the handle up at each latch.

### The aperture ###

**OO-2 (decided 2026-12-02, the kickoff's 13b and batch 3's 9):** 512 KB at `VIDEO_APERTURE` (`$F00000-$F7FFFF`,
`VIDEO_APERTURE_SIZE`), flat, and a contract on surfaces: a program asks for a surface, MEM_HOST gives the host its
address in the aperture and the bytes it shows, the host writes only inside surfaces it holds, and naming the handle in
a command hands it back ([surfaces and the aperture](#surfaces-and-the-aperture)). **OO-2 (decided 2026-12-02, batch 4's
dispositions):** what the card does behind it.

- **One run of card memory.** The aperture shows 512 KB of card memory in one run, from the card's base register,
  APBASE: aperture offset *o* is card memory APBASE × 64 KB + *o*. The card places every surface it gives an
  aperture address inside that run (a MAPPABLE surface is allocated there, or moved there by MEM_HOST if the card had
  moved it out), so a simple card needs one adder, no page table. **The host never writes APBASE:** a program keeps
  only the addresses MEM_HOST gave it, and the card may move the run, while the host holds no surface, as it lays
  card memory out. APBASE reads where the run is, for the monitor and the debugger. A later card that maps the
  aperture by pages reads `$FFFF` there; nothing a program does changes. *(This is how the kickoff's "one base
  register" sits under its own surface contract: the register is the card's, not the host's.)*
- **What fits.** 512 KB holds a 640×480 screen at 8 bits a pixel (an I8 surface 640 wide, 300 KB), the console's text
  layer and its font, with about 200 KB to spare. A direct 640 screen (600 KB) doesn't fit: it is filled by transfers
  and drawn by commands. A MEM_HOST that finds no room is `E_APERTURE`; MEM_UNMAP makes some.
- **Outside the surfaces held.** An aperture write outside every surface the host holds is the host's bug: the card
  may apply it (a simple card does, into whatever card memory the run holds there) or drop it, and a read there gives
  whatever the card has. A program never relies on either.
- **Ordering.** The card applies every aperture write it has taken before it takes a command whose doorbell came
  after it (batch 3), so a program stores into its surface, then sends the command that draws from it, with no fence.
- **The display and a held surface.** A register naming a handle doesn't hand it back to the card: a program may
  hold the surface it shows and store into it while it is shown (the console's text layer, a frame buffer), as on the
  OO-1. Tearing is the program's to avoid, by VSYNC or the vertical blank interrupt.
- <a id="bank-surfaces"></a>**BANK: a surface in one 65816 bank** (*decided by the owner, 2026-12-21, oo-2 issue 36;*
  the video firmware 1.1's feature BANK, [the features](#commands-1)). MEM_ALLOC's and SURF_ALLOC's flags bit 2, BANK,
  asks that whenever the host holds the surface its aperture address start on a 64 KB boundary of the aperture's run,
  which at `$F00000` is a bank of the CPU's: a surface of up to 64 KB then lies in one bank, so a program reaches all
  of it with 16-bit addresses and one data bank. BANK implies MAPPABLE. The card allocates it there when it can;
  MEM_HOST keeps it at a bank's start or moves it to one; **if no bank's start has room for it, MEM_HOST fails with
  `E_APERTURE`** and never places it elsewhere (MEM_UNMAP of another surface makes room). A surface without BANK is
  placed as before. On a card without the feature, bit 2 is reserved, and software sets it only when DP_FEATURES's
  BANK is set.
- **Bus masters.** DMA reaches the aperture by its address, with /TOPRAM high ([the bus](#the-ram-under-the-top-megabyte-topram));
  the Console card and the bus spy reach it as memory, so "the monitor sees video memory" through any surface held,
  or by MEM_READ for the rest.

**Wait states (decided 2026-12-02, batch 2's 13).** A write takes none: the card posts it into a write FIFO, and holds
/WAIT low, as a level before the cycle, only while that FIFO is full. A read takes **one built-in wait state**, which
the north bridge inserts on every aperture read: a hit in the card's read cache is answered within it, and a miss is
stretched by /WAIT until the line is in (about two cycles more). So an aperture read is 2 cycles (196 ns), or about 4
on a miss; a write is 1. The cache and the FIFO are [video-card-hw.md's](video-card-hw.md#the-aperture-the-read-cache-and-the-write-fifo).
Drawing is mostly writes, and reads come mostly in order (a copy, a save-under, a scroll), so the wait state costs a
read-modify-write of a pixel one cycle.

**Winning back a zero-wait read: what it would need (not promised).** Batch 2 left it to this batch, measured on the
card's RTL. By batch 2's estimates ([the read budget](#wait-states-and-the-read-budget)) the CPU's address reaches a
card about 54 ns into a 97.8 ns cycle, and the north bridge samples /WAIT at 69.9 ns. So, on a cycle with no built-in
wait state:

1. **The hit or miss must be known by about 65 ns,** 10 ns after the address arrives, less the card's decode: a tag
   compare made straight from the address pins, not on the card's 100.7 MHz clock (one or two of its ticks, 10-20 ns,
   are already too many). The OO-1's cache knew at about 75 ns.
2. **A hit's data must be at the CPU by about 88 ns** (its data setup before the PHI2 fall): out of the cache's
   memory and through the FPGA's pins and the transceivers in about 20 ns.
3. **The north bridge must know** that the fitted card can do it: a bridge setting the ROM turns on from a feature bit
   of the card's, since the bridge inserts the wait state, not the card.
4. **Measured, with margin at the slowest corner,** on the RTL and then the bench, not by estimate.

A 512 KB SRAM on the card holding the aperture's run would make every read a hit and remove the first need, but its
path through the FPGA's pins is about the RAM card's budget (about 6 ns to spare with a 5 ns CPLD in front) less the
FPGA's own delays, so by the estimate it is short too. **Until a card shows both with margin, the wait state stays,**
and nothing in the software depends on it either way.

### Video registers ###

**OO-2 (decided 2026-12-02, batch 4's dispositions).** The card's own registers are the first 128 bytes of its block, at
revision 2's offsets where revision 2 had them; the protocol's are at `+$080` up ([the protocol's
registers](#the-protocols-registers)). Offsets are from `VIDEO`. A 16-bit register is little-endian and takes its new
value when its high byte is written, the protocol's rule, so a 16-bit store fits.

| Offset | Name | Access | What | Latched |
|---|---|---|---|---|
| `$00` | CTRL | read/write | bit 0 the display on; bit 1 layer 0 on; bit 2 layer 1 on; bit 3 the sprites on | no |
| `$01` | BORDER | read/write | the border's colour, a palette index | no |
| `$02-$03` | PORTCM | read/write | [the pixel ports](#the-pixel-ports) (firmware 1.2): the colormap port's colormap, a handle of at least 256 bytes; 0 none. Reserved before firmware 1.2, as in revision 2 | no |
| `$04` | IEN | read/write | bit 0 vertical blank, bit 1 the line LINE, bit 2 a sprite collision | |
| `$05` | ISR | read; write 1 to clear | the same bits, pending, each set whether IEN has it or not. While ISR AND IEN isn't 0, DP_ISR's OWN is set and the card interrupts | |
| `$06-$07` | LINE | read/write | write: the line interrupt's line, 16 bits (VTOTAL or more never matches); read: the line drawn | no |
| `$08` | STATUS | read | bit 7 VBLANK, in vertical blank; bit 6 SURFBAD, a handle latched at the last vertical blank shows nothing ([above](#card-memory-and-surfaces)), or a text layer's shape is out of range ([its cells](#the-text-layers-cells)), or the pointer's loaded shape can't be shown ([the pointer](#the-mouse-pointer)); bit 5 PORTBAD, a write to PORT or PORTMAP was dropped because PORTSURF or PORTCM can't be used ([the pixel ports](#the-pixel-ports), firmware 1.2); bit 4 reserved, 0; bits 3-0 COLL, the collision groups in the last collision | |
| `$09` | SPLASH | read/write | bit 0: play the boot splash from SPLASHSRC's handle; it clears itself when the splash ends ([the splash](#boot-splash)) | at the next vertical blank |
| `$0A-$0B` | PAL | read/write | the palette's handle | yes |
| `$0C-$0D` | SPRTAB | read/write | the sprite table's handle | yes |
| `$0E` | SPRCTL | read/write | bit 0 FULL: an entry's byte 3 bit 7 makes its sprite full resolution ([sprites](#the-layers-the-sprites-and-the-palette)); the other bits 0 | no: from the next line |
| `$0F` | VMODE | read/write | bits 1-0 the mode: 0 native; 1 [the SNES mode](#the-snes-mode-reserved), reserved. A write of a mode the card hasn't (DP_FEATURES's SNES clear) is ignored. Bits 7-2 read 0 | |
| `$10-$1F` | layer 0 | | the layer's registers, below | |
| `$20-$2F` | layer 1 | | the same | |
| `$30` | PTRCTL | read/write | [the mouse pointer](#the-mouse-pointer): bit 0 SHOW | yes |
| `$31` | PTRPAL | read/write | an I4 shape's palette offset, bits 3-0 | yes |
| `$32-$33` | PTRX | read/write | the pointer's hotspot on the screen: X, 16 bits | yes |
| `$34-$35` | PTRY | read/write | Y, 16 bits | yes |
| `$36` | PTRHOTX | read/write | the hotspot in the loaded shape: X | yes |
| `$37` | PTRHOTY | read/write | Y | yes |
| `$38-$39` | PTRIMG | read/write | the loaded shape's handle; 0 the card's default arrow | yes |
| `$3A-$3B` | PORTSURF | read/write | [the pixel ports](#the-pixel-ports) (firmware 1.2): their surface, a handle (an I8 surface); 0 none | no |
| `$3C-$3D` | PORT | write | each byte written, at either offset, a pixel: written at (PORTX, PORTY), then the position steps; so a 16-bit store writes two, the low byte's first. Reads 0 | no |
| `$3E-$3F` | PORTMAP | write | each byte written a texel index: its entry in PORTCM's colormap written as PORT's pixel would be, then the position steps. Reads 0 | no |
| `$40-$41` | SPRIMG | read/write | the sprite images' handle: an entry's image is an offset into it | yes |
| `$42-$43` | SPLASHSRC | read/write | the boot splash's handle | with SPLASH |
| `$44-$45` | APBASE | read | where [the aperture's](#the-aperture) run starts in card memory, in 64 KB units; `$FFFF` on a card that maps the aperture by pages | |
| `$46-$47` | SCREEN | read/write | [the screen mode](#screen-modes): an index into the card's list; 0 at reset | yes |
| `$48-$49` | MODES | read | the entries in the list: 2 on this card | |
| `$4A-$4B` | MODESEL | read/write | the entry MODEINFO shows | no |
| `$4C-$4D` | PORTX | read/write | [the pixel ports](#the-pixel-ports) (firmware 1.2): the next pixel's X in PORTSURF's surface, 16 bits; read, where the port is now | no |
| `$4E-$4F` | PORTY | read/write | its Y, 16 bits | no |
| `$50-$6F` | MODEINFO | read | the entry MODESEL names: [a mode's entry](#a-modes-entry) | |
| `$70` | CURCTL | read/write | [the text cursor](#the-text-cursor): bit 0 SHOW, bit 1 LAYER, bit 2 OWNCOL | yes |
| `$71` | CURBLINK | read/write | the cursor's blink: 0 steady, else its half-period in frames | yes |
| `$72` | CURTOP | read/write | the cursor's first line in the cell, 0-31 | yes |
| `$73` | CURBOT | read/write | its last line, 0-31 | yes |
| `$74-$75` | CURX | read/write | its column, 16 bits | yes |
| `$76-$77` | CURY | read/write | its row, 16 bits | yes |
| `$78` | CURCOL | read/write | its colour with OWNCOL, a palette index | yes |
| `$79` | PORTCTL | read/write | [the pixel ports](#the-pixel-ports) (firmware 1.2): bit 0 DOWN, each pixel written steps PORTY (else PORTX); bits 7-1 reserved, 0 | no |
| `$7A-$7E` | | | reserved | |
| `$7F` | ID | read | `$93` | |

**A layer's registers** (layer 0 at `$10`, layer 1 at `$20`):

| Offset | Name | What | Latched |
|---|---|---|---|
| `+$0` | CONFIG | bits 2-0 TYPE ([below](#the-layers-the-sprites-and-the-palette)); bit 3 16×16 tiles (else 8×8); on bitmap 256, **WIDE**: 320 pixels across, not 256 (firmware 1.1's WIDE256, [below](#bitmap-256-wide); oo-2 issue 36); bit 4 tiles at 8 bits a pixel (else 4); bit 5 a map 64 entries wide (else 32); bit 6 64 high; bit 7, text: attribute bit 7 blinks (as on the PC) instead of a bright background | no |
| `+$1-$2` | MAP | a handle: text, the cells; tile, the map; a bitmap or mono, the image | yes |
| `+$3-$4` | TILE | a handle: tile, the tiles; text, the font | yes |
| `+$5-$6` | HSCROLL | 16 bits ([positions of 16 bits](#positions-of-16-bits)) | yes |
| `+$7-$8` | VSCROLL | 16 bits | yes |
| `+$9` | PALOFS | added to the high 4 bits of a 4-bit pixel's colour, text colours and mono pixels: any 16-colour slice of the palette | no |
| `+$A` | CELLW | text: the cell's width, 4-16 pixels; 0 means 8 ([below](#the-text-layers-cells)) | yes |
| `+$B` | CELLH | text: the cell's height, 4-32 lines; 0 means 16 | yes |
| `+$C` | COLS | text: the columns' low byte, with COLSHI 1-65,535; 0 means as many as fit the screen | yes |
| `+$D` | ROWS | text: the rows' low byte, with ROWSHI 1-65,535; 0 means as many as fit | yes |
| `+$E` | COLSHI | text: the columns' high byte ([the text layer's cells](#the-text-layers-cells)) | yes |
| `+$F` | ROWSHI | text: the rows' high byte | yes |

- **What changed from revision 2:** PALBASE, SPRBASE, MAPBASE and TILEBASE, card addresses in 256-byte units, are PAL,
  SPRTAB, MAP and TILE, handles, at the same offsets; SPRIMG is new, since a sprite entry's image was a card address
  too; revision 2's slots, port and MEMSIZE are gone; VMODE takes `$0F`, which sprites640 left reserved; SPLASHSRC
  and APBASE are new; STATUS gains SURFBAD. CONFIG's types, the scroll registers and PALOFS are revision 2's.
- **Added for the configurable text layer** (decided 2026-12-16, oo-2 issue 16): CELLW, CELLH, COLS and ROWS, in what was
  the layer's reserved `+$A-$D`; 0 in each is today's layer ([the text layer's cells](#the-text-layers-cells)).
- **Added for screen modes** (decided 2026-12-17, oo-2 issue 17): SCREEN, MODES, MODESEL and MODEINFO, in what was
  the card's reserved `$46-$6F`; COLSHI and ROWSHI, in what was the layer's reserved `+$E-$F`; the scroll registers
  widened to 16 bits and sprite positions to 15. SCREEN's 0 is today's timing ([screen modes](#screen-modes)).
- **Added for the text cursor** (oo-2 issue 23): CURCTL, CURBLINK, CURTOP, CURBOT, CURX, CURY and CURCOL, in what
  was the card's reserved `$70-$78`, under DP_FEATURES's CURSOR; 0 in each is the cursor hidden
  ([the text cursor](#the-text-cursor)).
- **Added for the mouse pointer** (oo-2 issue 29): PTRCTL, PTRPAL, PTRX, PTRY, PTRHOTX, PTRHOTY and PTRIMG, in what
  was the card's reserved `$30-$39` (revision 2's slots and port, gone), under DP_FEATURES's POINTER; 0 in each is the
  pointer hidden, its shape the card's default arrow ([the mouse pointer](#the-mouse-pointer)).
- **Added for the pixel ports** (oo-2 issue 41, firmware 1.2): PORTCM, PORTSURF, PORT, PORTMAP, PORTX, PORTY and
  PORTCTL, in what was the card's reserved `$02-$03`, `$3A-$3F` (revision 2's slots and port, gone), `$4C-$4F` and
  `$79`, under DP_FEATURES's PORT; 0 in each is the ports naming no surface, so nothing is written
  ([the pixel ports](#the-pixel-ports)). *Proposed:* these offsets, nearly the last free ones in the card's 128
  bytes (`$7A` is left; `$7B-$7E` are kept for [a card's firmware version](#a-cards-firmware-version-and-features)).
- **Latching.** The handle registers, the scroll registers, a text layer's CELLW, CELLH, COLS, ROWS, COLSHI and ROWSHI,
  SCREEN, (oo-2 issue 23) the cursor's registers and (oo-2 issue 29) the pointer's take effect at the next vertical
  blank (the start of the mode's line HEIGHT, 480 at 640×480), so one write flips between buffers without tearing;
  the card looks each latched handle up then. CTRL, BORDER, SPRCTL, CONFIG and PALOFS act from the next line drawn.
- **/RESET and DP_CTRL's RESET** set every register of the card's own to 0, but ID, APBASE, MODES and MODEINFO: the
  display off (black), every handle register naming none, and the screen at entry 0, 640×480. The timing and its
  interrupts keep running with the display off. Card memory and its handles are kept (the protocol's rule).
  **A reset in another mode** goes back to entry 0 at once, not at the next vertical blank: the beam starts again at
  line 0 of 640×480 (decided 2026-12-17, with the emulator, ooe-6502 issue 29).
- **In Apple IIe mode** the block can't be reached; the card follows AMODE ([below](#apple-ii-modes)).

**backplane.inc** gives the registers as `VIDEO` and the name: `VIDEO_CTRL`, `VIDEO_BORDER`, `VIDEO_IEN`, `VIDEO_ISR`,
`VIDEO_LINE`, `VIDEO_STATUS`, `VIDEO_SPLASH`, `VIDEO_PAL`, `VIDEO_SPRTAB`, `VIDEO_SPRCTL`, `VIDEO_VMODE`,
`VIDEO_SPRIMG`, `VIDEO_SPLASHSRC`, `VIDEO_APBASE`, `VIDEO_SCREEN`, `VIDEO_MODES`, `VIDEO_MODESEL`, `VIDEO_MODEINFO`,
`VIDEO_CURCTL`, `VIDEO_CURBLINK`, `VIDEO_CURTOP`, `VIDEO_CURBOT`, `VIDEO_CURX`, `VIDEO_CURY`, `VIDEO_CURCOL`,
`VIDEO_PTRCTL`, `VIDEO_PTRPAL`, `VIDEO_PTRX`, `VIDEO_PTRY`, `VIDEO_PTRHOTX`, `VIDEO_PTRHOTY`, `VIDEO_PTRIMG`,
`VIDEO_PORTCM`, `VIDEO_PORTSURF`, `VIDEO_PORT`, `VIDEO_PORTMAP`, `VIDEO_PORTX`, `VIDEO_PORTY`, `VIDEO_PORTCTL`,
`VIDEO_ID`; a mode's entry's fields `VIDEO_MI_WIDTH`, `VIDEO_MI_HEIGHT`, `VIDEO_MI_REFRESH`, `VIDEO_MI_HTOTAL`,
`VIDEO_MI_VTOTAL`, `VIDEO_MI_PCLK`, `VIDEO_MI_FLAGS`, `VIDEO_MI_SPRWRAP`, `VIDEO_MI_DIRECT`, `VIDEO_MI_SPRITES`,
`VIDEO_MI_SPRDIRECT`, `VIDEO_MI_FETCHES`, with `VIDEO_MI_SIZE` bytes; the layers `VIDEO_L0` and `VIDEO_L1`, with
`VIDEO_L0_CONFIG`, `VIDEO_L0_MAP`, `VIDEO_L0_TILE`, `VIDEO_L0_HSCROLL`, `VIDEO_L0_VSCROLL`, `VIDEO_L0_PALOFS`,
`VIDEO_L0_CELLW`, `VIDEO_L0_CELLH`, `VIDEO_L0_COLS`, `VIDEO_L0_ROWS`, `VIDEO_L0_COLSHI`, `VIDEO_L0_ROWSHI` and layer
1's the same (`VIDEO_L1_CONFIG`, `VIDEO_L1_MAP`, `VIDEO_L1_TILE`, `VIDEO_L1_HSCROLL`, `VIDEO_L1_VSCROLL`,
`VIDEO_L1_PALOFS`, `VIDEO_L1_CELLW`, `VIDEO_L1_CELLH`, `VIDEO_L1_COLS`, `VIDEO_L1_ROWS`, `VIDEO_L1_COLSHI`,
`VIDEO_L1_ROWSHI`). The values: `VIDEO_ID_V3`, `VIDEO_TYPE`,
`VIDEO_DEVICE`; CTRL's `VIDEO_ON_L0` and `VIDEO_ALL`; CONFIG's `VIDEO_TEXT80`, `VIDEO_TEXT40`, `VIDEO_TILE`,
`VIDEO_BITMAP256`, `VIDEO_BITMAP512`, `VIDEO_MONO`, `VIDEO_BITMAP640`, `VIDEO_DIRECT640`, `VIDEO_TILE16`,
`VIDEO_TILE8BPP`, `VIDEO_MAP_W64`, `VIDEO_MAP_H64`, `VIDEO_BLINK`, `VIDEO_TEXT80B` and `VIDEO_WIDE`; `VIDEO_IRQ_VBLANK`,
`VIDEO_IRQ_LINE`, `VIDEO_IRQ_COLLIDE`, `VIDEO_IRQ_ALL`; `VIDEO_ST_VBLANK`, `VIDEO_ST_SURFBAD`; `VIDEO_SPLASH_ON`;
`VIDEO_SPR_FULL`, `VIDEO_SPRX_FULL`; CURCTL's `VIDEO_CUR_SHOW`, `VIDEO_CUR_L1` and `VIDEO_CUR_OWNCOL`; PTRCTL's
`VIDEO_PTR_SHOW`; PORTCTL's `VIDEO_PORT_DOWN`; STATUS's `VIDEO_ST_PORTBAD`;
`VIDEO_VMODE_NATIVE`, `VIDEO_VMODE_SNES`; `VIDEO_APBASE_PAGED`; a mode's FLAGS `VIDEO_MF_HPOS` and `VIDEO_MF_VPOS`,
and a sprite position's bits `VIDEO_SPR_POS`; the formats `VIDEO_FMT_I1`, `VIDEO_FMT_I4`, `VIDEO_FMT_I8`,
`VIDEO_FMT_RGB444` and `VIDEO_DIRECT_T`; and the commands, flags, error and features below.

### The layers, the sprites and the palette ###

**OO-2 (decided 2026-12-02, batch 4's dispositions):** the OO-1's revision 2 rules, carried, with handles for addresses.
Everything here not marked as changed is the OO-1's decision (2026-10-24, and video640.md's and sprites640.md's of
2026-11-20).

**The layer types** (CONFIG's TYPE). The card draws two background layers and the sprites:

| TYPE | Name | What MAP names | What TILE names | Shown |
|---|---|---|---|---|
| 0 | text 80×30 | the cells: a character byte, then an attribute byte (foreground in the low 4 bits, background in the high 4), 80 a row | the font | 640×480, 8×16 cells |
| 1 | text 40×30 | the same, 40 a row | the font | doubled across |
| 2 | tile | the map | the tiles, 4 or 8 bits a pixel | 320×240, doubled both ways |
| 3 | bitmap 256 | an I8 surface, at least 256×240; with CONFIG's WIDE, at least 320×240 | | doubled both ways, x 64-575; with WIDE, 320×240 doubled, the whole 640 |
| 4 | bitmap 512 | an I4 surface, at least 512×480 | | x 64-575 |
| 5 | mono | an I1 surface, at least 640×480 | | 640×480 |
| 6 | bitmap 640 | an I8 surface, at least 640×480 | | 640×480 |
| 7 | direct 640 | an RGB444 surface, at least 640×480: 4,096 colours, no palette | | 640×480 |

*Decided (oo-2 issue 17, 2026-12-17):* "Shown" is the 640×480 screen's; in another mode text, tile, mono, bitmap 640
and direct 640 follow the screen and bitmap 256 and 512 are centred in it
([the layers in a mode](#the-layers-in-a-mode)).

- **Changed: a bitmap's rows are its surface's.** On the OO-1 each bitmap type had a fixed row (256, 1,024 or 1,280
  bytes) from MAPBASE. Now a bitmap or mono layer reads its surface at the surface's pitch, and HSCROLL and VSCROLL wrap
  at the surface's width and height (up to 65,535 each; until oo-2 issue 17, 1,024). A surface of the OO-1's size
  behaves as the OO-1's layer did, with one difference: a bitmap 640 surface 640 wide has 640-byte rows (300 KB a
  screen, the kickoff's figure), where the OO-1's had 1,024; a program that wants the OO-1's 1,024-wide scrolling
  allocates its surface 1,024 wide.
- **Text:** the font is 256 characters of 16 bytes, the leftmost pixel in bit 7; 40 columns are doubled across. (That
  is the default: a text layer's cell, columns and rows are settings, [below](#the-text-layers-cells).) With
  CONFIG bit 7 a cell whose attribute has bit 7 set shows only its background for 16 frames in every 32 (about 1.9 Hz,
  the PC's rate), and the background is the low 3 bits.
- **Tiles:** map entries are VERA's: the tile number's bits 0-7, then a byte of tile bits 8-9 (bits 0-1), H flip
  (bit 2), V flip (bit 3) and a palette offset (bits 4-7). Tile *n* is at TILE's offset *n* × its size, row by row. A
  4-bit tile's colour is ((the entry's offset + PALOFS) mod 16) × 16 + the pixel; an 8-bit tile's is the pixel.
- **Bitmaps:** bitmap 256 and 512 are centred (x 64-575), with the BORDER colour either side; PALOFS isn't used on
  bitmap 256, bitmap 640 or direct 640. Direct 640's colour is the pixel's own; two direct 640 layers at once are
  allowed.
- <a id="bitmap-256-wide"></a>**Bitmap 256's WIDE** (*decided by the owner, 2026-12-20, oo-2 issue 36;* the video
  firmware 1.1's feature WIDE256, [the features](#commands-1)). CONFIG bit 3, the tile layer's 16×16 tiles and unused
  on a bitmap layer until now, means WIDE on bitmap 256: the layer shows **320 pixels across, doubled to the full
  640**, 240 down doubled to 480 as before, so a 320×200 or 320×240 picture at a byte a pixel fills the screen across.
  Its surface must be I8 and at least 320×240 (a smaller one shows nothing, SURFBAD). Everything else is bitmap 256's:
  the rows at the surface's pitch, HSCROLL and VSCROLL wrapping at the surface's width and height, the palette, PALOFS
  not used, colour 0 transparent, the sprites and their depths; at 640×480 a doubled sprite's X and Y are the
  layer's pixels with no scroll. In another mode it is centred both ways as bitmap 256 is
  ([the layers in a mode](#the-layers-in-a-mode)). **Without the bit nothing changes,** and on a card whose firmware
  hasn't WIDE256 (1.0) the bit is ignored on bitmap 256 as before; the other types ignore it as they did (the tile
  layer keeps its 16×16 tiles), so a program sets it only when DP_FEATURES's WIDE256 is set. All eight TYPE values
  were taken, so WIDE is a bit of bitmap 256's, not a ninth type.
- **What shows through:** where every layer is transparent, the screen shows palette entry 0; outside the area a
  layer covers, the BORDER colour. Display off (CTRL bit 0 clear) is black, and the timing and its interrupts keep
  running.

**The palette** is 256 entries of 12-bit colour, `$0RGB` in 2 bytes (byte 0 `GGGGBBBB`, byte 1 `0000RRRR`), in the
handle PAL names. Colour 0 is transparent in layers and sprites. A write into it (through the aperture, or by a
transfer or a command) shows from the next line, and a write of PAL swaps it at the next vertical blank. The output
stays 12-bit.

**Sprites:** 64, each 8, 16, 32 or 64 pixels on a side, at 4 or 8 bits a pixel; about 32 a line; priority against the
two layers; a collision flag and interrupt. **The entry** (8 bytes, in SPRTAB's handle, VERA's layout as revision 2
widened it):

| Byte | Contents |
|---|---|
| 0-1 | bits 14-0: **the image's offset into SPRIMG's handle, in 256-byte units** (reaching 8 MB into the handle: a sprite's image is in SPRIMG's first 8 MB, which a handle of the card's 32 MB may be larger than; on revision 2 a card address); bit 15: 8 bits a pixel |
| 2-3 | X, 15 bits (10 until oo-2 issue 17); byte 3 bit 7 FULL, counted while SPRCTL's FULL is set |
| 4-5 | Y, 15 bits (10 until oo-2 issue 17); byte 5 bit 7 reserved, 0 |
| 6 | bits 0-1 H and V flip; bits 2-3 depth (0 off, 1 behind both layers, 2 between, 3 in front); bits 4-7 the collision groups |
| 7 | bits 0-3 the palette offset; bits 4-5 the width (8, 16, 32, 64); bits 6-7 the height |

- **Size and place:** a doubled sprite's pixel is 2×2 and its X and Y are in 320×240 units; a full-resolution sprite's
  (SPRCTL's FULL and its byte 3 bit 7) is 1×1, its X and Y in 640×480 units. Both wrap at 1,024, so a sprite can start
  off the left or the top; X 640-1,023 and Y 480-1,023 are off a full-resolution screen. In another mode the units are
  the mode's (400×300 and 800×600 at 800×600), and the wrap is its entry's SPRWRAP, 1,024 in both of this card's
  modes ([positions of 16 bits](#positions-of-16-bits)).
- **Order and count:** on each line the card draws the 32 lowest-numbered sprites whose rows cover it, of either size,
  depth 0 not counted, and a lower number is in front. Back to front: the border or entry 0, depth-1 sprites, layer 0,
  depth-2 sprites, layer 1, depth-3 sprites. A 4-bit sprite's colour is its palette offset × 16 + the pixel; an 8-bit
  sprite's is the pixel. Images are row by row, the left pixel high. The 32 is 640×480's: a mode's entry gives its
  SPRITES, and SPRDIRECT while a direct 640 layer is shown (16 at 800×600, [the budget](#the-bandwidth-budget-by-mode)).
- **Collisions** are found in screen pixels, 640×480 (the mode's, in another): opaque pixels of two drawn sprites on one
  spot whose groups share a bit. At the vertical blank after the frame, STATUS's COLL holds the shared groups and ISR's
  bit 2 is set. A doubled sprite marks its four screen pixels, so two doubled sprites collide exactly as on the OO-1's
  first card.
- **Software writes 0** into the entry's unused bits (byte 5's bit 7), so a later card may give it a meaning. Until oo-2
  issue 17 byte 3's bits 6-2 and byte 5's 6-2 were unused too, and written 0; they are now X's and Y's bits 14-10.

**Where in the frame:** the vertical blank interrupt and the latching are at the start of line 480 (the mode's
HEIGHT, in another); the line interrupt at the start of line LINE. Changes to card memory and the palette show from
the next line drawn.

**The owner's assumption for the real board, carried** (2026-11-20, for the 640 layers and the full-resolution
sprites): the card keeps up with two direct 640 layers and 32 sprites a line of either size. On the OO-2's card memory
it is about 160 of the 335 fetches a line the SDRAM gives ([video-card-hw.md](video-card-hw.md#the-bandwidth-budget));
the fallbacks the OO-1 recorded (one direct 640 layer at a time; a full-resolution sprite counted as two of the 32)
change only the definition, if a board ever needs them. That is 640×480's: each mode's entry reports its own, and at
800×600 the same layers don't fit this build's SDRAM ([the budget by mode](#the-bandwidth-budget-by-mode)).

#### The text layer's cells ####

**Decided (oo-2 issue 16, 2026-12-16; the owner's answers are on the issue):** a text layer's cell size,
columns and rows become settings, so a terminal's size can follow the screen and the font (80×60 with an 8×8 font,
106×43 with a 6×11 one). Each setting's 0 is today's layer, so nothing that runs today changes
([below](#why-nothing-existing-changes)). The emulator follows this (ooe-6502's issue 28); OODOS's side is its own.

**The settings** are six bytes of the layer's registers ([above](#video-registers)), reserved until now (COLSHI and
ROWSHI were added for [screen modes](#screen-modes), oo-2 issue 17). Text 80 and text 40 (TYPE 0 and 1) read them; the
other types ignore them, and software writes 0 there for a layer that isn't text, so a later card may give them a
meaning for other types. Below, COLS and ROWS name the 16-bit values, with their high bytes.

| Register | Values | 0 means |
|---|---|---|
| CELLW, `+$A` | the cell's width, 4-16 pixels | 8 |
| CELLH, `+$B` | the cell's height, 4-32 lines | 16 |
| COLS, `+$C` | the columns, with COLSHI | as many as fit: the screen's width ÷ the cell's shown width, rounded down |
| ROWS, `+$D` | the rows, with ROWSHI | as many as fit: the screen's height ÷ the cell's height, rounded down |
| COLSHI, `+$E` | the columns' high byte, so 1-65,535 in all | with COLS 0, as many as fit |
| ROWSHI, `+$F` | the rows' high byte, so 1-65,535 in all | with ROWS 0, as many as fit |

- **When they act:** at the next vertical blank, latched with MAP and TILE, so a new font, its cell size and its
  cells show together in one frame.
- **The cell's shown width** is CELLW, doubled for text 40 as today. **The layer's extent**, in its own pixels (the
  units HSCROLL counts), is COLS × CELLW across and ROWS × CELLH down; by default 640 (320 for text 40) by 480, the
  whole screen.
- **Out of range:** a CELLW of 1-3 or over 16, a CELLH of 1-3 or over 32, or an extent over 65,535 either way (the
  scroll registers' reach; 1,024 until [16-bit positions](#positions-of-16-bits)): the layer shows nothing, as for a
  bad handle, and STATUS's SURFBAD is set at the vertical blank that latched it. COLS and ROWS can't be out of range by
  themselves.

**The cells (MAP's handle):** ROWS rows of COLS cells, each cell 2 bytes as now (the character, then the attribute),
the rows one after another with nothing between them. A row is COLS × 2 bytes, and the handle must hold ROWS × COLS
× 2 (by default 4,800, or 2,400 for text 40); a smaller one shows nothing (SURFBAD), the rule for any handle
([above](#card-memory-and-surfaces)).

**The font (TILE's handle):** 256 glyphs, glyph *c* at *c* × the stride.

- **A glyph row** is 1 byte for a cell 4-8 wide and 2 bytes for one 9-16 wide, the leftmost pixel in bit 7 of its
  first byte (an I1 surface's order). Pixels past CELLW aren't shown, and a font holds 0 there.
- **A glyph** is its CELLH rows, top first, one after another. **The stride** is a row's bytes × 16 for a cell up to
  16 high, × 32 for one 17-32 high, so a glyph always starts on a 16-byte boundary:

| Cell | A glyph row | The stride | The font |
|---|---|---|---|
| 4-8 wide, 4-16 high (today's 8×16, and 8×8 and 6×11) | 1 byte | 16 bytes | 4,096 bytes |
| 4-8 wide, 17-32 high | 1 byte | 32 bytes | 8,192 bytes |
| 9-16 wide, 4-16 high | 2 bytes | 32 bytes | 8,192 bytes |
| 9-16 wide, 17-32 high (16×32) | 2 bytes | 64 bytes | 16,384 bytes |

So every font made for today's 8×16 cells still fits, and a smaller font up to 8×16 is laid out exactly as DRAWTEXT
takes one now (16 bytes a glyph, the rows it doesn't use left over): an 8×8 cell shows each glyph's first 8 rows.

**What shows.** The layer covers its extent from the screen's top left, as shown (doubled across for text 40), up to
the screen's edges; where its extent stops short of an edge the BORDER colour shows, as either side of a centred
bitmap. 106×43 cells of 6×11 cover 636×473, so 4 pixels at the right and 7 lines at the bottom show the border. An
extent larger than the screen (COLS or ROWS set above what fits) is reached by scrolling. Blinking, PALOFS,
transparency and the attribute's colours are as now, a cell at a time.

**Scrolling wraps at the last row:** HSCROLL wraps at COLS × CELLW and VSCROLL at ROWS × CELLH, where today they
wrap at 640 (320 for text 40) and 480. So a console scrolls as now, by adding the cell's height to VSCROLL (wrapping
at the extent) and clearing the row that comes in; with the defaults these are today's 16 and 480.

**Examples,** on today's 640×480 screen, with COLS and ROWS 0 (as many as fit):

| CELLW × CELLH | Columns × rows | Covers | MAP | Font |
|---|---|---|---|---|
| 0 × 0, so 8 × 16 | 80 × 30 (text 40: 40 × 30) | 640 × 480 | 4,800 (2,400) | 4,096 |
| 8 × 8 | 80 × 60 | 640 × 480 | 9,600 | 4,096 |
| 6 × 11 | 106 × 43 | 636 × 473 | 9,116 | 4,096 |
| 8 × 14 | 80 × 34 | 640 × 476 | 5,440 | 4,096 |
| 16 × 32, the largest | 40 × 15 | 640 × 480 | 1,200 | 16,384 |
| 4 × 4, the smallest | 160 × 120 | 640 × 480 | 38,400 | 4,096 |

**Other modes** (oo-2 issue 17, decided 2026-12-17, [screen modes](#screen-modes)): "as many as fit" counts the
screen the card shows, so a layer left at 0 follows any mode with nothing new (100×37 at 800×600); the 16×32 cell is
for the higher resolutions (64×24 at 1,024×768). COLS and ROWS reach 65,535 with COLSHI and ROWSHI, so 4-pixel cells
across an 8K screen (1,920 columns) are a setting too; COLSHI and ROWSHI at 0, as every program today leaves them,
give the byte-sized COLS and ROWS above.

##### How it fits the row glyph cache #####

The text render path is the row glyph cache (oo-2 issue 4, decided 2026-12-10 as (c2)): during each text row the
card reads the next row's cells and each cell's glyph rows once, from card memory into one of the layer's two row
buffers in block RAM, and draws the row's lines from it. The settings change only how many cells a row has, how many
lines it lasts, and how big a glyph is; the path is the same, every font stays a handle in card memory with no
shadow, and per-cell fonts (that study's question 3, CONFIG bit 3) still fit. Two details follow from the settings:

- **A glyph is aligned to its stride,** so its rows are 1 whole 16-byte fetch for a cell up to 8×16, 2 up to 8×32 or
  16×16, and 4 for 16×32.
- **The first two rows a frame shows are read in the vertical blank** (45 lines), so a top row that VSCROLL leaves
  only a line tall never has to fit the next row's reads into that line.

The largest cases, each figure on the resource it uses (the study's three: SDRAM bandwidth, block RAM, and SDRAM
capacity; none uses draw-engine time, since the scan-out draws text):

| Cell, columns × rows | SDRAM fetches: cells + glyphs a text row | SDRAM fetches a line | Block RAM a row buffer |
|---|---|---|---|
| 8 × 16, 80 × 30: today | 10 + 80 | about 6 | about 1.4 KB |
| 8 × 8, 80 × 60 | 10 + 80 | about 11 | about 0.8 KB |
| 6 × 11, 106 × 43 | 14 + 106 | about 11 | about 1.1 KB |
| 16 × 32, 40 × 15: the largest cell | 5 + 160 | about 5 | about 2.6 KB |
| 4 × 4, 160 × 120: the most cells | 20 + 160 | **about 45** | about 0.6 KB |
| 4 × 32, 160 × 15: the narrowest, tallest | 20 + 320 | about 11 | **about 2.8 KB** |

- **SDRAM bandwidth** (fetches of 16 bytes a line, a row's reads spread over its lines): at most about 45 a line
  for a text layer, at 4×4 cells, and 90 for two, against the 335 a line the SDRAM gives
  ([video-card-hw.md](video-card-hw.md#the-bandwidth-budget)). That is under the 160 of the owner's assumption's
  two direct 640 layers, so any two text layers fit beside the worst-case sprites as those do. The largest cell,
  16×32, costs less than today's 8×16.
- **Block RAM:** a row buffer holds the visible cells (up to one more than fit, for HSCROLL) at 2 bytes each, and
  their glyphs' rows packed at CELLW bits: at most (640 + CELLW) × CELLH bits. The largest is about 2.8 KB, so two
  buffers a layer and both layers text take **about 11 KB**, against about 6 KB for (c2) at today's 8×16. That
  fits the 45F's 243 KB beside the budgeted 48-80 KB, and the 25F's 126 KB too (at most about 91 KB). Rows kept a
  byte or two each rather than packed would take up to about 21 KB (4×32 cells); packing is the card's choice, and
  invisible to software.
- **SDRAM capacity:** the cells and fonts are the program's handles, as now: at most 38,400 bytes of cells on a
  640×480 screen (4×4 cells), 130,050 at 255 × 255 cells, and 16 KB a font; all small beside 32 MB, and within the
  aperture's 512 KB. Larger COLS and ROWS (with COLSHI and ROWSHI, oo-2 issue 17) are bounded by card memory, as any
  handle is. The card adds none.

##### Why nothing existing changes #####

1. **/RESET and DP_CTRL's RESET** set every register of the card's own to 0 ([above](#video-registers)), so CELLW,
   CELLH, COLS and ROWS start at 0 for every program and test.
2. **Nothing writes them now.** They were reserved; the BIOS writes each layer register by name and none of these,
   and OODOS 2.x's `VID_LAYER` writes only CONFIG, MAP, TILE, the scrolls and PALOFS. So they stay 0.
3. **0 is today's layer, exactly:** 8×16 cells; 80 or 40 by 30; MAP read as 4,800 or 2,400 bytes and TILE at 16
   bytes a glyph; an extent of the whole screen, so no new border shows; HSCROLL wrapping at 640 or 320 and VSCROLL at
   480, which is what the emulator does now.
4. **DRAWTEXT** with its flags' bits 7-3 at 0 and a height of 0-16 is today's command ([below](#commands)); the new
   heights were refused before (`E_PARAM`), and the bits weren't used (the records in the repositories send 0 or
   TRANSP).

So a program that doesn't write the new registers sees the same frames, byte for byte, and the existing video tests
keep passing unchanged, which the emulator's change (ooe-6502's issue 28) shows.

#### The text cursor ####

**Added (oo-2 issue 23, the owner 2026-12-17, for OODOS 2.13):** a cursor the card draws on a text layer by itself,
under a new feature bit, DP_FEATURES's byte 2 bit 4, CURSOR ([the features](#commands-1)). Until now OODOS has drawn
its cursor as sprite 1: it works out the pixels from the cell and the font, draws the shape and blinks it on a timer.
With the bit, a program gives the card a cell, a shape, a blink and a colour, and the card draws it, following the
layer's cells, its scrolling and the screen mode. Nothing existing changes ([below](#why-the-cursor-changes-nothing)).
The emulator follows this (ooe-6502 issue 40); OODOS's terminal uses it (oodos issue 125).

What the issue decided is stated as decided here. The five choices it left open were decided by the owner on
2026-12-18, as recommended: where the cursor stays when the layer scrolls (1), lines past the cell (2), the colour at
reset (3), the blink's timing (4) and when the registers act (5).

**The registers,** in what was the card's reserved `$70-$7E` ([video registers](#video-registers)). 16-bit registers
take their value when the high byte is written, the card's rule. Every one is 0 after /RESET and DP_CTRL's RESET, so
the cursor is hidden at reset.

| Offset | Name | Access | What | Reset |
|---|---|---|---|---|
| `$70` | CURCTL | read/write | bit 0 SHOW: the cursor is shown (else hidden); bit 1 LAYER: on layer 1 (else layer 0); bit 2 OWNCOL: drawn in CURCOL (else in the cell's colours swapped); bits 7-3 reserved, 0 | 0: hidden, layer 0, swapped colours |
| `$71` | CURBLINK | read/write | 0: steady, no blink; 1-255: blinking, shown for this many frames and hidden for as many (the half-period) | 0: steady |
| `$72` | CURTOP | read/write | the first of its lines in the cell, 0 at the cell's top: 0-31 | 0 |
| `$73` | CURBOT | read/write | the last of its lines in the cell: 0-31 | 0 |
| `$74-$75` | CURX | read/write | the column, 16 bits, 0 at the layer's left (as COLS counts) | 0 |
| `$76-$77` | CURY | read/write | the row, 16 bits, 0 at the layer's top (as ROWS counts) | 0 |
| `$78` | CURCOL | read/write | with OWNCOL, its colour: a palette index, taken whole (PALOFS not added) | 0 |
| `$79-$7E` | | | not the cursor's: `$79` is the pixel ports' PORTCTL (firmware 1.2), the rest reserved | |

- **The shape** is the lines CURTOP to CURBOT of the cell, both included, across the cell's whole shown width (CELLW,
  doubled for text 40). A block is 0 to CELLH less 1 (0 and 15 on today's 8×16 cell); an underline is the bottom
  lines (14 and 15 there; 6 and 7 on an 8×8 cell). CURTOP past CURBOT draws nothing. The lines count in the cell the
  layer has, whatever CELLW and CELLH say this frame.
- **Lines past the cell (decided, 2):** the cursor's lines are clipped to the cell: a line of CELLH or more isn't
  drawn, and a cursor whose CURTOP is CELLH or more draws nothing. Nothing is moved or scaled, so a program that
  changes CELLH writes CURTOP and CURBOT for the new cell in the same frame (all of them are latched together, 5). An
  underline of 14-15 left set for an 8×8 cell is not drawn, which shows at once and is plain to put right; clamping
  it to the cell's last line would make a different shape that a program didn't write.
- **The colour:** with OWNCOL clear (**decided, 3:** the reset value), each of the cursor's pixels takes the cell's
  other colour: a pixel showing the foreground shows the background, and one showing the background the foreground,
  both as the layer shows them (PALOFS added, and CONFIG bit 7's blink rule applied, so a cell blinked off shows its
  cursor lines in the foreground). So the cursor is seen on any cell in any palette, and the character under a block
  stays readable. With OWNCOL set, every cursor pixel is CURCOL. Either way the result is a layer pixel: a colour of
  index 0 is transparent, as any layer's 0 is.
- **The blink (decided, 4):** CURBLINK counts frames of the screen mode shown, at its vertical blanks, so its rate
  in seconds is CURBLINK ÷ the mode's REFRESH (16 frames is about 0.27 s at 640×480, the half-period of the
  attribute blink). The cursor has a blink counter of its own, not the attribute blink's: a write to CURCTL, CURX or
  CURY restarts it at the vertical blank that latches the write, the cursor shown for CURBLINK frames from that frame,
  so a cursor that moves as a program types is always seen. SHOW clear hides it whatever the blink. The issue
  decided frames; the counter and its restart are the choice here.
- **When they act (decided, 5):** every cursor register is latched at the next vertical blank, as a text layer's
  scrolls, cells and handles are, so a scroll and the cursor's new row written in one frame show together. A read
  gives the value last written.

**Where it draws.** The cursor belongs to a cell of the layer's map, not to a place on the screen:

- **Its cell** is the one at row CURY and column CURX of the layer LAYER names, the cell whose 2 bytes are at
  (CURY × COLS + CURX) × 2 in its MAP. COLS and ROWS here are the values the layer resolves this frame: "as many as
  fit" counted for the screen mode shown, when the registers are 0.
- **Scrolling (decided, 1):** the cursor moves with the scroll, as its cell does: it is drawn wherever its cell is
  drawn, at every HSCROLL and VSCROLL, a pixel at a time when the scroll isn't a whole number of cells. It stays on
  the character it sits on. A console that scrolls by adding CELLH to VSCROLL, so that the row it writes into is a
  new row of the map, writes that row to CURY in the same frame, as it already tracks the row in software. *(The
  other choice, a cursor fixed to a row of the screen, would leave the text under it as the layer scrolls, and fall
  between two rows at a scroll that isn't a whole cell.)*
- **At the edges:** the cursor is cut exactly where its cell is cut. At the screen's right or bottom edge, a cell
  partly shown (the extent larger than the screen, or a scroll that isn't a whole cell) shows that part of its
  cursor. The cursor never draws into the border: where the layer's extent stops short of the screen (106 columns of 6
  cover 636 of 640 pixels), the cursor in the last column ends where the cell does. A cell scrolled off the screen has
  its cursor off the screen with it.
- **Outside the layer:** a CURX of COLS or more, or a CURY of ROWS or more, isn't drawn: no wrap and no clamp, and the
  registers keep their values, so a cursor drawn again when the layer grows to include it is where it was written.
- **Not drawn,** too, while LAYER's layer isn't text (TYPE 0 or 1), is switched off in CTRL, or shows nothing
  (SURFBAD), or the display is off. That isn't an error: STATUS's SURFBAD stays the layer's, and the cursor sets
  nothing.
- **CELLW, CELLH and the screen mode** act on the cursor only through its cell. A new cell size gives the cursor the
  new cell's width and lines, clipped as 2 says. A new screen mode keeps every cursor register, as it keeps every other
  register ([what a change does](#screen-modes)); a layer left at "as many as fit" recounts its columns and rows, so a
  cursor at column 79, row 29 is still that cell's at 800×600 (now not the bottom right), and one at column 99 at
  800×600 isn't drawn after a change back to 640×480 until the program moves it.

**In front of what.** The cursor is drawn into its layer's pixels, so it takes the layer's place in the order
([sprites](#the-layers-the-sprites-and-the-palette)): it covers its own cell, and everything in front of that layer
covers it, the depth-2 sprites and layer 1 for a cursor on layer 0, and the depth-3 sprites for either. The card's
[mouse pointer](#the-mouse-pointer) is in front of it all; a pointer a program draws as a sprite, as OODOS does today,
is placed by the sprites' rule (in front of the cursor at depth 3). A cursor pixel of index 0 shows what is behind the
layer, as any transparent layer pixel does.

**Its cost on the card:** no card memory and no fetches. The scan-out compares the cell it draws with CURX and CURY
and the line within the cell with CURTOP and CURBOT, and swaps or replaces the colours there; the registers are a few
flip-flops beside the layer's own. So the row glyph cache's figures ([above](#how-it-fits-the-row-glyph-cache)) and
the bandwidth budget don't change.

<a id="why-the-cursor-changes-nothing"></a>

**Why nothing existing changes:**

1. **The registers were reserved,** `$70-$78`, and /RESET sets them to 0: the cursor hidden. Nothing writes them now:
   the BIOS writes each register by name and has none of these, and OODOS 2.x draws its cursor as a sprite.
2. **A card without the bit** (the emulator before ooe-6502 issue 40) reads 0 there and drops writes, the reserved
   rule, and draws no cursor. A program checks CURSOR before it uses the registers, and without it draws its cursor
   as it does today; reading the registers back is no test, since 0 is their reset value too.
3. **Hidden draws nothing:** with SHOW clear every pixel is the layer's own, so a program that doesn't set it sees the
   same frames, byte for byte.

#### The mouse pointer ####

**Added (oo-2 issue 29, the owner 2026-12-18, for OODOS 2.13):** a pointer for the mouse that the card draws by
itself, in front of everything else on the screen, under a new feature bit, DP_FEATURES's byte 2 bit 5, POINTER
([the features](#commands-1)). It works as the text layer's font and [the text cursor](#the-text-cursor) do: the card
has a default, here a built-in arrow, a program may load a shape of its own, and a program that loads nothing gets
the default. Until now OODOS has drawn its pointer as sprite 0 of a sprite table of its own (an arrow, and an
hourglass while it is busy), made when it is first shown and freed at a program's end. With the bit, the host writes
the mouse's place into two registers and the card does the rest. The mouse is on the USB card, and the host carries
its place over: nothing passes between the cards. Nothing existing changes ([below](#why-the-pointer-changes-nothing)).

**What the issue decided:** the place, in X and Y of 16 bits each, in the screen's pixels, written by the host; a
hotspot; shown or hidden; a built-in default arrow; a shape slot a program loads, its colours from the palette; drawn
always on top of the layers and the sprites; and the feature bit. **The choices numbered 1-7 below were decided by the
owner on 2026-12-18, as recommended.**

**The registers,** in what was the card's reserved `$30-$3F` (revision 2's slots and port, gone:
[video registers](#video-registers)). They are the only free run long enough: `$70-$78` is the cursor's, and
`$7B-$7E` are kept for [a card's firmware version](#a-cards-firmware-version-and-features). 16-bit registers take
their value when the high byte is written, the card's rule. Every one is 0 after /RESET and DP_CTRL's RESET, so the
pointer is hidden at reset, and its shape is the default arrow.

| Offset | Name | Access | What | Reset |
|---|---|---|---|---|
| `$30` | PTRCTL | read/write | bit 0 SHOW: the pointer is shown (else hidden); bits 7-1 reserved, 0 | 0: hidden |
| `$31` | PTRPAL | read/write | bits 3-0: an I4 shape's palette offset, as a 4-bit sprite's (a pixel's colour is PTRPAL × 16 + the pixel); bits 7-4 reserved, 0 | 0 |
| `$32-$33` | PTRX | read/write | the hotspot's place on the screen: X, 0 at the left, in the screen mode's pixels | 0 |
| `$34-$35` | PTRY | read/write | Y, 0 at the top | 0 |
| `$36` | PTRHOTX | read/write | the hotspot in the loaded shape: X, 0 at the shape's left | 0 |
| `$37` | PTRHOTY | read/write | Y, 0 at the shape's top | 0 |
| `$38-$39` | PTRIMG | read/write | the loaded shape: a surface's handle. **0: the card's default arrow** | 0: the default |
| `$3A-$3F` | | | reserved | |

- **When they act (decided, 7):** every pointer register is latched at the next vertical blank, as the cursor's
  are, so a new place and a new shape written in one frame show together, and the pointer never tears. The loaded
  shape's pixels are read in each vertical blank too: a program that draws into the shape's surface sees the new
  pixels from the next frame, whole. A read gives the value last written.
- **The host keeps the place,** as it does today for the sprite: on the USB card's mouse interrupt it writes PTRX and
  PTRY. In the mouse's absolute mode, with MAXX and MAXY set to the screen's WIDTH − 1 and HEIGHT − 1, MX and MY go
  straight into PTRX and PTRY ([the USB card](#the-usb-card)). The pointer moves at most one frame
  after the write, as a sprite does.

**The default arrow (decided, 3)** is built into the card: no handle, no card memory, nothing to load. It is the
arrow OODOS draws now, pixel for pixel: 8 pixels wide and 16 high, its hotspot its top left pixel
(0, 0), its outline black and its inside white, the rest clear. In the picture, `K` is black, `W` white and `.`
clear; the top row is row 0:

```
K.......
KK......
KWK.....
KWWK....
KWWWK...
KWWWWK..
KWWWWWK.
KWWWWWWK
KWWWWKKK
KWKWWK..
KK.KWWK.
K..KWWK.
....KWWK
....KWWK
.....KK.
........
```

Its two colours are the card's own, black `$000` and white `$FFF`, not palette entries: a program that rewrites the
palette, as a game or a picture viewer does, still sees the arrow. With PTRIMG 0 the card uses the arrow's own hotspot
and ignores PTRHOTX and PTRHOTY, so going back to the default is one write, PTRIMG 0. *(The other choice, two palette
indexes for the arrow, would make the default vanish in a palette whose entries are dark, or show it in a program's
colours that no one chose for it.)*

**A loaded shape** is a surface the program makes and names in PTRIMG, as a text layer's TILE names its font:

- **Loading one (decided, 1):** SURF_ALLOC a surface, write its pixels (through the aperture, by MEM_WRITE or
  RECT_WRITE, or with the draw commands), set PTRHOTX and PTRHOTY, and write its handle to PTRIMG. The card reads the
  shape from the handle in each vertical blank and keeps the latched handle as it keeps any other
  ([freeing what is shown](#card-memory-and-surfaces)), so a program frees it only after naming another or 0. A
  program with two shapes (an arrow of its own and an hourglass) keeps both surfaces and switches PTRIMG and the
  hotspot in one frame. *(The other choices: a window of pixel registers, which would take far more register space
  than is free and be written a byte at a time; or a command that copies a surface into the card's own slot, which
  would need the firmware running, and a second copy of what the handle already holds.)*
- **Its format and size (decided, 2):** an **I8** surface, each pixel a palette index; an **I4** surface, each
  pixel PTRPAL × 16 + the pixel, as a 4-bit sprite's; or an **RGB444** surface, each pixel its own colour, for a
  shape whose colours don't follow the palette. Its width and height are the surface's, **1-64 pixels each**, as a
  sprite's largest. The pitch is the surface's, as for any surface ([the formats](#card-memory-and-surfaces)).
- **Transparency** is the card's rule: a pixel of 0 before PTRPAL is added, on I8 and I4; on RGB444, bit 15. A clear
  pixel shows what is behind the pointer. Colour 0's being clear is the palette's rule for layers and sprites, so a
  palette pixel of the pointer is never palette entry 0.
- **Colours** are the palette's as it shows this frame, PTRPAL added on I4 and nothing else: a layer's PALOFS isn't.
- **The hotspot** is PTRHOTX and PTRHOTY, a pixel of the shape, 0-63; a hotspot outside the shape is allowed and
  draws the shape that far from the place, which is the program's to avoid.
- **A shape that can't be shown (decided, 4):** a PTRIMG that names no handle, a plain handle, an I1 surface, or a
  surface wider or higher than 64: the pointer shows the default arrow, at the arrow's hotspot, and STATUS's SURFBAD
  is set at the vertical blank that latched it. The user never loses the pointer to a program's mistake, and the
  program can still find it. *(The rule for every other handle register is to show nothing; for a pointer that would
  leave a user with no way to point.)*

**Where it draws (decided, 5).** The shape's top left pixel goes at (PTRX − the hotspot's X, PTRY − the hotspot's
Y), in the screen mode's pixels, one shape pixel to one screen pixel in every mode:

- **At the edges** the shape is clipped, never moved: whatever part of it falls off the screen isn't drawn. So a
  hotspot reaches every pixel of the screen, its left and top edges included: an hourglass whose hotspot is its
  middle (7, 7) at PTRX 0 shows its right half, its middle on the screen's first column. *(OODOS's sprite today stops
  the hourglass's corner at 0, so its middle can't reach the screen's first 7 columns or rows.)*
- **PTRX and PTRY are unsigned, with no wrap:** a place past the screen's right or bottom edge (PTRX of WIDTH or
  more) shows only what of the shape reaches back onto the screen, which with a hotspot inside it is nothing. The
  card never clamps or moves the place; the host keeps it within the screen, as the mouse's MAXX and MAXY do.
- **The border too:** the pointer is drawn over everything the native display shows, the BORDER colour included (at
  the sides of a centred bitmap 256 or 512, or past a text layer's extent), and over a splash a program plays.
- **In front of everything:** the pointer is the last thing drawn, in front of the border, both layers, every
  sprite at every depth, and the text cursor. It isn't a sprite: it isn't one of the 64, isn't counted in the
  sprites a line (SPRITES, SPRDIRECT), and takes no part in collisions.

**Screen modes and the display (decided, 6).**

- **A new screen mode keeps every pointer register,** as it keeps every other register
  ([what a change does](#screen-modes)). The place is in the new mode's pixels from the frame the mode changes, and
  the shape keeps its size in pixels (an arrow 16 pixels high at 640×480 is 16 at 800×600). A place past the smaller
  screen, after a change from 800×600 to 640×480, shows as the edges say until the host moves it. So a host that
  changes mode sets the mouse's MAXX and MAXY to the new screen and moves the pointer inside it in the same frame
  (for OODOS, its call that changes mode, oodos issue 92).
- **Display off** (CTRL bit 0 clear): black, and no pointer. **In the Apple II modes** the native display isn't
  drawn, so neither is the pointer; the registers keep their values, and /RESET (entering or leaving Apple IIe mode)
  clears them.
- **SHOW clear** hides it whatever else is set.

**Its cost on the card:** the default arrow is in the logic, 16 rows of 8 pixels at 2 bits. A loaded shape is read
in the vertical blank into a buffer of block RAM, at most 64 × 64 pixels of 12-bit colour and a clear bit, about
6.5 KB; on a 64 × 64 RGB444 surface (8 KB) that is 512 fetches of 16 bytes, against some 15,000 in the vertical blank
at 640×480 (45 lines of about 335) and some 7,800 at 800×600 (28 lines of about 278), beside the text layers' first
two rows ([the row glyph cache](#how-it-fits-the-row-glyph-cache)). The scan-out reads nothing from SDRAM for it
while it draws, so the fetches a line and each mode's figures ([the budget](#the-bandwidth-budget-by-mode)) don't
change. The block RAM brings the most the text layers and the pointer take at 800×600 to about 21 KB, at most about
101 KB of the 25F's 126 KB with the budgeted 48-80.

<a id="why-the-pointer-changes-nothing"></a>

**Why nothing existing changes:**

1. **The registers were reserved,** `$30-$39`, and /RESET sets them to 0: the pointer hidden. Nothing writes them
   now: the BIOS writes each register by name and has none of these, and OODOS 2.x draws its pointer as a sprite.
2. **A card without the bit** (the emulator before it follows this) reads 0 there and drops writes, the reserved
   rule, and draws no pointer. A program checks POINTER before it uses the registers, and without it draws its
   pointer as a sprite, as it does today; reading the registers back is no test, since 0 is their reset value too.
3. **Hidden draws nothing:** with SHOW clear every pixel is what the layers and sprites make, so a program that
   doesn't set it sees the same frames, byte for byte.

### Screen modes ###

**Decided (the owner, 2026-12-17, oo-2 issue 17; the decisions are quoted on the issue).** The software allows any
resolution and never locks to a fixed set:

- **The card describes its own modes:** a list of any length, read by the host, each entry giving the mode's size,
  refresh and timing, and what the card can show in it. There is no fixed table of mode numbers and no bit per mode.
- **Positions and sizes are 16 bits,** enough for 8K and beyond.
- **This card's list holds 640×480 and 800×600,** what its pixel clock and card memory allow; **640×480 stays the
  default**, so nothing that runs today changes ([below](#why-the-default-doesnt-change)).
- **The bandwidth limit is a per-mode figure the card reports,** not a rule software is built around.

The details below (where the setting lives, when it acts, which layers follow the screen, the sprite wrap, the
scrolls' reach, the splash and the Apple II modes, the feature bit) were the coordinator's to settle, and are settled
here. The emulator follows this (ooe-6502 issue 29); OODOS's side, a mode in `VID_OPEN`, the list and a call to change
mode, is oodos issue 92.

The setting is called **the screen mode** (SCREEN), not the video mode, since VMODE already chooses between the
native layers and the SNES mode; the two are independent.

#### The setting and the list ####

| Register | Access | What | Latched |
|---|---|---|---|
| SCREEN, `$46-$47` | read/write | the screen mode: **an index into the card's list**; 0, its first, from reset | yes |
| MODES, `$48-$49` | read | **how many entries the list has:** 2 on this card; 0 on a card without it | |
| MODESEL, `$4A-$4B` | read/write | which entry MODEINFO shows: 0 to MODES less 1; 0 from reset | no: at once |
| MODEINFO, `$50-$6F` | read | **the entry MODESEL names,** 32 bytes ([below](#a-modes-entry)); 0 past the end | |

- **Reading the list:** write MODESEL, then read MODEINFO's bytes; repeat for each index below MODES. MODESEL changes
  nothing on the screen, so a program, the ROM or the monitor reads the list at any time, with the display running.
- **Choosing a mode:** write its index to SCREEN. A write of an index of MODES or more is ignored, as VMODE's is; a
  read gives the index last taken. **By size:** the host reads the entries and writes the index of the one whose
  width and height (and refresh, if two share a size) it wants; OODOS's call to change mode does this (oodos issue 92).
  There is no register that takes a size, since a size names no timing.
- **Entry 0 is the mode /RESET sets.** On this card, and on every card whose ID is `$93`, it is 640×480 at 59.94 Hz,
  which the splash, the Apple II modes and every program written so far assume. The order of the rest is the card's:
  a program reads the sizes and never assumes what an index means beyond 0.
- **A card without the list** reads 0 in MODES and MODEINFO (the reserved rule), which a host takes as one mode,
  640×480, the card's only timing; DP_FEATURES's byte 2 bit 3, MODES, says the same ([the features](#commands-1)).
- **SCREEN, MODES and MODESEL are 16 bits,** little-endian, each taking its value when its high byte is written (the
  card's rule for its 16-bit registers), so the list's length is not capped by a byte. A 16-bit store writes them.

**Why an index register and a window.** The ROM, a program and the monitor all read registers with plain loads, and
the card's registers answer at once, even while its firmware restarts ([the protocol's
registers](#the-protocols-registers)). A command that returned the list would need the firmware running, a ring
round trip and a reply to parse for what is a constant, and the monitor couldn't read it with a peek. A descriptor
table in card memory would need a handle the host knew in advance (handles are the host's own choice) and a transfer
or an aperture mapping to read it. The index and window take 38 of the card's reserved bytes, work for any number of
entries, and an entry can grow into its own reserved bytes, which read 0 on earlier cards.

<a id="a-modes-entry"></a>

**A mode's entry** (MODEINFO, offsets from `$50`; multi-byte fields little-endian):

| Offset | Field | What | 640×480 | 800×600 |
|---|---|---|---|---|
| `+$00-$01` | WIDTH | the pixels a line shows | 640 | 800 |
| `+$02-$03` | HEIGHT | the lines a frame shows; the vertical blank starts at this line | 480 | 600 |
| `+$04-$05` | REFRESH | frames a second, in hundredths | 5,994 | 6,032 |
| `+$06-$07` | HTOTAL | the pixels a line takes, blanking included | 800 | 1,056 |
| `+$08-$09` | VTOTAL | the lines a frame takes: LINE counts 0 to VTOTAL less 1 | 525 | 628 |
| `+$0A-$0D` | PCLK | the pixel clock, in kHz | 25,175 | 40,000 |
| `+$0E` | FLAGS | bit 0 HSYNC positive; bit 1 VSYNC positive; the rest 0 | 0 | 3 |
| `+$0F` | SPRWRAP | the sprite wrap is 2 to this power ([positions](#positions-of-16-bits)) | 10 | 10 |
| `+$10` | DIRECT | the most direct 640 layers shown at once | 2 | 1 |
| `+$11` | SPRITES | the sprites drawn a line | 32 | 32 |
| `+$12` | SPRDIRECT | the sprites drawn a line while a direct 640 layer is shown | 32 | 16 |
| `+$13` | | reserved, 0 | | |
| `+$14-$15` | FETCHES | about how many 16-byte fetches a line the scan-out has: a figure, not a promise | 290 | 240 |
| `+$16-$1F` | | reserved, 0: a later card's fields | | |

- **The limits are the card's to enforce,** a mode at a time: a direct 640 layer past DIRECT shows nothing, and
  STATUS's SURFBAD is set at the vertical blank that latched it; while a direct 640 layer is shown, a line draws its
  SPRDIRECT lowest-numbered sprites, else its SPRITES. So a program, or the emulator, knows exactly what will show
  from the entry, and a program that wants more than a mode gives picks another mode or fewer layers.
- **A direct 640 layer counts as shown,** for DIRECT and SPRDIRECT, only while it is switched on and its handle is
  valid: with layer 0's handle bad, layer 1 is the one shown (decided 2026-12-17, with the emulator).
- **FETCHES** is for a program or a tool that wants to judge a mix of its own; the card promises only what DIRECT,
  SPRITES and SPRDIRECT say.
- **800×600's timing** is VESA's standard 800×600 at 60 Hz: 800 pixels shown, then 40 of front porch, 128 of sync
  and 88 of back porch; 600 lines shown, then 1 of front porch, 4 of sync and 23 of back porch. The Si5351A, fitted,
  makes the 40 MHz; the TFP410 (to 165 MHz) and the ADV7123 take it with room to spare
  ([video-card-hw.md](video-card-hw.md#display-outputs)), so the card needs no new part. A later bitstream may add
  modes that fit its clock and its SDRAM; a program finds them in the list with nothing new.

**When it takes effect.** SCREEN is latched at the next vertical blank, with the handles, the scrolls and a text
layer's settings: the frame being drawn finishes in the old mode, and its vertical blank interrupt comes at the old
mode's HEIGHT; the blank, the syncs and the next frame are the new mode's. So a program writes SCREEN and whatever
goes with it (a text layer's new MAP, say) in one frame, and they show together. A display may take a moment to lock
to the new timing; that is the display's, not the card's.

**What a change does.**

- **No other register changes.** The layers, their handles, scrolls and text settings, the sprites, the palette, the
  border, IEN, LINE and MODESEL keep their values; card memory and the handles are untouched, and nothing is cleared.
- **What the registers mean follows the mode:** each layer covers the new screen as [below](#the-layers-in-a-mode); a
  text layer whose COLS or ROWS is 0 counts "as many as fit" afresh; the sprites' units and wrap are the new mode's.
- **The text layer:** at 8×16 cells with COLS and ROWS at 0, 80×30 becomes 100×37 at 800×600, so its MAP must hold
  7,400 bytes; the 4,800 of 80×30 show nothing (SURFBAD), the rule for any handle too small. So the host gives the
  layer its new MAP in the same frame, or sets COLS and ROWS to 80 and 30, which keeps the old layer at the top left
  with the border round it. OODOS's change-mode call does one or the other (oodos issue 92).
- **LINE** keeps its value: a line of VTOTAL or more never matches. Its read is the line being drawn, counted in the
  mode's own lines.
- **The splash and the Apple II modes are entry 0's, 640×480.** /RESET sets SCREEN to 0, and entering and leaving
  Apple IIe mode are both a /RESET. A splash a program starts in another mode is drawn at 640×480, centred, black
  round it (at 800×600, x 80-719 and y 60-539).

#### The layers in a mode ####

In a mode WIDTH × HEIGHT, six of the eight types follow the screen: they cover it all, and a bitmap's surface must be
at least the screen's size (a smaller one shows nothing, SURFBAD). Bitmap 256 and 512 are defined by a fixed size, so
they keep it, centred both ways with the BORDER round them, as they are centred across at 640×480 (where the centring
down is 0):

| TYPE | Name | Shown in a mode W × H | At 800×600 | MAP's surface, at least |
|---|---|---|---|---|
| 0 | text 80×30 | as many cells as fit (COLS, ROWS 0), else COLS × ROWS | 100×37 of 8×16 | ([below](#text-at-800600)) |
| 1 | text 40×30 | the same, doubled across | 50×37 | |
| 2 | tile | W/2 × H/2, doubled both ways | 400×300 | |
| 3 | bitmap 256 | 512×480 (256×240 doubled), from x (W − 512)/2, y (H − 480)/2 | x 144-655, y 60-539 | I8, 256×240 |
| 3, WIDE | bitmap 256 with [WIDE](#bitmap-256-wide) | 640×480 (320×240 doubled), from x (W − 640)/2, y (H − 480)/2 | x 80-719, y 60-539 | I8, 320×240 |
| 4 | bitmap 512 | 512×480, from x (W − 512)/2, y (H − 480)/2 | x 144-655, y 60-539 | I4, 512×480 |
| 5 | mono | W × H | 800×600 | I1, W × H |
| 6 | bitmap 640 | W × H | 800×600 | I8, W × H |
| 7 | direct 640 | W × H | 800×600 | RGB444, W × H |

- **Halves and centring round down,** for a mode with an odd size; a mode smaller than 512×480 shows the middle of
  bitmap 256 and 512, cut at the edges (smaller than 640×480, of a WIDE bitmap 256).
- **The names stay:** bitmap 640 and direct 640 keep their names and backplane.inc's `VIDEO_BITMAP640` and
  `VIDEO_DIRECT640`. What they mean is a byte a pixel, and RGB444, over the whole screen; at 640×480 that is today's.
- **The aperture at 800×600:** an I8 surface of 800×600 is 480,000 bytes, so it fits the 512 KB aperture with the
  console's text and font beside it (about 30 KB to spare at 100×37). A direct one (960,000 bytes) doesn't, as direct
  640's 600 KB doesn't now: it is filled by transfers and drawn by commands. **Card memory:** 960,000 bytes of 32 MB, or
  about 1.9 MB double-buffered. A larger mode's screens are the same sums.

<a id="text-at-800600"></a>

**Text at 800×600,** with V1's cells ([the text layer's cells](#the-text-layers-cells)) and COLS and ROWS at 0:

| CELLW × CELLH | Columns × rows | Covers | MAP | Font |
|---|---|---|---|---|
| 0 × 0, so 8 × 16 | 100 × 37 (text 40: 50 × 37) | 800 × 592 | 7,400 (3,700) | 4,096 |
| 8 × 8 | 100 × 75 | 800 × 600 | 15,000 | 4,096 |
| 6 × 11 | 133 × 54 | 798 × 594 | 14,364 | 4,096 |
| 8 × 14 | 100 × 42 | 800 × 588 | 8,400 | 4,096 |
| 16 × 32, the largest | 50 × 18 | 800 × 576 | 1,800 | 16,384 |
| 4 × 4, the smallest | 200 × 150 | 800 × 600 | 60,000 | 4,096 |

**The row glyph cache at 800×600,** each figure on its resource: SDRAM bandwidth, at most about 56 fetches a line for a
text layer (4×4 cells: 25 + 200 a text row, over 4 lines), against 45 at 640×480; block RAM, a row buffer at most
about 3.5 KB (4×32 cells), so about 14 KB for two text layers' four buffers against about 11 KB (at most about 94 KB
of the 25F's 126 KB with the budgeted 48-80); SDRAM capacity, 60,000 bytes of cells at most, within the aperture. The
first two rows a frame shows are still read in the vertical blank, 28 lines at 800×600: the largest pair (4×32 cells,
850 fetches) takes about 4 of them. A row buffer grows with the screen's width, so a card lists only the modes its
block RAM holds.

#### The bandwidth budget by mode ####

This is how this card's DIRECT, SPRITES, SPRDIRECT and FETCHES are found. It is the SDRAM's bandwidth, counted as
[video-card-hw.md](video-card-hw.md#the-bandwidth-budget) counts it, in fetches of 16 bytes a line. **The SDRAM keeps
its 100.7 MHz clock in every mode** (from the 25.175 MHz oscillator, not from the pixel clock), so it gives the same
170 MB/s or so; but a line at 800×600 is shorter, 26.40 µs against 31.78, so it gets **about 278 fetches a line**
against about 335. Refresh takes about 4, and the bus's traffic at most about 34 (word DMA through DP_DATA at its
fastest), which leaves **about 240 for the scan-out** against about 290.

| What | Fetches a line at 640×480 | At 800×600 |
|---|---|---|
| Text, 8×16 cells (the row glyph cache) | about 6 | about 7 |
| Tile, 8×8, 4 or 8 bits a pixel | 47 | 58: 51 tile rows and 7 bursts of map |
| Bitmap 256 or 512 | 16 | 16 (the same size) |
| Bitmap 256 with WIDE | 20 | 20 (the same size) |
| Mono | 5 | 7 |
| Bitmap 640, a byte a pixel | 40 | 50 |
| Direct 640, two bytes a pixel | 80 | 100 |
| 32 sprites of 16 pixels at 4 bits, typical | 32 | 32 |
| 32 sprites of 64 pixels at 8 bits, the worst case | 128 | 128 |

At 800×600, against about 240:

| Layers and sprites | Fetches | Fits |
|---|---|---|
| Two direct layers, the worst-case sprites: 640×480's figures | 328 | no |
| Two direct layers, typical sprites | 232 | yes, near the edge |
| Direct, bitmap 640, the worst-case sprites | 278 | no |
| Direct, tile, the worst-case sprites | 286 | no |
| Direct, text, the worst-case sprites | 235 | yes |
| Direct, tile, 16 worst-case sprites | 222 | yes |
| Direct, bitmap 640, 16 worst-case sprites | 214 | yes |
| Two bitmap 640 layers, the worst-case sprites | 228 | yes |
| Two tile layers, the worst-case sprites | 244 | at the edge, as 640×480's worst case is (288 of about 290) |

The tile layer's 7 bursts of map come once a tile row, not every line, so two tile layers' real figure is nearer
232; the table counts them every line, as video-card-hw.md's does.

**So 800×600's entry reports DIRECT 1 and SPRDIRECT 16:** one direct layer, and while it is shown the 16
lowest-numbered sprites a line; everything else is as at 640×480, whose entry reports 640×480's figures (two direct
layers and 32 sprites of any size, the owner's assumption, carried). These are the OO-1's recorded fallback (one direct
layer at a time) and a sprite limit of the kind the card has already, so the card enforces them exactly and the
emulator shows them exactly. The draw engine gets what the scan-out leaves, as now. A board with more bandwidth (two
SDRAMs on 32 bits, [video-card-hw.md](video-card-hw.md#headroom)) reports larger figures, and a program that reads them
uses them with nothing new.

#### Positions of 16 bits ####

**Decided (the owner, 2026-12-17):** positions and sizes are 16 bits. **Settled here:** where the bits go, and how
they wrap.

- **The scrolls:** HSCROLL and VSCROLL take all 16 bits. A layer wraps at its extent, as now, so the value is taken
  modulo it: a bitmap or mono layer's surface's width and height, a text layer's COLS × CELLW and ROWS × CELLH, a tile
  layer's map. Extents reach 65,535 each way in every mode, so the display shows any surface it can hold.
- **Sizes:** a surface's width and height are 1-65,535 each (SURF_ALLOC's, [commands](#commands-1)), as card memory
  allows (`E_MEMORY`); a text layer's COLS and ROWS are 16 bits, their high bytes in the layer's `+$E` and `+$F`
  ([the text layer's cells](#the-text-layers-cells)). The draw commands' x, y, width and height were 16 bits already.
- **The sprites:** X is byte 2 and byte 3's bits 6-0, Y is byte 4 and byte 5's bits 6-0: **15 bits each,** since byte
  3's bit 7 is FULL, which programs set today, and Y matches X. Byte 5's bit 7 stays reserved, written 0. The card
  takes X and Y modulo **the mode's sprite wrap**, its entry's SPRWRAP.
- **The sprite wrap** is the smallest power of two that is at least 1,024 and at least the larger of the mode's
  WIDTH and HEIGHT plus 64 (the largest sprite), so a sprite can always start wholly off the left or the top: 1,024 at
  640×480 and at 800×600 (864), 2,048 at 1,920×1,080, 8,192 at 7,680×4,320. The same wrap serves a doubled sprite,
  whose units are half the screen's each way, as it does today. 15 bits reach a wrap of 32,768, so they serve any
  screen up to 32,704 each way, four times 8K's width.
- **So one rule serves every mode:** a program that writes a position modulo 32,768 (a sprite 4 pixels off the left
  at 32,764) is right in every mode, since each wrap divides 32,768 (32,764 modulo 1,024 is 1,020); one that writes
  modulo 1,024, as today, is right in every mode whose wrap is 1,024, both of this card's included.

**How today's 10-bit writes keep their meaning at 640×480** (and at 800×600):

1. **Scrolls of 0-1,023,** bits 15-10 at 0, show the same picture: the value was taken modulo the extent, and still
   is. That is every write in the repositories: OODOS's `GX_SCROLL` takes 0-1,023, Basic writes 0 and 440, the console
   keeps its own within 480 (oodos and oobasic `main`, 2026-12-17). A write with bits 15-10 set had them dropped and is
   now taken whole, which differs only where the extent doesn't divide 1,024; nothing writes one.
2. **A surface over 1,024 named by a layer** showed its first 1,024 (the emulator wraps there); now it shows whole.
   Nothing shows one: the wider surfaces in the repositories (Basic's 2,048-wide font sheet) are drawn on, not shown.
3. **A text extent over 1,024** showed nothing; now it shows: a refusal becomes an answer, as DRAWTEXT's new heights
   were. A SURF_ALLOC of a width or height over 4,096 was `E_PARAM`, and is now made.
4. **Sprites:** bits 14-10 of X and Y were reserved and written 0, and both modes' wrap is 1,024, so an entry written
   today shows in the same place. OODOS's pointer (written "less the hotspot, modulo 1,024") still shows its hotspot
   at the left and top edges. A wrap of 32,768 or 65,536 in every mode would have put such a pointer off the right or
   the bottom, out of sight: the reason the wrap is the mode's, and the smallest that serves it.

#### Why the default doesn't change ####

1. **/RESET and DP_CTRL's RESET set SCREEN to 0** ([video registers](#video-registers)), entry 0, 640×480, so every
   program and test starts there, as do the ROM, the splash, the diagnostics and Apple IIe mode.
2. **Nothing writes it now.** `$46-$6F` were reserved; the BIOS writes each register by name, and OODOS 2.x's
   `VID_OPEN` takes no mode until oodos issue 92 adds one, which gives an existing program 640×480 (the plan's
   promise).
3. **640×480 is today's timing exactly,** 59.94 Hz: the Apple II's frame rate, the OO-1's reason for it, and what
   every count in frames assumes (the splash's 300 frames in 5 s, the blink's 1.9 Hz, a game's speed). 800×600 runs at
   60.32 Hz, about 0.6 % faster; a program that counts frames reads REFRESH.
4. **640×480 is the one timing every DVI display must take,** and every VGA display does; 800×600 is common, not
   required.
5. **640×480's figures** (two direct layers and 32 sprites of any size) are its entry's; another mode's are its own
   ([above](#the-bandwidth-budget-by-mode)).

So a program that doesn't write SCREEN sees the same frames, byte for byte, and the existing video tests keep passing
unchanged, which the emulator's change (ooe-6502 issue 29) shows.

### Commands ###

**OO-2 (decided 2026-12-02, batch 4's dispositions).** The card's own commands, in the class's range (`$20-$EF`),
grouped by the high nibble. Arguments are little-endian; x and y are pixels, from the surface's top left.

| Op | Name | Arguments | The reply's results |
|---|---|---|---|
| `$20` | SURF_ALLOC | +0-1 a handle, the host's choice; +2-3 the width, 1-65,535; +4-5 the height, 1-65,535; +6 the format (1-4); +7 flags, MEM_ALLOC's: bit 0 CLEAR, bit 1 MAPPABLE, bit 2 [BANK](#bank-surfaces) (firmware 1.1) | +0-1 the pitch, **always the width × the format's bits rounded up to 16 bits, in bytes: the rows are never padded** ([the pitch](#card-memory-and-surfaces)); +2-5 the size in bytes, the pitch × the height |
| `$21` | SURF_INFO | +0-1 a handle | +0-1 the width, +2-3 the height (a plain handle: its size as the width, and 1), +4 the format (0 a plain handle), +5 bit 0 MAPPABLE, bit 1 the host holds it, +6-7 the pitch, +8-11 the size, +12-14 its aperture address while the host holds it, else 0 |
| `$30` | RECT_WRITE | +0-1 a surface; +2-3 x; +4-5 y; +6-7 the width; +8-9 the height | none; a transfer to the card opens: the rectangle's rows, top first, each its width's bytes |
| `$31` | RECT_READ | the same | none; a transfer from the card opens, the rows as RECT_WRITE takes them: **the read-back** |
| `$40` | FILL | +0-1 a surface; +2-3 x; +4-5 y; +6-7 the width; +8-9 the height; +10-11 a pixel value | none, once filled |
| `$41` | COPY | +0-1 the source; +2-3 x; +4-5 y; +6-7 the destination; +8-9 x; +10-11 y; +12-13 the width; +14-15 the height | none, once copied |
| `$42` | BLIT | COPY's, then +16 flags: bits 1-0 OP (0 copy, 1 AND, 2 OR, 3 XOR), bit 2 KEY, bit 3 EXPAND; +17 reserved, 0; +18-19 the key; +20-21 the foreground; +22-23 the background | none, once drawn |
| `$43` | DRAWLINE | +0-1 a surface; +2-3 x0; +4-5 y0; +6-7 x1; +8-9 y1 (the four signed); +10-11 a pixel value | none, once drawn |
| `$44` | DRAWTEXT | +0-1 a surface; +2-3 x; +4-5 y (signed); +6-7 the font's handle; +8 the glyphs' height (1-32; 0 means 16); +9 flags: bit 0 TRANSP, the background not drawn; bits 7-3 the glyphs' width (1-16; 0 means 8); +10-11 the foreground; +12-13 the background; +14 the count *n*; +15… *n* character codes | none, once drawn |
| `$45` | SCOLS | +0-1 an I8 surface; +2-3 the texture's handle; +4-5 the list's handle; +6-9 the list's offset in it; +10-11 the entries *n*; +12-13 the view's x, +14-15 its y, +16-17 its width, +18-19 its height; +20-21 the texels a column, 1-256; +22 flags: bit 0 KEY, bit 1 CMAP; +23 the key; +24-25 a colormap's handle (with CMAP) | +0-1 the entries drawn, +2-3 those skipped, once drawn: [scaled columns](#scaled-columns) (firmware 1.2) |
| `$50` | VSYNC | none | none, at the start of the next vertical blank: the commands after it run after it |
| `$70` | APPLE_CHARS | +0-3 the length, 2,048-8,192 | none; a transfer to the card opens for the IIe's character set ([Apple II modes](#apple-ii-modes)) |

The numbers in `$22-$2F`, `$32-$3F`, `$46-$4F`, `$51-$6F` and `$71-$7F` are kept for the class's later commands;
`$80-$8F` for [the SNES mode](#the-snes-mode-reserved).

- **The rectangle transfers replace revision 2's port.** A transfer of a whole surface, or of any run of bytes, is the
  protocol's MEM_WRITE and MEM_READ; a rectangle of a surface is RECT_WRITE and RECT_READ, which do what PSTEP's
  strides did (a column is a rectangle 1 wide). Both go through DP_DATA, by DMA on channel 1 or by the CPU
  ([transfers](#data-transfers-and-dma)), and RECT_READ is the kickoff's read-back. The rectangle must lie inside the
  surface (`E_RANGE`); on I1 and I4 its x and width are whole bytes (multiples of 8 and of 2: `E_PARAM`). A plain
  handle has no rows: `E_FORMAT`.
- **The draw commands** run on the card, in order with everything else in the ring. FILL, COPY, BLIT, DRAWLINE and
  DRAWTEXT clip to their surfaces: what falls outside is not drawn, and a command that draws nothing still replies 0.
  COPY and BLIT copy overlapping rectangles as if through a buffer, and need the two surfaces of one format (`E_FORMAT`)
  but for BLIT's EXPAND. A pixel value is the format's: its low bits for I1, I4 and I8, the word for RGB444.
- **Edge cases (decided 2026-12-03, the emulator's M4b, points 1-3):** RECT_WRITE and RECT_READ with a width or height
  of 0 answer E_PARAM and open no transfer; DRAWTEXT whose count runs past the codes sent answers E_LENGTH; SURF_INFO
  reads the host-holds bit and never clears it.
- **BLIT's flags.** OP combines each source pixel with the destination's (the bits, in the format); KEY leaves a
  destination pixel alone where the source's is the key; EXPAND takes an I1 source into any destination, its 1s drawn
  in the foreground and its 0s in the background (or not at all, with KEY). So a cursor, a glyph cache and a
  save-under are one command each.
- **DRAWTEXT** draws glyphs of its width and height (8×16 when both are 0, as before), left to right, a glyph's
  width apart, with no wrap, from a font laid out as a text layer's for that cell ([the text layer's
  cells](#the-text-layers-cells): a glyph at its code × the stride, its rows top first, 1 or 2 bytes each, the
  leftmost pixel in bit 7); up to 237 codes in a record. A width over 16 or a height over 32 is `E_PARAM`; flags bits
  2-1 are reserved, and software writes 0 there. *Added 2026-12-16 (oo-2 issue 16):* the width, and heights of 17-32; until
  now glyphs were 8 pixels wide and 1-16 high, and the font's stride 16 bytes, which a width up to 8 and a height up
  to 16 keep.
- **SCOLS** (firmware 1.2) draws a whole list of scaled columns in one command, the list read from card memory:
  [scaled columns](#scaled-columns). It clips to its view and its surface as the others do.
- **VSYNC** is for drawing without tearing: a host queues VSYNC and then the copy of its back buffer, and the copy runs
  in the blank. Its reply is the protocol's REPLY, so a host that waits on it waits for the frame.
- **The protocol's commands on this card:** STOP ends the draw command running, the queue's later ones then running as
  usual, and the splash; the display and its registers carry on. SELFTEST's bits are card memory's free part (bit 0),
  the scan-out's line buffers and palette memory (bit 1) and the draw engine, a fill and a copy checked by their CRC
  (bit 2). MEM_READ, MEM_HOST and MEM_UNMAP work, and DP_DATA takes words. IDENTIFY's name is "OO-2 video".
- **No events of its own** in this version: the vertical blank, the line and a collision are its own registers'
  interrupts (DP_ISR's OWN), and the draw commands' ends are their REPLYs. The class's event kinds are kept, numbered as
  its commands.

**The class's errors** (`$40-$7F`): `$40` `E_FORMAT`, a handle that isn't a surface where one is needed, or a format
that doesn't suit the command (a COPY between two formats, a rectangle on a plain handle). Every other refusal is the
protocol's: `E_PARAM`, `E_HANDLE`, `E_RANGE`, `E_MEMORY`, `E_APERTURE`.

**The class's features** (DP_FEATURES's byte 2, batch 3's 19, and byte 3 from firmware 1.2); bytes 4-7 reserved, 0:

| Bit | Name | Meaning |
|---|---|---|
| 0 | DRAW | the draw commands (`$4x`) and VSYNC |
| 1 | APPLE | the Apple II modes, and APPLE_CHARS |
| 2 | SNES | the SNES mode, VMODE's 1: **reserved**, 0 until a card has it |
| 3 | MODES | [screen modes](#screen-modes) (oo-2 issue 17): the list of modes, SCREEN, and 16-bit positions and sizes |
| 4 | CURSOR | [the text cursor](#the-text-cursor) (oo-2 issue 23): CURCTL, CURBLINK, CURTOP, CURBOT, CURX, CURY and CURCOL |
| 5 | POINTER | [the mouse pointer](#the-mouse-pointer) (oo-2 issue 29): PTRCTL, PTRPAL, PTRX, PTRY, PTRHOTX, PTRHOTY and PTRIMG |
| 6 | WIDE256 | [bitmap 256's WIDE](#bitmap-256-wide) (oo-2 issue 36): CONFIG bit 3 on bitmap 256 shows 320 pixels across, doubled to 640. Firmware 1.1 on. (Not byte 0's WIDE, which is DP_DATA's words) |
| 7 | BANK | [BANK surfaces](#bank-surfaces) (oo-2 issue 36): MEM_ALLOC's and SURF_ALLOC's flags bit 2, the surface held at a 64 KB bank's start of the aperture. Firmware 1.1 on |

*Byte 3* (firmware 1.2 on; byte 2 is full). *Proposed:* these two bits, in the order the owner put the work:

| Bit | Name | Meaning |
|---|---|---|
| 0 | PORT | [the pixel ports](#the-pixel-ports) (oo-2 issue 41): PORTCM, PORTSURF, PORT, PORTMAP, PORTX, PORTY and PORTCTL, and STATUS's PORTBAD |
| 1 | SCOLS | [scaled columns](#scaled-columns) (oo-2 issue 42): the command SCOLS, `$45` |
| 2-7 | | reserved, 0 |

The protocol's byte 0 on this card: FWUPDATE, READ, WIDE, APERTURE and SELFTEST all set. Bitmap 640, direct 640 and the
full-resolution sprites have no bit: they are part of `$93`'s definition, as the OO-1 made them part of revision 2's.

<a id="the-video-cards-firmware"></a>**The card's firmware versions** (DP_FWVER; the card is `$93` with every
firmware, [a card's firmware](#a-cards-firmware-version-and-features)). A driver uses a feature by its bit, never by
the version:

| Firmware | DP_FWVER | Byte 2 | Byte 3 | What it adds |
|---|---|---|---|---|
| **1.0** | `$01 $00` | `$3B` | `$00` | the card as the kits `oo2/0.1`-`oo2/0.14` model it (their `dpvideo` line has no `fw=`): DRAW, APPLE, MODES, CURSOR and POINTER |
| **1.1** | `$01 $01` | `$FB` | `$00` | **WIDE256**, [bitmap 256's WIDE](#bitmap-256-wide) (the owner, 2026-12-20), and **BANK**, [BANK surfaces](#bank-surfaces) (2026-12-21), oo-2 issue 36; kits `oo2/0.15`-`oo2/0.17` |
| **1.2** | `$01 $02` | `$FB` | `$03` | **PORT**, [the pixel ports](#the-pixel-ports) (oo-2 issue 41), and **SCOLS**, [scaled columns](#scaled-columns) (oo-2 issue 42), from the OOGS work packet (the owner, 2026-12-21 and 2026-12-25); kit `oo2/0.18` on, with the card's 32 MB |

**What a program checks** for 1.2's additions: DP_FEATURES's byte 3 (`DP_FEATURES` + 3), bit 0 (`VIDEO_F3_PORT`)
before it writes the port registers and bit 1 (`VIDEO_F3_SCOLS`) before it sends SCOLS; on a card without them the
port's offsets are reserved (reads 0, writes ignored) and SCOLS is `E_UNKNOWN`. It reads DP_MEMSIZE, and MEM_INFO
for what is free, rather than taking 32 MB from the version; DP_FWVER is for showing. A card's memory and its
firmware are separate things: the kits before `oo2/0.18` model 8 MB, and kit `oo2/0.18` 32 MB with firmware 1.2.

**backplane.inc:** the commands `VIDEO_SURF_ALLOC`, `VIDEO_SURF_INFO`, `VIDEO_RECT_WRITE`, `VIDEO_RECT_READ`,
`VIDEO_FILL`, `VIDEO_COPY`, `VIDEO_BLIT`, `VIDEO_DRAWLINE`, `VIDEO_DRAWTEXT`, `VIDEO_VSYNC`, `VIDEO_APPLE_CHARS`;
BLIT's flags `VIDEO_BL_AND`, `VIDEO_BL_OR`, `VIDEO_BL_XOR`, `VIDEO_BL_KEY`, `VIDEO_BL_EXPAND`; DRAWTEXT's
`VIDEO_TX_TRANSP` and `VIDEO_TX_WIDTH` (the width's bits); SELFTEST's `VIDEO_T_MEMORY`, `VIDEO_T_LINES`,
`VIDEO_T_DRAW`; the error `VIDEO_E_FORMAT`; the features `VIDEO_F_DRAW`, `VIDEO_F_APPLE`, `VIDEO_F_SNES`,
`VIDEO_F_MODES`, `VIDEO_F_CURSOR`, `VIDEO_F_POINTER`, `VIDEO_F_WIDE256`, `VIDEO_F_BANK` (DP_FEATURES's byte 2),
`VIDEO_F3_PORT`, `VIDEO_F3_SCOLS` (byte 3); SCOLS `VIDEO_SCOLS`, its flags `VIDEO_SC_KEY` and `VIDEO_SC_CMAP`, and
an entry's fields `VIDEO_SC_X`, `VIDEO_SC_W`, `VIDEO_SC_H`, `VIDEO_SC_Y`, `VIDEO_SC_TEX`, `VIDEO_SC_T0`,
`VIDEO_SC_T1`, with `VIDEO_SC_SIZE` bytes.

### Which path for what ###

*Decided (the owner, 2026-12-21, the OOGS work packet, oocs issue 33; oo-2 issue 40):* DMA is the stated bulk path
to the card. Nothing here is new: it says which of the card's ways in suits which work, so a program and OODOS
choose the same way.

| Path | For | About |
|---|---|---|
| **DMA through DP_DATA:** MEM_WRITE and RECT_WRITE (MEM_READ and RECT_READ back), on channel 1 ([transfers](#data-transfers-and-dma)) | **bulk:** a whole frame built in RAM, images, fonts, tiles, textures, a list for [SCOLS](#scaled-columns) | about 20.5 MB/s with WIDE, 10.2 without ([the figures](#transfers)), the CPU free between pieces |
| **The aperture** ([above](#the-aperture)) | small, scattered or read access to a surface the host holds: a few pixels, a save-under, reading back what is there | about 3 MB/s of CPU stores; a read takes a wait state more |
| **The pixel ports** (firmware 1.2, [below](#the-pixel-ports)) | a column or a span drawn by the CPU pixel by pixel, through a colormap or not | a store a pixel, the card stepping the address |
| **The draw commands** ([above](#commands-1)) | drawing on the card: fills, copies, blits, lines, text, scaled columns | the card's own speed, at about 14 µs a command's round trip on the host's side |

- **The crossover is about 100 bytes.** Below it the aperture is quicker, since a transfer costs a command and its
  reply (about 14 µs, [the cost](#the-rings)) before its bytes move; above it DMA is, at several times the CPU's
  rate. The figure is the work packet's estimate, not a measurement.
- **A frame goes by DMA.** A program that builds its frame in RAM sends it whole, by RECT_WRITE or MEM_WRITE, rather
  than storing it through the aperture; the transfer is a command naming the surface, so it hands the surface to the
  card ([the surface contract](#surfaces-and-the-aperture)).
- **The card draws what it can.** A fill, a copy or a column list is one command, with no bytes crossing the bus but
  its record.

### The pixel ports ###

*Decided (the owner, 2026-12-21, the OOGS work packet; oo-2 issue 41):* a store to a fixed register writes one pixel
and steps the address by a preset stride (1, or a row for columns); a store of a texel index is looked up in a
colormap and the result written; a feature bit in a new DP_FEATURES byte. The video firmware 1.2's feature **PORT**
(DP_FEATURES's byte 3 bit 0). ***Proposed,*** for the owner to confirm: the registers, their offsets and the rules
below.

**What they are for:** a column (a ray-cast wall, a scaled sprite's post) or a span drawn by the CPU a pixel at a
time, where the CPU's work is the texels and the card's is the address. The work packet's estimate is about 15-20
cycles a column pixel, against 30-40 through the aperture: **an estimate, to be measured on the emulator.**

| Register | What |
|---|---|
| PORTSURF (`$3A-$3B`) | the surface the ports write: an I8 surface's handle; 0 none |
| PORTCM (`$02-$03`) | the colormap: a handle of at least 256 bytes, byte *i* the pixel for index *i*; 0 none |
| PORTX (`$4C-$4D`), PORTY (`$4E-$4F`) | the next pixel's place in the surface, 16 bits each, unsigned; read, where the port is now |
| PORTCTL (`$79`) | bit 0 DOWN: each pixel steps PORTY (a column); clear, PORTX (a span). Bits 7-1 reserved, 0 |
| PORT (`$3C-$3D`) | each byte written, at either offset, is a pixel value |
| PORTMAP (`$3E-$3F`) | each byte written, at either offset, is an index into PORTCM's colormap |

**How a byte written is drawn:**

1. **Its value:** a byte written to PORT is the pixel; a byte *i* written to PORTMAP gives PORTCM's byte *i*.
2. **Its place:** it is written at (PORTX, PORTY) of PORTSURF's surface, if that is inside the surface; outside, it
   is dropped.
3. **The step:** then PORTY (with DOWN) or PORTX goes up by 1, modulo 65,536, whether the pixel was written or not.

- **So a column** is PORTSURF and DOWN once, then for each column PORTX, PORTY and its texels, one store each; a span
  is the same with DOWN clear. A column that starts *n* rows above the surface's top starts at PORTY 65,536 − *n*: its
  first *n* pixels are dropped, and the rest land from row 0, so the host doesn't clip at the top or the bottom.
- **A 16-bit store writes two pixels,** the low byte's first, as the bus gives them, so a span at stride 1 goes two
  pixels a store, and PORTMAP turns two indices into two pixels.
- **What can't be used** drops the write and sets STATUS's **PORTBAD** (bit 5): a PORTSURF that names no handle, a
  freed one or one that isn't an I8 surface, or, for PORTMAP, a PORTCM that names no handle or one under 256 bytes.
  PORTBAD clears when PORTSURF or PORTCM is written. A place outside the surface is clipping, not an error: it sets
  nothing.
- **The registers act at once,** not at the vertical blank, a 16-bit one when its high byte is written (the card's
  rule). Many colormaps (a light level each) are many handles, or one handle's 256-byte pieces as handles of their
  own; the program writes PORTCM between columns.
- **Order.** The ports' writes reach the card in the bus's order with aperture writes, and the card applies every
  one it has taken before it takes a command whose doorbell came after it, the aperture's rule: a program draws its
  columns and then sends the COPY or VSYNC that uses them, with no fence. A port write after a doorbell may land
  before or after that command runs, so a program doesn't write by the ports into a surface that a command it hasn't
  had the reply of names.
- **No MEM_HOST.** The ports write card memory through the card, not through the aperture, so they need no
  aperture address and work on any I8 surface, held or not, a BANK one or one too large to map. Naming a surface in
  PORTSURF doesn't hand it to the card or back ([the surface contract](#surfaces-and-the-aperture)).
- **Speed.** The card takes a port write on every bus cycle the CPU can make one: it posts each into the aperture's
  write FIFO ([video-card-hw.md](video-card-hw.md#the-aperture-the-read-cache-and-the-write-fifo)), holding /WAIT
  only while that is full, and the registers answer within the I/O wait state, as every register does.
- **I8 only, in firmware 1.2.** Other formats (RGB444 with a colormap of words, I4) would be a later firmware's, with
  a bit of their own; PORTCTL's reserved bits leave room for a stride other than 1.
- **/RESET and DP_CTRL's RESET** set them to 0, as every register of the card's own: no surface, no colormap, a
  span, at (0, 0).

### Scaled columns ###

*Decided (the owner, 2026-12-25, OOGS G5's Q3; oo-2 issue 42):* **one command that reads a whole list of scaled
columns from card memory,** so a frame's walls are one DMA upload of the list and one command, rather than a command
a column (about 320 a frame, some 4.5 ms of commands); general for any ray-cast or sprite-scaling game, not shaped
for one (the owner: "make sure everything we add to OOGS is useful to most games, not just DOOM or Wolf"); the pixel
rule OOGS G5's; sprite runs (a part of a column only) in the same command; its own feature bit in DP_FEATURES's byte
3. The video firmware 1.2's feature **SCOLS** (DP_FEATURES's byte 3 bit 1). ***Proposed,*** for the owner to confirm:
the command's arguments, the entry's layout, the placement by the host, the clipping, KEY and CMAP, and the reply.

**SCOLS (`$45`)**, its arguments (26 bytes):

| Bytes | What |
|---|---|
| +0-1 | the destination, an I8 surface |
| +2-3 | the texture: any handle; a column's texels are bytes in a row, its top texel first |
| +4-5 | the list: any handle, filled by MEM_WRITE |
| +6-9 | the list's first entry, an offset into it |
| +10-11 | *n*, the entries |
| +12-13, +14-15 | the view's top left in the destination: x, y |
| +16-17, +18-19 | the view's width and height: nothing is drawn outside it |
| +20-21 | *N*, the texels a column, 1-256 (64 for 64 × 64 wall textures) |
| +22 | flags: bit 0 KEY, a texel equal to the key is not drawn; bit 1 CMAP, each texel is looked up in the colormap; bits 7-2 reserved, 0 |
| +23 | the key, with KEY |
| +24-25 | the colormap, with CMAP: a handle of at least 256 bytes, byte *i* the pixel for texel *i* |

**An entry** (16 bytes, little-endian; the list's entries one after another):

| Bytes | Name | What |
|---|---|---|
| +0-1 | X | its first column in the view, signed |
| +2-3 | W | the columns drawn side by side, each the same (a post wider than one column); 0 draws nothing |
| +4-5 | H | the post's height in rows; 0 draws nothing |
| +6-7 | Y | its top row in the view, signed: the host places the post (centred on the view's middle, on a horizon, standing on a floor) |
| +8-11 | TEX | the texture column: its texel *t* is the texture's byte TEX + *t* |
| +12-13 | T0 | the first texel drawn |
| +14-15 | T1 | one past the last: a wall's whole column is 0 and *N*; a sprite's post a run inside it |

**The pixel rule** (OOGS G5's, whose `gsr_col_ref` is its oracle): row *r* of the post, 0 ≤ *r* < H, shows texel
⌊(*N*·*r* + *N* − 1) / H⌋, and only rows ⌊T0·H / *N*⌋ to ⌊T1·H / *N*⌋ − 1 are drawn: every row with T0 0 and T1
*N*, a run's rows with others, the rest left as they were. Row *r* lands on the view's row Y + *r*; each of the
columns X to X + W − 1 gets the same pixels. A pixel is drawn only inside the view and the surface, so a post taller
than the view shows its middle, and the host never clips. With KEY a texel equal to the key is left out (before the
colormap); with CMAP the texel's pixel is the colormap's byte for it.

- **In list order:** a later entry's pixels over an earlier's, so walls go first and sprites after them, far to near.
- **The host places and sizes.** The card draws H and Y as they come; a game's own rules (OOGS's even heights, its
  tallest scaler, its horizon) are the host's, which keeps the command general and the software and card paths
  equal byte for byte.
- **Refused, nothing drawn:** a destination that isn't an I8 surface (`E_FORMAT`); a handle that doesn't exist (the
  destination, the texture, the list, or the colormap with CMAP: `E_HANDLE`); *n* entries running past the list's
  end, or a colormap under 256 bytes (`E_RANGE`); *N* of 0 or over 256, or a reserved flag (`E_PARAM`).
- **Skipped, the rest drawn:** an entry whose TEX + T1 runs past the texture's end, or whose T0 is over T1 or T1 over
  *N*. **The reply** counts them: +0-1 the entries drawn, +2-3 those skipped. An entry with W or H 0, T0 equal to T1,
  or wholly outside the view draws nothing and counts as drawn.
- **The handles' rules hold:** SCOLS naming its destination hands it to the card, as every draw command does
  ([the surface contract](#surfaces-and-the-aperture)); the list and the texture may be rewritten once the reply has
  come, or a program keeps two lists and alternates. VSYNC before it draws it in the blank.
- **The cost on the host:** a frame of 320 entries is 5 KB, about 0.25 ms by DMA with WIDE, and one command.
- **Later, with a flag each:** a colormap an entry (a light level a column), a texture step in fixed point (DOOM's
  rule, which isn't this one), other formats. Until then a game that lights by distance sends a command a colormap.

### Apple II modes ###

**OO-2 (decided 2026-12-02, the kickoff's 4 and 13b, batch 1's 8):** the card's Apple II modes stay, and the card
watches main RAM for them, as on the OO-1; Apple IIe mode's memory is in the OO-1's banks. **OO-2 (decided 2026-12-02,
batch 4's dispositions):** how the card does it on the OO-2.

- **What it watches.** While AMODE is high the card watches every bus cycle, as on the OO-1:
  - **memory writes** with A16-A23 `$00` (main) or `$01` (auxiliary) and /TOPRAM high, into its own copy of the text
    and low-res pages 1 and 2 (`$0400-$0BFF`) and the hi-res pages 1 and 2 (`$2000-$5FFF`) of each bank. In Apple IIe
    mode the north bridge drives A16-A23 from the IIe's switches ([Apple IIe mode's
    memory](#apple-iie-modes-memory)), so a write that RAMWRT or 80STORE sends to auxiliary memory is a write to bank
    `$01` on the bus, and the card needs none of the switches' state to place it;
  - **the display switches,** `$C050-$C05F` and `$C00C-$C00F`, read or written: I/O cycles (/MEM high) with those A0-A15,
    whichever card the bridge sends them to.
- **The flat map changes nothing here:** batch 1 kept Apple IIe mode in banks `$00`-`$05` and `$0E` with A20-A23 0,
  as on the OO-1, so the card's snoop is the OO-1's. The language card's banks (`$02`-`$05`) and the ROM image (`$0E`)
  aren't watched; DMA is held idle in the mode, so every write the card sees is the CPU's.
- **Its copy** of the two banks' video pages is the card's own memory, not a handle: no program can name it, FREEALL
  leaves it, and it survives /RESET (the pulse that enters the mode, and every Ctrl-Reset).
- **The character set** comes by **APPLE_CHARS**, sent by the ROM before it enters the mode: a transfer of the IIe's
  video ROM image, as flash page 5 holds it ([the ROM's pages](#the-roms-page-registers)), by DMA from the flash. The
  card keeps it in its own memory, as the copy, until FWRESTART or power-on. The card draws text from its first 2 KB,
  the OO-1's rule: 8 bytes a code, bit 0 the leftmost of 7 dots, a dot lit where its bit is 0. Without APPLE_CHARS
  since power-on text shows no dots (the owner, 2026-12-03: the ROM's launcher always sends it, [what the mode
  leaves out](#what-the-cards-do-in-it)).
- **What it draws:** 40- and 80-column text, low-res, hi-res, double low-res, double hi-res and mixed mode; flashing
  characters, the alternate character set and MouseText; NTSC colour by the OO-1's simple artifact rules. Apple
  graphics (280×192, or 560×192 in the double modes) are doubled to 560×384 and centred in 640×480, at the one timing.
  `$C019`'s vertical blank comes from the north bridge, counted in the mode's own cycles
  ([Apple II mode](#apple-ii-mode)), not from the card, whose display isn't locked to the CPU.
- **While the mode runs** the card's block can't be reached, the protocol is idle (the kickoff's rule for the protocol
  cards), the aperture is inert, and the native display isn't drawn. Leaving the mode is a hard reset, after which the
  ROM sets the native display up again; the handles it had are kept, as /RESET keeps them.
- **The limit, carried:** the display is not locked to the CPU's clock, so effects that switch modes at an exact cycle
  mid-frame (vapor lock, raster splits by cycle counting) won't show correctly. Ordinary software is unaffected.

### The SNES mode, reserved ###

**OO-2 (decided 2026-12-02, the kickoff's 15):** a SNES mode is reserved in the video card's mode registers; the picture
chip (tile layers, sprites, Mode 7) would be a mode of the card's FPGA, later. **OO-2 (decided 2026-12-02, batch 4's
dispositions):** what is reserved, and what such a mode would need. Nothing here is designed.

- **Reserved now:** VMODE's value 1; DP_FEATURES's byte 2 bit 2, SNES; the surface formats `$80-$8F`; the commands
  and events `$80-$8F`.
- **What it would draw:** the console's picture as its own chip makes it: up to four tile layers in the console's
  eight background modes, 128 sprites from its 544-byte table, a 256-entry palette of 15-bit colour, and the rotated
  and scaled layer of its seventh mode, at 256 pixels across and 224 or 239 lines, shown doubled (512×448 or 512×478)
  and centred in 640×480 at the one timing.
- **How the console reaches it:** through ports and DMA, not an aperture (the kickoff's table: the data port's model).
  In a SNES mode the north bridge sends the console's picture registers (`$2100-$213F`) to the video card's block, at
  `+$000-$03F`, in place of the native registers, which are hidden as in Apple IIe mode, and the console's 64 KB of
  video memory, its palette and sprite table are the card's own memory, written through those ports.
- **Its timing:** the console's picture and the OO-2's 60 Hz output are not locked; a frame is shown as it is
  finished, as the Apple II modes are.
- **The way back** is the SNES mode's design (batch 2's 20).

### Boot splash ###

**OO-2 (decided 2026-12-02, batch 4's dispositions):** the OO-1's splash, drawn by the card as before, **its image
loaded by DMA from the system flash** (batch 2's page layout, its page 8) into a handle the ROM names, rather than kept
in a ROM inside the card. The logo builds itself in 5 s at power-on and keeps going while the boot carries on behind it;
the sound card plays its sound alongside ([below](#the-splashs-sound)).

**What it shows** (carried). The two Os and the ≡ of the icon scream in from the left as a pack, 8 frames apart, then
DIGITAL MANUFACTURING from the right, each at up to 160 pixels a frame, motion-blurred, overshooting home by 9 pixels,
holding a frame, snapping back with a short blur and flashing white as it lands. The logo is whole at 1.4 s. Half a
second later VINTAGE FAST is rubber-stamped under it: a bordered imprint set in Phillip Cavette's distressed stamp
face "4990810", tilted 4°, in red ink with thin patches, coming down from a faint ghost 2.2 times its size in 4
frames, landing at 1.97 s at full ink, squashing 4 %, springing back, and the page jolts. A glint crosses the logo
(not the ink) from 2.8 s, and the last 8 frames fade it out; the card then shows its layers again.

**How the ROM starts it:**

1. waits for the card's READY (the protocol's: within 250 ms of power-on);
2. MEM_ALLOC: a handle of 32 KB;
3. MEM_WRITE of it, fed by DMA on channel 1 straight from the flash page (ASPACE's FLASH, [DMA](#dma)): about 3 ms,
   with no CPU time and no ROM slot;
4. SPLASHSRC written with the handle, then SPLASH's bit 0 with 1.

- **SPLASH written 1:** the splash starts at the next vertical blank, latched with SPLASHSRC, and covers the whole
  screen, whatever CTRL says, for its 300 frames. Then the card goes back to its layers by itself and bit 0 reads 0;
  the ROM may then free the handle. A program that wants the screen sooner writes 0.
- **Written 0,** it stops at the next vertical blank. /RESET and STOP stop it.
- **The vertical blank and line interrupts** carry on as usual underneath.
- **A handle that isn't a valid image** (its header's magic or counts wrong) shows nothing: SPLASH reads 0 at once and
  STATUS's SURFBAD is set.

**The image** (32 KB, version 3, made from the logo by the OO-1's `splashgen.py`, which the ROM work ports; it also
writes the emulator's copy):

| Offset | Contents |
|---|---|
| `$0000` | Header, 32 bytes: `OOES`, version, part and curve counts, glint band width, frame count (300), glint start frame and speed, fade length (log2), shake start frame and curve |
| `$0020` | Palette: 48 entries in the card's 12-bit format. 0-15 the logo's ramp (0 the background), 16-31 the bright ramp for the flash and the glint, 32-47 the ink |
| `$0080` | Parts, up to 8 of 12 bytes: image offset, width, height, home X and Y, start frame, flags (mirrored: from the right; zoom: the curve scales it; ink: the ink ramp; which curve) |
| `$00E0` | Curves, up to 4: offset and length |
| `$00F0` | Curve data, 2 bytes a frame since a part's start. A moving part's: an offset from home in x (11 bits, signed), blur (0-6), flash, visible. A zooming part's: 1/scale in 256ths, ink level (0-15), visible. After its end, a part sits at home, sharp and whole. The shake curve moves every part in y |
| then | Images at 2 bits a pixel (coverage 0-3), rows padded to a byte, leftmost pixel in the high bits. The two Os share one image |

**The pixel rule** (carried), per part on each pixel, after the shake:

- **A part moving across:** the image's coverage summed over a box of 2^blur pixels centred on the part's source
  column, times 5, shifted right by blur. In the FPGA the box is a running sum: each part streams its row through a
  64-pixel delay line, adding the pixel coming in and subtracting the one leaving, so it costs no extra memory reads.
  At most three such parts touch one line.
- **The zooming part (the stamp):** scaled about its centre, the source column and row stepping 1/scale a pixel (in
  the FPGA, two accumulators, one stepped each pixel and one each line: no multiplies, one read a pixel). Its coverage
  times 5 times (level + 1) / 16. The tilt is drawn into its image, so there's no rotation.
- Either gives an intensity of 0-15. With the flash, the part uses the bright ramp; with ink, the ink ramp. The
  brightest part wins (a later one on a tie), so the stamp's faint ghost passes behind the logo.
- Then the glint, a diagonal band 40 pixels wide moving 16 pixels a frame from frame 170, moves the logo's covered
  pixels to the bright ramp. Over the last 8 frames the intensity scales down to 0.

The card reads the image from card memory as it likes (it may copy it into its own fast memory when the splash
starts). `splashgen.py`'s `Rom.render_frame()` is the reference, and the emulator matches it pixel for pixel.

**Why from the system flash.** The logo is then the ROM's, changed by a ROM update and not a card's firmware update;
the card's firmware carries no picture; and batch 2's page layout already has a place for it. The cost is the READY
wait before the first frame, which the ROM waits for anyway, and 3 ms of DMA. The other way, the image in the card's
own flash, as the sound card keeps the boot sound, was batch 4's open point 10's alternative, not taken.

#### The splash's sound ####

**OO-2 (decided by the owner, 2026-12-03, option A): from the system flash, as the image is.** The splash is one piece
of content, the logo and its sound, so both are the ROM's and change together by a ROM update; the sound card's flash
keeps only what is really the card's (the bell and the default sound bank, [below](#the-beep-the-bell-and-the-built-in-sounds)).
This replaces batch 4's carrying of the OO-1's decision (the card playing it from its own flash). The boot sound's
samples and sequence (about 80 KB) are in **flash page 9** ([the ROM's pages](#the-roms-page-registers)). The ROM
strobes the sound card's DP_CTRL RESET, waits for READY (else the splash runs silent), allocates a handle and loads
the boot sound into it by DMA straight from page 9 (ASPACE's FLASH, as the image's load), and at the vertical blank
the splash's frame 0 begins on sends one record, BOOTSOUND with that handle; the card plays it on its own clock, the
same samples and the same sequence as the OO-1's. Break stops it early, as it stops any sound. The handle's type, the
object's layout and BOOTSOUND's argument are the emulator's sound work's to settle, recorded as open points: below.
*Built in BIOS 0.4 (2026-12-03), with handle 1 and the object in pages 9-10; the blank the splash's frame 0 begins
at is found as the first rising edge of VIDEO_STATUS's VBLANK after SPLASH is written: [bios.md](bios.md#the-splashs-sound).*

**Open points raised by the emulator's sound work** (ooe-6502's `feat/bootsound-handle`, 2026-12-03; built there as
recommended; **decided by the owner on 2026-12-03, as recommended**):

1. **The handle's type: a typed object of its own, the boot sound,** loaded by a new class command, **BOOT_LOAD
   (`$63`)**, beside BOOTSOUND: +0-1 a handle, +2-5 the object's length; a transfer opens, and the object is checked
   at its XFERDONE (`E_DATA`, the handle left free, as any load). The alternatives: a plain handle (MEM_ALLOC and
   MEM_WRITE) that BOOTSOUND reads, which breaks [the rule](#card-memory-typed-handles) that no sound command plays a
   plain handle and checks the bytes only when they play; or an existing kind, which doesn't fit honestly (a music
   block's notes go through the voice manager, a sample is one waveform, and the boot sound is a sequence that drives
   the ES5503's 24 oscillators itself, over 80 KB of its wave RAM). *Recommended: the typed object and BOOT_LOAD.*
2. **The object's layout, version 1** (little-endian): a 16-byte header, `+0-3` "OOBS", `+4` the version (1), `+5`
   the header's length (16), `+6-7` the sequence's length *S*, `+8-11` the samples' length *W* (1 to 81,920: the
   ES5503's lower 80 KB, which the boot sound has while it plays), `+12-15` a CRC-32 (the cards' CRC-32) of the *S*
   + *W* bytes after the header; then the sequence, *S* bytes: `+0-1` its frames, `+2` its rows, `+3` its voices
   (6), `+4` its oscillators (24), `+5` the impact's frame, `+6` the whoosh's frame, `+7` the upshift's row, `+8-13`
   the crack's, the push's and the thunk's one-shot frequencies (2 bytes each), `+14-15` the crack's left and right
   volumes, `+16-21` the table registers of the engine, the wind, the crack, the push and the thunk's left and right,
   `+22-27` their pointers, then per voice its first frame, first row, flags (1 right, 2 body, 4 wind, 8 main) and
   pitch offset's low and high bytes (a row of 6 each), then per row the pitch's low and high bytes and the left and
   right volumes (a row of the rows' count each); then the samples, *W* bytes, wave RAM's image from 0. The OO-1's
   sound is 490 bytes of sequence and 81,920 of samples: **82,426 bytes**. The card refuses a bad magic, version,
   length or CRC (`E_DATA`). The OO-1's tools make it (ooe-6502's `tools/mkbootsound.py`, from the samples and the
   tables `docsamples.py` and `docgen.py` made: Python 3 alone, the same bytes every run), so the ROM work runs or
   ports that to build the page's image. *Recommended: this layout.*
3. **BOOTSOUND's argument: +0-1 the boot sound's handle.** 0 is `E_PARAM` (no handle: revision 3's form, with no
   argument, is refused); a free handle `E_HANDLE`; a handle of another kind, a plain one included, `E_KIND`; a bad
   object never gets this far (2). MEM_FREE of the handle stops the sound first; a reset stops it and keeps the
   handle, so BOOTSOUND plays it again. Its end still sends nothing. *Recommended: this argument.*
4. **The pages: 9 and 10.** 82,426 bytes is more than a 64 KB page, so the object takes page 9 and the first 16,890
   bytes of page 10 (free until now, [the pages](#the-roms-page-registers)); DMA reads the flash by its 21-bit offset,
   so one transfer runs across the two, in two DMA runs (a channel's COUNT is 64 KB at most) into the one BOOT_LOAD
   opened. The alternative, the samples cut to fit 64 KB, would not be the OO-1's sound. *Recommended: pages 9-10.*

**The scene.** Four MotoGP bikes scream past, one for each part of the logo, each panning on its own and changing
pitch as it passes (Doppler, with a real engine's rpm climbing and its upshifts, the quickshifter's crack and the
ignition cut); then the stamp comes down with a push of air and lands with a thunk, a rubbery smack and the handle's
wooden knock. All of it is gone by about 2.4 s; the rest of the splash is quiet. The samples are synthesised from
measurements of the real thing, the same bytes every build, by the OO-1's tools (`docsamples.py`, `docgen.py`,
`mksndflash.py`), which the ROM work ports to build page 9's image. *(The OO-1's samples left its system ROM with its
BIOS 0.21 for the sound card's flash; on the OO-2 they are back in the system flash, page 9: the owner, 2026-12-03.)*

### Reset, firmware and the emulator ###

- **Reset:** the protocol's ([reset](#reset-and-apple-iie-mode)), and the card's own registers as [above](#video-registers).
  Power-on and FWRESTART empty card memory: the ROM allocates the console's surfaces afresh.
- **The firmware** is the card's logic, in two images in its flash ([the protocol's firmware](#firmware)); on an FPGA
  card that is its configuration and the program of any processor inside it ([video-card-hw.md](video-card-hw.md#the-firmware-on-an-fpga)).
- **The emulator** ([batch 6](#the-device-models), decided 2026-12-02) builds the card on the protocol's base: the OO-1's `VideoCard` drawing code carries over,
  with handles where it read card addresses, the draw commands added, and the aperture answered with its one wait
  state and no misses until the card's RTL gives their pattern ([clock-8mhz.md's question
  3](clock-8mhz.md#open-questions)).


## Sound ##

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)'s 7, 13a, 13c, 13d, 15 and 16):** the sound card is the OO-1's
revision 3, on [the device protocol](#the-device-protocol); it stays commands and DMA only, with no aperture; it has
**8 MB** of card memory, with no smaller version (**32 MB** since the owner's decision of 2026-12-23, oo-2 issue 51:
[card memory](#card-memory-typed-handles)); its first OO-2 firmware plays **Amiga MOD files** (four channels of
8-bit samples, by a command like playing a `.sid`); and a SNES sound core is reserved in its command set. **OO-2 (decided 2026-12-02, batch 3's 14, 16 and 21):** its typed loads become handles in card memory, its command and
event numbers are kept in the class's ranges, the 6510's JAM moves into the class's own errors; DMA channel 2 is the
card's. **OO-2 (decided 2026-12-02, batch 4's
dispositions):** everything else in this section. Batch 4's open points were those choices, all decided as recommended.

**What carries, unchanged in what it does:** the card is one device with features, and a caller never knows what is
inside it (the owner, 2026-11-21); the 6510 runs `.sid` tune code, PSID and RSID, at a C64's speed, with the
firmware's player; two SIDs, heard through the codec's ADC, so they are mixed, EQ'd, in the vis page and under the
master volume with everything else; an **ES5503** with 128 KB of wave RAM plays samples; a **stream decoder** plays raw
PCM and MP3, gaplessly, in chunks; the sound bank's effects and the voice manager share the chips; music plays note
blocks; the tone generator beeps and the bell rings; the mix, the EQ and the vis page; two firmware images in the
card's flash; every timed thing on the card's own clock, so results don't depend on the host. **What changes:**
revision 3's registers and byte FIFOs become the protocol's registers and rings; its objects, named by slots, become
handles; its store of 2, 4 or 8 MB is 32 MB (8 MB until oo-2 issue 51); its device commands become the protocol's; the
JAM error moves; MOD playback is added; the firmware image's header is the protocol's `OOFW`. Revision 3's records on
the OO-1 (its decisions' history, OODOS 0.17's driver, the emulator's as-built notes) are the OO-1's: oo-1 v1.0.1 keeps
them.

**Why a 6510 on the card,** carried: a `.sid` file is 6502 code, the tune's own player, not data, so playing it needs a
CPU at a C64's speed with the SIDs in its own map. The main CPU can't: the SIDs must appear at `$D400` in the tune's
own 64 KB, sample tunes time their `$D418` writes for 1 MHz, and many players use the NMOS 6510's undocumented
opcodes, which the 65C816 doesn't have. The card's 6510 runs from the SID clock, PAL 985,248 Hz or NTSC 1,022,727 Hz,
and its player gives a tune what a C64 would (the free page, the vectors, the port, CIA 1's timer, a frame interrupt,
the KERNAL's interrupt path).

### The card at a glance ###

| | |
|---|---|
| Module | `0xA`; its block at `IO_BASE` + `$A000`, `$F8A000` (`SOUND`) |
| ID byte (`+$07F`) | **`$A3`**: module A, revision 3, as the kickoff names it |
| The protocol | DP_CLASS 2, sound; DP_VENDOR `$4F4F`; **DP_DEVICE `$00A3`** (`SOUND_DEVICE`); DP_HWREV 1; DP_MEMSIZE 512, 32 MB (128, 8 MB, on the kits `oo2/0.1`-`oo2/0.17`); DP_QUEUES `$01` |
| Card memory | 32 MB, the store: tunes, samples, music blocks and streams' rings, each a handle ([below](#card-memory-typed-handles)) |
| The card's own memory | the 6510's 64 KB, the ES5503's 128 KB of wave RAM, and the firmware's working memory: not card memory, and never named |
| DMA | channel 2, CARD `$0A` from reset; DP_DATA takes words (WIDE) |
| Interrupts | vectored, its entry at IVBASE + 4 × `$A`; events only (DP_ISR's EVT) |
| Firmware | two images in the card's flash, with the built-in sounds ([the protocol's](#firmware)); 1.1 the current, [its versions](#the-sound-cards-firmware) |

### The registers ###

**OO-2 (decided 2026-12-02, batch 4's dispositions).** Every register revision 3 had is now the protocol's, so the
card's own 128 bytes hold only its ID at `+$07F`; the rest of `+$000-$07E` reads `$FF` (in a SNES mode, `+$000-$003`
would be the console's sound ports: [below](#the-snes-sound-reserved)).

| Revision 3 (`$C500` + ) | On the OO-2 |
|---|---|
| CTRL `$00`: DRQ, FWRESTART, RESET | DP_CTRL: the same bits, and XABORT (revision 3's XFERABORT command) |
| STATUS `$01` | DP_STATUS: READY, EVT, XFER, DATA, EVLOST and the card interrupting, as before but at the protocol's bits; CMDRDY becomes the command ring's room (DP_CMDHEAD and DP_CMDTAIL); ERR becomes CMDERR |
| ERROR `$02` | DP_ERROR, for a malformed ring only; a refused command's error is its REPLY's status |
| CMD `$03`, CMDFREE `$04` | the command ring, DP_CMDRING, with its head and tail |
| EVT `$05`, EVTLEN `$06` | the event ring, DP_EVTRING, with its head and tail |
| DATA `$07` | DP_DATA |
| XLEFT `$08-$0A`, XTAG `$0B` | DP_XLEFT (32 bits), DP_XTAG |
| IEN `$0C`, ISR `$0D` | DP_IEN, DP_ISR: EVT (a level, as before), XDONE, CMDROOM and READY keep their bits |
| MEMSIZE `$0E` | DP_MEMSIZE: 512 (128 on the kits `oo2/0.1`-`oo2/0.17`) |
| FEATURES `$0F` | DP_FEATURES's byte 2 ([features](#features-and-errors)) |
| FWVER `$10-$11` | DP_FWVER, with DP_FWBUILD beside it |
| ID `$7F` | the ID byte at `+$07F`: `$A3` |

**backplane.inc** gives `SOUND`, `SOUND_ID` and the values `SOUND_ID_V3`, `SOUND_TYPE` and `SOUND_DEVICE`; the
protocol's registers are its `DP_` names, from `SOUND`.

### Card memory: typed handles ###

**OO-2 (decided 2026-12-02, the kickoff's 13d and batch 3's 14):** the store is 8 MB, and its typed loads are handles
in it. **OO-2 (decided 2026-12-02, batch 4's dispositions):** the rest. *Changed (the owner, 2026-12-23, oo-2 issue
51: "sound card to 32 MB"):* the store is **32 MB**, DP_MEMSIZE 512, as the video card's memory is; the frozen kits
`oo2/0.1` to `oo2/0.17` keep 8 MB. What was built on 8 MB, re-read: nothing in the card's interface is bounded by it
(a load's length, a stream's ring and MEM_INFO's counts are 32 bits, and there are no slots), so a program sees only
more room, in MEM_INFO's free bytes and its largest free run.

- **The objects.** A load names a handle, the host's choice (1-65,535, as MEM_ALLOC's), and makes a typed object under
  it: **a tune** (TUNE_LOAD: a `.sid` file as it came), **a sample** (SAMPLE_LOAD), **a music block** (MUSIC_LOAD),
  **a MOD** (MOD_LOAD: a `.mod` file as it came), or **a stream** (STREAM_OPEN: its ring of chunks); and, *proposed*
  ([the splash's sound](#the-splashs-sound), open point 1), **the boot sound** (BOOT_LOAD). Revision 3's
  slots (4 tunes, 256 samples, 32 music blocks, 2 streams) go: the host loads as many as the store holds. Two streams
  can be open at once, as before, and up to 32 music blocks queued.
- **The effects stay numbered,** 0-255, in the card's sound bank: they are short definitions, not memory the host
  manages, and EFFECT_DEF and EFFECT_LOAD fill them by number as before.
- **A load names a free handle.** A handle in use is refused (`E_HANDLE`, the protocol's rule): the host frees the old
  object first, where revision 3 replaced a slot's object. A refused load changes nothing; a load whose transfer then
  fails (XABORT, a reset, or `E_DATA` at XFERDONE) leaves its handle free.
- **Freeing:** MEM_FREE frees any object (revision 3's TUNE_FREE goes); STREAM_CLOSE frees a stream; BANK_FREE frees
  every sample at once; FREEALL frees everything. MEM_FREE of what is playing stops it first.
- **What else the protocol's memory commands do here:** MEM_INFO says what is free. CHECKSUM takes any handle, and an
  object's checksum is of its bytes as they came through DP_DATA, before any conversion (a sample's sign, its `$00`
  bytes), as revision 3's was. MEM_ALLOC makes a plain handle, which no sound command plays (`E_KIND`); MEM_WRITE,
  MEM_FILL and MEM_COPY into a typed object are refused (`E_KIND`), so an object is only ever what its load checked.
  MEM_READ is refused: data goes in, never out, as on revision 3 (DP_FEATURES's READ clear). MEM_HOST and MAPPABLE are
  refused: there is no aperture (the kickoff's 13c).
- **Wave RAM is a cache of the store,** as before: a sample is copied into wave RAM when an effect or a music voice
  needs it, so the samples loaded can be far more than 128 KB, and (firmware 1.1) a sample far longer than a table
  plays whole ([long samples](#long-samples)). A tune's file stays in the store, and is put into the
  6510's RAM at each play.

**The streaming arithmetic,** for 32 MB (the store isn't all the stream's: tunes, samples and MODs share it; a
stream's ring is what STREAM_OPEN asks for, a few chunks, not the store):

| Stream | Bytes a second | 32 MB holds | Of the bus, by demand DMA |
|---|---|---|---|
| PCM 44.1 kHz, 16-bit, stereo | 176,400 | 3.2 min | about 1.7 % (0.9 % in words) |
| PCM 48 kHz, 16-bit, stereo | 192,000 | 2.9 min | about 1.9 % |
| PCM 22.05 kHz, 8-bit, mono | 22,050 | 25.4 min | about 0.2 % |
| MP3 128 kbit/s | 16,000 | 35.0 min | about 0.2 % |
| MP3 320 kbit/s | 40,000 | 14.0 min | about 0.4 % |

A fly-by demand transfer moves about 10.2 MB/s, 20.5 in words ([transfers](#transfers)); under OODOS a chunk goes in
pieces with the CPU free between them, so no tick is lost.

#### Long samples ####

*Decided (oo-2 issue 67, requested by One Off Doom and filed on the owner's word, 2026-12-28; in the train the owner
agreed on 2027-01-01):* a sample plays whole however long it is, up to what the store holds, and the book says what
the longest is. The sound firmware 1.1's feature **LONG** (DP_FEATURES's byte 3 bit 5). ***Proposed,*** for the
owner to confirm: the bit and the version, and that the store is the only limit.

- **Where 32 KB came from.** The ES5503 plays from a wavetable of 256 bytes to 32 KB, a power of two, and loops only
  a whole table ([why the mixer](#mod-playback)). A sample goes into wave RAM as one table when a voice needs it, so a
  sample, or a loop, longer than the largest table had no table to go in, and the emulator's model (firmware 1.0,
  the kits `oo2/0.1` to `oo2/0.17`) plays its first 32 KB. The book set no limit (SAMPLE_LOAD's length is 32 bits):
  this says what it meant.
- **Firmware 1.1 plays it whole:** a one-shot to its last byte, and a looped sample from its start and then its loop,
  loop start to loop end, each of any length. It sounds as a short sample does (its rate, PLAY's pitch offset, the
  volume, the pan and the envelope; effects' or music's level on the same channels), and it is one voice, as any
  sample is. VOICE_DONE comes at its end, at the time its length and rate give.
- **How is the card's:** the firmware chains tables on the voice's oscillators, refilling wave RAM from the store as
  the sample plays, or plays it through the digital path's mixer as MOD's samples are; either meets this. A sample of
  32 KB or less plays as before, from one table, and a long one needs room in wave RAM for its tables as any sample
  does (`E_BUSY` as [before](#the-firmwares-port)).
- **The longest** sample that plays whole is the longest SAMPLE_LOAD can load: whatever run the store has free for
  it, MEM_INFO's largest free run, nearly 32 MB on an empty card (about 50 minutes at 11,025 Hz, a byte a sample).
  There is no other limit, so SAMPLE_LOAD refuses nothing for its length but `E_MEMORY`, and INFO's report doesn't
  grow. One Off Doom's longest sound, `DSSPIDTH` (33,880 bytes), plays whole at its own rate.
- **A program checks** DP_FEATURES's byte 3 bit 5 (`SOUND_FT2_LONG`). With it clear, a sample over 32 KB plays only
  its first 32 KB, so a program that needs the whole of one resamples or cuts it to fit, as One Off Doom does today.

### Commands ###

**OO-2 (decided 2026-12-02, batch 3's 5 and 14):** the protocol's `$00-$1F` are its own, the class's `$20-$EF` grouped
by the high nibble; revision 3's numbers are kept in the class's range. **OO-2 (decided 2026-12-02, batch 4's
dispositions):** the moves and the arguments. Arguments are little-endian, from the record's `+4` (the protocol's header
first), so revision 3's "+3" is "+0" here.

**Revision 3's device commands (`$0x`)** are where the protocol already has their meaning:

| Revision 3 | On the OO-2 |
|---|---|
| `$00` NOP | the protocol's NOP, `$00` |
| `$01` IDENTIFY, 32 bytes | the protocol's IDENTIFY, `$01`, 64 bytes; the class's own report is INFO, `$A0` |
| `$02` STOPALL | the protocol's STOP, `$02`: every sound stops (tunes, music, effects, MOD, streams each flushed, the beep) |
| `$03` FREEALL | the protocol's FREEALL, `$03` |
| `$04` EVENTS | the protocol's EVENTS, `$04`: its mask 16 bits, a bit a group as before (bit 2 tunes, 3 voices, 4 music, 5 streams, 6 the beep, 8 MOD) |
| `$05` LOSTCLR | gone: the protocol's LOST event, in order, and EVLOST clears itself |
| `$06` TIME | gone: DP_TIME |
| `$07` SELFTEST | the protocol's SELFTEST, `$05`, with revision 3's bits: 0 the store, 1 wave RAM, 2 the SIDs, 3 the codec's loop |
| `$08` CHECKSUM | the protocol's CHECKSUM, `$06`, by handle |
| `$09` BOOTSOUND | `$62`, beside the bell ([below](#the-beep-the-bell-and-the-built-in-sounds)) |
| `$0D` FW_BEGIN, `$0E` FW_COMMIT | the protocol's, `$08` and `$09` |
| `$0F` XFERABORT | DP_CTRL's XABORT, a strobe |
| `$27` TUNE_FREE | the protocol's MEM_FREE |

**The class's commands:**

| Op | Name | Arguments | The reply's results |
|---|---|---|---|
| `$20` | TUNE_LOAD | +0-1 a handle; +2-5 the file's length | none; a transfer to the card opens for the `.sid` file, whole |
| `$21` | TUNE_PLAY | +0-1 a tune; +2 the song (0: the file's start song); +3 flags: bit 0 PAL, bit 1 NTSC (neither: the file's); +4-7 a length in ms (0: until stopped); +8-9 a fade at the end, in ms | none. The tune's chips are taken ([sharing](#how-the-firmware-shares-the-chips)); `E_BUSY` if music holds them |
| `$22` | TUNE_STOP | none | none: the tune's chips silenced and given back |
| `$23` | TUNE_PAUSE | none | none: the 6510 held where it is, its chips at volume 0 |
| `$24` | TUNE_RESUME | none | none |
| `$25` | TUNE_STATUS | none | 18 bytes ([below](#the-replies-results)) |
| `$26` | TUNE_INFO | +0-1 a tune | 104 bytes: the header's fields and its three strings |
| `$30` | SAMPLE_LOAD | +0-1 a handle; +2-5 the length; +6 flags: bit 0 8-bit signed (else unsigned, as the ES5503 wants), bit 1 `$00` bytes kept as stop markers (else made `$01`); +7 reserved, 0; +8-9 the rate it was recorded at, in Hz; +10-13 a loop start; +14-17 a loop end (0: none) | none; a transfer opens |
| `$31` | EFFECT_DEF | +0 an effect (0-255); +1 its kind (0 a SID effect, 1 a sample); +2… its definition ([below](#the-sound-banks-definitions)) | none |
| `$32` | EFFECT_LOAD | +0 the first effect; +1-4 the table's length | none; a transfer opens for a table of definitions, many at once |
| `$33` | PLAY | +0 the effect; +1 the volume (0-255); +2 the pan (0 left, 128 centre, 255 right); +3 the priority (0-3); +4-5 a pitch offset in cents (signed); +6 the chip: 0 any, 1 a SID, 2 the ES5503 | +0 a voice (1-255) |
| `$34` | VOICE_STOP | +0 a voice, or 0 for every effect voice | none |
| `$35` | BANK_FREE | +0 what: 0 every effect, 1 every sample, 2 both | none |
| `$40` | MUSIC_LOAD | +0-1 a handle; +2-5 the block's length | none; a transfer opens for a [note block](#the-note-block) |
| `$41` | MUSIC_PLAY | +0-1 a block; +2 flags: bit 0 queue it after what plays (PLAY's MB), bit 1 free its handle when it is done | none |
| `$42` | MUSIC_STOP | none | none: every queued block dropped, the voices released |
| `$43` | MUSIC_PAUSE | none | none |
| `$44` | MUSIC_RESUME | none | none |
| `$45` | MUSIC_STATUS | none | 24 bytes ([below](#the-replies-results)) |
| `$46` | MUSIC_THRESH | +0 *n* (0 off) | none: MUSIC_COUNT when the notes waiting fall below *n* (GW-BASIC's ON PLAY(n)) |
| `$50` | STREAM_OPEN | +0-1 a handle for the stream; +2 the codec (0 raw PCM, 1 MP3; 2 up unassigned); +3-4 the rate; +5 the format: bit 0 stereo, bit 1 16-bit; +6-9 the ring's size in bytes, at least two chunks; +10-12 the chunk size the host will send (0: 32 KB); +13-14 the prebuffer in ms (0: 500) | none: the ring is allocated under the handle (`E_MEMORY` if there's no room) |
| `$51` | STREAM_DATA | +0-1 a stream; +2-5 the chunk's length | none; a transfer opens, into the stream's ring (`E_MEMORY` if the ring hasn't room) |
| `$52` | STREAM_END | +0-1 a stream | none: no more data; what is in plays out |
| `$53` | STREAM_NEXT | +0-1 a stream; +2-3 the next | none: when the first ends, the next starts with no gap |
| `$54` | STREAM_PAUSE | +0-1 a stream | none |
| `$55` | STREAM_RESUME | +0-1 a stream | none |
| `$56` | STREAM_FLUSH | +0-1 a stream | none: a seek. The ring and the decoder emptied; it buffers again |
| `$57` | STREAM_STATUS | +0-1 a stream | 21 bytes ([below](#the-replies-results)) |
| `$58` | STREAM_CLOSE | +0-1 a stream | none: stopped, and its handle freed |
| `$60` | BEEP | +0-1 the pitch in Hz (20-20,000); +2-3 the length in ms; +4 the volume (0: the default) | none; BEEP_DONE when it ends |
| `$61` | BELL | none | none: the console's bell, from the card's flash |
| `$62` | BOOTSOUND | +0-1 the boot sound's handle, a BOOT_LOAD object (0: `E_PARAM`; another kind: `E_KIND`). *Decided 2026-12-03: [the splash's sound](#the-splashs-sound), point 3* | none: the boot sound plays from the handle the ROM loaded from page 9; its end sends nothing |
| `$63` | BOOT_LOAD | +0-1 a handle; +2-5 the object's length. *Decided 2026-12-03: [the splash's sound](#the-splashs-sound), points 1 and 2* | none; a transfer opens for the boot sound's object, checked at XFERDONE |
| `$70` | VOLUME | +0 left, +1 right (0-255, 255 unity) | none: the master volumes |
| `$71` | MIX | +0 a source: 0 tunes, 1 music, 2 effects, 3 streams, 4 the beep, 5 MOD; +1 its level (255 unity) | none |
| `$72` | EQ | +0 a band (0 the preamp, 1-10); +1 a gain in signed half-dB (±24) | none |
| `$73` | EQ_ALL | +0-10 the preamp's gain and the ten bands' | none; each checked before any is set |
| `$74` | EQ_ON | +0: 0 off, 1 on | none |
| `$75` | VIS | none | the vis page, 98 bytes, the OO-1's layout as revision 3 kept it, taken at this moment |
| `$76` | SIDREGS | none | both SIDs' 25 registers as last written, 50 bytes |
| `$77` | LEVELS | none | ten bytes: eight bands and the VU pair, for every source |
| `$80` | MOD_LOAD | +0-1 a handle; +2-5 the file's length | none; a transfer opens for the `.mod` file, whole ([MOD playback](#mod-playback)) |
| `$81` | MOD_PLAY | +0-1 a MOD; +2 the first position; +3 flags: bit 0 LOOP (at the song's end, go on from its restart position), bit 1 NTSC (the Amiga's NTSC clock; else PAL), bit 2 SMOOTH (linear interpolation; else the Amiga's held samples); +4 the blend (0 the Amiga's channels hard left and right, 255 mono, between them mixed); +5-8 a length in ms (0: to the song's end, or until stopped with LOOP); +9-10 a fade at the end, in ms | none |
| `$82` | MOD_STOP | none | none |
| `$83` | MOD_PAUSE | none | none |
| `$84` | MOD_RESUME | none | none |
| `$85` | MOD_STATUS | none | 16 bytes ([below](#the-replies-results)) |
| `$86` | MOD_INFO | +0-1 a MOD | 28 bytes ([below](#the-replies-results)) |
| `$A0` | INFO | none | 16 bytes: the card's own report, revision 3's IDENTIFY's class part ([below](#the-replies-results)) |

The numbers in `$27-$2F`, `$36-$3F`, `$47-$4F`, `$59-$5F`, `$64-$6F`, `$78-$7F`, `$87-$8F` and `$A1-$EF` are kept for
the class's later commands; `$90-$9F` for [the SNES sound](#the-snes-sound-reserved).

- **The player is the firmware's,** revision 3's unchanged: the free page, the vectors, the port, CIA 1's timer, the
  frame interrupt, the imitated KERNAL paths, the song in A, the second SID's address, so the `.sid` corpus plays
  identically (the owner's sense, 2026-11-23: the 6510's SID writes and each chip's own output). Later firmware may
  imitate more of a C64 for RSIDs, each step with a new corpus baseline. One tune plays at a time.
- **A SID effect** is a short table of steps, our own format; **a sample effect** names a sample's handle, its pitch,
  its loop and an envelope ([the definitions](#the-sound-banks-definitions)). **Voices** are given by the voice
  manager, and a voice is a number, 1-255, not a handle.
- **A note block** is a header, an instrument a voice and the entries (notes, frequencies, rests, each with a length in
  µs, 32 bits; instrument and volume changes; markers), one transfer however many notes. Its layout is [below](#the-note-block).
- **The beep** is the firmware's tone generator on the digital path, a band-limited square wave, so it takes no SID
  voice or oscillator and plays over whatever else is playing. A second BEEP replaces the first.
- **The EQ's bands, the vis page's layout and the volumes' meaning** are the OO-1's, as revision 3 kept them; with
  the SIDs in the digital path they cover the SIDs too.

**backplane.inc:** the commands, each `SOUND_` and its name: `SOUND_TUNE_LOAD`, `SOUND_TUNE_PLAY`,
`SOUND_TUNE_STOP`, `SOUND_TUNE_PAUSE`, `SOUND_TUNE_RESUME`, `SOUND_TUNE_STATUS`, `SOUND_TUNE_INFO`,
`SOUND_SAMPLE_LOAD`, `SOUND_EFFECT_DEF`, `SOUND_EFFECT_LOAD`, `SOUND_PLAY`, `SOUND_VOICE_STOP`, `SOUND_BANK_FREE`,
`SOUND_MUSIC_LOAD`, `SOUND_MUSIC_PLAY`, `SOUND_MUSIC_STOP`, `SOUND_MUSIC_PAUSE`, `SOUND_MUSIC_RESUME`,
`SOUND_MUSIC_STATUS`, `SOUND_MUSIC_THRESH`, `SOUND_STREAM_OPEN`, `SOUND_STREAM_DATA`, `SOUND_STREAM_END`,
`SOUND_STREAM_NEXT`, `SOUND_STREAM_PAUSE`, `SOUND_STREAM_RESUME`, `SOUND_STREAM_FLUSH`, `SOUND_STREAM_STATUS`,
`SOUND_STREAM_CLOSE`, `SOUND_BEEP`, `SOUND_BELL`, `SOUND_BOOTSOUND`, `SOUND_BOOT_LOAD`, `SOUND_VOLUME`, `SOUND_MIX`, `SOUND_EQ`,
`SOUND_EQ_ALL`, `SOUND_EQ_ON`, `SOUND_VIS`, `SOUND_SIDREGS`, `SOUND_LEVELS`, `SOUND_MOD_LOAD`, `SOUND_MOD_PLAY`,
`SOUND_MOD_STOP`, `SOUND_MOD_PAUSE`, `SOUND_MOD_RESUME`, `SOUND_MOD_STATUS`, `SOUND_MOD_INFO`, `SOUND_INFO`; MOD_PLAY's
flags `SOUND_MOD_LOOP`, `SOUND_MOD_NTSC`, `SOUND_MOD_SMOOTH`; MIX's MOD source `SOUND_SRC_MOD`; SELFTEST's bits
`SOUND_T_STORE`, `SOUND_T_WAVE`, `SOUND_T_SIDS`, `SOUND_T_CODEC`.

### Events ###

**OO-2 (decided 2026-12-02, batch 4's dispositions).** Revision 3's events in the protocol's record: the kind at `+0`
keeps its number; the object that was revision 3's `+2` is the payload's first bytes (a handle in 2 bytes, a voice or a
logical voice in 1); the card's ms stamp is the header's; the tag is that of the command that started what the event
reports (TUNE_PLAY's for a tune's events, PLAY's for a voice's), or 0. XFERDONE and FWRESULT are the protocol's, at
revision 3's numbers (`$10`, `$11`), and LOST is new.

| Kind | Name | Tag | Status | Payload |
|---|---|---|---|---|
| `$20` | TUNE_STARTED | TUNE_PLAY's | 0 | +0-1 the tune, +2-3 the song (1-based): init returned and the first play call came |
| `$21` | TUNE_STALL | TUNE_PLAY's | 0 | +0-1 the tune, +2-5 ms since the last play call: none for 2 s when one was due (10 s before the first) |
| `$22` | TUNE_JAM | TUNE_PLAY's | `E_JAM` | +0-1 the tune, +2-3 the 6510's address of the JAM opcode; the tune is stopped |
| `$23` | TUNE_ENDED | TUNE_PLAY's | 0 | +0-1 the tune, +2-5 ms played: its length and fade ran out |
| `$30` | VOICE_DONE | PLAY's | 0 | +0 the voice, +1 the effect |
| `$31` | VOICE_STOLEN | PLAY's | 0 | +0 the voice, +1 the effect, +2 the priority that took it |
| `$40` | MUSIC_MARK | MUSIC_PLAY's | 0 | +0 the logical voice (0-7), +1 the marker (0-254), +2-3 the block |
| `$41` | MUSIC_COUNT | MUSIC_THRESH's | 0 | +0-1 the notes waiting (all voices), +2 the threshold |
| `$42` | MUSIC_DONE | the last block's MUSIC_PLAY's | 0 | +0-1 the last block, +2-5 ms played since MUSIC_PLAY began the queue: one, at the last entry's end |
| `$50` | NEED | STREAM_OPEN's | 0 | +0-1 the stream, +2-5 the room in bytes, +6-9 ms buffered, +10 bit 0 urgent (under 1 s buffered) |
| `$51` | UNDERRUN | STREAM_OPEN's | 0 | +0-1 the stream, +2-5 the frame position, +6-7 the underruns so far |
| `$52` | UNDERRUN_END | STREAM_OPEN's | 0 | +0-1 the stream, +2-5 the frame position sound came back at, +6-9 the frames missed |
| `$53` | TRACK | STREAM_NEXT's | 0 | +0-1 the stream now playing, +2-3 the stream that ended (now closed) |
| `$54` | STREAM_ENDED | STREAM_OPEN's | 0 | +0-1 the stream, +2-5 the frames played |
| `$60` | BEEP_DONE | BEEP's or BELL's | 0 | none: the sound ended, or a second BEEP replaced it |
| `$80` | MOD_POSITION | MOD_PLAY's | 0 | +0-1 the MOD, +2 the position now, +3 its pattern: once a position, so a player can show it |
| `$81` | MOD_ENDED | MOD_PLAY's | 0 | +0-1 the MOD, +2-5 ms played: its song, or its length and fade, ran out |

- **XFERDONE's results** (after the protocol's `+0-3`, the bytes moved), by the load that opened the transfer:
  TUNE_LOAD +4-5 the songs, +6-7 the start song, +8 the clock (0 unknown, 1 PAL, 2 NTSC, 3 either), +9 the SIDs (1 or
  2), +10 bit 0 RSID, bit 1 the start song CIA-timed; MUSIC_LOAD +4-7 the entries; EFFECT_LOAD +4 the definitions
  taken; MOD_LOAD +4 the samples (15 or 31), +5 the song's positions, +6 the patterns, +7 the restart position;
  SAMPLE_LOAD, STREAM_DATA, BOOT_LOAD and FW_BEGIN none. A load whose data doesn't parse is `E_DATA` here.
- **Coalescing,** as revision 3's: one NEED outstanding a stream, one MUSIC_COUNT a threshold crossing, one
  MOD_POSITION a position. Every count in a status reply is exact, so an event dropped to a full ring (the protocol's
  LOST) is found by asking.

**backplane.inc:** `SOUND_EV_TUNE_STARTED`, `SOUND_EV_TUNE_STALL`, `SOUND_EV_TUNE_JAM`, `SOUND_EV_TUNE_ENDED`,
`SOUND_EV_VOICE_DONE`, `SOUND_EV_VOICE_STOLEN`, `SOUND_EV_MUSIC_MARK`, `SOUND_EV_MUSIC_COUNT`, `SOUND_EV_MUSIC_DONE`,
`SOUND_EV_NEED`, `SOUND_EV_UNDERRUN`, `SOUND_EV_UNDERRUN_END`, `SOUND_EV_TRACK`, `SOUND_EV_STREAM_ENDED`,
`SOUND_EV_BEEP_DONE`, `SOUND_EV_MOD_POSITION`, `SOUND_EV_MOD_ENDED`.

### Features and errors ###

**OO-2 (decided 2026-12-02, batch 3's 16):** JAM in the class's own errors. **OO-2 (decided 2026-12-02, batch 4's
dispositions):** the numbers, and the feature bytes as batch 3's 19 proposed them (batch 4's 19).

**The class's errors** (`$40-$7F`). Revision 3's codes 1-9 and 11 are the protocol's, with the same numbers and
meanings (its `E_SLOT`, 3, is the protocol's `E_HANDLE`); 10 isn't reused.

| Code | Name | Meaning |
|---|---|---|
| `$40` | `E_JAM` | the 6510 met a JAM opcode, and the tune is stopped: TUNE_JAM's status, and TUNE_STATUS's state 5 |
| `$41` | `E_KIND` | a handle of the wrong kind for the command: a sample's given to TUNE_PLAY, a plain handle to any play, a write into a typed object |

**The features** (DP_FEATURES). Byte 0, the protocol's: FWUPDATE, WIDE and SELFTEST set; READ and APERTURE clear.
Byte 2 is revision 3's FEATURES as it was, and byte 3 its FEATURES2, with MOD and the SNES core beside them; bytes 4-7
are reserved, 0.

| Byte | Bit | Name | Meaning |
|---|---|---|---|
| 2 | 0 | TWOSID | two SIDs |
| 2 | 1 | TUNES | the 6510: `.sid` tunes |
| 2 | 2 | DOC | the ES5503: samples |
| 2 | 3 | PCM | raw PCM streams |
| 2 | 4 | MP3 | MP3 streams |
| 2 | 5 | EQ | the EQ |
| 2 | 6 | VIS | the vis page |
| 2 | 7 | MORE | byte 3 has bits (revision 3's "more in IDENTIFY") |
| 3 | 0 | TONE | the tone generator: BEEP |
| 3 | 1 | SIDMODEL | the SIDs' model set per tune |
| 3 | 2 | FWUPDATE | the firmware update, as revision 3 had it (the protocol's byte 0 bit 0 says the same) |
| 3 | 3 | **MOD** | MOD playback, the `$8x` commands (the kickoff's 16) |
| 3 | 4 | **SNES** | an SNES sound core, the `$9x` commands: **reserved**, 0 until a firmware has it (the kickoff's 15) |
| 3 | 5 | **LONG** | [long samples](#long-samples) (oo-2 issue 67): a sample of any length plays whole. Firmware 1.1 on |

<a id="the-sound-cards-firmware"></a>**The card's firmware versions** (DP_FWVER; the card is `$A3` with every firmware).
A driver uses a feature by its bit, never by the version:

| Firmware | DP_FWVER | Byte 2 | Byte 3 | What it adds |
|---|---|---|---|---|
| **1.0** | `$01 $00` | `$FF` | `$0F` | the card as the kits `oo2/0.1`-`oo2/0.17` model it: TONE, SIDMODEL, FWUPDATE and MOD in byte 3; a sample's first 32 KB played |
| **1.1** | `$01 $01` | `$FF` | `$2F` | **LONG**, [long samples](#long-samples) (oo-2 issue 67); kit `oo2/0.18` on, with the card's 32 MB |

**backplane.inc:** `SOUND_E_JAM`, `SOUND_E_KIND`; byte 2's `SOUND_FT_TWOSID`, `SOUND_FT_TUNES`, `SOUND_FT_DOC`,
`SOUND_FT_PCM`, `SOUND_FT_MP3`, `SOUND_FT_EQ`, `SOUND_FT_VIS`, `SOUND_FT_MORE`; byte 3's `SOUND_FT2_TONE`,
`SOUND_FT2_SIDMODEL`, `SOUND_FT2_FWUPDATE`, `SOUND_FT2_MOD`, `SOUND_FT2_SNES`, `SOUND_FT2_LONG`.

### MOD playback ###

**OO-2 (decided 2026-12-02, the kickoff's 16):** Amiga MOD files in the first OO-2 firmware: four channels of 8-bit
samples played from the store (8 MB then, 32 MB now), by the ES5503 or the firmware's mixer, by a command like playing a
`.sid`; later tracker formats take the same path. **OO-2 (decided 2026-12-02, batch 4's dispositions): by the firmware's
mixer, not the ES5503.**

**Why the mixer.**

1. **Loops.** A MOD's sample loops at any start and any length. The ES5503 loops only a whole wavetable of 256 bytes
   to 32 KB, a power of two, so every loop would be resampled or cut to fit, and an odd loop would drift out of tune.
   The mixer loops at the byte the file says.
2. **Size.** A MOD's samples are often a few hundred KB, more than the 128 KB of wave RAM, and every one of them may
   sound within one pattern, so wave RAM would be refilled note by note. The mixer reads the samples where they are,
   in the store.
3. **The effects** (a sample started at an offset, a retrigger, fine slides of pitch and volume, vibrato and arpeggio at
   the tick's rate) want exact control of a channel's position, step and volume every tick, which a mixer has for
   nothing.
4. **The ES5503 stays free** for effects and music while a MOD plays.
5. **The same path for later formats,** as the kickoff wants: more channels, 16-bit samples and envelopes are more of
   the same mixer, where the ES5503's 32 oscillators and 8-bit wave RAM would run out.

The cost is four voices resampled to 48 kHz and summed on the digital path, small beside the MP3 decoder already
there, and nothing in hardware.

**What it plays,** in the first firmware: the four-channel files of the ProTracker family, with 31 samples and the
tag `M.K.`, `M!K!`, `FLT4` or `4CHN`, and the older 15-sample files of the first Soundtracker, which have no tag.
Files with more channels (`6CHN`, `8CHN`, `FLT8`) and the later formats are refused, `E_DATA`, until a firmware adds
them (with a feature bit each).

**How it plays it:**

- **The samples** are 8-bit signed, read from the file in the store as it came; each channel steps through its sample
  at the rate its Amiga period gives (the Amiga's sound clock, 3,546,895 Hz on a PAL machine, 3,579,545 Hz on NTSC,
  divided by the period), resampled to 48 kHz: held, as the Amiga's own output was, or with SMOOTH interpolated.
- **The timing:** a tick is 20 ms (50 a second, a PAL machine's frame) until the song sets a tempo, then 2.5 s divided
  by the tempo; a row lasts the speed's ticks (6 at the start). The effects are those ProTracker 2 documents, each
  as its own documentation describes it, written from that description in our own code; the Amiga's low-pass filter
  switch is ignored in the first firmware.
- **The stereo:** the Amiga's: the first and fourth channels left, the second and third right, as hard as the blend
  leaves them.
- **In the mix:** MOD is a source of its own (MIX's 5), under the master volume, the EQ and the vis page, and plays
  beside a tune, effects, music and streams at once. One MOD plays at a time.
- **Its status** (MOD_STATUS) and its events (MOD_POSITION, MOD_ENDED) are what a player shows, as TUNE_STATUS is
  for a `.sid`; MOD_INFO gives its title and counts.

### How the firmware shares the chips ###

Carried from revision 3, with MOD beside it:

- **The resources:** SID A (three voices, a filter, a volume), SID B (the same), the ES5503 (32 oscillators, in pairs
  where a mode needs two), and the digital path (streams, MOD's mixer, the tone generator). A chip's filter and volume
  are shared by its voices, so **a tune takes whole chips:** a one-SID tune takes SID A, a two-SID tune both. The 6510
  is the tune's alone.
- **The 6510's map** is the OO-1's firmware's decode for now: a second SID at `$D420`, or `$D500` when the header names it, and
  every other `$D400-$D7FF` address SID A. The spec's map (SID A mirrored over `$D400-$D7FF` for a one-SID tune, the
  second SID where the header says) comes as a later firmware step with its own corpus baseline. The ES5503 isn't in
  the 6510's map.
- **A one-SID tune** plays on SID A alone, mixed into both ears through the ADC, so SID B is always free for effects
  and music while it plays.
- **Music** takes the voices its block names, given at MUSIC_PLAY: SID voices from the chips no tune holds, sample
  voices from the ES5503, the tone generator. If they aren't free it is refused with `E_BUSY`; music is never stolen.
- **Effects** take a free voice of the chip asked for (any: a SID first for a SID effect, the ES5503 for a sample),
  else the lowest-priority, oldest effect voice at or below their priority, which gets VOICE_STOLEN. Never a tune's
  chip, never music's voice.
- **MOD takes no chip:** its four channels are the mixer's.
- **The ES5503 is the card's:** its oscillators are voices for effects and music, and its interrupt is the firmware's,
  never the host's.
- **The register shadows** of both SIDs are kept for every write, so SIDREGS answers at any time.
- **MIX's sources reach every chip by its holder.** Each SID is mixed at its holder's level: a tune's chip at the
  tunes' (with the tune's fade), else music's while a music voice is on it, else the effects'. The ES5503's music
  voices play on its channels 2 and 3, at music's level; its effects and the boot sound on channels 0 and 1, at the
  effects'. So muting one source leaves the others heard.

### Gapless streaming ###

Carried from revision 3, with a stream named by its handle:

- **The ring.** A stream's chunks go into its ring, the size STREAM_OPEN gave. The decoder reads the ring as one byte
  stream: chunk boundaries mean nothing to it, so a frame split across two chunks plays.
- **Who asks.** The card: NEED (the stream, the room, the ms buffered) whenever it has room for a whole chunk of the
  size STREAM_OPEN named and no NEED is outstanding. A STREAM_DATA answers it. So the host never polls, and never sends
  what the card can't hold.
- **When it plays.** After the prebuffer (500 ms of audio by default, by the stream's byte rate; for MP3 by the first
  frames' bitrate), or at STREAM_END, whichever comes first.
- **The low-water mark.** Below 1 s buffered, NEED carries an urgent flag, so a player can put its disk reads ahead of
  its drawing.
- **Underrun.** The ring empty with no STREAM_END: silence, and UNDERRUN. Data again plays from the next frame due,
  with no new prebuffer; UNDERRUN_END says when sound came back, and the count is in STREAM_STATUS.
- **Between songs.** STREAM_NEXT queues a second stream behind the first: when the first's data ends, the second's
  first frame follows the first's last with no gap, at its own rate. An MP3 with an encoder's gapless header has its
  leading delay and trailing padding taken off. TRACK says the second has started, and the first is then closed.
- **An MP3 stream is read as a file would be:** an ID3v2 tag is skipped by its size; a frame in step with the stream is
  decoded once its end and the next header have come (or the data has ended); one out of step only once the decoder's
  own sync rule has decided on it. An ID3v1 record at a frame in step's end is skipped as a tag is, and a frame in step
  followed by a valid header of another format is taken by its own length, so files joined end to end play as each
  decodes on its own, with no audio lost at a join (the owner, 2026-11-26).
- **STREAM_END waits for the chunk coming:** sent while the stream's own STREAM_DATA transfer is open, it takes effect
  when that transfer ends.
- **Arithmetic for the rule.** At CD quality with 32 KB chunks the card asks about five times a second; at 128 kbit/s
  MP3, once every two seconds. With 32 MB about three minutes of CD quality can be buffered (a minute with 8 MB).

### The beep, the bell and the built-in sounds ###

**OO-2 (decided 2026-12-02, batch 4's dispositions): carried** from revision 3 (the owner, 2026-11-21): **the beep is
the card's** tone generator, and **the console's bell** a sound of its own in the card's flash. No card, no sound, not
even a beep. The USB card's speaker stays, for Apple IIe mode and the diagnostics. The card's flash holds the built-in
sounds beside its two firmware images: the bell (BELL) and a small default sound bank. *(The boot sound left it for the
system flash's page 9: the owner, 2026-12-03, [the splash's sound](#the-splashs-sound).)* The ROM's console rings the bell on BEL; the ROM's BEEP and STOP entries, in its
new jump table, are the ROM work's, as BIOS 0.21's `$C818` entries were the OO-1's. *Built in BIOS 0.4 (2026-12-03):
`BIOS_BEEP` at `$FF0024` and `BIOS_STOP` at `$FF0028`, PROVISIONAL as the whole table is ([bios.md](bios.md#the-sound-card)).*

### The SNES sound, reserved ###

**OO-2 (decided 2026-12-02, the kickoff's 15):** the SNES's sound chips (the SPC700 with its 64 KB and its DSP) would be
a core in the sound card's firmware, as the 6510 and the SIDs are now, and the sound card's command set reserves a
place. **OO-2 (decided 2026-12-02, batch 4's dispositions):** what is reserved, and what it would need. Nothing here is
designed.

- **Reserved now:** the commands and events `$90-$9F`; DP_FEATURES's byte 3 bit 4, SNES; in a SNES mode, the card's
  `+$000-$003`.
- **The core:** the SPC700 at its own clock (the console's sound crystal, batch 1's reserved SNES domain), its 64 KB
  of RAM, and the DSP's eight voices of compressed samples with their envelopes and echo, at the DSP's 32 kHz,
  resampled into the 48 kHz path like any other source.
- **In a SNES mode** the console's four sound ports (`$2140-$2143`, mirrored up to `$217F`), its program's only way to
  the sound CPU, which games poll in tight loops, reach the card as `+$000-$003` of its block, answered at once by the
  front end, as the protocol's registers are, with the core's side of each port beside it.
- **Without a SNES mode,** the natural first use is playing a `.spc` file (a snapshot of the 64 KB and the DSP's
  registers) by commands, as a `.sid` is played now.

### Boot, reset and Apple II mode ###

- **Power-on:** the firmware starts from the card's flash, tests the store briefly, and sets READY within the
  protocol's 250 ms (the card's own aim stays revision 3's 100 ms). The ROM waits for it as the protocol says; the
  splash's sound, with no READY in time, is left out.
- **/RESET and DP_CTRL's RESET:** the protocol's (the transfer abandoned, the rings emptied, the event mask all ones,
  card memory and its handles kept), and the card's own: every sound stops, the volumes go to 255 and the EQ off.
  Break's QUIET strobes DP_CTRL's RESET, so a record half written is never published.
- **FWRESTART:** the protocol's: the firmware starts again, the store emptied. A watchdog in the firmware does the same
  if it stops answering.
- **Apple II mode:** the card is idle and its block can't be reached; entering the mode pulses /RESET, which stops
  everything. Apple software never addresses the card, and nothing here plans an Apple sound card; the IIe's speaker
  is the USB card's.

### Bare metal ###

The card's command and event records, now the protocol's, are its documented interface: a program with no OODOS (the
ROM, the monitor, the diagnostics) writes records into the command ring and reads the event ring as OODOS does, by
the protocol's rules ([commands](#commands)). Under OODOS a program goes through OODOS alone: how OODOS 2.x offers the
card is OODOS's.

### The card's logic ###

The spec says what the card does, not the part (the owner, 2026-11-21: "treat it like the Video Card here as well, its
good to know the specs, but assume the hardware can be built to support those specs"), the ES5503 excepted, which is
the design. **"The firmware"** is the card's logic, whatever implements it: a microcontroller, an FPGA, or both.

What the card does, as specs the hardware meets:

- **The backplane:** the protocol's front end: its registers and both rings answered within the I/O wait state, with
  /WAIT where it must; DP_DATA taking a byte a cycle (or a word) for as long as a transfer lasts; the front end
  answering while the firmware restarts.
- **The 6510:** cycle-exact at the SID clock with its C64-like map. **The SIDs:** two (6581 or 8580 behaviour), each
  register write reaching the chip on the 6510's cycle. **The ES5503:** 32 oscillators and 128 KB of wave RAM.
- **The digital path at 48 kHz:** the ES5503's output, raw PCM, MP3, MOD's mixer, the tone generator and the SIDs from
  the ADC, then the EQ, the vis tap, the volumes and the mix, all at once, out through the codec.
- **The sequencers:** music, effects, MOD and the voice manager, stepped each millisecond (MOD at its ticks).
- **Time:** every timed thing on the card's own clock, never the host's.

**An example build** (one way to meet the spec, not a choice; parts from memory, to check when a card is built): an
RP2350B-class microcontroller runs the firmware from the card's QSPI flash and keeps its working state in its own SRAM;
the store needs 32 MB (oo-2 issue 51): the video card's module, with its 32 MB SDRAM, is the natural choice, recorded
when the card's hardware is designed (the example had one 8 MB QSPI PSRAM, too small now; CD-quality PCM is about 176
KB/s and the bus's DMA about 10 MB/s at most, so the store's speed is no concern); the 6510's 64 KB and the wave RAM,
read cycle by cycle at their own clocks, are fast SRAM or an FPGA's block RAM. **New on the OO-2:** the protocol's rings
are memory the bus reads and writes at once, so the bus side is a small FPGA or CPLD with about 4 KB of dual-ported RAM
in front of the microcontroller, which also keeps the front end answering through a firmware restart. An FPGA build
carries the 6510, the SIDs and the ES5503 itself, with the store beside it, as the video card carries its memory.

<a id="flash-and-the-update"></a>

**The SIDs and the codec:** two SIDs driven only by the card, and a stereo codec with an ADC, whose DAC plays the
digital path and whose ADC takes the SIDs' outputs back in. **The flash:** two images (A and B), a settings page and
the built-in sounds; the update is the protocol's (FW_BEGIN, FW_COMMIT, FWRESULT, the on-trial boot), its image with
the protocol's `OOFW` header, vendor `$4F4F` and device `$00A3` (revision 3's `OOSD` header goes). A card whose images
are both bad is recovered by a programming header, not by software.

### The firmware's port ###

Carried: the firmware talks to the chips through one interface, so the same code drives the emulator's chips, a
microcontroller's pins or an FPGA's cores: the 6510 (its RAM, reset, run, hold, stop; its play-call signal, which
reaches the firmware and not the host; its JAM; its cycle count); the SIDs (a register write by chip, register and
value; the model; the ADC's samples); the ES5503 (a register write, wave RAM, its output and interrupt); the codec's
DAC; and the card's clock, in SID clocks and 48 kHz samples. MOD's mixer reads the store and writes the digital path,
inside the firmware. What the firmware promises beyond the tables:

- **A refused load leaves its handle as it was;** a load taken and then failed leaves its handle free
  ([above](#card-memory-typed-handles)). The card keeps no second copy of an object.
- **A sample PLAY checks wave RAM first:** an effect needing room in wave RAM that playing voices hold is refused
  `E_BUSY` before a voice is taken.
- **A paused sample note starts again** from the sample's start, for the rest of its length, at MUSIC_RESUME (the
  ES5503 starts a halted oscillator from the top).
- **An update is written at the end of its flash write,** and marked to boot only then, just before FWRESULT.
- **XABORT runs at once,** the protocol's rule: a command naming an object whose transfer is still open waits for it,
  in order, but XABORT is a strobe, not a command, and ends the transfer; the waiting command then finds its object's
  handle free (`E_HANDLE`).

### The records' layouts ###

**OO-2 (decided 2026-12-02, batch 4's dispositions):** revision 3's layouts (approved 2026-11-23), with handles where
they had slots. Every multi-byte field is little-endian; "ms" is the card's own millisecond count (DP_TIME's); "µs"
lengths are 32 bits.

#### The replies' results ####

| Command | Results |
|---|---|
| TUNE_STATUS (18) | +0 the state (0 stopped, 1 starting, 2 playing, 3 paused, 4 stalled, 5 jammed, 6 ended), +1 reserved, +2-3 the tune (0 none), +4-5 the song, +6-9 ms played (paused time out), +10-13 play calls, +14-15 the 6510's cycles in the last frame, +16-17 ms since the last play call (held at 65,535) |
| TUNE_INFO (104) | +0-1 the songs, +2-3 the start song, +4 the clock (as XFERDONE's), +5 bit 0 RSID, bit 1 two SIDs, bit 2 written for the 8580, bit 3 the start song CIA-timed, +6-7 the second SID's address (0 none), +8-39 the name, +40-71 the author, +72-103 the released field, 32 bytes each as the file has them |
| PLAY | +0 the voice (1-255) |
| MUSIC_STATUS (24) | +0 the state (0 stopped, 1 playing, 2 paused), +1 the blocks queued, +2-17 the notes waiting on each logical voice (8 × 2), +18-21 ms played, +22-23 the notes waiting on all (held at 65,535) |
| STREAM_STATUS (21) | +0 the state (0 idle, 1 buffering, 2 playing, 3 paused, 4 underrun, 5 ended, `$80` up an error), +1 the codec, +2-3 the rate, +4 the format, +5-8 the bytes buffered, +9-12 ms buffered, +13-16 frames played, +17-18 kbit/s, +19-20 underruns |
| MOD_STATUS (16) | +0 the state (0 stopped, 1 playing, 2 paused, 3 ended), +1 reserved, +2-3 the MOD (0 none), +4 the position, +5 its pattern, +6 the row, +7 the speed (ticks a row), +8 the tempo, +9 reserved, +10-13 ms played, +14-15 reserved |
| MOD_INFO (28) | +0 the samples (15 or 31), +1 the song's positions, +2 the patterns, +3 the restart position, +4-7 the tag as the file has it (0 for a 15-sample file), +8-27 the title, 20 bytes as the file has it |
| INFO (16) | +0 the effects less 1 (255), +1 the streams open at once (2), +2 the music blocks that can be queued (32), +3 the SID voices (6), +4 the oscillators (32), +5 SID A's model, +6 SID B's (0 not known, 1 6581, 2 8580), +7 MOD's channels (4), +8-15 reserved, 0 |
| VIS (98), SIDREGS (50), LEVELS (10) | as the commands say |

- **"Notes waiting"** are a block's note, frequency and rest entries not yet begun; the one sounding isn't counted.
  MUSIC_COUNT comes when the total falls from the threshold *n* to *n* − 1.
- **The CRC-32** everywhere (CHECKSUM, the firmware image) is the protocol's: polynomial `$04C11DB7` reflected,
  starting at `$FFFFFFFF`, the result inverted.

#### The note block ####

A block is a header, an instrument table and its entries, in one transfer (MUSIC_LOAD).

| Part | Bytes | What |
|---|---|---|
| Header | 8 | +0 the version (1), +1 the logical voices used (bit *n* voice *n*), +2-3 reserved (0), +4-7 the entries that follow the instruments |
| Instruments | 8 each | one for each voice in +1's mask, in voice order: the voice's sound until an instrument entry changes it |
| Entries | 2-12 each | in time order per voice; the voices' entries may be interleaved, and each voice keeps its own time |

**An instrument** (8 bytes): +0 the source (0 a SID voice, 1 an ES5503 sample, 2 the tone generator). For a SID voice:
+1 the control register's waveform, ring and sync bits (the gate is the entries'), +2 AD, +3 SR, +4-5 the pulse width
(12 bits). **For a sample (changed: a handle where revision 3 had a slot):** +1-2 the sample's handle, +3 the note it
plays at its recorded rate, +4 0 one-shot or 1 looped at the sample's loop points, +5 reserved. For all: +6 the volume
(0-255, 255 unity), +7 the pan (0 left, 128 centre, 255 right; a SID voice takes its chip's place in the mix, so it
is ignored there). Unused bytes are 0.

**An entry:** +0 the kind in the high nibble, the logical voice (0-7) in the low.

| Kind | Bytes | After +0 |
|---|---|---|
| 0 note | 10 | +1 the note (0-127, 69 the A at 440 Hz), +2-5 the length in µs, +6-9 the gate in µs (at most the length; equal is legato) |
| 1 frequency | 12 | +1-3 Hz × 16 (24 bits), +4-7 the length in µs, +8-11 the gate in µs |
| 2 rest | 5 | +1-4 the length in µs |
| 3 instrument | 9 | +1-8 an instrument, as the table's, for this voice's notes from here |
| 4 volume | 2 | +1 the voice's volume (0-255) from here |
| 5 marker | 2 | +1 the marker (0-254): MUSIC_MARK when the voice reaches it |

32-bit lengths in µs reach 71 minutes. On the tone generator's voice a note or frequency above 20,000 Hz, BEEP's top,
is a rest. A block whose header, counts or entries don't parse is refused at XFERDONE with `E_DATA` (a voice outside
the mask, an entry past the transfer's end, a gate longer than its length, a kind above 5). An instrument's handle
that isn't a sample is found at MUSIC_PLAY: `E_KIND`.

#### The sound bank's definitions ####

**A SID effect** (EFFECT_DEF kind 0): +0 the steps (1-16), +1 the step to loop back to after the last (`$FF` none: the
effect ends), then 13 bytes a step: +0-1 its length in ms (1-65,535), +2 the control register (waveform, ring, sync and
gate bits as the chip's, the test bit 0), +3-5 the frequency, Hz × 16, +6-7 the pulse width (12 bits), +8 AD, +9 SR,
+10-11 a frequency sweep, signed Hz × 16 a ms, +12 a pulse-width sweep, signed, a ms.

**A sample effect** (EFFECT_DEF kind 1), 11 bytes, **changed: a handle where revision 3 had a slot:** +0-1 the
sample's handle, +2-3 the rate to play it at in Hz (0: the rate it was recorded at), +4 0 one-shot or 1 looped at the
sample's loop points, +5-6 the attack in ms, +7-8 the hold in ms (0: to the sample's end, or to VOICE_STOP when
looped), +9-10 the release in ms. PLAY's pitch offset in cents applies to both kinds.

**EFFECT_LOAD's table** is a run of definitions, each +0 its length (the bytes after it), +1 the kind, +2 on the
definition, numbered from the command's first effect on.

### What carries from revision 3's decisions ###

Revision 3's decisions of 2026-11-21 and 2026-11-23 (oo-1 v1.0.1 has them, with their numbers) that still bind the card,
carried: **one code base** for the card's logic and the emulator, the firmware model portable C++ with no emulator
dependencies, the card's code or the FPGA's reference model (Q2); **the note block's units** (Q8); **the SID effect
format**, our own (Q9); **a tune's length** given by the program, with a fade, since a `.sid` has no end (Q10);
**gapless MP3 trimming** (Q11); **the SIDs' model** set per tune, as the header asks (Q13); **"plays identically"**
meaning the 6510's SID writes and each chip's own output, the corpus the acceptance test (ruling 2); **the boot sound**
played by the firmware from the card's flash (ruling 9). The rest were OODOS 1.x's (its claims, function 82's table,
the `MU_` calls, its older cards), and are OODOS's to carry or not. **Revision 3's later steps** (the spec's 6510 map,
fuller C64 support for RSIDs, a load from an open file through OODOS's buffer) stay later steps.

### Sound card revision 3: in the emulator ###

[Batch 6 details it](#the-device-models) (decided 2026-12-02, batch 6's dispositions). The OO-1's model is most of the protocol already, split along the protocol's line (batch 3's 22):
the front end (`sound_card3`) becomes the protocol's base with the card's ID; the firmware model (`sound_fw`) keeps
the command parser, the store's allocator (now by handle), the voice manager, the players, the sequencers, the stream
rings and decoders, the tone generator and the digital path, and gains MOD's player and mixer; the chips (the 6510, the
SIDs, the ES5503) are unchanged. Its `memsize=` option goes: the card is 8 MB, and 32 MB from kit `oo2/0.18` (oo-2
issue 51).


## Storage ##

**OO-2 (decided 2026-12-02, the kickoff's 4 and 7, and batch 3's 1):** two storage cards are carried. The **SD card**
(module 7, "mass storage") is the native machine's storage, a register card, not on the device protocol: an
IDE-style card whose sectors move by DMA, as on the OO-1. The **Disk II** (module `0xC`) is kept for Apple IIe mode.
**OO-2 (decided 2026-12-02, batch 1's 1 and batch 2's dispositions):** each card's registers are its block's first
128 bytes, at `IO_BASE + ID × $1000`, its ID byte at `+$7F`, and DMA is the eight-channel controller with 24-bit
addresses. **OO-2 (decided 2026-12-02, batch 5's dispositions):** the rest of this section: the blocks' contents, the word port, the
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

**OO-2 (decided 2026-12-02, batch 5's dispositions):** module 7's block, `SD` = `IO_BASE` + `$7000` (`$F87000`). The OO-1's registers keep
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
`SD_MOUNT`, `SD_LIST`, `SD_IDENTIFY` (CMD); `SD_NOT_FOUND`, `SD_NO_FAT` (ERROR); `SD_IDENT_WORD` (IDENTIFY's flag); `SD_ID_V2`;
and the interrupt poll's `NB_IRQ_SD`.

### What changes at 10.23 MHz, and with 24-bit DMA ###

**OO-2 (decided 2026-12-02, batch 5's dispositions).**

- **The bus outruns a byte port now.** A demand take moves a byte a cycle, about 10.2 MB/s
  ([transfers](#transfers)): a sector in about 50 µs, twice the card's 25 µs. With WIDE the grant moves a word, about
  20.5 MB/s, a sector in about 25 µs: the card's own pace. So **the word port** (decided, batch 5's dispositions): a WIDE grant moves two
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
controller with a Floppy Emu for its drive (the OO-1's decisions of 2026-10-24 and 2026-10-25). **OO-2 (decided 2026-12-02, batch
5's dispositions):** its native block, and its figures at 10.23 MHz.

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
- **The emulator's model** (the OO-1's `disk2_card.h`, carried: [batch 6](#the-device-models)): the PROM read as the 341-0028 is wired;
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
boot shadow off for the mode ([the boot shadow's register](#the-boot-shadows-register)). **OO-2 (decided 2026-12-02, batch 5's
dispositions):** the rest of this section. The bridge's map and switches are [Apple II mode](#apple-ii-mode), under the north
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

**OO-2 (decided 2026-12-02, batch 5's dispositions):** the ROM's launcher, carried from the OO-1's `C806R`, does it; OODOS 2.x reaches it
the way OODOS 1.x's `APPLE2` did, through the ROM.

1. **The image.** The launcher chooses one of the four IIe images in flash page 4 (`IIE_PAGE`) and checks its
   signature (`IIE_ID` at `IIE_ID_AT` in the image); an erased or foreign image is refused before anything changes.
2. **The copies, by DMA from the flash** (no ROM slot needed: [the banked ROM](#the-banked-rom)): the image's 16 KB
   into `APPLE_ROM` (`$0EC000-$0EFFFF`), by a channel with ASPACE's FLASH bit; then banks `$00-$05` filled with 0, a
   memory-to-memory fill with HOLD (384 KB, about 38 ms). The IIe's character set, from flash page 5
   (`IIE_CHARS_PAGE`), goes to the video card by APPLE_CHARS ([Video's Apple II modes](#apple-ii-modes)).
3. **Quiet.** Every card's interrupt off, every DMA channel stopped and the controller's master enable off; the
   protocol cards are left to the /RESET that follows.
4. **MODE's APPLE written.** The bridge switches the map to the IIe's, changes the divider to ÷70/÷80 at a cycle
   boundary, drives AMODE high and pulses /RESET. BOOTCTL's SHADOW stays 0, so it doesn't touch the mode.
5. **The IIe's reset.** The CPU starts in emulation mode and fetches its reset vector at `$FFFC`; after /RESET the
   language card reads ROM, so the vector is the image's, in bank `$0E`, as a IIe starts at power-on.

Native bank 0 is overwritten, and nothing native survives the mode: it is left only by a hard reset.

**As built (BIOS 0.5, stage A2, the owner's "start A2", 2026-12-03):** the launcher is `cards.s`'s `apple_launch`, in
the ROM's page 2, with the steps above in the order the bank 0 fill needs (the image, the character set, quiet, the
fill, the master enable off, MODE): [hw/bios.md, "Apple IIe mode"](bios.md#apple-iie-mode). The ROM's entry for OODOS
2.x is the jump table's `BIOS_APPLE` (`$FF002C`, PROVISIONAL), A the image or `$FF` for the first there is; the
monitor's `I` and the Console card's switch 20 at a reset are **proposed** ways in. The kit is `oo2/0.5`, whose
machine file fits the Disk II; ooe-6502's `test_oo2_kit_05` booted it, and today `test_oo2_kit_12` covers the
launcher on the latest kit.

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
- **Decided (batch 5's dispositions):** document the differences, and change nothing in the bridge
  ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02), point 10).
  The IIgs ran IIe software on a 65C816 with the same differences. **Nothing guards against `XCE` in Apple IIe
  mode,** as on the IIgs: IIe software that runs it leaves emulation mode, and the bridge doesn't stop it.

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
later extras), the cassette, and floating-bus video data (unused reads give `$FF`). **No wait states in the mode** (decided by the owner, 2026-12-03, raised by the emulator's A1): the IIe's bus has none, so the `$C000` page's cycles take none either. **The character set:** the video card draws text from APPLE_CHARS, which the ROM's launcher always sends before it sets the mode; with none sent since power-on, text shows no dots (the same day). The display isn't locked to the
CPU, so effects that switch modes at an exact cycle mid-frame don't show as on a IIe; ordinary software is unaffected.

### The IIe ROM images ###

**OO-2 (decided 2026-12-02, batch 2's page layout, as a starting point for the ROM work):** flash page 4 holds four
IIe ROM images of 16 KB each, as `$C000-$FFFF`, and page 5 their character sets, 8 KB each. **OO-2 (decided 2026-12-02, batch
5's dispositions):** the names below.

- Apple's IIe ROMs are copyrighted: the owner supplies them, and the flash update writes them from the owner's files.
  None is ever shipped.
- `IIE_PAGE` is the images' page, `IIE_IMAGES` their number, `IIE_IMAGE_SIZE` each image's size; image *n* is at
  offset *n* × `IIE_IMAGE_SIZE` in the page. `IIE_CHARS_PAGE` is the character sets' page, set *n* at *n* ×
  `IIE_CHARS_SIZE`. `IIE_ID_AT` is where in an image its machine byte is (`$FBB3` as the CPU sees it), and `IIE_ID`
  the value a IIe's has.


## Interrupts ##

**OO-2 (decided 2026-12-02): interrupts are vectored** (the kickoff's 6, north bridge revision 4's stage that waited
for a 65816), **the native and emulation vectors come from bank 0's system area** (batch 1's 4: `$00FFE0-$00FFFF`),
and **per-CPU routing is reserved** (the kickoff's 19; designed 2026-12-26:
[interrupts on the dual-816 card](#interrupts-on-the-dual-816-card)). **OO-2 (decided 2026-12-02, batch 2's dispositions):** how a card's interrupt
looks on the bus, how the vector is made, the priority, and the uses of NMI and ABORT below.

### A card's interrupt on the bus ###

As on the OO-1, cards are chosen by module ID, not by slot, so the north bridge can't see which card pulled /IRQ;
it asks.

- **/IRQ** is one open-drain line, pulled up on the backplane. A card with an interrupt pending and enabled in its
  own registers holds it low until software clears the cause in the card (a level, not an edge). The DMA controller
  and the north bridge, on the CPU card, are sources too, as IDs `0x8` and `0xD`.
- **The poll** is one cycle with /IACK low, /DMA and /MEM high and PS0-PS3 `0xD`. In it each card with an interrupt
  pending pulls **its own data line, D(ID),** on D0-D15, and leaves the rest alone; the weak pull-ups hold every
  other line high. So one cycle reads all 16 IDs, 0 meaning interrupting. **Changed from the OO-1 (decided, batch 2's 3),** whose
  cards answered on D(ID mod 8), A0 choosing the half: on a 16-bit bus the interrupt poll answers as the DMA request
  poll already does, which is one rule for both polls and one cycle for both halves.
- **IRQL and IRQH** read the poll's low and high bytes; each read makes a poll cycle. The poll is a card's register
  read, so it takes the I/O wait state. **Revision 6** (the E2 review): IRQL and IRQH read the live poll and make no
  cycle, and the poll takes no wait state ([interrupts on the dual-816 card](#interrupts-on-the-dual-816-card)).
- **The bits** are the OO-1's: IRQL bit n is ID n, IRQH bit n is ID 8 + n. backplane.inc keeps `NB_IRQ_VIA`,
  `NB_IRQ_VIDEO`, `NB_IRQ_USB`, `NB_IRQ_DMA`, `NB_IRQ_SOUND` and `NB_IRQ_NB` at their values, and adds `NB_IRQ_OOAP`,
  `NB_IRQ_SD` and `NB_IRQ_CONSOLE` (batch 5's 25).
- **In Apple IIe mode** /IACK is never used: Apple software polls its own cards, and native-only cards keep quiet
  while AMODE is high.

### Vectored IRQs ###

**In native mode** the 65C816 fetches its IRQ vector from `$00FFEE-$00FFEF`, with VPB low. The north bridge answers
that fetch itself:

1. In the vector fetch's first cycle (`$00FFEE`) it makes the poll cycle on the backplane instead of a memory read,
   and takes the interrupting ID of highest priority.
2. It gives the CPU, as the vector, **IVBASE + 4 × ID**: an entry in a table of 16 four-byte entries in bank 0,
   which IVBASE (IVBASEL, IVBASEH) places on a 64-byte boundary. The fetch's first cycle takes the I/O wait state, for
   the poll; its second (`$00FFEF`) takes none (**decided 2026-12-03, the emulator's M2, point 2**). **Revision 6**
   (the E2 review): the fetch answers from the live poll with no wait state and no poll cycle
   ([interrupts on the dual-816 card](#interrupts-on-the-dual-816-card)). An entry holds a long jump (`JML`, 4 bytes) to that
   ID's handler anywhere in the 16 MB, or a short jump to a common one.
3. **No card interrupting** (one let go between /IRQ and the fetch) gives **entry 15,** ID `0xF`'s, which no card
   has: the spurious entry, which returns.

- **The priority is fixed, the lowest ID first:** `0x0` (the IPI, on revision 6 only), `0x5` (the OO-AP), `0x6` (serial), `0x7` (storage), `0x8` (DMA), `0x9` (video),
  `0xA` (sound), `0xB` (USB), `0xC` (Disk II), `0xD` (the north bridge's tick), `0xE` (the Console card). A
  handler that returns with another card still interrupting is entered again at once, for that card.
- **Masking stays in the cards:** each card's IEN turns its interrupt off, as on the OO-1. The bridge has no mask
  register; the processor's I flag masks all.
- **The cost:** one wait state on the vector fetch (the poll is an I/O cycle; none on revision 6), and no poll or
  dispatch in software:
  the dispatcher the OO-1 needed (read IRQL and IRQH, find the bit, jump) is gone.
- **IVBASE's reset value** is `$FF80`, in the system area; with the boot shadow on, the table is the ROM fixed
  page's own. The ROM copies its table into RAM with the vectors.

**In emulation mode** IRQ and BRK share the vector at `$00FFFE`, so the bridge can't tell an IRQ's fetch from a
BRK's and **doesn't substitute it**: the vector comes from RAM as stored. Code that takes an IRQ there, or polls,
reads **IRQWHO,** the poll's answer as an ID (bit 7 NONE if no card), to reach the same table. Apple IIe mode's IRQ
is the IIe's own and never vectored. (**Removed 2026-12-04** (the owner): OODOS 1.x's programs, the emulation-mode
case this was for.)

### NMI ###

**/NMI** stays one open-drain line, edge-triggered at the CPU, as on the OO-1. Its sources are the USB card's
Pause/Break and the Console card's breakpoint; software asks each card which (the USB card's KBCFG, the Console
card's ISR), since two sources need no poll. The vectors are bank 0's: `$00FFEA` in native mode, `$00FFFA` in
emulation mode. Room is left for a SNES mode's way back, an NMI the bridge takes itself
([mode switching](#mode-switching)); nothing is defined for it now.

### ABORT ###

The W65C816S's **ABORTB** makes the CPU finish the instruction under way without changing its registers, then take
the ABORT vector (`$00FFE8` native, `$00FFF8` emulation), with the return address pointing at the aborted
instruction (its datasheet's description, read for meaning). **Unused and reserved:** the pin is pulled up on the
CPU card, and nothing drives it in the first OO-2. **Removed 2026-12-04** (the owner): its one use, the system
area's guard for OODOS 1.x's programs (EMUCTL's SYSRO and ABORT), went with OO-1 software. Later uses, each its own
design: write protection in native mode, and a SNES mode's map; ABORT can't stop a write by itself (the bus cycle
still happens), so such a guard drops the strobe first.

### Interrupts on the dual-816 card ###

**Dual-816 (decided 2026-12-26, the owner's D6; the design's section 7).** On revision 6:

- **The FPGA keeps the poll live** (the owner, review rounds 1 and 2): it polls the cards again whenever /IRQ changes,
  and after any backplane I/O access, a read as well as a write, since some cards clear an interrupt when a register is
  read (the serial chip's RBR and IIR, the VIA's T1C-L). **The poll only while /IRQ is low** (the owner, 2026-12-26,
  from E2's measurement): the poll after an I/O access is made only while the backplane's /IRQ is low during the
  access, some card asserting it, **or while a poll is still due** after an earlier access (the E2 review): the write
  that clears a card may not have reached it yet, so /IRQ is low still. With /IRQ high and no poll due no card was
  interrupting, so the access can't have cleared one: the live
  state is already right and no poll is due. A card that asks afterwards pulls /IRQ low, and that change makes a poll,
  as above. **The poll is one backplane cycle with no wait state** on revision 6, the cycle "A card's interrupt on the
  bus" defines (/IACK low, PS0-PS3 `0xD`, each card on its own data line); the FPGA samples it at the cycle's end, so
  revision 5's I/O wait state, a CPU's register read's, isn't needed. The CPU card's own sources (the IPI `0x0`, DMA `0x8`, the tick
  `0xD`) are always current. It raises /IRQ on the CPU that ROUTE names. An ID goes to one CPU, never both. ROUTE's
  reset sends every ID to CPU 0, so with ROUTE 0 every card's interrupt reaches CPU 0, as on revision 5.
- **The IPI is ID `0x0`, the highest priority,** its entry the first in the reader's vector table (IVBASE + 0).
  Writing IPI's bit n makes CPU n's pending, and it stays pending until that CPU writes IPIACK, so a wake-up can't be
  lost, one sent just before a `WAI` included. ROUTE's bit 0 does nothing: an IPI goes to the CPU it names.
- **The tick is ID `0xD` on both CPUs,** each with its own flags (TBCTL's MSF, OVR and MSIE); ROUTE's bit 13 does
  nothing.
- **NMI goes to CPU 0 only.**
- *New:* **a CPU's vector fetch and IRQWHO consider only interrupts sent to that CPU:** its own IPI, its own tick and
  the IDs ROUTE sends it. With none, the fetch gives entry 15, the spurious entry, as now. **IRQL and IRQH show the
  whole poll,** with bit 0 the reader's own IPI (0 while pending, as for a card, `NB_IRQ_IPI`).
- **The vector** is the CPU's own IVBASE + 4 × ID, as [above](#vectored-irqs).

- **Reading the poll** (the owner, review rounds 1 and 2): IRQL, IRQH and IRQWHO answer with no wait from the live
  state, unless a poll is due after an I/O access; then the read waits for that poll. **They wait for what is queued,
  as a backplane read does** (the E2 review): a read of the poll made while writes are still queued waits for the
  entries queued before it, so a write that raises or clears an interrupt has reached its card, and then for the poll
  that is due. With nothing queued and no poll due they cost nothing. The result reads exactly as revision 5's fresh
  poll does, so the BIOS's NB3 test and OODOS's `k_polled` run unchanged. A read makes no poll cycle
  of its own.
- **The /IRQ hold** (the owner, review rounds 1 and 2): after a CPU's backplane I/O access, read or write, posted
  ([the queue](#the-backplanes-write-queue)) or not, the interrupts of the cards on the backplane are held off that
  CPU's /IRQ until the poll due after its last I/O access has been made. So a handler that clears a card, by a write
  or a read, and returns can't take a false interrupt from the stale line. Aperture writes don't start or extend the
  hold, and the CPU card's own sources (the IPI, DMA, the tick) are never held. **The poll only while /IRQ is low**
  (the owner, 2026-12-26): an access made while /IRQ is high, with no poll due, makes no poll due, so it starts no
  hold; there is no stale line to hold off. One made while a poll is still due extends the hold (the E2 review).

**Proposed (S1, round 1),** for the owner to confirm, the details E2 needs:

- **A CPU's /IRQ** is low while its IPI, its tick or DMA's ID (if ROUTE sends DMA to it) is pending, or while the
  live state shows a backplane card's ID sent to it and no hold is on.
- **The poll after an I/O access** goes on the backplane right after that access, ahead of anything asked later
  (only while /IRQ is low: one cycle, no wait state, as above).
- **While /IRQ stays low,** the FPGA also polls in each backplane cycle left free, so a card that asks while another
  holds the line is seen without waiting for the other card's handler to write.
- **The native IRQ vector fetch** answers from the live state, as IRQWHO does: no wait, unless writes are queued or a
  poll is due (the E2 review: it waits for them as IRQWHO does).
- **IRQH's bit 5** (ID `0xD`) is the reader's own tick.

### Two CPUs, reserved ###

**Superseded 2026-12-26** by the dual-816 CPU card ([the card](#the-dual-816-cpu-card),
[revision 6](#revision-6-the-dual-816-cards-registers), [interrupts](#interrupts-on-the-dual-816-card),
[starting CPU 1](#starting-cpu-1)). It is kept as the record of the asks the card answers; the frozen kits' revision 5
still reads `$FF` at `$40-$4F`.

**Reserved (the kickoff's 19).** The two 65816s are on one CPU card, a dual-CPU card that replaces the single one
(corrected 2026-12-02, the owner: one card, not two). They would need their interrupts routed to one CPU or the
other, by ID, and mailboxes and locks to signal between them. All of it is the CPU card's: the bridge reserves
`$40-$4F` for those registers, and the backplane carries nothing for them; a card's interrupt still reaches the CPU
card on /IRQ and the poll, which the bridge routes. Nothing else is designed.

**OODOS's asks, a note for when the card is designed** (OODOS's scheduler plan, signed off 2026-12-06: its question
15). OODOS 2.x's preemptive scheduler is designed so a second CPU needs no rework, and lists what it would ask of a
dual-CPU card: a CPU ID register; interrupt routing by module ID; an inter-processor interrupt that wakes a CPU in
`WAI`; a tick for each CPU; the second CPU held until CPU 0 starts it, and a way to park it; MLB held through a
16-bit read-modify-write; what a north bridge cache would need (its coherence model in a register, a shared or private
attribute per page, flush and invalidate, coherent MLB and DMA, a barrier if needed); the `$40-$4F` locks as optional;
and a second CPU domain in ooe-6502's 65C816 core. The asks, with their reasons, are in
[oodos's `hw/future/sched.md`, section 13](https://github.com/jeffersonjhunt/oodos/blob/560d3d3d202c2ab5a06bb7abb1a4f65462e27b43/hw/future/sched.md#the-asks-of-the-future-dual-cpu-card).
They are asks, not a design: oo-2 decides.

**What the dual-816 card gives for each ask (2026-12-26):** a CPU ID (CPUID); routing by module ID (ROUTE); an IPI
that wakes a CPU in `WAI` (IPI, IPIACK, ID `0x0`); a tick for each CPU (TBCTL's flags); CPU 1 held until CPU 0 starts
it, and parked (CPUCTL, START1); MLB held through a read-modify-write (the lock; its cover of a 16-bit
read-modify-write's every byte is assumed, for ooe-6502's core and the datasheet to confirm:
[open questions](#the-oo-2s)); no cache, so none of the cache's asks (MEMMODEL reads 1); the locks (LOCK0-LOCK3); and
a second CPU in ooe-6502, its switch and interleave ([the emulator](#the-dual-816-card-in-the-emulator)). Each CPU's
own data at the same addresses is the private page (the owner's Q1 (a)).


## Input and Ports ##

**OO-2 (decided 2026-12-02, the kickoff's 7, and batch 3's 1):** the serial card and the USB card are carried, as
register cards, not on the device protocol; the USB card keeps the game port and the speaker, for Apple IIe mode.
**OO-2 (decided 2026-12-02, batch 1's 1 and batch 2's dispositions):** each card's registers are its block's first
128 bytes at `IO_BASE + ID × $1000`, its ID byte at `+$7F`; every access takes the I/O wait state, and more by /WAIT.
**OO-2 (decided 2026-12-02, batch 5's dispositions):** the rest of this section.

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

**USB card registers** (**OO-2 (decided 2026-12-02, batch 5's dispositions):** module `0xB`'s block, `USB` = `IO_BASE` + `$B000`,
`$F8B000`; the OO-1's offsets kept, the gamepads new at `$40-$48`).

*The keyboard.*

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$00` | KEY | read | cooked: ASCII in the current layout, with key repeat; bit 7 the strobe, as on the Apple |
| `$01` | KEYCLR | read/write | any access clears the strobe; a read gives bit 7 = a key held down |
| `$02` | MODS | read | the modifiers held now, in USB HID bit order (left Ctrl, Shift, Alt, GUI, then the right ones) |
| `$03` | EVCOUNT | read | bytes waiting in the raw event FIFO (stops at 255) |
| `$04` | EVENT | read | raw events, two bytes each: the USB HID usage, then flags (bit 7 a release). The modifiers come as keys too (`$E0-$E7`) |
| `$05` | LEDS | write | bit 0 Num Lock, bit 1 Caps Lock, bit 2 Scroll Lock: the lights, lit as written. **With firmware 1.1's Caps Lock** (feature bit 0, [below](#the-usb-cards-firmware)) bit 1 is ignored: Caps Lock's light is the card's |
| `$06` | REPEAT | read/write | KEY's repeat: bits 0-3 the rate, bits 4-5 the delay |
| `$07` | KBCFG | read/write | bits 0-3 the layout (0 US); bits 4-6 reserved, write 0; bit 7 Pause/Break pulls /NMI |
| `$08` | LOCKS | read/write | **with firmware 1.1's Caps Lock** (feature bit 0, [below](#the-usb-cards-firmware)): bit 0 Caps Lock: read, 1 when it is on; written, sets it, and its light with it. Bits 1-7 reserved (read 0, write 0). Without the feature it reads `$FF` and drops writes |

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

*The gamepads* (**new;** decided 2026-12-02, batch 5's dispositions).

| Offset | Name | Access | Purpose |
|---|---|---|---|
| `$40-$41` | PAD0 | read | pad 0's state, 16 bits, low byte first, 1 pressed: bit 0 up, 1 down, 2 left, 3 right, 4 A, 5 B, 6 X, 7 Y, 8 L, 9 R, 10 Select, 11 Start; bits 12-15 0. Reading `$40` latches `$41` |
| `$42-$43` | PAD1 | read | pad 1's |
| `$44-$45` | PAD2 | read | pad 2's |
| `$46-$47` | PAD3 | read | pad 3's |
| `$48` | PADS | read | bit n: pad n is connected. Pads take the lowest free number as they are plugged in, and keep it until they go |
| `$7C` | FWMAJ | read | the firmware's major version ([a card's firmware](#a-cards-firmware-version-and-features)): 1 from firmware 1.0; `$FF` on a card whose firmware predates the registers |
| `$7D` | FWMIN | read | its minor version |
| `$7E` | FWFEAT | read | the firmware's features: bit 0 `USB_FW_CAPS`, firmware 1.1's Caps Lock in the card ([below](#the-usb-cards-firmware)); bits 1-6 0; bit 7 reserved, 0 |
| `$7F` | ID | read | **`$B2`**: module B, revision 2, the OO-2's (the gamepads; the OO-1's was `$B1`), with every firmware |

A pad that isn't one of these (an analogue stick, more buttons) is read by its d-pad or left stick as the four
directions and its first twelve buttons in this order; a full HID report for it is a later addition.

**Decided on the OO-1 (2026-10-24), carried,** filling in what the tables leave open:

- KEY holds one character, as on the Apple: a new one replaces it, read or not. It follows the Apple keyboard's
  conventions in native mode too: the arrows `$08`, `$15`, `$0A` and `$0B`, Delete `$7F`, Ctrl with `$40-$5F` or a
  letter giving `$00-$1F` (and with `` ` `` `{` `|` `}` `~`, as a terminal cooks them: Ctrl-`` ` `` is NUL, Ctrl-`{`
  ESC). Letters are cooked by Shift: `a` is `a`, Shift-`a` is `A`. Caps Lock is the computer's, not the card's
  (firmware 1.2, [below](#the-usb-cards-firmware)): its key reaches the computer as a key like any other, and its
  light is LEDS's bit 1, lit when the computer writes it. (Firmware 1.0 and 1.1, and the unversioned card, kept a
  Caps Lock of their own: below.)
- REPEAT: the last character key repeats while held, after (bits 4-5 + 1) × 250 ms, every (bits 0-3 + 1) × 33 ms;
  `$10` at reset, 500 ms then 30 a second.
- The raw event FIFO holds 128 bytes (64 events); when it is full a new event is dropped whole, so pairs never split.
- A paddle's GAME bit stays high about 11 µs a count after PTRIG, in real time, as on the Apple.
- An event sets its ISR bit whether IEN has it or not; the card's interrupt is ISR AND IEN. A key's press or release
  sets the key bit even when the FIFO has no room, and so does a repeat.
- /RESET puts back what the CPU programs (LEDS, REPEAT, KBCFG, MCTRL, MAXX and MAXY, IEN, ISR) and empties the FIFO.
  The keys held, the mouse's position, the pads and the game port are the host's and carry on (so do the Caps Lock
  of firmware 1.1 and earlier: with 1.1's, LOCKS reads as it was, and its light stays as it was).
- Key changes reach the card at the keyboard's USB polling interval, one each 8 ms, so a burst of keys arrives as
  separate presses.

<a id="the-usb-cards-firmware"></a><a id="caps-lock-revision-3"></a>**The USB card's firmware, and Caps Lock** (**OO-2
(decided 2026-12-05,** the owner's "as recommended": [plans/firmware-versions.md](https://github.com/jeffersonjhunt/oo-2/blob/1cc53a5dc7d252a232af5ccad74060defad900c2/hw/plans/firmware-versions.md), which
redoes [plans/usb-caps.md](https://github.com/jeffersonjhunt/oo-2/blob/6b3c43824683c97638d0314ef97d77b1adec3611/hw/plans/usb-caps.md);
**firmware 1.2 decided 2026-12-20,** the owner, oo-2 issue 34). The card is `$B2` with every firmware; the firmware
says what it has ([a card's firmware](#a-cards-firmware-version-and-features)):

| Firmware | `+$07C-$07E` | What it does |
|---|---|---|
| (unversioned) | `$FF $FF $FF` | the card as the kits `oo2/0.1`-`oo2/0.9` model it: a Caps Lock of the card's own, on at power-up, toggled by its key, never readable; LEDS's bit 1 is Caps Lock's light, software's, dark at reset, so the light and the state disagreed from power-up |
| **1.0** | `$01 $00 $00` | the same, with the version registers: the first firmware under the convention |
| **1.1** | `$01 $01 $01` | **feature bit 0, `USB_FW_CAPS`:** the card's Caps Lock in the open (below) |
| **1.2** | `$01 $02 $00` | **no Caps Lock in the card** (below): feature bit 0 clear, LOCKS reads `$FF` |

**Firmware 1.2, the current one: Caps Lock is the keyboard's and the computer's, not the card's.** A USB keyboard
only reports the key; the computer keeps the state, drives the light and decides the case of letters, as a PC's
operating system does. So the card:

- **cooks characters with Shift and Ctrl only:** `a` is `a`, Shift-`a` is `A`, whatever Caps Lock is;
- **passes the Caps Lock key through as a key** like any other: its usage `$39` in the raw events (EVENT), a press
  and a release, and it makes no character in KEY;
- **lights Caps Lock only as LEDS's bit 1 says,** as Num Lock and Scroll Lock: dark at reset until the computer
  writes it;
- **has no Caps Lock to read or set:** FWFEAT's bit 0 is 0 and LOCKS (`$08`) reads `$FF` and drops writes, as on a
  card without the feature.

The earlier firmwares are described below as they were; the kits that model them are frozen.

**Firmware 1.1** (feature bit 0), from 2026-12-05 to 1.2: Caps Lock was the card's alone, on at power-up and toggled
by its key. Before 1.1 it was never readable, and its light was LEDS's bit 1, which software wrote and which reset to
0, so the light and the state disagreed from power-up and no program could know or set Caps Lock. With feature bit 0:

- **The card drives Caps Lock's light itself, from its own state,** as a PC keyboard's controller does: lit at
  power-up, toggled with the key, set by LOCKS. The light can never disagree with the state.
- **LOCKS (`$08`, `USB_LOCKS`):** bit 0 `USB_LK_CAPS`, Caps Lock: read, 1 when it is on; written, sets it, and the
  light with it. Bits 1-7 are reserved (read 0, write 0), kept for Num Lock's and Scroll Lock's state if a later
  firmware ever acts on them.
- **KBCFG is as before:** bits 0-3 the layout, bit 7 Pause/Break's NMI, bits 4-6 reserved. Caps Lock isn't in KBCFG,
  so software that writes KBCFG whole (BIOS 0.9, OODOS 2.0's input group) can't change it.
- **LEDS keeps Num Lock (bit 0) and Scroll Lock (bit 2)** as software's; its bit 1 is ignored, the light being the
  card's. The card never acts on Num Lock or Scroll Lock itself.
- **/RESET** leaves Caps Lock and LOCKS, as before: they are the host's.

*(History: on 2026-12-05 Caps Lock was first made the card's revision 3, `$B3`, with KBCFG's bit 6 as Caps Lock
([plans/usb-caps.md](https://github.com/jeffersonjhunt/oo-2/blob/6b3c43824683c97638d0314ef97d77b1adec3611/hw/plans/usb-caps.md)), and withdrawn the same day before any release: the owner, "a firmware
feature shouldn't spend an ID revision"; and a `$B2`-only OODOS 2.0 lost its keyboard on `$B3`.)*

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
`USB_FWMAJ`, `USB_FWMIN`, `USB_FWFEAT` (the firmware's version and features at `+$07C-$07E`), `USB_ID`. The values:
`USB_NMI_PAUSE` and `USB_KB_LAYOUT` (KBCFG's bit 7 and its layout's bits 0-3), `USB_LED_NUM` and `USB_LED_SCROLL`
(LEDS's bit 0, Num Lock's light, and bit 2, Scroll Lock's), `USB_RELEASE` (EVENT's flags), `USB_MOUSE_ABS` (MCTRL),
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

**Serial card registers** (**OO-2 (decided 2026-12-02, batch 5's dispositions):** module 6's block, `SER` = `IO_BASE` + `$6000`,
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
  CPLD's strobe fits inside it with room. So (decided, batch 5's dispositions; the strobe's timing to confirm on the bench) a single access needs no /WAIT (on the OO-1 at 8.18 MHz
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
registers, `SER_DMASEL1`, `SER_DMASEL3`, `SER_INTSTAT`, `SER_LPTCTL`, `SER_DMASTREAM`, DMASEL's sources `SER_DMASEL_NONE`, `SER_DMASEL_COM1IN`, `SER_DMASEL_COM1OUT`, `SER_DMASEL_COM2IN`, `SER_DMASEL_COM2OUT` and `SER_DMASEL_LPT`, `SER_ID` with `SER_ID_V1`, and
INTSTAT's `SER_INT_COM1`, `SER_INT_COM2`, `SER_INT_LPT`, `SER_INT_VIA`. The UARTs' registers, as offsets from `COM1`
or `COM2` in the PC's order: `UART_RBR`, `UART_THR`, `UART_DLL`, `UART_IER`, `UART_DLM`, `UART_IIR`, `UART_FCR`,
`UART_LCR`, `UART_MCR`, `UART_LSR`, `UART_MSR`, `UART_SCR`, and their bits `UART_IER_DATA`, `UART_IER_THRE`,
`UART_FCR_ON`, `UART_FCR_RXRST`, `UART_FCR_TXRST`, `UART_FCR_DMA`, `UART_FCR_T8`, `UART_LCR_8N1`, `UART_LCR_DLAB`, `UART_LCR_FMT`,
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
- **In Apple IIe mode** the VIA is out of sight with the rest of the card, its interrupts never seen, and the
  joystick ports unused.

**backplane.inc** names the VIA `VIA` and its registers `VIA_ORB`, `VIA_ORA`, `VIA_DDRB`, `VIA_DDRA`, `VIA_T1CL`,
`VIA_T1CH`, `VIA_T1LL`, `VIA_T1LH`, `VIA_T2CL`, `VIA_T2CH`, `VIA_SR`, `VIA_ACR`, `VIA_PCR`, `VIA_IFR`, `VIA_IER` and
`VIA_ORA_NH` (port A without handshake), with `VIA_ACR_T1FREE`, `VIA_IRQ_T1`, `VIA_IRQ_OTHERS` and `VIA_IER_SET`.


## The OO-AP ##

**OO-2 (decided 2026-12-02, the kickoff's 17):** the math coprocessor is the OO-AP, the microcoded floating-point
array processor designed on the OO-1 ([its design](https://github.com/jeffersonjhunt/ooap/blob/main/docs/design.md), in ooap): scalar commands used like
an FPU, vector jobs for FFT and matrix work, GW-BASIC's MBF formats; no second FPU design. **OO-2 (decided
2026-12-02, batch 3's 1, 15 and 21):** it takes the device protocol; its scalar registers stay registers, in its first
128 bytes; its jobs go through the command ring; its vector memory becomes handles; its range in the top megabyte is
dropped; its DMA channel under OODOS is 4. **OO-2 (decided 2026-12-02, batch 2's dispositions, as corrected):** BR0-BR2
are reserved for the bridged expansion bus, so the OO-AP is a card in a slot and uses none of them. **OO-2 (decided 2026-12-02,
batch 5's dispositions):** the rest of this section, the port's detail; the design document's OO-2 parts and the emulator
spec's host interface follow it.

**The card is ooap's** (moved 2026-12-06, ooap's AP2 and oo-2's APO1). The OO-AP has its own repository,
[ooap](https://github.com/jeffersonjhunt/ooap): its design ([`docs/design.md`](https://github.com/jeffersonjhunt/ooap/blob/main/docs/design.md)),
its spec for every build ([`docs/spec.md`](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md)),
and its host interface, contract (a) ([`contracts/host.md`](https://github.com/jeffersonjhunt/ooap/blob/main/contracts/host.md)):
every register, bit, command, format, job operation, error and feature bit below the device protocol. This section
keeps the machine's side: the module, its ID and class, its window, its interrupt and DMA, and the diagnostics
stage. The batch 5 records below stand as decided; the detail they decided is the card's, and is kept in ooap
([the plan, section 2](https://github.com/jeffersonjhunt/ooap/blob/9e98cfd72bc5147086273e5a346ba3d87c4e021b/docs/plan.md#2-what-ooap-owns-and-what-stays-elsewhere)).

What doesn't change: the datapath, the microcode and its sequencer, the number formats, the scalar commands, the job
operations and their arguments, and the game workloads. What changes is only how the host reaches the card.

### The card on the OO-2 ###

| | The OO-1's design | The OO-2's |
|---|---|---|
| Where | a slot, or the expansion bus (BR0-BR2) | **a slot**: module 5, its block at `OOAP` = `IO_BASE` + `$5000` (`$F85000`) |
| Identification | ID byte `$51` and "OAP" at `$7C-$7E` | ID byte **`$51`** at `+$7F`; DP_MAGIC, **DP_CLASS 4** (a coprocessor, `DP_CLASS_MATH`), DP_VENDOR `$4F4F`, **DP_DEVICE `$0051`** (`OOAP_DEVICE`); "OAP" dropped |
| Scalar commands | the registers at `$00-$0F` | **the same registers at the same offsets,** in the block's first 128 bytes, and a 32-byte text buffer for FTOA and ATOF |
| Vector jobs | 16-byte descriptors in a ring in vector memory, HEAD, TAIL, DONE_TAG, FAIL_TAG | **the JOB command** in the protocol's command ring; its REPLY is the job's end, with the command's tag and its status |
| Vector memory | 256 KB of slots, addressed by VADDR, VDATA and a memory range at `$E40000` | **1 MB of card memory named by handles** (DP_MEMSIZE 16, since ooap 0.4), allocated by MEM_ALLOC; no address range |
| Moving data | HOSTIN and HOSTOUT jobs, VDATA | **MEM_WRITE and MEM_READ,** through DP_DATA, by DMA (channel 4 under OODOS, WIDE) or the CPU |
| Microcode | UCODE, UADDR, MAPIDX and MAPDATA, loaded from `A:` | the resident microcode is **the protocol's firmware** (two images in the card's flash); an overlay is loaded by **the UCLOAD command** |
| Interrupt | ID 5, its STATUS's bit 4 | ID 5, IRQL bit 5 (`NB_IRQ_OOAP`): DP_ISR's events, and its own registers' through DP_ISR's OWN |

**Its window:** module 5's 4 KB block at `$F85000-$F85FFF`, as every module's (["Module decode"](#module-decode)):
the card's own registers at `+$00-$7F`, with the ID byte at `+$7F`, then the device protocol's registers from
`+$080` ([the protocol's registers](#the-protocols-registers)). No memory range of its own: its vector memory is
reached only by the protocol (DP_FEATURES's APERTURE clear).

### Its own registers ###

**OO-2 (decided 2026-12-02, batch 5's dispositions):** the scalar unit keeps its OO-1 registers and offsets, at `OOAP` + `$00-$7F`; the
job ring's, the port's and the control store's registers go (their offsets read `$FF`).

The registers, their bits and the scalar commands are contract (a)'s:
[`contracts/host.md`, "The card's own registers"](https://github.com/jeffersonjhunt/ooap/blob/main/contracts/host.md#the-cards-own-registers)
and ["Scalar commands"](https://github.com/jeffersonjhunt/ooap/blob/main/contracts/host.md#scalar-commands);
how the card behaves behind them is [the spec's section 4](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md#4-the-cards-own-registers).

### Jobs: the JOB command ###

**OO-2 (decided 2026-12-02, batch 5's dispositions):** one class command, **JOB** (`$20`), whose arguments are the OO-1's descriptor with
its slot indices made handles and offsets. The job operations keep their numbers (`$01-$82`), so the microcode's
mapping is unchanged; HOSTIN and HOSTOUT (`$F0`, `$F1`) go.

**Its class's numbers** (decided 2026-12-02, batch 5's dispositions): commands `$20` JOB and `$30` UCLOAD; errors `$40` OVF, `$41` UNF, `$42` DZ,
`$43` OPERR, `$44` BADJOB (an operation the card doesn't know, or bad arguments for it), `$45` NOUCODE (the operation's
routine isn't in the control store); feature bits in DP_FEATURES's byte 2: bit 0 JOBS (JOB works), bit 1 OVERLAYS
(UCLOAD works), bit 2 DOUBLE (reserved: full double precision, the design's open question).

JOB's fields, its REPLY, the job operations and the class's errors are contract (a)'s
([`contracts/host.md`, "The class's commands"](https://github.com/jeffersonjhunt/ooap/blob/main/contracts/host.md#the-classs-commands));
the order jobs run in, and what an error does, are [the spec's section 7](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md#7-jobs-and-overlays).

### Vector memory as handles ###

**1 MB of card memory,** DP_MEMSIZE 16 (since ooap 0.4; ooap's `contracts/host.md` at `ooap-0.7`), named by the protocol's handles (MEM_ALLOC, MEM_FREE, FREEALL) and moved by
MEM_WRITE and MEM_READ through DP_DATA ([data: transfers and DMA](#data-transfers-and-dma)): by DMA on the channel
OODOS gives the card (4, CARD `$15` with WIDE: a word a cycle, about 20 MB/s) or by the CPU. **No aperture:** the
OO-1's range at `$E40000-$E7FFFF` is dropped; the OO-2's top megabyte has no room kept for it, and handles make it
unneeded. The card's allocation unit (a slot, 8 bytes) and what lives in vector memory are the card's:
[the spec's section 7](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md#7-jobs-and-overlays).

### Microcode ###

**The resident microcode** and the card's own logic are **the protocol's firmware:** two images in the card's flash,
the `OOFW` header with DP_DEVICE `$0051`, updated by FW_BEGIN and FW_COMMIT, booted on trial with fallback
([firmware](#firmware)), so nothing loads it from a disk. **An overlay** is loaded by the class's UCLOAD command. The
firmware image's form is ooap's contract (b), and the microcode engine and overlays are
[the spec's sections 7-9](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md#8-the-microcode-engine).

### What else ###

- **Interrupts:** the card pulls /IRQ, ID 5, while DP_ISR AND DP_IEN isn't 0 (events, a transfer done) or its scalar
  unit interrupts with CONTROL's IEN (DP_ISR's OWN). Under the fixed priority, lowest ID first, it comes before
  every other card.
- **DMA:** by module ID, as every card's ([DMA](#dma)); OODOS gives it channel 4, with WIDE.
- **Wait states:** its registers, DP_DATA and the rings answer within the I/O wait state; the card pulls /WAIT only
  where its front end must (a ring's memory shared with the card's processor).
- **Apple IIe mode:** idle and out of sight, as every protocol card ([reset and Apple IIe mode](#reset-and-apple-iie-mode)).
- **The ROM:** the card list names it by `OOAP_ID_V1`, and the diagnostics test it in stage 11
  ([diag.md](diag.md)); the stage's class tests are ooap's plan's APO3.

**backplane.inc** names the module: `OOAP` (its block), `OOAP_ID` and `OOAP_ID_V1`, `OOAP_DEVICE`, and the
interrupt poll's `NB_IRQ_OOAP`. Every other `OOAP_` name (the registers, their bits, the scalar commands and formats,
JOB's and UCLOAD's fields, the job operations, the class's errors, feature bits and SELFTEST bits) is contract (a)'s.
For now they are hand-written in backplane.inc, with the same values as ooap's `ooap.inc` at `ooap-0.1` (compared
name by name, 2026-12-06). **At APO3** (the owner, 2026-12-06), when stage 11 first uses the card's registers,
backplane.inc includes ooap's generated `ooap.inc` instead, vendored in `backplane/bios/ooap/` with its MANIFEST at
the release `backplane/bios/ooap.pin` names, held by ooap's `tools/check_pin.py`
([the plan, section 4](https://github.com/jeffersonjhunt/ooap/blob/9e98cfd72bc5147086273e5a346ba3d87c4e021b/docs/plan.md#4-version-tracking-and-pins)).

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

**Dual-816 (2026-12-26):** the backplane's contacts and lines don't change. On the dual-816 card it carries I/O, the
aperture, the interrupt poll, DMA's grants and the external masters, and RAM and flash cycles only as MONSEL's copies
([the backplane on the dual-816 card](#the-backplane-on-the-dual-816-card)).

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
| PHI2 | out | the CPU's clock, 10.23 MHz in native mode, 4:3 high to low; on the dual-816 card, CPU 0's |
| OSC | out | 14.31818 MHz, in every mode |
| /IRQ, /NMI | in | interrupts, open drain ([Interrupts](#interrupts)) |
| /IACK | out | the interrupt poll; with /DMA, the DMA request poll (PS0-PS3 `0x8`) and the external grant (`0xE`) |
| /DMA, /DREQ, TC | out, in, out | DMA's grant and poll, the external grant, the cards' request, terminal count |
| RDY | in/out | stops the CPU: the DMA controller's; and the Console card's and the bus spy's request for the bus (or a halt), which the CPU card passes to the CPU at a cycle boundary. On the dual-816 card DMA never pulls it, and the FPGA stops both CPUs |
| BE | in/out | floats the CPU's address, data and RWB, so another master can drive: the DMA controller, or the Console card or the bus spy after its grant. On the dual-816 card DMA never pulls it |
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
| The external grant: the Console card or the bus spy may take the bus | high | low, low | high | `0xE` | nobody; the master that asked by RDY sees it |
| DMA: a fly-by grant | low (high for a flash source) | low, high | low for the top megabyte's RAM | the channel's module | the memory by address, and the named card's data register |
| DMA: memory to memory, each side | low (high for a flash read) | high, high | low for the top megabyte's RAM | `0x8` | the memory by address |
| The Console card, the bus spy | low (it drives it) | high, high | as it chooses | `0xE` | the memory by address; or, with /MEM high and PS0-PS3 from A12-A15, a card's registers |
| Apple IIe mode: its memory | low | high, high | high | `0xD` | the RAM card, A16-A23 from the switches (A20-A23 0) |
| Apple IIe mode: `$C000-$C0FF`, a slot's ROM | high | high, high | high | the answering card's | that card; `0xD` for the bridge's own switches |

The video card's Apple II snoop watches the memory writes to banks `$00` and `$01` with A20-A23 0 and /TOPRAM high,
and the display switches' I/O cycles, as on the OO-1.

**On the dual-816 card** (2026-12-26): the CPUs' RAM and flash cycles, and Apple IIe mode's memory cycles, are the CPU
card's own, and the backplane shows them only as [MONSEL's copies](#monsel-the-copies-on-the-backplane), which have the
shape of the rows above (Apple IIe mode's writes always, so the snoop works); DMA's takeover keeps its place in a take,
with RDY and BE left high; memory to memory makes no backplane cycle unless a side is the aperture; and a fly-by's or a
master's memory side below `TOPMB`, or with /TOPRAM low, is answered by the CPU card's RAM.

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
| `0x0` | **reserved: the IPI** (the owner's D6, 2026-12-26), on the dual-816 card's revision 6; no card takes it | the CPU card |
| `0x1`-`0x4` | free | |
| `0x5` | the OO-AP, ID byte `$51` (the kickoff's 17; batch 5's dispositions: [The OO-AP](#the-oo-ap)) | a slot |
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
| none | the RAM card, 16 MB, by address (the frozen kits'; on the dual-816 card the RAM is the CPU card's); the bus spy, a master with no registers | slots |

Ethernet (the kickoff's 18), when it comes, takes a free ID, one of `0x1`-`0x4`. Which cards share a board or which slot holds what is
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
  undone. **Dual-816 (2026-12-26):** the card needs none ([the dual-816 card](#the-dual-816-cpu-card)).
- **The bridged expansion bus** keeps its three reserved contacts, as on the OO-1, where it was possible, not
  designed, with the OO-AP its likely only device; the OO-2 makes the OO-AP a card (the kickoff's 17).
- **The Console card and the bus spy** stay bus masters: they ask by RDY, wait for the CPU card's external grant (a
  cycle with /DMA and /IACK low and PS0-PS3 `0xE`), then pull BE and drive single cycles
  ([taking the bus](#taking-the-bus-the-cpu-cards-grant)). No contact is added: RSV1 stays spare.
- **The counts:** 68 lines (BR0-BR2 among them, still reserved), 6 +5V, 23 GND and one spare (RSV1) fill the 98
  contacts; the ground rule (at most four lines between grounds) holds, since the draft already counted the spares as
  lines.

<a id="the-ram-card-33-v-sram"></a>

### The RAM card ###

**Superseded 2026-12-26** (the owner's D2): the RAM moves onto the CPU card, the same eight 1M × 16 parts at 8 ns
([the RAM on the dual-816 card](#the-ram-on-the-dual-816-card)); no RAM card is fitted with the dual-816 card. This
section stays as the RAM card the frozen kits `oo2/0.1` to `oo2/0.15` model, with their `ram` lines.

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

### The RAM on the dual-816 card ###

**Dual-816 (decided 2026-12-26, the owner's D1 and D2; the slots and their order are the design's, the lock the
design's as changed by oo-2 issue 60, 2026-12-27).** The
16 MB is on the CPU card: eight 1M × 16 SRAMs at 3.3 V and 8 ns on the FPGA's pins alone, with no cache, so both CPUs
and DMA use one copy. A CPU's RAM cycle takes no wait state.

**The slots.** The FPGA splits a CPU cycle (97.8 ns) into 14 **half-ticks** of 6.98 ns. A RAM slot is four half-ticks
([clock-8mhz.md](clock-8mhz.md#the-dual-816-card-ram-slots)).

| | Half-ticks | ooe-6502 master ticks (286.36 MHz) |
|---|---|---|
| One CPU cycle | 14 | 28 |
| CPU 1's cycle starts after CPU 0's by | 8 | **16** |
| Slot A, CPU 0's read | 7-10 | 14-21 |
| Slot D, usually DMA | 11-14 | 22-29 |
| Slot B, CPU 1's read | 15-18, which is 1-4 of the next cycle | 30-37 |

An 816 puts out write data too late for its own read slot, so writes go later:

| CPU 0 this cycle | CPU 1 last cycle | Slot A | Slot D |
|---|---|---|---|
| reads | didn't write | CPU 0's read | DMA |
| writes | didn't write | DMA | CPU 0's write |
| reads | wrote | CPU 0's read | CPU 1's write |
| writes | wrote | CPU 1's write | CPU 0's write |

Slot B is CPU 1's read, or DMA's if CPU 1 isn't reading RAM. DMA always gets one access per CPU cycle on average.

<a id="the-reference-model"></a>**The reference model.** *New in the design, as code; the rules are the design's.*
The emulator must give these results. The order matters: CPU 0 can read a byte **before** a write CPU 1 made in its
previous cycle has landed.

```
for each CPU 0 cycle n:
    dma_credit = min(dma_credit + 1, 2)

    a = CPU 0's cycle n
    if a is a RAM read and allowed:    do it
    if CPU 1 has a pending write:      do it, and clear it
    if a is a RAM write and allowed:   do it

    b = CPU 1's cycle n                       # starts 16 of ooe-6502's master ticks (286.36 MHz) after CPU 0's
    if b is a RAM read and allowed:    do it
    if b is a RAM write and allowed:   hold it as CPU 1's pending write   # its byte held until it lands (the lock)

    DMA: for each of the three slots left unused, spend a credit on one access, if it has one to make
```

<a id="the-lock"></a>**The lock: by the bytes the locked instruction touches** (oo-2 issue 60, the owner's decision 6 of
the oocs wiki's "OODOS threads and OOGS jobs", 2026-12-27; *replaces the design's first rule,* under which a CPU
inside a locked instruction held off every RAM write of the other CPU's). MLB low marks a locked cycle. A CPU's
**locked sequence** is the run of its cycles with MLB low: one read-modify-write instruction (`ASL`, `LSR`, `ROL`,
`ROR`, `INC`, `DEC`, `TSB`, `TRB` on memory), whose reads and writes are of one byte, or of two at 16 bits. It
**starts** at its first cycle with MLB low, VDA high and RWB high (its first data read), and **ends** at the first
cycle with MLB high, once that CPU's last write has reached RAM. While it runs, the CPU **holds** the bytes its first
read names, and the other CPU and DMA are held off **only from those bytes**. A cycle with VDA and VPA both low (an
internal cycle, the modify cycle among them) touches no RAM: it is never compared, never refused, and never starts
or ends a hold.

```
bytes(i, a):  # the bytes a sequence of CPU i's that starts at a (CPU i's own address) holds, as real addresses
    switch_i(a) and switch_i(a + 1), a + 1 in 24 bits; and switch_i($000000) too when a is $00FFFF
    # switch_i: the private page's switch for CPU i (CPU 0's is none)

held(cpu i):                    # by real addresses
    empty outside a locked sequence
    set to bytes(i, a) at the allowed cycle that starts i's sequence, at a
    emptied when the sequence ends: MLB high, and its last write in RAM

pending(cpu 1): the real address of CPU 1's pending write, from the cycle it is allowed until it lands
pending(cpu 0): always empty: CPU 0's writes land in their own cycle, in slot D, before CPU 1's read in slot B

allowed(cpu i, cycle c, real address r; c's own address a):     # the other CPU is j; c has VDA or VPA high
    if c starts a locked sequence, and a byte of bytes(i, a) is in held(j) or is pending(j):        no
    if c is a RAM write or a locked cycle, and r is in held(j):                                      no
    if c starts a locked sequence, and a byte of bytes(i, a) is in waiting(j):                       no  # waiter first
    otherwise yes

waiting(cpu j): while j repeats a cycle refused by one of the first two lines (never by the third): that cycle's
    bytes, bytes(j, b) for a sequence's start at b, else its real address alone; empty otherwise
```

- **The bytes held are named from the first read,** not from the instruction: the FPGA can't know the width or the
  addressing mode from the bus, so the first locked read at `a` holds `a` and the byte after it at once, which is a
  16-bit form's second byte at any alignment: across a page (`$12FF` and `$1300`) and across a bank (`$12FFFF` and
  `$130000`), as the 816 makes an absolute address's second byte. A direct-page word at `$00FFFF` wraps to `$000000`
  instead, so that byte is held as well. A byte form holds its neighbour too, one byte more than it needs: a
  write of the other CPU's to that neighbour waits a few cycles, and nothing is wrong. Every later cycle of the
  sequence is to a byte it already holds, so it is never refused: a sequence waits, if at all, only at its start.
- **Real addresses:** the compare is on the addresses the FPGA sends to the RAM, after [the private
  page's](#the-private-page) switch, so CPU 0's page P and CPU 1's page P + 1 are never confused. The pair is named
  from the CPU's own address and each byte switched apart, so a word of CPU 1's across page P's edge holds the bytes
  it really touches.
- **CPU 1's pending write holds its byte** from the cycle it is allowed until it lands (in CPU 0's next cycle). A
  sequence of CPU 0's can't start on it meanwhile, as its first read would come before the write and its own write
  would undo it. **This hole was in the design's first rule too,** which let CPU 0's sequence start in the same
  cycle; this rule closes it. Other cycles go on as the reference model orders them: a plain read of CPU 0's sees the
  old byte (the write hasn't landed), and a plain write of CPU 0's lands after CPU 1's, in slot D.
- **Refused** means as before: the CPU repeats the cycle with RDY low. A refused write never reaches RAM. A refused
  read **of RAM** is harmless: it changes nothing, so the FPGA may make it in its slot and discard it. A refused read
  of an I/O address is never put on the backplane, where a card's register may have a read side effect.
- **I/O:** a locked instruction on an I/O address (a card's register) holds its bytes as on RAM: the other CPU's
  locked cycles to them are refused, but its plain writes to the I/O region are not, as under the first rule; they
  go into [the backplane's queue](#the-backplanes-write-queue) in the order they were made. An I/O sequence's last
  write never reaches RAM, so its hold ends when that write enters the queue, which keeps the order.
- **Plain reads are never held,** of any byte. A 16-bit plain store isn't one access, and can still be seen torn by
  the other CPU, as before.
- **It rests on MLB,** as the first rule did: low from a 16-bit form's first read to its last write, which is
  assumed for ooe-6502's core and the datasheet to confirm ([open questions](#the-oo-2s)).
- **Both CPUs may hold bytes at once,** each its own: a sequence starts only when none of its bytes is held by the
  other, so two `held` sets never share a byte.
- **The waiter goes first:** a CPU refused for a byte (by a hold or a pending write) gets it at its release, before
  the CPU that held it can start another locked sequence on it. This is the design's fairness rule, kept for each
  byte: a CPU waits at most about 5 cycles for a byte both CPUs lock constantly, and not at all for bytes the other
  doesn't hold.
- **No CPU waits for ever.** A CPU inside a sequence never waits: every cycle after its start is to its own bytes. A
  CPU refused by a hold or a pending write waits on something that ends: the holder finishes its one instruction,
  and a pending write lands in the next cycle. A CPU refused by the third line (the waiter first) waits on a waiter,
  but such a refusal never makes it a waiter itself (`waiting` counts only the first two lines), so two CPUs can
  never refuse each other by it in turn: the first waiter's own wait is on a hold or a pending write, which ends, and
  then nothing refuses it. **Clearing RUN1** empties CPU 1's `held`, `pending` (after its write lands) and
  `waiting`, so a CPU held in reset holds off nothing.
- **DMA's writes to RAM wait only for a held byte,** either byte of a word write (**decided, the owner, 2026-12-27:**
  "narrowed DMA"; the design held off every DMA write while either CPU held the lock). Why it is safe: a correct
  program never touches memory a DMA transfer is using until its terminal count, and a locked instruction stays
  atomic against DMA anyway, since DMA can't write its bytes while it runs. DMA's reads never wait, as before. DMA
  has no waiter's priority: two CPUs locking one word back to back can hold off a DMA write to it for as long as
  they keep it up, which the first rule did for any word. DMA's credit rule is unchanged, so a copy takes one access
  per CPU cycle on average **except while a write waits for a held byte**: the credit is capped at 2, so cycles of
  waiting are lost. A copy beside a CPU's locked instructions on other bytes no longer waits at all.
- **Clearing RUN1** frees CPU 1's bytes, as it freed its lock ([CPU 1's stop](#cpu-1s-stop-and-the-locks)).
- **The Console card and the bus spy** still stop each CPU outside any locked sequence of its own: a stopped CPU
  starts no new one, so both stop within one instruction each.

**The cases:**

| The locked instruction (CPU 0) | CPU 1's cycle, during it | Result |
|---|---|---|
| `INC $1000`, 8 bits: holds `$1000` (and `$1001`) | a write to `$1000` | refused until `INC`'s write lands, then written: one order, `INC` first |
| the same | a write to `$1002`, or anywhere else | **allowed**, in its slot (the design held it off) |
| the same | a plain read of `$1000` | allowed: it sees the old byte or the new, never a mix (one byte) |
| the same | its own `DEC $1001`, 8 bits: a locked read of `$1001` | refused, as `$1001` is held; it waits a few cycles (the extra byte) |
| `INC $12FF`, 16 bits: holds `$12FF` and `$1300`, across the page | a write to `$1300` | refused: the word's second byte is held from the first read |
| the same | its own `INC $12FE`, 16 bits: its first read, at `$12FE` | refused, as its second byte `$12FF` is held; it starts at CPU 0's release and sees CPU 0's result: both increments land |
| `INC $5000`, 16 bits: holds `$5000` and `$5001` | its own `INC $5002`, 16 bits | **allowed:** adjacent words, no byte shared, both go at full speed |
| `INC $5000`, 16 bits | its own `INC $5000`, 16 bits (one shared counter) | the first locked read is refused until CPU 0's release; then CPU 1 holds the pair: no addition lost, as before |
| `INC $5000`, 8 bits | DMA's word write to `$5000`-`$5001` | the write waits (a byte of it is held), then lands: one order, `INC` first |
| CPU 1's `INC` at 16 bits at the last byte of page P - 1, with its private page at P (so its P is P + 1 in RAM) | CPU 0's write to P's first byte, and DMA's to P + 1's | CPU 0's goes ahead (a byte CPU 1 doesn't touch); DMA's waits (CPU 1's second byte, switched) |
| the same | DMA's word write to `$6000`-`$6001` | **allowed** (the design held it off) |
| `TSB` on a card's register in the I/O region | a locked cycle of CPU 1's to the same address | refused until CPU 0's write enters the backplane's queue |
| the same | a plain write of CPU 1's to the same register | **not refused** (as under the first rule): it enters the queue in the order made |
| `TSB $4000` (a mutex, 8 bits) as CPU 1's `STZ $4000` (its release) is pending | CPU 0's `TSB`'s first read in the next cycle | **refused** for a cycle (the pending write's byte), then reads 0, takes the mutex: the release is never lost. The first rule let the `TSB` read 1, the `STZ` land, and the `TSB` write 1 back: a mutex taken by nobody |

**What the bus and the other CPU see.** Nothing new reaches the backplane: MLB never leaves the CPU card, and RAM
cycles appear there only as MONSEL's copies, which copy the cycles that complete, as before. The other CPU sees only
fewer waits: a cycle that would have been refused under the design's rule and touches no held byte now completes in
its slot. Every result a program can see under the new rule, it could see under the old one with some writes moved
earlier: a write, or a locked instruction of the other CPU's, that no longer waits lands at its own time instead
of after the locked instruction, and since it touches none of that instruction's bytes, no read can tell. So the
results a program can see are the first rule's, less the pending write's hole that this rule closes, and only the
time differs; the reference model's order,
MEMMODEL's promise and the tests of the lock (two CPUs adding to one counter, DMA beside a locked `INC`) hold
unchanged.

**In the FPGA,** for each CPU, two 24-bit registers for its held bytes' real addresses (the first byte and the
second, each switched) with a valid bit, set at an allowed cycle that starts a sequence and cleared at its end, and
a wrap bit for the `$00FFFF` case's third byte (compared, not stored). The wrap bit is set from the CPU's own
address being `$00FFFF`, never from the stored real byte, which for CPU 1 can read `$00FFFF` from another own
address (`$00FEFF` with its private page at `$00FE`). One more register holds the address the CPU is waiting on,
as **its own address**, switched through the private page each time it is compared, so a wait on a word at page
P's edge names its second byte rightly. CPU 1's pending write's address is held already, for the write itself.
Each cycle of the other CPU's that is a RAM write or a locked cycle, and each DMA write to RAM, is compared with the
holder's bytes. *Estimated, not built:* it **adds** about 150 flip-flops and about 300-500 LUTs (24-bit compares,
an incrementer for each CPU's `a + 1`, and DMA's two bytes against both CPUs'), about 1% of the LFE5U-45F's about
44,000 LUTs. What the rest of the chipset has **in use** isn't known until its design is built (the FPGA's
Verilog is outside this spec).

**Timing** (*estimated, not built,* as the slots' are). The bank byte is latched at PHI2's rise (half-tick 6), so a
cycle's whole address is known from then:

- **A write** is refused before its slot. CPU 0's write is in slot D (half-ticks 11-14), 4 half-ticks (28 ns) after
  the address is whole; CPU 1's lands in the next cycle's slot A or D, later still. A 24-bit compare and the
  refusal's gate are about 3-4 ns in the LFE5U at its speed grade, inside both.
- **A locked read** is refused by RDY, which must be low a setup time before PHI2 falls at the cycle's end
  (half-tick 14): about 8 half-ticks (56 ns), less RDY's setup, after the address is whole. The read itself may go
  in its slot and be discarded.
- **A held byte's set** is updated where the design's lock bit was, so the order between CPU 0's cycle n and CPU 1's
  cycle n, 8 half-ticks later, is the reference model's, unchanged.
- **One CPU:** with CPU 1 out of reset no CPU cycle is ever refused, as before, and DMA's writes wait only for
  CPU 0's held bytes instead of for its whole locked instruction: no cost on one CPU, and a little less wait for DMA.

**What it gives** (E7's figures, the oocs wiki's "dual-816 E7 speed (ooe-6502 123)", measured on the emulator and
reported, never pinned): two CPUs each running a loop with one locked instruction every about 50 cycles on private
data reached 1.85-1.87 times one CPU under the design's rule, all of the loss the other CPU's writes refused (about 8%
of its cycles); with the rule by bytes they share nothing, so the estimate is the 2.00 times of the same loop with no
locked instruction. Multiply- and divide-heavy C (oocc's helpers, one locked shift every about 20 cycles) goes from an
estimated 1.5-1.6 times to 2.00 times, on the same basis.

**In the emulator:** ooe-6502 issue 123's `lock=address` option models a lock by address; its default for this card
follows this rule in a follow-up there, after its pull request 124 merges. Until then its default is the design's
first rule, which gives the same results a program can see (above), at the first rule's speed, but for the pending
write's hole, which ooe-6502 issue 125 closes with the rest.

**What follows, and can be relied on:**

- Each CPU's write lands before that CPU's next RAM access, so both see one order. No barriers are needed: MEMMODEL
  reads 1 ([revision 6](#revision-6-the-dual-816-cards-registers)).
- A CPU waits at most 5 cycles for a byte when both CPUs lock it constantly, and never for a byte the other
  doesn't hold.
- The credit makes DMA's rate exactly one access per CPU cycle, so a copy takes as long as it does today.

The design simulated the slots and the lock for 200 random runs of 5,000 cycles: two CPUs adding to one 16-bit counter
15,000 times each gave exactly 30,000; without the lock rule, half the additions were lost. That was under the
design's first rule; one shared counter is the case where the two rules agree (every cycle of the other CPU's that
matters is to the counter's bytes), so it holds under the rule by bytes. If the FPGA's work
changes the slot timing, the slots and the reference model may change; the registers, the lock's rules and the
ordering guarantee are what software depends on, and they should hold.

**MEMMODEL's promise covers the backplane too** (the owner, review round 1). Both CPUs' aperture and I/O writes go
through one queue in the order they were made, and every backplane read and DMA backplane cycle goes after what is
queued ([the queue](#the-backplanes-write-queue)). So what any CPU wrote to the aperture or to a card's registers is
seen by every later read, by either CPU, and by every later DMA transfer. No barrier is needed anywhere: not in
OODOS's lock macros, and not before a channel's GO.

### The backplane on the dual-816 card ###

**Dual-816 (decided 2026-12-26, the design's section 6, and the owner's review round 1).** The backplane carries I/O,
the aperture, the interrupt poll, DMA's grants and external masters. It follows CPU 0's clock and has one user at a
time. Its lines and the shapes of its cycles don't change, so a card sees no difference.

| Cycle | Cost |
|---|---|
| RAM, either CPU | no wait |
| The bridge's and the DMA controller's own registers | no wait; they never reach the backplane |
| CPU 0's I/O or aperture read | 2 cycles, as now, if the backplane is free and nothing is queued before it |
| CPU 1's I/O or aperture read | 4 cycles, likewise |
| An aperture or I/O write | no wait until the backplane's queue fills: posted (the owner, review round 1) |
| **Proposed (S1):** a ROM read (the flash, on the FPGA's local bus) | 2 cycles, one wait state, as now, for either CPU; the flash has one user at a time, and a CPU that finds DMA or the other CPU reading it waits |

A card's /WAIT stretches a backplane cycle as [above](#wait-states-and-the-read-budget); a posted write's /WAIT holds
the queue, not the CPU.

- **One order, the order things were asked** (the owner, review round 1): both CPUs' aperture and I/O writes join one
  queue as they are made, and every backplane read, either CPU's, and every DMA backplane cycle goes after what is
  queued when it asks ([below](#the-backplanes-write-queue)). **Proposed (S1, round 1):** MONSEL's copies take their
  place in the same order ([below](#monsel-the-copies-on-the-backplane)); the interrupt poll goes as
  [Interrupts](#interrupts-on-the-dual-816-card) has it; a cycle with nothing to do is an idle cycle, as now.
- **DMA keeps the design's rule** (the owner, review round 2): a take goes after what is queued when it asks, then a
  DMA burst runs up to its BURST limit, and then the CPUs get the backplane in turn; BURST limits how long a CPU
  waits for it, and a low BURST gives the interleave where it is wanted. A gap inside a take makes no new takeover
  or request poll, so a card sees what revision 4's BURST gap gives it.
- **The Console card and the bus spy** ask by RDY as now ([taking the bus](#taking-the-bus-the-cpu-cards-grant)). The
  FPGA stops both CPUs, outside any lock, then answers their memory cycles in place of the RAM card: below `TOPMB`,
  or with /TOPRAM low, from the CPU card's RAM; the aperture and a card's registers answer as now. **Proposed (S1,
  round 1):** the queue drains before the grant, so a master sees every write made before it took the bus.
- **RAM and flash cycles no longer show on the backplane.** MONSEL picks a CPU whose accesses are copied to the
  backplane, for the front panel's lights and the spy's trace, exactly ([below](#monsel-the-copies-on-the-backplane)).
- **Apple IIe mode** holds CPU 1 in reset, with DMA off. CPU 0's writes are copied to the backplane, so the video
  card's snoop works. **Proposed (S1, round 1):** nothing is queued in Apple IIe mode. Each of CPU 0's backplane
  cycles, its I/O and its writes' copies, goes in the CPU's own cycle, as on revision 5, so the mode stays cycle-exact
  for the Disk II's code.

#### The backplane's write queue ####

**Decided 2026-12-26 (the design, and the owner's review round 1, replacing a buffer for each CPU):** one queue for the
backplane, which both CPUs' aperture and I/O writes join in the order they were made; it joins two neighbouring bytes
into one word cycle; every backplane read and every DMA take goes after what is queued; I/O writes are posted through it
with no wait until it fills; and a CPU's I/O accesses hold off the backplane cards' interrupts until the poll after them
([interrupts](#interrupts-on-the-dual-816-card)); MONSEL's copies take entries too (review round 2). **The poll only
while /IRQ is low** (the owner, 2026-12-26, from E2's measurement): an I/O access is followed by the poll, one backplane
cycle with no wait state, only while /IRQ is low; with /IRQ high it is followed by nothing, so back-to-back I/O reads
cost 2 cycles each, as on revision 5. **Proposed (S1),
kept from the first round: four entries.**

- **Four entries,** first in, first out, never reordered. An entry is one write cycle, to the aperture or to a card's
  register, or a MONSEL copy ([below](#monsel-the-copies-on-the-backplane)), and remembers which CPU made it.
- **Between the CPUs** (proposed, round 1), the order is that of their write cycles. The two never start a cycle
  together (CPU 1's starts 8 half-ticks after CPU 0's), so the order is always defined.
- **Joining, the aperture's only** (proposed, round 1 for the aperture-only part): an even byte waits in its entry for
  its CPU's next cycle, and a write of the odd byte above it in that cycle joins it, as a 16-bit store's two bytes
  come; otherwise it goes as a byte. An I/O write always goes as the byte cycle a card's register sees now.
- **A write takes no wait** while the queue has room; with it full, the writing CPU waits for the oldest entry to go.
  An entry goes as the write cycle a card sees now: an aperture write one backplane cycle, an I/O write two (its
  built-in wait state), each stretched by the card's /WAIT as now.
- **Reads and DMA:** a backplane read, either CPU's, waits for the entries queued before it asked, and goes ahead of any
  queued later; so does a DMA take, which then runs to its BURST limit ([above](#the-backplane-on-the-dual-816-card)).
  So a card's register read sees every write made before it, by either CPU, and a read's side effect happens after them.
- **Why four:** the two CPUs together make about one entry a cycle at most, each at most one word in two cycles, which
  the free backplane drains as fast. Four entries cover the backplane held for a while: one of CPU 1's reads (4
  cycles), or a DMA burst up to BURST 2's four transfers. A deeper queue would lengthen what a read waits for, which
  with four is at most four entries: eight backplane cycles if all are I/O writes with /IRQ high, twelve with /IRQ low,
  each write's poll after it (the E2 review), and more only by a card's /WAIT.

#### MONSEL: the copies on the backplane ####

**Decided 2026-12-26 (the design):** RAM cycles no longer show on the backplane; MONSEL picks a CPU whose accesses are
copied to the backplane, for the front panel's lights and the spy's trace; in Apple IIe mode CPU 0's writes are copied,
so the video card's snoop works. **MONSEL is exact (the owner, review rounds 1 and 2):** when MONSEL names a CPU, that
CPU waits for each RAM or flash cycle's copy to reach the backplane, so the lights, the spy's trace and a RAM or ROM
breakpoint are exact, with nothing dropped and no lag. The copies take queue entries and the backplane's cycles in its
one order, so with MONSEL 1 or 2 the other CPU's I/O and DMA's backplane cycles slow too, not only the watched CPU;
MONSEL 0 runs both at full speed. **Proposed (S1, the first round): what a copy, and an idle MONSEL cycle, look like on
the lines.**

- **A copy has the shape of revision 5's CPU RAM cycle** ([the cycles](#the-cycles)): A0-A23 the access's real
  address (after the private page), /MEM low, /DMA, /IACK and /TOPRAM high, PS0-PS3 `0xD`, RWB as the access (low for
  a write), /WORD high, and SYNC and VPB as the access had them, in a cycle of the backplane's PHI2. **D0-D7 carry the
  byte read or written, driven by the CPU card,** and **/OE stays high,** so nothing on the backplane drives the data
  lines.
- **An idle cycle** with MONSEL 0, or with nothing to copy, is the plain idle cycle, as now: /MEM and /OE high, RWB a
  read, PS0-PS3 `0xF`.
- **What is copied:** every RAM cycle and every flash cycle of the CPU MONSEL names (the owner, review round 2: so
  the lights and a ROM-address breakpoint see the BIOS), reads and writes, opcode fetches and vector pulls included.
  Its I/O and aperture cycles are on the backplane anyway, as themselves. MONSEL 3 copies nothing.
- **A flash cycle's copy** has the shape of revision 5's flash cycle, which was an idle cycle with the address: A0-A23
  the flash's address in the CPU's map, /MEM, /OE, /DMA, /IACK and /TOPRAM high, PS0-PS3 `0xF`, and RWB, SYNC and
  VPB as the access had them. **Proposed (S1, round 2),** needed to write it: D0-D7 carry the byte, driven by the CPU
  card, as a RAM copy's do.
- **When** (proposed, round 1): a copy takes a queue entry (review round 2) and its place in the backplane's one order
  straight after its cycle, after whatever was queued before it, and the watched CPU's next cycle waits until the copy's
  backplane cycle has ended and the backplane's RDY has been sampled in it. What that costs the watched CPU and the
  backplane's other users is E4's and the bench's to measure and report.
- **Apple IIe mode** copies CPU 0's RAM writes whatever MONSEL says, in the write's own cycle (above), so they cost
  nothing; with MONSEL 1, its reads too. **MONSEL survives the /RESET pulse** that enters Apple IIe mode, and every
  Ctrl-Reset in it, as APPLE does (the E2 review): the mode can't reach the bridge's registers to set it again, so only
  a hard reset clears it. The pulse resets revision 6's other registers.
- **Why this shape:** the Console card's lights, latch and breakpoint, the bus spy's trace and the video card's Apple
  II snoop read it as they read revision 5's cycle, so no card changes. Nothing else on the dual-816 machine answers a
  /MEM-low cycle below `TOPMB`, so a copy selects nothing; a write's copy is taken only by the snoop, in its Apple II
  modes. /OE high keeps any stray memory card from driving against the CPU card.
- **What it means for the panel:** its lights, latch and breakpoint see every RAM and flash cycle of the CPU MONSEL
  names, in order, and that CPU hasn't gone on past a copied cycle when the panel sees it, so a breakpoint on a RAM or
  ROM address halts at that cycle, with LADDR, LDATA and LSTAT holding it. With MONSEL 0 the panel sees no RAM or
  flash cycles, and a breakpoint on one can't fire. A step is the chip's ([the Front Panel](#front-panel)).

### Wait states and the read budget ###

**OO-2 (decided 2026-12-02):** /WAIT, open drain, pulled up on the backplane, is how any card asks for wait states;
the north bridge turns it into RDY for the CPU and the DMA controller stretches its grant by it; RDY stays the DMA
controller's, and the Console card's and the bus spy's as a request the CPU card's arbiter passes on and grants
([taking the bus](#taking-the-bus-the-cpu-cards-grant)); 8 ns SRAM with no wait states, one wait state on every I/O cycle and on a ROM read
(the kickoff's 2, batch 1's 13). A write to the flash (ROMCTL's FLWE set) takes none: PHI2's high half, 55.9 ns, is longer
than the flash's write pulse. A card's /WAIT adds to a built-in wait state; it doesn't replace it. **OO-2 (decided 2026-12-03, the
emulator's M1, points 1-2).** **OO-2 (decided 2026-12-02, batch 2's dispositions):** the per-module wait registers dropped, the
aperture's read wait state, and /WAIT's timing below.

**The budget at 10.23 MHz,** a cycle 97.8 ns, PHI2 low 41.9 ns then high 55.9 ns, with the OO-1's assumed delays
(tADS 30 ns, the bank byte's latch 9 ns, the north bridge 10 ns, a transceiver 5 ns, a card's decode 5-10 ns):

| Cycle | Built in | More by /WAIT | Why |
|---|---|---|---|
| RAM | 0 | no | 8 ns SRAM: about 6 ns to spare ([clock-8mhz.md](clock-8mhz.md#the-read-budget-at-1023-mhz)) |
| I/O: every card's registers, the bridge's and DMA's own, the interrupt poll | **1** | yes | a CPLD's register read is about 6 ns short in one cycle; with one wait state about 92 ns to spare. Revision 6 (the E2 review): the bridge's and DMA's own and the poll none ([interrupts on the dual-816 card](#interrupts-on-the-dual-816-card)) |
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
  for 13b has it ("writes buffered, reads with wait states"); writes stay at none. **Decided 2026-12-02 (batch 4's
  dispositions, its 13):** the zero-wait read is not promised; the one wait state stays, and [Video](#the-aperture)
  says what a later card would need to win it back, measured on its RTL.
- **The CPU's RDY pin.** The W65C816S drives RDY low itself while it waits after WAI. The CPU card keeps the CPU's
  pin apart from the backplane's RDY (an open-drain buffer each way), so a WAI never reads as a master's halt and the
  CPU's pin is never driven against.

**On the dual-816 card** (2026-12-26) the costs are
[the backplane on the dual-816 card](#the-backplane-on-the-dual-816-card)'s: RAM with no wait for either CPU, the
bridge's and DMA's registers with none, posted writes with none until the queue fills, and a backplane read waiting
its turn in the backplane's one order ([the queue](#the-backplanes-write-queue)); /WAIT works as above on the
backplane's cycles.


## Front Panel ##

**OO-2 (decided 2026-12-02, the kickoff's 7 and batch 3's 1):** the Console card is carried, a register card: a
PDP-11-style front panel on its own card, module `0xE`, with a switch register and live lights, which works without
the bus spy. **OO-2 (decided 2026-12-02, batch 2's dispositions):** it is a bus master by RDY and BE, and may drive
/TOPRAM ([the cycles](#the-cycles)); on a dual-CPU card the CPU card's arbiter grants it the bus only outside a CPU's
lock (the kickoff's 19). **OO-2 (decided 2026-12-02, batch 5's dispositions):** the rest: 24 address switches and lights, the registers'
widths, and how the CPU card grants the bus. This supersedes the switch list in [console.md](console.md).

**Dual-816 (2026-12-26; the owner's review round 1):** the card doesn't change. The CPU card stops both CPUs for a halt,
outside any lock. The lights and the breakpoint see either CPU's I/O and aperture cycles as themselves, and every RAM
and flash cycle of the CPU MONSEL names as an [exact copy](#monsel-the-copies-on-the-backplane). **The chip does the
step:** a step ends on the stepped CPU's own opcode fetch (VDA and VPA at its pins), whatever MONSEL says. **Proposed
(S1, round 1):** the stepped CPU is the one MONSEL names, CPU 0 when MONSEL is 0, and the other stays stopped. The chip
shows the fetch it stops on as a copy with SYNC high, even with MONSEL 0, so the Console card, which releases RDY until
it sees SYNC, ends its step as now. An S BUS CYCLE step runs the stepped CPU for one cycle and shows that cycle the same
way.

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
- **EXAM and DEP, halted or running** (decided 2026-12-03, the emulator's M5, points 1-3). Halted, as on the PDP-11,
  they take no time. Running, the card asks for the bus by RDY and the CPU card's arbiter grants it
  ([taking the bus](#taking-the-bus-the-cpu-cards-grant)): four cycles, the grant, the take, the access and the idle
  cycle, the access taking the same built-in wait states as the CPU's (one on an I/O cycle and on an aperture read).
- **Live lights.** The CPLD latches the address, the data and the status on every bus cycle, so the lights glow with
  real bus activity and freeze when halted.
- **Wiring.** Shift-register chains, or LED drivers, keep the card to the panel down to one ribbon cable.
- **In Apple IIe mode** the registers are out of the CPU's sight, but the panel still works: halting, stepping, EXAM,
  DEP and the lights are hardware, so IIe software can be single-stepped.
- **The bus spy** can plug into a small SPI header on the card that shows the same registers, so it can halt, step
  and read the latched cycle even when the bus is hung, and mirror the panel over Wi-Fi ([the bus spy](#the-bus-spy)).

### Taking the bus: the CPU card's grant ###

**OO-2 (decided 2026-12-02, batch 5's dispositions, point 14).** On the OO-1 the Console card and the bus spy took
the bus themselves, by RDY and then BE. On the OO-2 two things make the CPU card the arbiter: a DMA take under way
must end before another master drives, and a dual-CPU card (the kickoff's 19) must never give the bus away inside a
CPU's lock (MLB), which never leaves the CPU card. The grant reuses the bus's own grant signalling, so no contact is
added:

- **The request:** the Console card or the bus spy pulls **RDY** low, as on the OO-1. The CPU card keeps the CPU's
  own RDY pin apart from the backplane's ([wait states](#wait-states-and-the-read-budget)), so it holds the request
  until the moment is right, and a CPU inside a lock finishes it first.
- **The grant:** the CPU card's arbiter, beside the DMA controller, stops the CPU at a cycle boundary when no DMA
  take is under way and (on a dual-CPU card, the dual-816 card's FPGA stopping both) no CPU holds MLB, then makes one **external grant** cycle: /MEM high,
  **/DMA and /IACK both low, PS0-PS3 `0xE`.** The master that asked sees it on lines every slot has, and pulls BE in
  the next cycle, driving as before (its first cycle PS0-PS3 `0xE`, /MEM and /OE high). From the grant until the
  backplane's RDY goes high again, the DMA controller starts no take and the arbiter makes no other grant.
- **Why it can't be mistaken:** /DMA with /IACK both low is otherwise only the DMA request poll, whose PS0-PS3 is
  always `0x8`; a card answers the request poll only with `0x8`, so in the external grant no card drives the data
  lines. A fly-by grant has /IACK high; an idle cycle and a BE handover have /DMA and /IACK high (their pull-ups);
  and the CPU card drives /DMA and /IACK at all times, a BE take included, so they are never left to float into it.
  The Console card's registers are chosen by PS0-PS3 `0xE` only with /DMA and /IACK high.
- **The release:** the master drives its idle cycle, lets BE go, then RDY; when the arbiter sees RDY high it lets
  DMA take the bus again and the CPU run.
- **Halting without the bus** (HALT, a step, a breakpoint's halt) is RDY alone, as on the OO-1: the arbiter passes it
  on at the same boundary and makes the grant, which a master that only halts ignores.
- **One external master at a time:** both ask by RDY and the grant names `0xE` for either, so the arbiter can't tell
  them apart. With a Console card fitted, the bus spy reaches the bus through the Console card's SPI header (its
  EXAM and DEP), and takes it itself only while it holds /RESET (its boot override, [Boot](#boot)), when the Console
  card has nothing to do.
- *Considered:* a new grant line, /XGNT, on the spare RSV1. It works as well, but the external grant cycle says the
  same with the lines the bus already has, and keeps the backplane's last spare contact free. Also considered,
  keeping the OO-1's way (no grant): a master pulling BE in the middle of a take, or of a dual-CPU card's lock,
  breaks it.

### Console registers ###

**OO-2 (decided 2026-12-02, batch 5's dispositions):** module `0xE`'s block, `CONSOLE` = `IO_BASE` + `$E000` (`$F8E000`); the OO-1's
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
[the boot shadow's register](#the-boot-shadows-register)), and it may drive /TOPRAM. **OO-2 (decided 2026-12-02, batch 5's
dispositions):** the rest of this section.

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
  AMODE, /IRQ, /NMI, RDY, BE and /WAIT (on the dual-816 card, RAM and flash cycles only as
  [MONSEL's copies](#monsel-the-copies-on-the-backplane)). At 10.23 MHz a cycle is 97.8 ns, faster than a microcontroller's own pins can
  sample, so a live trace needs a latch and a FIFO on the spy's card (a small CPLD or FPGA), or the trace is taken
  step by step through the Console card's halt. Which, is **proposed, for the spy's board design** ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02), point 15).
- **Over the Console card's SPI header,** it is the panel's remote: it reads the switches and the latched cycle, and
  presses the keys, with no bus cycle of its own ([Front Panel](#front-panel)).
- **Its cycles** are the Console card's kind: PS0-PS3 `0xE` in the cycle it takes the bus, everything inactive for one
  cycle before it gives it back, /WORD left to its pull-up (byte cycles only).
- **In Apple IIe mode** its trace sees the mode's cycles, A16-A23 as the bridge drives them; its override, by a hard
  reset, ends the mode.

## The diagnostics ##

**OO-2 (decided 2026-12-02, batch 1's 3 and batch 2's 11):** the diagnostics are in the ROM, in flash pages 6 and 7,
run from a ROM slot, as the OO-1's plan 2 put them all in its ROM (the owner, 2026-11-13). **OO-2 (decided 2026-12-02, batch 5's
dispositions):** the plan per card, rewritten for the OO-2 in [diag.md](diag.md): what each stage checks, from the CPU and
the flash out to every card, at the level of a plan, not code. The code is the ROM work's (roadmap C6).


## Emulator ##

**OO-2 (decided 2026-12-02, [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)'s 9 and its "What comes next"):** the OO-2 boots its own ROM in
[ooe-6502](https://github.com/jeffersonjhunt/ooe-6502) before any board is made, as a machine file of its own on the
emulator's 65C816 core (merged on ooe-6502's main), with new device models; **done when the OO-2 boots its own ROM in
the emulator** (the kickoff's step 4, roadmap C5 and C6). **OO-2 (decided 2026-12-02, batch 3's 22):** the emulator
implements the device protocol once, as a base the protocol cards' models share. **OO-2 (decided 2026-12-02, batch
1's 11):** the SNES clock lines stay comments in `oo-2.machine` until ooe-6502 has the domains. **OO-2 (decided 2026-12-02, batch 6's dispositions):**
everything else in this section, batch 6's twenty open points, all as recommended; ooe-6502 is its own repository, so what is
written here is the OO-2's ask of it, and each piece is built there under its own plan.

This replaces the OO-1's list of emulator steps, all of which were built for the OO-1 (oo-1 v1.0.1 keeps the list).

### What the emulator has now ###

What the OO-2 builds on, in ooe-6502's main as of 2026-12-02 (its README and `docs/testing.md`):

- **The master tick and its clock domains** (`components/timebase`): one master tick, 20 × OSC, and domains that are
  locked (a whole number of ticks a cycle), patterned (a long cycle every so many) or rational (a crystal of their
  own), with no drift. The OO-2's native clock is `clock cpu ticks=28`, proven by `machines/clock-proof`; the 4:3
  shape of PHI2 is below the emulator's resolution, which is whole cycles, so it stays the bench's
  ([the clock](#the-clock-1023-mhz)).
- **The bus** (`components/bus`): the `Decoder`, a pluggable `NorthBridge` that routes each CPU access, the
  scheduler that puts the CPU's cycles on the master tick and catches devices up, /WAIT as whole cycles, the DMA
  controller as a `BusMaster` with its takeover, poll and fly-by cycles, and word cycles.
- **Machines as config** (`components/machine`): a machine file of one line a chip, each device type a registration
  (`device_registry.h`) with its keyword, options, clocks and wiring, found by type with `find<T>()`; a kit's images
  resolve beside its file.
- **The W65C816S core** (`components/cpu65816`), native and emulation modes, every cycle classed by VDA and VPA, an
  internal cycle an `idle()` with no device selected, verified cycle by cycle against Harte's 65816 tests. Its known
  gaps are below.
- **The OO-1's devices,** most of which the OO-2 carries in kind: the north bridge revision 4 with its DS3231 and
  ATECC608B, the DMA controller revision 3, the flash, the video card revision 2, the sound card revision 3 (its
  front end `sound_card3` and its firmware `sound_fw`), the SD card, the USB card, the serial card with its VIA and
  the joystick ports, the Console card, Apple II mode's I/O and the Disk II.
- **The Session** (one running machine, a budget of cycles at a time: the web app's core), **the test API**
  (`ooe::test_api`, a `Rig`, version 0.1.0, reported, never checked) on the libraries' testhooks variant, and the
  OO-1 1.0 kit (`oo1/1.0/`: `backplane.machine`, the ROM, a MANIFEST of sums).

### `oo-2.machine` ###

**OO-2 (decided 2026-12-02, batch 6's dispositions),** in ooe-6502's machine-file syntax as it stands (`machine.h`: `<type>
<first>-<last> [space=S] [name=ID] [module=0-F] [wait=N] [drq] [irq] [options] [image]`), with the clock lines
[CPU and clocks](#the-machine-files-clock-lines) decided. A sketch: the comments say what each line is, and the
table after it says which words are new.

```
# The OO-2 (hw/design.md): a W65C816S at 10.23 MHz, its north bridge revision 5 with the 2 MB banked flash,
# 16 MB of RAM, the DMA controller revision 4, and the cards. Addresses in space=io are offsets into the
# I/O region at $F80000: module n's 4 KB block is n000-nFFF.

cpu          w65c816s
northbridge  oo2  rng_chip=locked              # ID $D5 at $F8D000; add `bootsel` to start from RAM

clock  master  hz=6300000000/22         # the emulator's master tick: 20 x OSC
clock  osc     ticks=20                 # 14.31818 MHz: the north bridge's timebase counts it
clock  cpu     ticks=28                 # native mode's PHI2: 10,227,272 Hz (7 OSC clocks in 5 cycles)
clock  apple   ticks=280  long=320/65   # Apple IIe mode: 64 cycles of 280 and the 65th of 320, 18,240 ticks
clock  disk2   ticks=140                # the Disk II's sequencer: OSC / 7
# clock  snes  ticks=13  long=14/3      # reserved: the SNES's 21.477 MHz master, 13, 13 and 14 ticks
# clock  spc   hz=24576000              # reserved: the SNES sound chip's own crystal

# The RAM card: eight 1M x 16 parts, 2 MB each. `topram`: the part answers /TOPRAM, so DMA reaches the top
# megabyte's RAM under the aperture, the I/O and the ROM.
ram    000000-1FFFFF  name=ram0
ram    200000-3FFFFF  name=ram1
ram    400000-5FFFFF  name=ram2
ram    600000-7FFFFF  name=ram3
ram    800000-9FFFFF  name=ram4
ram    A00000-BFFFFF  name=ram5
ram    C00000-DFFFFF  name=ram6
ram    E00000-FFFFFF  name=ram7  topram

# The CPU card's flash: 32 pages of 64 KB in a space of its own; the bridge shows page 0 at $FF0000 and
# ROMPG0-ROMPG2's pages at $FC0000-$FEFFFF, and DMA reads it by ASPACE's FLASH.
flash  000000-1FFFFF  space=rom  name=flash  bios.rom

dma       8000-807F  space=io  name=dma  irq  rev=4            # ID $84; ASPACE, DSPACE, /TOPRAM
dpvideo   9000-9FFF  space=io  name=video  irq  drq  fw=1.1    # ID $93: the device protocol, 8 MB; firmware 1.1, WIDE and BANK
aperture  F00000-F7FFFF  name=aperture  video=video            # 512 KB, one wait state on a read
dpsound   A000-AFFF  space=io  name=sound  irq  drq            # ID $A3: the device protocol, 8 MB
sd        7000-707F  space=io  name=sd  irq  drq  rev=2        # ID $72: DATAW and word grants
serial    6000-607F  space=io  name=serial  irq  drq  wait=0   # ID $61: COM1 (the terminal), COM2, the LPT
via6522   6040-604F  space=io  name=via  irq                   # the serial card's VIA, in its block
joyports  name=joysticks  via=via                              # on PA0-4 and PB0-4
usb       B000-B07F  space=io  name=usb  irq  rev=2  fw=1.2    # ID $B2: four gamepads; firmware 1.2, no Caps Lock in the card
disk2     C000-C07F  space=io  name=disk2                      # slot 6 in Apple IIe mode
console   E000-E07F  space=io  name=console  irq  rev=2        # ID $E2: 24-bit, TOPRAM, the grant
ooap      5000-5FFF  space=io  name=ooap  irq  drq  engine=hle  hz=25000000  # ID $51: fitted only with the emulator's OO-AP switch on
```

This is the frozen kits' file (`oo2/0.1` to `oo2/0.15`); the dual-816 card's words are
[below](#the-dual-816-card-in-the-emulator), and `machine/oo-2.machine` is in them from `oo2/0.16`.

A register card's line maps its first 128 bytes, the OO-1's block, so the rest of its 4 KB reads `$FF` as the
spec says ([module decode](#module-decode)); a protocol card's line maps the whole 4 KB. The north bridge maps its
own block, as now; the DMA controller has a line of its own, as now.

| Word | Today | The OO-2 needs |
|---|---|---|
| `cpu w65c816s` | a machine file may name it; the Session and the app refuse it | the 65816 run loop ([below](#the-65c816-cores-remaining-work)) |
| the `clock` lines | all five domains exist | nothing; `snes` and `spc` later ([below](#the-snes-lines-and-domains-reserved)) |
| `northbridge oo2` | `northbridge backplane` (revision 4) only | **a new device type** ([the north bridge](#the-device-models)) |
| `ram`, `name=` | as written | nothing |
| `topram` on a `ram` line | none | **a new option:** the mapping answers a DMA or bus-master cycle with /TOPRAM low, whatever is mapped over it |
| `space=io` | the OO-1's I/O hole: `000-7FF`, 128-byte blocks, module = offset ÷ `$80` | **a changed space:** with `northbridge oo2`, `0000-FFFF`, 4 KB blocks, module = offset ÷ `$1000`; the decoder takes the geometry from the bridge, and the OO-1 kit's file keeps today's |
| `flash`, `space=rom` | `space=flash` is a name for memory `$F00000-$FFFFFF` (ROM A then ROM B); a chip is 256 KB | **a new space:** `rom`, the CPU card's flash, 21-bit offsets, reached only through the bridge's pages and DMA's FLASH; the flash model's size from its line (two 1 MB halves, even and odd bytes) |
| `dma ... rev=4` | revision 3, ID `$83` | **a changed model** (an option, so the OO-1 kit keeps revision 3) |
| `dpvideo`, `dpsound` | `video` (revision 2) and `sound` (revision 3's byte FIFOs) | **new device types** on the protocol's base; the OO-1's `video` and `sound` stay for its kit. `dpvideo`'s `fw=1.1` is [the video firmware](#the-video-cards-firmware) with bitmap 256's WIDE and BANK surfaces (from `oo2/0.15`), and `fw=1.2` the pixel ports and SCOLS (from `oo2/0.18`); without `fw=`, firmware 1.0. `dpsound`'s `fw=1.1` is [the sound firmware](#the-sound-cards-firmware) with long samples (from `oo2/0.18`); without it, 1.0. *Proposed* (oo-2 issues 39 and 51): a `mem=32` on each, the card's memory in MB, since memory and firmware are separate things; without it 8 MB, the frozen kits' |
| `aperture ... video=` | 64 KB, forwarding to the card's four slots | **changed:** 512 KB flat, on `APBASE`'s run of card memory, a read one wait state |
| `sd`, `usb`, `console` with `rev=2`; `usb` with `fw=` | the OO-1's cards | **changed models,** chosen by `rev=` (the ID byte's low digit), so the OO-1 kit's lines keep theirs; `usb`'s `fw=1.0`, `fw=1.1` or `fw=1.2` the firmware (without it, the unversioned card of the kits before `oo2/0.11`; `fw=1.2` from `oo2/0.14`) |
| `serial ... wait=0` | holds one /WAIT unless `wait=` says otherwise | nothing new: the line says 0 (batch 5's 4: /WAIT only back to back, which the model leaves out) |
| `disk2`, `via6522`, `joyports` | as written | nothing but the addresses |
| `ooap ... engine=hle hz=` | ooe-6502's model of the OO-AP (APE1), `engine=hle` its high-level model, `hz=` the card's clock | **in the kit since `oo2/0.13`** (BIOS 0.13, ooap's plan APO2): the card is optional, so the emulator fits the line only when its OO-AP switch is on, off by default (the owner, 2026-12-06); with it off, module 5 is empty |

### The kit ###

**OO-2 (decided 2026-12-02, batch 6's dispositions):** as the OO-1's 1.0 kit is shaped (`oo1/1.0/`), a folder in ooe-6502 per OO-2
release, `oo2/<version>/`, committed built and frozen, held to a MANIFEST of sha256 sums by `tools/check_kit.py`:

| File | What | Built in |
|---|---|---|
| `oo-2.machine` | the machine file above, with its clock lines | oo-2's `machine/oo-2.machine`, at the release's tag |
| `bios.rom` | the whole 2 MB flash as a programmer writes it: page 0 the BIOS core, pages 1-3 the rest, 6-7 the diagnostics, 8 the splash's image, 9-10 the boot splash's sound (since 2026-12-03, [the splash's sound](#the-splashs-sound)); pages 4-5 (the Apple IIe images) and 11-31 erased | oo-2's `backplane/bios` (ca65), the ROM work |
| `bios.rom.lbl` | its labels (ld65 `-Ln`, 24-bit addresses) | the same build |
| `bios-even.rom`, `bios-odd.rom` | the 16-bit flash's two halves, for a programmer | the same build |
| the font's licence | the font inside `bios.rom` | oo-2's `backplane/bios/font/` |
| `MANIFEST` | each file's sum and where it was built (oo-2's tag and commit) | |

No card firmware is in the kit: the video and sound cards' firmware is the emulator's own C++ models, and the IIe
images are the user's, written into pages 4 and 5 by the emulator's options as the OO-1's ROM A's blocks 0-5 are.
The emulator stays compatible with every kit it has, the OO-1's included.

**Before the ROM exists,** ooe-6502 carries a proof machine of its own, as it does `machines/w65c816-proof`: a copy of
`oo-2.machine` with a small test ROM of ooe-6502's (`test/host/roms/`, committed built with its sums), so the device
models are built and tested before the OO-2's ROM is. The machine file's master copy is oo-2's, as the OO-1's was
oo-1's.

### The dual-816 card in the emulator ###

**Dual-816 (decided 2026-12-26: the owner's D4, Q2, Q3 and Q7, and the design's section 8).** ooe-6502 builds it under
its own issues, 110 (how to run two cores) to 115.

- **The frozen kits don't change.** `oo2/0.1` to `oo2/0.15` (and `oo1/1.0`) keep the north bridge's revision 5 (or
  the OO-1's), the DMA controller's revision 4 and a RAM card, and must run exactly as now. The new behaviour is chosen
  by the machine file.
- **The new kit** is `oo2/0.16`, with OODOS 2.16 (Q7). With CPU 1 off it is still the new card: its DMA runs alongside
  the CPU and it has revision 6's registers.
- **Revision 7** (oo-2 issue 74): kit `oo2/0.16` keeps revision 6, and revision 7's multiplier and divider
  ([revision 7](#revision-7-the-multiplier-and-divider)) comes with kit `oo2/0.17`. The unit has no switch (the
  owner, 2026-12-31: [revision 7](#revision-7-the-multiplier-and-divider)): a machine with `rev=7` always has it, and
  one without it is `rev=6`, kit `oo2/0.16` or earlier. Its machine file, oo-2's `machine/oo-2.machine` since BIOS
  0.17, names `northbridge oo2 rev=7` (ID `$D7`); the rest of it is `oo2/0.16`'s.
- **OODOS must run on both:** `NB_ID` tells it which bridge it has. Whether revision 5's support can later be dropped
  is the owner's decision.
- **The switch** (D4): the emulator can switch CPU 1 on and off. An empty socket and the switch off look the same to
  software. CPU 1 is **off by default** until OODOS's stress on two CPUs (its K3) is accepted, then on (Q3).
- **The interleave** (Q2): whole instructions first, so OODOS can start, then cycle by cycle, before the design is
  trusted on the emulator's word. With whole instructions, [the reference model's](#the-reference-model) order holds
  between instructions, not inside them.

**The machine file's words** (the design's proposal; **proposed (S1)** in its detail, for the owner to confirm; kit
`oo2/0.16`'s file, oo-2's `machine/oo-2.machine` since BIOS 0.16, is written in them, oo-2 issue 56):

```
cpu          w65c816s                                  # CPU 0
cpu          w65c816s  name=cpu1                       # CPU 1: fitted only with the emulator's CPU 1 switch on
northbridge  oo2  rev=6  rng_chip=locked               # ID $D6 at $F8D000: the dual-816 card's chipset
dma       8000-807F  space=io  name=dma  irq  rev=5    # ID $85: alongside the CPUs
```

| Word | What it says | Why |
|---|---|---|
| `northbridge oo2 rev=6` | revision 6, ID `$D6`: its registers at `$40-$4F`, the copies for each CPU, the slots and the lock, CPU 1's cycle 16 master ticks after CPU 0's, MONSEL, the private page, the backplane's queue and costs; without `rev=`, revision 5, so the frozen kits' files keep theirs | the option the other models already take for a revision (`dma rev=4`, `sd rev=2`) |
| `dma ... rev=5` | revision 5, ID `$85`: alongside the CPUs, by the credit and the lock, its backplane cycles in the backplane's one order, and the mirror as two word writes; `rev=4` stays | as above |
| a second `cpu w65c816s` line | CPU 1, named `cpu1` for the debugger: the second `cpu` line is CPU 1, allowed only behind `northbridge oo2 rev=6`, read and checked always, and fitted only with the switch on | one line a chip, as a machine file has it; the OO-AP's line already works so, in the kit and fitted by a switch; a frozen kit's file, with one `cpu` line, can never grow a CPU 1 |
| the `ram` lines | as they are: eight parts, the last `topram` | the CPU card's RAM is the same parts at the same addresses |

**CPU 1's clock** (the owner, review round 1): `rev=6` puts CPU 1's cycle 16 master ticks (ooe-6502's, at 286.36 MHz)
after CPU 0's, on `clock cpu`'s 28 ticks. CPU 1 has no clock line of its own.

### The 65C816 core's remaining work ###

**OO-2 (decided 2026-12-02, batch 6's dispositions),** in this order:

1. **The run loop in the Session and the emu app.** Both build a `Cpu6502` and refuse a `w65c816s` machine. The
   loop (the Console card's halt before each instruction, IRQ after each, /NMI and START, the console serviced about
   every 64 cycles) is the same for both cores, so it is written once over either; the Session's inspection (its
   registers, `peek()` through the CPU's map, the trace) learns the 65816's registers and 24-bit addresses. The Mac
   client and the web page run the OO-2 once the Session can ([out of scope](#out-of-scope)).
2. **ABORT as the chip does it.** The core models ABORT at an instruction boundary: the next instruction isn't run.
   The W65C816S finishes the instruction under way, cycles and all, leaves its registers as they were before it,
   and pushes that instruction's own address, so RTI runs it again; the instruction's other bus cycles still
   happen. (The system area's guard, which needed it, was **removed 2026-12-04** with EMUCTL: nothing on the OO-2
   pulls ABORTB now ([ABORT](#abort)), and the core keeps the chip's behaviour for a later use.) So the core samples the pin
   in every cycle, keeps the registers as they were at the instruction's start, and at its end puts them back and
   takes the vector. Tested against the datasheet's description with a test bus, since Harte's tests have no ABORT.
3. **The Debugger stepping a 65816:** its step, its register view and its disassembler (both already written,
   `disasm65816.h`), breakpoints at 24-bit addresses, and memory shown through the CPU's map or physical.
4. **The bank byte and the CPU's pins reaching the decoder.** The core already gives the decoder A16-A23 and makes an
   internal cycle an `idle()`. What the OO-2's flat map adds: bank 0 routed by the bridge as any bank, not through
   the OO-1's 16-bit `route()` (today `route_long()` sends bank 0 there); **the E pin** with every access, as VPB is
   given now; VDA and VPA with each access, so the bridge's built-in wait states fall only on the cycles that have
   them. (**Removed 2026-12-04:** EMUCTL's use of the E pin, and the bridge's ABORTB back to the core.)

The milestones below need item 1 and item 4's bank 0 and E pin first; items 2 and 3 come with interrupts
([the order of work](#the-order-of-work)).

### The device models ###

**OO-2 (decided 2026-12-02, batch 6's dispositions).** New: written for the OO-2. Change: the OO-1's model changed, the OO-1 kit's
behaviour kept by an option or a type of its own. Carry: as it is, at its new address.

| Model | | What | Needs first |
|---|---|---|---|
| **The decoder** (`decoder.h`) | change | the I/O space's geometry from the bridge (64 KB, 4 KB blocks), with Apple IIe mode's `$C000` page moved past it; the `rom` space; **built-in wait states** given by the bridge with each route, the CPU's and DMA's (one on an I/O cycle, a ROM read, an aperture read and a flash read by DMA; none on an aperture write or a DMA fly-by), where today /WAIT is the only source; /TOPRAM on a bus master's cycle; the interrupt poll over 16 IDs on D(ID) in one cycle; the external grant as a cycle of its own | the core's item 4 |
| **The north bridge** (`northbridge oo2`) | new | its register map at `$F8D000` ([its registers](#its-registers)); the decode ([module decode](#module-decode)); the boot shadow (bank 0's reads from flash page 0, BOOTCTL's SHADOW written only to 0); ROMPG0-ROMPG2 and ROMCTL's FLWE; MODE's APPLE with the ÷70/÷80 clock (the `apple` domain) and a /RESET pulse; Apple IIe mode's map in banks `$00-$05` and `$0E`, A16-A23 from the switches; **vectored IRQs** (the poll in the native IRQ fetch's first cycle, IVBASE + 4 × ID, entry 15 spurious) and IRQWHO; the timebase as revision 4's with TBSUB in native cycles (0-10,227), MIRCTL and TBDIV; `$40-$4F` reserved. Carried from revision 4's model: the DS3231, the ATECC608B and its engine, the RTC's registers, the timebase's arithmetic, Apple II mode's I/O (`apple_io`). Not carried: the windows, VEC, MAP, HOLE, the window shadow, WAIT0-WAIT3, TURBO | the decoder; the core's items 1 and 4 |
| **The flash** (`flash.h`) | change | its size from its line: two 1 MB halves, even and odd bytes, 16 bits wide; the command set's addresses for the larger part; pages of 64 KB in the `rom` space; the IIe images' options write pages 4 and 5, only when their bytes change; the Session keeps the whole flash across a power cycle, as a real part keeps it and as it keeps ROM A's blocks 0-5 (built 2026-12-04) | the decoder's `rom` space |
| **The RAM** | carry | `ram` lines; the `topram` option on the part under the top megabyte | the decoder's /TOPRAM |
| **DMA** (`dma_controller.h`, `rev=4`) | change | ID `$84`, its block at `$F88000`; ASPACE and DSPACE (`$n3`, `$nB`): the RAM bit pulls /TOPRAM in that side's top-megabyte cycles, FLASH makes ADDR a 21-bit offset into the flash, read with one wait state, a fly-by from it to a card included (the splash's image, the IIe images); starts no take from the external grant until RDY is released. Carried: the eight channels, the poll, fly-by, WIDE, BURST, AUTO, the mirror on channel 7 | the decoder; the flash |
| **The device protocol's base** | new | once, for every protocol card ([the device protocol](#the-device-protocol)): the ID byte and the protocol's registers at `+$080-$0BF`; the command ring and its doorbell (DP_CMDHEAD's high byte), the event ring and DP_EVTTAIL, the 16-bit registers' latches; one REPLY a command in order, room kept for it, QUIET and FENCE, LOST; one transfer open at a time through DP_DATA, by the CPU or a DMA grant (bytes, words with WIDE), its /DREQ; DP_ISR and DP_IEN and the card's line; handles chosen by the host and the allocator over the card's memory (DP_MEMSIZE); MEM_HOST and the aperture's surfaces; the common commands (`$00-$1F`) and errors (`$01-$3F`); two firmware slots, FW_BEGIN and FW_COMMIT, the on-trial boot and FELLBACK, the slots kept across a session's power cycle; RESET, FWRESTART and READY (within 250 ms), the front end answering through a restart. A class adds its commands (`$20-$EF`), events, errors (`$40-$7F`), features and its own 128 bytes. Built from `sound_card3`'s front end, which is most of it, with `sound_fw`'s record handling split into a portable part the classes share | the decoder |
| **Video** (`dpvideo`, `aperture`) | change | the OO-1's `VideoCard` drawing code (the compositor, the layers, the sprites, the text layers, the splash's renderer) carried on the base: 8 MB; its registers naming surfaces by handle, latched at vertical blank; the surface formats I1, I4, I8 and RGB444; the draw and rectangle commands (SURF_, RECT_, the `$4x` draws, VSYNC, APPLE_CHARS); a displayed handle's memory kept until no latched register reads it; the 512 KB flat aperture at `APBASE`'s run, a read one wait state, **no cache misses** until the card's RTL gives their pattern ([clock-8mhz.md's question 3](clock-8mhz.md#open-questions)); the Apple II snoop on banks `$00` and `$01` as now; (firmware 1.1, 2026-12-20 and 21, oo-2 issue 36, `fw=1.1`) bitmap 256's WIDE and BANK surfaces, DP_FEATURES's WIDE256 and BANK; (firmware 1.2, oo-2 issues 41 and 42, `fw=1.2`) the pixel ports and SCOLS, DP_FEATURES's byte 3 PORT and SCOLS; (oo-2 issue 39) 32 MB from kit `oo2/0.18`. Not carried: the slots, PADDR/PSTEP, MEMSIZE `$3F` | the base; DMA |
| **Sound** (`dpsound`) | change | revision 3 moved onto the base: `sound_card3`'s front end becomes the base with ID `$A3`; `sound_fw` keeps the parser, the store's allocator (by handle now), the voice manager, the players, the sequencers, the streams and their decoders, the tone generator and the digital path, and gains **MOD**'s player and mixer (MOD_PLAY, MOD_POSITION, MOD_ENDED); its numbers into the class's ranges, INFO and BOOTSOUND among them; the 6510, the SIDs and the ES5503 unchanged; `memsize=` goes (8 MB; 32 MB from kit `oo2/0.18`, oo-2 issue 51); (firmware 1.1, oo-2 issue 67, `fw=1.1`) a sample of any length played whole, DP_FEATURES's byte 3 LONG | the base |
| **The OO-AP** (`ooap`) | new | as [its emulator spec](expansion/ooap-emulator-spec.md) has it, on the base: the scalar registers, JOB, UCLOAD, vector memory as handles; its milestones are its own | the base; DMA |
| **SD** (`sd`, `rev=2`) | change | ID `$72`; DATAW at `$14-$15`; a WIDE grant moves a word through DATA; IDENTIFY's flag bit 2. Carried: the commands, the buffers, FAT mounting, the timing | DMA |
| **USB** (`usb`, `rev=2`, `fw=1.2`) | change | ID `$B2`; four gamepads (PAD0-PAD3, PADS, IEN's bit 4), the host's pads given to them in our own bit order; (firmware 1.1, 2026-12-05) the version registers at `$7C-$7E`, Caps Lock's light from the card's state, LOCKS reading and setting it, LEDS's bit 1 ignored; (firmware 1.2, 2026-12-20) no Caps Lock in the card: letters by Shift alone, the Caps Lock key a key, LEDS's bit 1 a light, LOCKS `$FF`. Without `fw=`, the unversioned card (the kits before `oo2/0.11`). Carried: the keyboard, the mouse, the game port and the speaker for Apple IIe mode | the decoder |
| **The Console card** (`console`, `rev=2`) | change | ID `$E2`; SWR, BPADDR, LADDR and PADDR at 24 bits; CTRL's TOPRAM; EXAM and DEP reaching I/O at `$F8xxxx`; **the external grant** before it drives ([taking the bus](#taking-the-bus-the-cpu-cards-grant)); AMODE hiding its registers in Apple IIe mode. EXAM and DEP stay timeless while halted, as now: the grant and the idle cycle go into the trace, not the time | the decoder's grant cycle |
| **The serial card, its VIA, the joystick ports** | carry | at `$F86000`; the line's `wait=0` | |
| **Apple IIe mode** | change | the bridge's map on a 65816 in emulation mode at the `apple` domain; the ROM's launcher copies the images from flash pages 4 and 5 by DMA; `$C019` counted by the bridge in the mode's cycles (`apple_io` counts it so already); the bank byte ignored; the controller and the protocol cards quiet | the bridge; DMA's FLASH; the core's item 1 |
| **The Disk II** (`disk2`) | carry | at `$F8C000`; 5 native cycles a step and 320 a byte fall out of the `disk2` and `cpu` domains | |
| **Ethernet** | later | with its card ([Ethernet](#ethernet)): the host's sockets natively, a WebSocket proxy in a browser | the base |

The bus spy has no model now, and needs none to boot: its override is the bridge's `bootsel` option.

### The order of work ###

**OO-2 (decided 2026-12-02, batch 6's dispositions).** The smallest milestone first, then each step adding what the ROM work needs next.
The ROM work (roadmap C6) runs beside it, on the kit's ROM.

1. **M1, the banner:** the CPU, the RAM, the bridge, the banked flash and the serial card. The core's run loop
   (item 1) and its bank 0 route (item 4); the decoder's I/O geometry, `rom` space and built-in wait states;
   `northbridge oo2` with its decode, the boot shadow, BOOTCTL, ROMPG0-ROMPG2, ROMCTL, MODE (native only), STATUS and
   ID; the 2 MB flash; the eight `ram` lines; the serial card at `$F86000`. **Done when** the proof machine's test ROM
   comes out of reset in emulation mode through the shadow, goes native, jumps long into `ROM_FIXED`, copies the
   vectors into bank 0, turns the shadow off, shows a slot's page, and prints its banner on COM1, which a Rig's
   `wait_for` sees.
2. **M2, interrupts and time:** vectored IRQs, IRQWHO and IVBASE; the timebase at 10.23 MHz, the RTC and the random
   source carried; real ABORT (item 2); the Debugger (item 3). A test ROM takes a tick's vectored IRQ. (**Removed
   2026-12-04:** EMUCTL with the E pin, and an ABORT from a guarded write.)
3. **M3, DMA and storage:** the controller's revision 4 with ASPACE, DSPACE and /TOPRAM; the SD card's word port. A
   test copies a flash page by DMA, fills and reads back the top megabyte's RAM, and reads a sector WIDE.
4. **M4, the protocol and the screen:** the base, then video on it (handles, surfaces, the aperture, the text layer,
   the draw commands, the splash's image from page 8). The Rig's `screen_text` reads the console's text surface.
5. **M5, input and the panel:** the USB card's revision 2, the Console card's revision 2 with the external grant.
6. **The kickoff's "done":** the kit's first ROM (`oo2/0.1`) boots in the Session: its banner on the screen and COM1,
   the cards found by their ID bytes and DP_MAGIC, the keyboard at its monitor, and the boot sector read from the SD
   card. Everything after is the OO-2's growth, not the boot:
7. **Sound** on the base with MOD (the splash's sound and BOOTSOUND come with it); **Apple IIe mode** on the 65816
   with the Disk II (the kickoff's early check already ran: [the early
   check](#the-cpu-in-emulation-mode-the-early-check)); **the fault hooks** the diagnostics' tests need
   ([below](#fault-injection-for-the-diagnostics)), when the ROM's diagnostics are written; **the OO-AP**, by its own
   milestones.

Each model brings its suites and its labels in ooe-6502's test map (`tools/test-map.txt`), as a new device does
there.

### The test API ###

**OO-2 (decided 2026-12-02, batch 6's dispositions).** The OO-2's ROM suites drive the emulator through
`ooe::test_api`, as OODOS's do. *(They live in ooe-6502, against the kit `oo2/<version>/`, and oo-2 keeps only
the ROM's build checks: the owner, 2026-12-03, C6's plan, decision 6.)* What the Rig needs, every piece **additive** (no call changes or goes; the version,
0.1.0 now, rises to 0.2.0, reported, never checked):

- **Loading:** `load_kit("oo2/0.1")` finds a kit's machine file by its MANIFEST (or the one `.machine` in the
  folder), so `oo-2.machine` loads as `backplane.machine` does; `load()` of a `w65c816s` machine works once the
  Session runs it.
- **The 65816's registers:** `regs816()` (C, X, Y, S, D, DBR, PBR, PC, P and E), with `regs()` kept for a 6502
  machine; `cpu()` saying which.
- **24-bit addresses:** labels of 24 bits from an ld65 `-Ln` file (`label_long()`), `break_at_long()` at a 24-bit
  address or a label, and `peek_cpu()` through the bridge's map as the CPU sees it now (the boot shadow, Apple IIe
  mode's banks), beside today's `peek_physical()`.
- **The RAM under the top megabyte:** `peek_physical()` and `write_physical()` with a /TOPRAM flag.
- **The flash:** a page read and written, as a programmer would (the IIe images into pages 4 and 5).
- **The protocol cards:** a card by module ID; a command record written and its doorbell rung; the events read; a
  handle's memory read and written with no bus cycle (a test's setup); a card's firmware slots and FELLBACK set.
- **The screen:** `screen_text()` from the OO-2's console text surface (the first text layer on, found by its
  handle).
- **Input:** a gamepad's state on the USB card (`pad(n, buttons)`), beside `type_usb()`.

### Fault injection for the diagnostics ###

**OO-2 (decided 2026-12-02, batch 6's dispositions):** what [diag.md](diag.md#what-is-left)'s item 7 asks. As on the OO-1, a fault is
either a hook inside a model, compiled only into the testhooks variant (`EMU_FAULT_HOOKS`), or an overlay mapped over
the machine's own devices after it is built (the OO-1's `fault_devices.h`). The overlays move into the test API
(additive), so the ROM suites reach them; each fault is one a real board could have, for a stage that should name
it ([the plan](diag.md#stages-and-order)):

| Stage | Fault | Kind |
|---|---|---|
| 1 | a flash page's byte wrong (its sum fails); a ROMPG bit stuck, so a slot shows the wrong page | overlay on the `rom` space; a bridge hook |
| 2 | BOOTCTL's SHADOW stuck at 1; a bad cell in bank 0's stack or system area | bridge hook; overlay |
| 3 | A16-A23 wrong on the RAM card alone (an overlay over its parts); a data line stuck on one RAM part | overlay; overlay |
| 4-6 | an address line stuck or shorted (24 bits, any size of block, not the OO-1's 16 KB); a part not answering (one `ram` line floated); a stuck bit for the march | overlay (the OO-1's FaultyMemory and FloatingMemory widened) |
| 7 | the interrupt poll: an ID's line stuck low, or IRQWHO wrong; the RTC's BUSY stuck; the timebase's faults (MSF never set, MSF not cleared by a 1, MSS not restarted), carried; the clock wrong (a machine file with another `clock cpu`) | bridge hooks; the machine file |
| 8 | a channel's register bit stuck; ASPACE's RAM bit ignored (/TOPRAM never pulled); a transfer that never reaches its count (channel 3's is seen first by stage 7's NB3, which borrows its terminal count; NB3's message is to name DMA as suspect, a later BIOS's); D8-D15 wrong on a word cycle only (only DMA makes word cycles: the CPU never does) | DMA hooks; overlay on word cycles |
| 9-11 | the protocol's: READY never set, FELLBACK set, DP_MAGIC or DP_CLASS wrong, IDENTIFY disagreeing, SELFTEST's parts failing (sound's `set_faults` moved to the base), a card memory cell bad (CHECKSUM fails), the card's line dead (sound's `set_irq_dead` moved to the base) | base hooks |
| 12-13 | an SD read error, DATAW's bytes swapped; COM2's loopback broken, the VIA's timer wrong (the OO-1's SerialFault); an ID byte read twice disagreeing (a floating bus, which needs the 65816's last fetched byte: the card is SKIPped as not fitted, since the ROM can't tell a floating card from an empty slot) | card hooks; overlays |

A card that isn't fitted (a stage's `SKIP`) needs no hook: its line is left out of the machine file.

**As built at R2b (decided by the owner on 2026-12-03, as recommended):** three faults the batch 6 table listed are
out of the ROM's reach, and the table above is corrected for them. **A DISPLAY bit stuck:** DISPLAY is write-only, so
no stage can read it back; stage 14's interactive tests ask whether the lights show `$A5` instead. **A bank-byte latch
bit stuck in the CPU card:** it moves every cycle's A16-A23, the ROM's and the I/O's too, so the machine is dead before
the first question prints: the bus spy's to find, not the diagnostics'. **Stage 4's reach:** its tags flip each line at
`$3000` only, so a line wrong inside one part is stage 5's to name; A16-A23 are stage 3's.

### The SNES lines and domains, reserved ###

**OO-2 (decided 2026-12-02, batch 1's 10 and 11): reserved only.** When a SNES mode is designed, ooe-6502 adds:

- **The domains** `snes` (patterned: 13, 13 and 14 ticks) and `spc` (rational: 24.576 MHz) to the loader's list, so
  the two comment lines in `oo-2.machine` become lines ([the SNES domain](#the-snes-domain-reserved)).
- **CPU cycles of more than one length in one domain:** the SNES CPU takes 6, 8 or 12 of its master's cycles an
  access, chosen by the address, so the scheduler would put each CPU cycle on the `snes` domain by the bridge's
  answer for that access. Today the CPU's domain has one cycle length (or one pattern), so this is new scheduler
  work, for the SNES mode's design.
- **The models:** the bridge's SNES map (MODE's bit 2), the video card's SNES mode, the SPC700 and its DSP as a core
  of the sound card's firmware on the `spc` domain ([the SNES sound](#the-snes-sound-reserved)), the 5A22's DMA, and
  controllers through the USB card's pads.

Nothing of it is built now.

### Out of scope ###

- **The web page and the Mac client** (the Swift client on ooe-6502's branch `feat/mac-client`, which loads machine
  files through a C API over the Session) run the OO-2 once the Session can. Their own changes (the OO-2's panels,
  the protocol cards' views) are their plans, not this spec's.
- **The bus spy's model,** the OO-AP's microcode engine, Ethernet and the SNES mode: each with its own design.
- **Cycle timing inside a cycle** (PHI2's 4:3 shape, /WAIT's sample point, the bank byte's setup): below the
  emulator's resolution; the bench checks them.


## Open Questions ##

**OO-2 (decided 2026-12-02, batch 6's dispositions):** the OO-1's questions are each answered by a batch, carried as the OO-2's,
or dropped as the OO-1's only; the OO-2's own follow, the few things the six batches left open, each with its owner.

### The OO-1's questions ###

| The OO-1's | Now |
|---|---|
| 1. **Bus masters and I/O** (a master driving physical addresses couldn't reach a card's registers) | **Answered by batch 2:** I/O has physical addresses, so the Console card and the bus spy make I/O cycles at `$F8xxxx` ([module decode](#module-decode), [the Console card's EXAM](#front-panel)) |
| 2a. **The sound card's later steps:** the spec's 6510 map, fuller C64 support for RSIDs | **Carried** as the OO-2's 2 below |
| 2b. A load from an open file through OODOS's own buffer | **Carried,** OODOS 2.x's: its driver's, on the protocol's handles (OO-2's 3 below) |
| 2c. WIDE on the sound card's DATA port, which nothing set | **Answered by batch 4:** DP_DATA takes words, and sound's DP_FEATURES has WIDE set ([Sound](#sound)) |
| 2d. A `fwslots=` machine option so the firmware's slots outlast a power cycle | **Answered by batch 6:** the protocol's base keeps every card's firmware slots across a session's power cycle, as the flash keeps its pages ([the device models](#the-device-models)) |

### The OO-2's ###

1. **The ROM's layout in detail** (the ROM work, roadmap C6): the pages' content past batch 2's starting point
   ([the ROM's page registers](#the-roms-page-registers)), the jump table, the diagnostics' entry and the sums' table,
   the breakpoint test's address ([diag.md's What is left](diag.md#what-is-left)).
2. **The sound firmware's later steps:** the spec's 6510 map and fuller C64 support for RSIDs, each a firmware step
   with its own corpus baseline (none scheduled).
3. **OODOS 2.x's, its phase E1:** its interface policy;
   `DIAG` and SYSINFO; the sound card's load from an open file.
4. **The bench's checks,** before a board is trusted: the bank byte's setup in PHI2's 41.9 ns low phase (batch 1's
   12); the read budget's assumed delays (batch 1's 13); the divider at 71.59 MHz in the bridge's part, and which part
   (an FPGA likelier); /WAIT's sample point and the level rule (batch 2's 14); the serial card's strobe timing (batch
   5's 4); the Si5351A's NVM holding PLL B with output 2 off, and its I²C address against the ATECC608B's
   ([clock-8mhz.md's 1 and 7](clock-8mhz.md#open-questions)); how polling SEC meets the bridge's own I²C reads. **The
   dual-816 card's** (2026-12-26): the FPGA's timing, CPU 0's write path's about 3 ns to spare being estimated, not
   built ([clock-8mhz.md's 11](clock-8mhz.md#open-questions)); and that MLB covers every read and write byte of a
   16-bit read-modify-write, assumed, for ooe-6502's core and the W65C816S's datasheet to confirm. For [the lock by
   bytes](#the-lock) (oo-2 issue 60), the same two sources are to confirm that no cycle with MLB low and VDA or VPA
   high falls outside the bytes the first read names (the indexed modes' cycles at an uncarried address, the modify
   cycle), and whether emulation mode writes the unmodified byte back in the modify cycle, as the 6502 does (a write
   to a byte the sequence holds, so the rule is unchanged if it does).
5. **The video card's RTL:** the aperture's miss pattern, and whether a zero-wait read can be won back (clock-8mhz.md's
   3, batch 4's 13); the emulator models no misses until then.
6. **Designs reserved, each its own:** the SNES mode (its way back, batch 2's 20; its domains above); the dual-CPU
   card (designed 2026-12-26: [the dual-816 CPU card](#the-dual-816-cpu-card)); Ethernet's ID, channel and DP_DEVICE (batch 5's 23); the bus spy's live
   trace (batch 5's 15); the OO-AP's own open decisions (ooap's: [its spec's
   section 13](https://github.com/jeffersonjhunt/ooap/blob/main/docs/spec.md#13-decisions) and
   [its plan's questions](https://github.com/jeffersonjhunt/ooap/blob/9e98cfd72bc5147086273e5a346ba3d87c4e021b/docs/plan.md#9-questions-for-the-owner)).
7. **A SATA SSD, if the SD card's durability proves an issue** (the owner, 2026-12-03: future work, not scheduled).
   It would be a storage card of its own, a register card with DMA as [the SD card](#the-sd-card) is, beside or in
   place of it. OOFS needs no change for it: its durability promise assumes only torn writes and reordering since the
   last barrier, the cautious floor for an SD card and an SSD alike. What a barrier costs differs by drive (an SSD with
   power-loss protection keeps its cache safe, one without doesn't), so OOFS's deferred descriptors (its spec's point
   53) are decided on the real drive, not on Linux's `fsync`.
8. **The configurable text layer's choices** (oo-2 issue 16): answered by the owner on 2026-12-16, as recommended
   ([the text layer's cells](#the-text-layers-cells)): the largest cell 16x32 and the smallest 4x4, four byte
   registers at `+$A-$D`, an out-of-range shape showing nothing, a fixed font stride, and DRAWTEXT's width.
9. **Screen modes** (oo-2 issue 17, decided by the owner on 2026-12-17: [screen modes](#screen-modes)): the card
   lists its own modes, of any number, each with its size, timing and what it can show; positions and sizes are 16
   bits; this card lists 640×480, the default, and 800×600. The details (the registers, latching, the layers in a
   mode, the sprite wrap, the scrolls, the splash and the feature bit) were the coordinator's, settled in the spec.
10. **The dual-816 card's S1 proposals** (oo-2 issue 55, 2026-12-26), for the owner to confirm: the backplane queue's
    depth ([four entries](#the-backplanes-write-queue)), MONSEL's copies and the idle cycle on the lines
    ([the copies](#monsel-the-copies-on-the-backplane)), the machine file's words
    ([the emulator](#the-dual-816-card-in-the-emulator)), the private page's register
    ([the private page](#the-private-page)), and each other point marked **proposed (S1)**, **proposed (S1, round
    1)** or **proposed (S1, round 2)**, the details review rounds 1 and 2 left to E2, E3, E4, R1 and K1. *Settled
    since:* [the lock by bytes](#the-lock) (oo-2 issue 60, the owner's decision 6), with DMA's writes narrowed to
    the held bytes too (the owner, 2026-12-27: "narrowed DMA").
