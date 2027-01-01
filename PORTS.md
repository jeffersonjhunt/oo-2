# What could carry over from the OO-1

**Candidates, of which the kickoff's choice was ported on 2026-12-02 (each marked "Ported 2026-12-02").** The kickoff has decided (2026-12-02, [its record](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)); where it differs from a note below (Apple II mode and the Disk II are kept, for one), the kickoff stands. The owner chooses what the OO-2 takes in an OO-2 kickoff. A chosen file
is ported with its history (`git filter-repo` from its repository) and is the OO-2's from then on: a port, never a
dependency. Paths are as of each repository's `v1.0`.

Each line has one of three notes:
- **as-is:** carry it over, and change it only where the OO-2 differs;
- **redesign:** carry it as the starting point for a new design;
- **OO-1 only:** listed so the choice is explicit; recommended to stay behind.

## What the OO-1's records already say about the OO-2

- oo-1's [roadmap](https://github.com/jeffersonjhunt/oo-1/blob/v1.0/hw/roadmap.md), phase 8 ("the long horizon"),
  lists the 65C816 and 16 MB (with the 10.23 MHz option), the native file system, the OOUI bitmap backend, the
  card-side blitter, and the GPU for OO-2/OO-3; the OO-AP's last step is "the OO-2 port"; vectored IRQs (the north
  bridge revision 4's stage 4) wait for the 65816.
