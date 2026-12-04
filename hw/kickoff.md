# The OO-2 kickoff

**Decided by the owner, 2026-12-02** ("as recommended", after the discussion recorded here). This is the OO-2's
first record: what the machine is, what it takes from the OO-1, and what is left room for. Where
[PORTS.md](../PORTS.md) says otherwise, this file stands. The details (the register map, the memory map's addresses,
the device protocol's records) belong to the OO-2's design spec, written next; this file fixes the decisions it
starts from.

## The machine

1. **The CPU is a W65C816S, in native mode.** The OO-1's records already lean this way: its bus has 24 address
   lines, OODOS 1.0's records carry 3-byte addresses, and the GUI and the native file system need a 65C816. The
   emulator gains a 65C816 core, the largest single piece of new emulator work.
2. **The clock is 10.23 MHz** (10,227,272 Hz), from the Si5351 settings the OO-1 recorded
   (oo-1's `hw/clock-8mhz.md`, "Later: 10.23 MHz and the 65816"). It asks for 8 ns SRAM on the RAM card, a 5 ns
   decode and one I/O wait state. In the emulator it is the machine file's `clock cpu ticks=28`, already proven
   (ooe-6502's `machines/clock-proof`).
3. **16 MB of RAM is the standard,** and what the OO-2 is built and tested with. Less can be supported; nothing is
   designed around less.
4. **Apple IIe mode stays,** as the Apple IIgs did it: the 65C816 in emulation mode at 1.02 MHz, with 64 KB (128 KB
   with auxiliary memory) mapped as the IIe's and its `$C000` I/O page, the Disk II card, and the video card's
   Apple II modes. The emulator already has the Apple clock domain, the Disk II and the IIe's ROM path. To check
   early, not a blocker: whether the few places where the 65C816's emulation-mode timing differs from a 65C02 matter
   to the Disk II's cycle-counted code.
5. **The bus carries over as it is:** 24 address lines, memory by address, DMA by module ID, one backplane, /WAIT.
   The wait-state budget is recomputed for 10.23 MHz.
6. **Interrupts are vectored,** the north bridge revision 4's stage that waited for a 65816.
7. **The cards carry over:** video (revision 2's register model), sound (revision 3), serial, SD, USB, the console,
   the bus spy and the OO-AP. The USB card keeps the game port and speaker, for Apple IIe mode (decision 4). The
   LVGL GPU stays parked; it is not in the first OO-2.
8. **The north bridge is redesigned for the 65C816.** It keeps the timebase, the random number chip, the DS3231
   real-time clock and the common hole in kind; the window shadow goes, since it existed for the 6502's windows.

## The memory map

14. **16 MB of RAM, with the top 1 MB (`$F00000-$FFFFFF`) set aside** for ROM, I/O and apertures. The RAM under
    that megabyte is reached by DMA only, so the CPU has 15 MB of RAM directly. The 65C816 takes its vectors from
    bank 0, so they come from ROM shadowed into RAM at boot, as the OO-1 already does.

## The video and sound cards

The OO-1 reaches its two big cards in opposite ways. The video card is memory the CPU draws into: a 64 KB aperture
in four 16 KB slots, and a DMA-fed data port. The sound card is a device the CPU commands: data goes in by DMA,
commands play it, events come back, and nothing of the card's memory is visible. The kickoff keeps what each model
is good at and shares the rest.

13a. **One device protocol** for the video and sound cards, and later Ethernet and the OO-AP: identification, a
    memory size register, a command area, an event queue, DMA into and out of card memory, and two firmware images
    in the card's flash. The video card's draw commands (fill, blit, text, copy, read-back) join its register model.
    OODOS 2.x then has one driver shape for every smart card.

13b. **The video card keeps an aperture,** flat (no slots) with one base register, **512 KB**, in the top megabyte.
    It is a contract on surfaces, not on the card's layout: a program asks the card for a surface (a frame buffer,
    the console's text layer) and is given its address in the aperture; it writes only inside surfaces it was
    given, and hands a surface to the card before the card draws in it. The rest of the card's memory stays
    private, so a later engine (a blitter, a GPU, a compositor for the GUI) can change how it is laid out. 512 KB
    holds a 640x480 screen at 8 bits a pixel (300 KB) and the text layer; anything larger is drawn by commands.

13c. **The sound card stays commands and DMA only,** with no aperture: its store sits behind a microcontroller's
    QSPI, with more latency than the bus can wait for, nothing in sound needs the CPU's random access, and "a caller
    never knows what is inside it" is worth keeping.

13d. **Both cards have 8 MB** of card memory, with no smaller versions.

Why the aperture is kept (13b), and what it costs, for the record:

| | With an aperture | Without one |
|---|---|---|
| Small updates (a character, a cursor, one sprite) | one store | a command or a DMA each |
| Reading back | one load | a DMA out and an event |
| Debugging | the monitor sees video memory | it asks the card |
| The card's insides | frozen where programs write; free elsewhere (the surface contract) | free |
| Bus timing | the card answers at 10.23 MHz while scan-out reads the same memory: writes buffered, reads with wait states | none |
| Address space | 512 KB of the top megabyte | none |

Neither compatibility mode needs the aperture: Apple IIe video lives in main RAM and the card watches it, and a
SNES's video memory is reached through ports and DMA, which is the data port's model.

## How the work goes

9. **Emulator first.** The OO-2 boots its own ROM in ooe-6502 before any board is made. Real boards are a later
   track.
10. **The documents are ported, then the spec is written.** One branch here ports the chosen `hw/` documents and
    `backplane.inc` from oo-1 with their history (`git filter-repo`), each marked as the OO-2's starting point. Then
    the OO-2's design spec and register map, reviewed by the owner section by section.
11. **The ROM is a new native BIOS,** ported card by card from the OO-1's, with a new jump table and the 65C816's
    native vectors. A small machine-code monitor carries over.
12. **OODOS 2.x runs OODOS 1.x's `.COM` programs** in the 65C816's emulation mode, in a 64 KB bank: what 1.x's
    "rules for programs: the 65C816" were written for. (OODOS 2.x's own interface policy is oodos's decision, its
    phase E1.)

    **Reversed by the owner, 2026-12-04:** the OO-2 doesn't run OO-1 software. In the owner's words: "there really
    isnt any software for the oo-1 besides the ooamp. all the tooling gw-basic, etc... and ooamp can be ported to be
    native on the oo-2 without all the baggage." The emulation-mode controls built for it (the north bridge's
    EMUCTL) are removed from the spec, the ROM (BIOS 0.6) and the emulator. Apple IIe mode (4) stays: it is a
    separate compatibility.

## Room left for later

None of these is in the first OO-2 except MOD playback (16), which is. Each says what the design leaves room for now.

15. **SNES support: running SNES cartridges, or at least ROM images.** The SNES's CPU, the 5A22, is a 65816, so the
    OO-2 runs its code natively. What it needs besides: the picture chip (tile layers, sprites, Mode 7) as a mode of
    the video card's FPGA; the sound chips (the SPC700 with its 64 KB and its DSP) as a core in the sound card's
    firmware, as the 6510 and SIDs are now; the 5A22's DMA; the cartridges' memory maps; controllers through USB.
    Cartridges with extra chips (SuperFX, SA-1, DSP-1) are left out. The timing fits the master tick: the SNES's
    21.477 MHz master clock is a patterned domain (13, 13 and 14 ticks), its CPU's speeds 80, 106⅔ (patterned) and
    160 ticks, and the SPC700's own crystal a rational domain. No ROM image is ever shipped; the chips are modelled
    from public hardware documents, in our own code; the images are the user's. **Now:** a SNES mode is reserved in
    the video card's mode registers, the sound card's command set and the memory map. Real cartridges are a later
    card.
16. **Amiga MOD playback** goes in the sound card's first OO-2 firmware: four channels of 8-bit samples, played from
    the 8 MB store by the wavetable chip (the ES5503) or the firmware's mixer, by a command like playing a `.sid`.
    Later tracker formats take the same path.
17. **The math coprocessor is the OO-AP,** the microcoded floating-point array processor already designed for the
    OO-1 and OO-2 (oo-1's `hw/expansion/ooap-design.md`): scalar commands used like an FPU, vector jobs for FFT and
    matrix work, GW-BASIC's MBF formats. No second FPU design.
18. **Ethernet with IPv4** is a card with its own network stack, so the 65C816 never runs TCP: an RP2350 with a
    W5500-class chip, or the RP2350 running lwIP. OODOS reaches it through socket-like commands under the device
    protocol (13a). On top: Telnet and FTP (client and server), an NFS client mounted as an OODOS drive (OODOS 2.x's
    drive layer), and DHCP with BOOTP, with TFTP for booting from the network in the ROM's plan. In the emulator,
    native builds use the host's sockets; a browser can't open raw sockets, so the web page needs a WebSocket proxy.
    It comes after the OO-2 boots.
19. **Far-future references:**
    - **A GUI with OpenSTEP's look and feel,** on OOUI's bitmap back end: its look and behaviour, with our own
      artwork, no copied images or fonts.
    - **Two 65816s (SMP).** The W65C816S's memory-lock pin, held through read-modify-write instructions, lets a bus
      arbiter keep the bus for one CPU's lock. The two CPUs are on one CPU card: a dual-CPU card replaces the single
      one. **Now:** the backplane needs nothing for them, because the arbitration between the two, the lock and the
      per-CPU interrupts are the CPU card's; the north bridge reserves its `$40-$4F` for the per-CPU interrupt
      routing, mailboxes and locks. The emulator's scheduler already allows a second CPU domain. (Corrected
      2026-12-02, the owner: one card, not two.)

## What comes next

1. Port the documents (decision 10), in one branch here.
2. Write the OO-2's design spec and register map from them and from this file, section by section with the owner.
3. In ooe-6502: the 65C816 core, then `oo-2.machine` and the new device models (roadmap phase C5).
4. The OO-2's ROM BIOS (C6). **Done when** the OO-2 boots its own ROM in the emulator.