- [hw/design.md, "Future: a 65C816 and 16 MB"](https://github.com/jeffersonjhunt/oo-1/blob/v1.0/hw/design.md#future-a-65c816-and-16-mb)
  is a note, not a decision (the owner, 2026-11-14): the bank byte latched on the CPU card, the wider bus (decided:
  24 address lines on the new connector, which the OO-1's bus already has), a region set aside for ROM and I/O,
  wider window registers. The new bus's WIN0H-WIN3H already give A20-A23.
- [hw/clock-8mhz.md, "Later: 10.23 MHz and the 65816"](https://github.com/jeffersonjhunt/oo-1/blob/v1.0/hw/clock-8mhz.md#later-1023-mhz-and-the-65816):
  the Si5351's settings for 10.2273 MHz with Apple II timing kept, and what a 65816 asks of the bus.
- [roadmap-inventory.md, H17](https://github.com/jeffersonjhunt/oo-1/blob/v1.0/hw/roadmap-inventory.md): OODOS 1.0
  doesn't widen (decided 2026-11-29): its records already carry 3-byte addresses, a 65C816 gets new calls in the
  reserve (86-97), and a 65C816 OODOS is a build of its own that may refuse `OF_NOT816`.
- oodos's [hw/future/fs.md](https://github.com/jeffersonjhunt/oodos/blob/v1.0/hw/future/fs.md#the-cpus): the GUI
  and the native file system's driver require a 65C816 (the owner, 2026-11-21).
- oo-1's [hw/future/gpu-lvgl.md](https://github.com/jeffersonjhunt/oo-1/blob/v1.0/hw/future/gpu-lvgl.md): an LVGL
  GPU on the video card, parked for OO-2 or OO-3.

## From oo-1: the bus and the backplane

- `hw/design.md`, "Backplane Signals" and "The new bus" (memory by address, DMA by module ID, one backplane,
  24-bit addresses, /WAIT): **as-is**, the bus was designed with the 65C816 in mind. **Ported 2026-12-02.**
- `hw/design.md`, "One backplane: the slots and the reserved pins", and the pin map work (B6): **redesign**, if
  the OO-2 changes slots or the connector. **Ported 2026-12-02.**
- `hw/design.md`, "Wait states and the read budget": **redesign**, recomputed for the OO-2's clock. **Ported 2026-12-02.**
- `hw/design.md`, "The 62-pin bus, the first design's": **OO-1 only**, a superseded record. **Ported 2026-12-02,** with the whole of `hw/design.md`.
- `hw/modules.md` (the chain of cards) and the module IDs (`hw/design.md`, "Module decode"): **as-is**, IDs are
  per card, not per memory size. **Ported 2026-12-02.**
- `hw/design.md`, "Interrupts" (the /IACK poll, IRQL/IRQH): **redesign**, with the vectored IRQs left for the 65816. **Ported 2026-12-02.**

## From oo-1: the CPU card and the north bridge

- `hw/design.md`, "CPU and clocks": **redesign**, for a W65C816S. **Ported 2026-12-02.**
- `hw/clock-8mhz.md` (the Si5351, the 4:3 shape, the early write strobe, 3.3 V SRAM): **redesign**, from its
  10.23 MHz section. **Ported 2026-12-02.**
- `hw/design.md`, "Memory" (1 MB in 16 banks, four 16 KB windows): **redesign**, for 16 MB and 24-bit addressing. **Ported 2026-12-02.**
- `hw/design.md`, "The north bridge, revision 3" and "revision 4" (the timebase and tick hook, the common hole,
  the window shadow, the ATECC608B random number chip): **redesign**; the timebase, RNG and common hole are
  candidates to keep in kind, the shadow exists for the 6502's windows. **Ported 2026-12-02.**
- `hw/design.md`, "Real-time clock" (the DS3231 behind the bridge's I2C): **as-is**. **Ported 2026-12-02.**
- `hw/design.md`, "Boot" (ROM shadowed into RAM; the bus spy's override): **redesign**. **Ported 2026-12-02.**
- `hw/design.md`, "DMA" and "The DMA controller, revision 3" (eight channels, a CARD byte a channel, 24-bit
  addresses, WIDE), "16-bit transfers": **as-is**, already 24-bit. **Ported 2026-12-02.**
- `hw/design.md`, "Apple II Mode" and the Disk II card: **OO-1 only**, unless the owner wants the OO-2 to keep a
  IIe mode. **Ported 2026-12-02,** with the whole of `hw/design.md` (the kickoff keeps both).

## From oo-1: the cards

- **Video,** `hw/video-rev2.md` (2 MB private memory, the 64 KB aperture, layers), `hw/video640.md`,
  `hw/sprites640.md`: **as-is** for the register model, **redesign** for the aperture if the CPU reaches card memory
  directly. **Ported 2026-12-02;** the three files were removed the same day, when the spec's batches 4 and 5
  rewrote the card in [hw/design.md, "Video"](hw/design.md#video).
- **Video hardware,** `hw/video-card-hw.md` (the FPGA, SDRAM, the DAC, the Si5351A) and `hw/video/` (KiCad, the
  pin maps, the FPGA constraints, the generators): **as-is**, a card that has not been built yet. **Ported 2026-12-02.**
- **Sound,** `hw/design.md`, "Sound card revision 3" (a device: an RP2350 with firmware, DMA and commands, the
  6510, SIDs and ES5503): **as-is**. **Ported 2026-12-02.**
- `hw/sound-rev2.md`: **OO-1 only**, a replaced revision's emulator record.
- **Serial,** `hw/design.md`, "Input and Ports" (the TL16C552A, the parallel port, "The VIA and the joystick
  ports", "The serial card's stream select"): **as-is**. **Ported 2026-12-02.**
- **SD storage,** `hw/design.md`, "Storage" and "Mass storage registers" (an RP2350, module 7, DMA): **as-is**. **Ported 2026-12-02.**
- **USB,** `hw/design.md`, "Input and Ports" (an RP2350 with TinyUSB, the game port with a 558, the speaker):
  **as-is**; the speaker and 558 serve Apple II mode. **Ported 2026-12-02.**
- **Console,** `hw/console.md` and `hw/design.md`, "Front Panel" and "Console registers": **as-is**. **Ported 2026-12-02.**
- **The OO-AP,** `hw/expansion/ooap-design.md` and `ooap-emulator-spec.md`: **as-is**, its roadmap ends with the
  OO-2 port. **Ported 2026-12-02.**
- **The GPU,** `hw/future/gpu-lvgl.md`: **redesign**, parked for this machine. **Ported 2026-12-02;** since 2026-12-13 a backlog issue on the OOCS board.
- **The bus spy (ESP32)** in `hw/design.md` and `hw/modules.md`: **as-is**. **Ported 2026-12-02.**

## From oo-1: the ROM, the register map and the machine file

- `backplane/bios/backplane.inc`: **redesign**, the starting register map; OODOS 2.x takes the OO-2's from here. **Ported 2026-12-02.**
- `backplane/bios/` structure: the jump table at `$C800`, the flash blocks' layout, `bios.cfg`: **redesign**, the
  6502-mode entries and a 65C816's native vectors to decide. **Redesigned 2026-12-03 (C6's R0 and R1):**
  [hw/bios.md](hw/bios.md), fresh 65816 code.
- The BIOS's boot, SD, video and input code (`bios.s`, `sd.s`, `video.s`, `input.s`): **redesign**, ported per
  card.
- `wozmon.s`, `apple.s`, `flash.s`: **OO-1 only** unless the owner wants them (the monitor could be **as-is**).
  The OO-2's monitor is its own (`monitor.s`, 2026-12-03): the OO-1 monitor's commands at 24 bits, no code taken.
  The OO-2's flash update is its own too (`flash.s`, R2a, 2026-12-03): the OO-1's safety rules in kind (checks
  before any erase, read back after), no code taken.
- `backplane/bios/romsum.py` and `romsplit.py`: **as-is**. **`romsplit.py` ported 2026-12-03.**
- `backplane/bios/font/` (the VGA 8x16 font, CC BY-SA 4.0) and `splash/` (the splash generators): **as-is**.
  **`font/` ported 2026-12-03,** with its licence. **`splash/` ported 2026-12-03 (R2a):** `splashgen.py`,
  `stamp.py`, `render.py`, the logo and `splash.bin`, the image unchanged; the sound's generators stay behind (the
  sound card's firmware's).
- `backplane/bios/demo/` and `demo.s`: **OO-1 only**, the video demo.
- The diagnostics (`diag*.s`, `diag*.inc`, `hw/diag.md`) and `backplane/oohw/`: **redesign**, per card, from the
  same plan. **`hw/diag.md` ported 2026-12-02;** the sources stay behind for the ROM work. The OO-2's own
  diagnostics are `backplane/bios/diag6.s`, `diag7.s` and `diag.inc` (BIOS 0.3, 2026-12-03).
- `machine/backplane.machine`: **redesign**, as a new `oo-2.machine` for ooe-6502, with its clock as config.
  **Done 2026-12-03:** [`machine/oo-2.machine`](machine/oo-2.machine), in the kit `oo2/0.1`.
- `tools/clock_literals.py`: **as-is**, the rule that the clock is one constant.
- `docs/` (the OO-1 Technical Reference and its check against `backplane.inc`): **redesign**, the same book and
  check for the OO-2.

## From oodos: what OODOS 2.x would take

OODOS 2.x develops on oodos's main, so these move by being developed there, not by a port to this repository.
Listed so the kickoff decides what the OO-2 needs of them.

- `hw/oodos.md`, "Goals", "Disk format", "Drives", the BDOS, the CCP, the RSXs: **as-is**, the CP/M 3 interface
  and cpmtools interoperability.
- `hw/oodos.md`, "Rules for programs: the 65C816", and `oodos/tools/rules.py`: **as-is**, why 1.x programs run on a
  65C816. *(Moot since 2026-12-04, the owner: the OO-2 runs no OO-1 software; [the kickoff's 12](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md#how-the-work-goes).)*
- `hw/oodos.md`, "Memory", the BIOS and banking: **redesign**, for 16 MB and 24-bit addresses (6-bit block numbers
  and the 1 MB checks are what don't fit).
- `hw/oodos.md`, the transfer framework (OODOS 0.22) and the serial receive buffer: **as-is**.
- `hw/oodos.md`, "Apple II disks": **OO-1 only**, unless the Disk II stays.
- `hw/oodos.md`, GW-BASIC (translated from Microsoft's source): **as-is**, a program.
- `hw/oolib.md` (the three layers, the services by area): **as-is** for the interface, **redesign** for its
  drivers.
- `hw/ooui.md`: **redesign**; its bitmap backend and the GUI (65C816 only) are the OO-2's.
- `hw/future/fs.md`, the native file system: **as-is**, designed for the 65C816.
- `hw/roadmap-memory.md`: **OO-1 only**, the 64 KB squeeze.
