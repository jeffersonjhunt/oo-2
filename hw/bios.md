# The OO-2's ROM BIOS

**Roadmap C6, stages R0 and R1 (the plan approved by the owner, 2026-12-03, "as recommended"), R2a (the owner,
2026-12-03: "start R2"), R2b (the owner, 2026-12-03: "start R2b"), BIOS 0.4 (the owner, 2026-12-03: "start BIOS
0.4") and BIOS 0.5, Apple IIe mode's stage A2 (the owner, 2026-12-03: "start A2").** This is the design note for the BIOS in [`backplane/bios/`](../backplane/bios/): its
layout, its PROVISIONAL jump table, its boot, its monitor, the boot splash and the flash update. The machine is
[design.md](design.md)'s: this note says only what the BIOS does with it. R1 ended at the kickoff's "done"
([design.md, "The order of work"](design.md#the-order-of-work), item 6). R2a adds [the boot splash](#the-boot-splash)
and [the flash update](#the-flash-update), as BIOS 0.2 and the kit `oo2/0.2`. R2b adds [the diagnostics](#the-diagnostics)
in pages 6-7, as BIOS 0.3 and the kit `oo2/0.3`; [diag.md](diag.md#as-built-r2b-bios-03) is their record. BIOS 0.4
adds the sound card: [the splash's sound](#the-splashs-sound) in pages 9-10, [the bell, BEEP and STOP](#the-sound-card),
and the diagnostics' stage 10 ([diag.md](diag.md#as-built-bios-04-stage-10)), as the kit `oo2/0.4`. BIOS 0.5 adds
[Apple IIe mode's launcher](#apple-iie-mode), with the Disk II in the machine file, as the kit `oo2/0.5`. BIOS 0.6
removes the north bridge's EMUCTL (the OO-2 runs no OO-1 software, the owner, 2026-12-04): the boot no longer writes
it, and the diagnostics' NB4 is retired; the kit is `oo2/0.6`.

The owner's decisions for R0 and R1 (2026-12-03):

1. Fresh 65816 code, following the OO-1's structure; nothing copied from another ROM.
2. ca65 assembly.
3. A small jump table in page 0, **PROVISIONAL** ([below](#the-jump-table)).
4. The monitor: the OO-1 monitor's commands at 24-bit addresses (examine, deposit, dump, run by JML or JSL); a `B`
   command that reads the SD card's LBA 0 and shows it; no OS boot in R1.
5. The OO-1's VGA 8×16 font, copied with its licence and README into [`font/`](../backplane/bios/font/README.md).
6. The kit's tests live in ooe-6502 (`test/host/test_oo2_kit.cpp`) through the test API; oo-2 has the build's checks.
7. The first kit is `oo2/0.1`; the banner says "OO-2 BIOS 0.1".
8. No splash in R1.

R2a's (the owner's brief, 2026-12-03):

9. The splash as design.md's ["Boot splash"](design.md#boot-splash) says, between `video_init` and the banner, its
   image built by the OO-1's `splashgen.py`, ported into [`splash/`](../backplane/bios/splash/README.md) with its
   assets and their licences. No sound: the sound card's model isn't there yet.
10. The flash update runs from bank 0's RAM, FLWE set only while it writes. Its source is RAM (BIOS 0.2 has no file
    reader): a monitor command, `W`. It asks before erasing, asks twice for the BIOS's own pages, and keeps page 0's
    top 2 KB the system area's image.
11. The jump table gets entries only if R2a needs them: it needs none.
12. The kit is `oo2/0.2`; the banner says "OO-2 BIOS 0.2". `oo2/0.1` stays as it is.

R2b's (the owner's brief, 2026-12-03):

13. The diagnostics as [diag.md](diag.md) plans them, stages 0-15 in pages 6 and 7, entered by switch 19 at a reset,
    the monitor's `T`, and a hand-off for OODOS 2.x (`BIOS_DIAG`); their tests in ooe-6502 (`test_oo2_diag`), a stage
    for each fault the emulator injects.
14. Stage 1's sums in a table in page 7, made by the build over the pages' programmed contents.
15. Each wait and limit from `HZ`; the breakpoint test's address chosen and kept by the owner
    ([diag.md](diag.md#the-breakpoints-address-open-point)).
16. The kit is `oo2/0.3`; the banner says "OO-2 BIOS 0.3". `oo2/0.1` and `oo2/0.2` stay as they are.

BIOS 0.4's (the owner's brief, 2026-12-03):

17. The splash's sound as design.md's ["The splash's sound"](design.md#the-splashs-sound) says: the object made by the
    OO-1's `mkbootsound.py`, ported into [`bootsound/`](../backplane/bios/bootsound/README.md) with its sources as
    data, in flash pages 9-10, loaded by BOOT_LOAD and DMA, and BOOTSOUND at the vertical blank where the splash's
    frame 0 begins. No card, or a card not READY, means a silent splash and the boot carries on. Break stops it.
18. BEL rings the card's BELL; the jump table gets BEEP and STOP, PROVISIONAL, after `BIOS_DIAG`. With no card BEL
    does nothing and BEEP returns carry set.
19. The diagnostics' stage 10: the protocol's common checks, SELFTEST's four parts, a short stream's rate against the
    timebase (its tolerance from `HZ`), the tones in stage 14, and `SKIP` when the card isn't fitted.
20. The machine file gets its `dpsound` line. The kit is `oo2/0.4`; the banner says "OO-2 BIOS 0.4". `oo2/0.1` to
    `oo2/0.3` stay as they are.

BIOS 0.5's (the owner's brief for stage A2, 2026-12-03; A1, the emulator's side, was ooe-6502's):

21. The launcher as design.md's ["Entering it"](design.md#entering-it) says: the image in page 4 checked (never Apple's
    bytes in our source), and absent said so with the monitor kept; the copies by DMA; APPLE_CHARS from page 5 once
    the video card is READY (left out, with a message, with no card); the DMA controller's master enable off; MODE's
    APPLE.
22. How it is started: what the spec gives (the ROM's entry for OODOS 2.x), and a monitor command and a key or switch
    at a reset, recommended and marked proposed where the spec doesn't decide them.
23. The machine file's `disk2` line. The kit is `oo2/0.5`; the banner says "OO-2 BIOS 0.5". `oo2/0.1` to `oo2/0.4`
    stay as they are.

BIOS 0.6's (the owner, 2026-12-04, reversing the kickoff's 12: the OO-2 runs no OO-1 software):

24. EMUCTL goes from the spec, `backplane.inc` (`NB_EMUCTL`, `NB_EMU_IOVIEW`, `NB_EMU_SYSRO`, `NB_EMU_ABORT`), the
    boot and the diagnostics (stage 0's and the end's writes, NB4 and its bank-0 kernel). NB4's number is left unused
    ([diag.md](diag.md#the-north-bridge-and-the-clock)).
25. The kit is `oo2/0.6`; the banner says "OO-2 BIOS 0.6". `oo2/0.1` to `oo2/0.5` stay as they are.

## The build

`make -C backplane/bios` builds, from `core.s`, `monitor.s`, `flash.s`, `cards.s`, `sd.s`, `splash.s`, `bootsound.s`,
`diag6.s` and `diag7.s` with `bios.cfg`:

- **`bios.rom`**: the whole 2 MB flash, its 32 pages of 64 KB in order;
- **`bios.rom.lbl`**: its labels from ld65 `-Ln`, at 24-bit addresses (`al FF0000 .BIOS_COLD`);
- **`bios-even.rom` and `bios-odd.rom`**: the 16-bit flash's two 1 MB halves, the even and the odd bytes
  (`romsplit.py`, the OO-1's).

Between the link and the image, `romsums.py` writes the flash's sums into page 7's table (the diagnostics' stage 1
checks them: [diag.md](diag.md#the-flashs-sums)).

`make check` builds them with any ca65 or ld65 warning an error. Then `romcheck.py` checks:

- the size;
- pages 4-5 and 11-31 erased, and pages 0-3 and 6-10 written;
- pages 6 and 7 start with the diagnostics' header ("OO2DIAG" and the digit), page 6's entry is a JML, and page 7's
  table holds each summed page's sum, summed again here;
- the diagnostics' memory kernels linked to run at `$00FB00` and ending below the IRQ table;
- page 8 the splash's image, `splash/splash.bin` byte for byte at its start (version 3), and erased after it;
- pages 9-10 the splash's sound, the build's `bootsound.bin` byte for byte from page 9's start (its "OOBS" header,
  version 1, its lengths and its CRC-32 right, between 64 and 128 KB), and erased after it;
- the flash update's writer linked to run at `SECBUF` and no larger;
- the jump table (twelve entries, `BIOS_BEEP` at `$FF0024`, `BIOS_STOP` at `$FF0028` and `BIOS_APPLE` at `$FF002C`) and
  the IRQ table are all JMLs;
- the Apple IIe launcher (`apple_find`, `apple_launch`) in page 2, linked in slot 1;
- the reset vector is the label `reset`;
- the font is in page 3 at its label;
- the halves interleave to the image.

`BUILD=dir` puts it all in another folder.

**The splash's sound** is made by the build: `bootsound/mkbootsound.py` (Python's standard library alone) writes
`bootsound.bin` into the build folder from the committed `bootsound/wave.bin` and `bootsound/doctables.inc`, and
`bootsound.s` includes it (ca65's `--bin-include-dir`). Their provenance is in
[bootsound/README.md](../backplane/bios/bootsound/README.md): synthesised by the OO-1's own tools, never recorded.

`splash/splash.bin`, the splash's image, is committed, so the BIOS builds with cc65 alone; `make -C
backplane/bios/splash` remakes it from the logo, with Python's numpy and Pillow and the stamp's font, which isn't in
git ([splash/README.md](../backplane/bios/splash/README.md)).

[`tools/make_kit.py`](../tools/make_kit.py) writes the kit (design.md, ["The kit"](design.md#the-kit)) into an
ooe-6502 checkout: `oo2/<version>/` with the machine file, the four images, the font's licence, and a MANIFEST of
sha256 sums naming the oo-2 commit it was built from. It refuses a tree with changes not committed unless `--dirty`.

## The layout

| Page | Linked at | What | Used (R1) |
|---|---|---|---|
| 0 | `ROM_FIXED`, `$FF0000` | the core: the jump table, reset and the boot, the far call, the console (COM1 and the screen), the keys, the timeouts; at `$FFF800-$FFFFFF` the system area's image | 1,122 bytes of code and text, and the 2 KB image (BIOS 0.5: 4,028 bytes not `$FF` in all; BIOS 0.6: 4,014) |
| 1 | slot 0, `$FC0000` | the monitor and the flash update (`flash_update`), then the update's writer, which runs from `SECBUF` | 2,929 bytes, and the writer's 446 |
| 2 | slot 1, `$FD0000` | the video card's console (`video_init`), the splash's start and end (`splash_poll`), the card table; Apple IIe mode's launcher (`apple_find`, `apple_launch`, BIOS 0.5) | 1,729 bytes (BIOS 0.5: 3,260 not `$FF`) |
| 3 | slot 1, `$FD0000` | the SD card (`sd_boot`); the font at `$FD1000` (page offset `$1000`), which DMA reads from the flash | 636 bytes and the 4 KB font |
| 4-5 | none: DMA reads them, the launcher checks page 4 through slot 2 | erased (`$FF`) as built: the IIe images and their character sets, written by the flash update from the owner's files | |
| 6 | slot 1, `$FD0000` | the diagnostics' entry, stages 0-6 and their library ([diag.md](diag.md#the-pages)); the memory kernels, copied to `$00FB00` to run | 7,819 bytes, and the kernels' 597 |
| 7 | slot 2, `$FE0000` | the diagnostics' stages 7-14, the device protocol's library; the flash's sums at `$FEFFC0` | 17,117 bytes, and the 48-byte table (BIOS 0.6: 431 bytes fewer, NB4 and its 88-byte kernel gone) |
| 8 | none: DMA reads it | the boot splash's image (`splash.s`), linked at its flash offset, `$080000` | 31,795 bytes |
| 9-10 | none: DMA reads it | the splash's sound (`bootsound.s`), linked at its flash offset, `$090000`, on into page 10 | 82,426 bytes (BIOS 0.4) |
| 11-31 | | erased, free | |

Pages 2 and 3 are both linked in slot 1, so the drivers' slot is really switched. The monitor's `B` runs page 3 in
slot 1 and puts page 2 back after.

**Bank 0's system area** (`$00F800-$00FFFF`, `BANK0_SYS`). Page 0's top 2 KB is its image, linked at its bank 0
addresses, and the boot copies the whole of it at once:

| Bank 0 | What |
|---|---|
| `$F800-$F8FF` | the BIOS's direct page (`BIOS_DP`): its variables, zero in the image (140 bytes used) |
| `$F900-$FAFF` | the code that must be in bank 0: RTI, the BRK and NMI entries, the IRQ handlers, the key ring's `ring_put` |
| `$FB00-$FB7F` | the monitor's input line |
| `$FB80-$FBBF` | the key ring (64 bytes), filled by the interrupts |
| `$FC00-$FDFF` | a sector's buffer (`SECBUF`): `B` reads LBA 0 here; the flash update's writer runs here while it writes |
| `$FE00-$FF7F` | the stack, from `$FF7F` down |
| `$FF80-$FFBF` | the IRQ vector table at IVBASE's reset value: 16 JMLs, one for each module ID |
| `$FFC0-$FFDF` | free |
| `$FFE0-$FFFF` | the vectors: native COP, BRK, ABORT, NMI, IRQ; emulation mode's, RESET read through the shadow |

While the diagnostics run, `$FB00-$FF7F` holds their memory kernels and `$FFC0` a JML to their NMI handler; their
end starts the BIOS afresh, which copies the whole area again.

## The jump table

**PROVISIONAL** (decision 3). These are the BIOS's entries for programs the monitor runs. They change freely until
OODOS 2.x's interface policy freezes them, and nothing outside this repository may rely on them yet. Each entry is
four bytes (a JML) at `$FF0000`:

| Address | Name | What |
|---|---|---|
| `$FF0000` | `BIOS_COLD` | start again as at reset (the boot shadow aside) |
| `$FF0004` | `BIOS_MONITOR` | the monitor, afresh: its stack and direct page reset |
| `$FF0008` | `BIOS_PUTC` | A to the console, COM1 and the screen |
| `$FF000C` | `BIOS_GETC` | wait for a key: A (COM1 or the USB keyboard) |
| `$FF0010` | `BIOS_KEYHIT` | a key? carry set and A; carry clear if none |
| `$FF0014` | `BIOS_PUTHEX` | A as two hex digits |
| `$FF0018` | `BIOS_FARCALL` | the far call: `JSL`, then the target's 3-byte address and its flash page |
| `$FF001C` | `BIOS_VERSION` | A the major version, X the minor |
| `$FF0020` | `BIOS_DIAG` | the diagnostics, A the options (bit 0 the interactive tests, 1 the loop, 2 the full run), from either mode; never back, but with carry set when pages 6-7 hold none (R2b) |
| `$FF0024` | `BIOS_BEEP` | a beep on the sound card: 800 Hz for A x 10 ms (A = 0: 250 ms), the card's default volume; it doesn't wait for the beep's end. Carry set: no card up, or the card refused it (BIOS 0.4) |
| `$FF0028` | `BIOS_STOP` | stop every sound the card plays (DP_STOP): the beep, the bell, the splash's sound. Carry set: no card up, or refused (BIOS 0.4) |
| `$FF002C` | `BIOS_APPLE` | [Apple IIe mode](#apple-iie-mode), A the image (0-3, or `$FF` the first there is); never back, but with carry set when there is no such image, having said so (BIOS 0.5) |

R2a adds none: the splash and the flash update are the BIOS's own, reached from the boot and the monitor. R2b adds
`BIOS_DIAG`, the hand-off OODOS 2.x's `DIAG` will use. BIOS 0.4 adds `BIOS_BEEP` and `BIOS_STOP`, as the OO-1's
BIOS had them (its `$C818`: 800 Hz, A x 10 ms); like the rest they are PROVISIONAL. `BIOS_PUTC` of BEL (`$07`) rings
the card's bell ([the sound card](#the-sound-card)). BIOS 0.5 adds `BIOS_APPLE`, the ROM's entry into Apple IIe mode that
design.md's ["Entering it"](design.md#entering-it) has OODOS 2.x reach, as OODOS 1.x's `APPLE2` reached the OO-1's
`$C806`; PROVISIONAL with the rest.

**How to call them:**

- Call with `JSL` in native mode, with A, X and Y 8 bits.
- Any direct page and data bank: the entries keep the caller's.
- Each returns with A, X and Y 8 bits, the carry where it says.

**The far call** (`far_call` in page 0) is how code reaches another page:

1. It reads the target's address and page from the four bytes after the `JSL`.
2. It shows that page in the target's slot.
3. It calls the target with A, X and Y as they were.
4. It gives the slot its page back, and returns past the four bytes with the target's carry.

Code in a slot never switches its own slot. A far call from a slot to another page of the same slot is refused: the
BIOS says so and goes to the monitor. In the source, the `FAR` macro checks at link time that the target is linked in
its page's slot.

## The boot

1. **Reset**, in emulation mode, through the boot shadow: bank 0's reads come from flash page 0, so the reset vector
   is page 0's `$FFFC`. `reset` goes native and jumps long into `reset_check` in `ROM_FIXED`, which needs no RAM:
   - with the Console card there (its ID read twice), the diagnostics' breakpoint is turned off if BPADDR holds its
     address, `$EF5A10`, and only then ([diag.md](diag.md#the-breakpoints-address-open-point));
   - with switch 19 up, it asks on COM1 whether to run the diagnostics: CONT or `Y` within 5 s runs them, with
     switches 16-18 as their options ([diag.md](diag.md#the-entry)); anything else goes on to `cold`.
2. **The system area:** one `MVN` copies page 0's top 2 KB into `$00F800-$00FFFF`, with the shadow still on, since
   writes go to RAM. Then BOOTCTL is written 0 (the shadow off), S is set to `$FF7F` and D to `$F800`.
3. **The bridge:**
   - IVBASE is set to `$FF80` (the table just copied);
   - ROMPG0-ROMPG2 are set to 1, 2 and 3;
   - ROMCTL is cleared (no flash writes).
4. **DMA:** every channel aborted and its terminal count cleared, the controller on.
5. **COM1:** set up as the OO-1's was (`SERSET`), with its receive interrupt on.
6. **The USB keyboard:** found by its ID (`$B2`); its pending interrupts cleared, its key interrupt on, and
   Pause/Break routed to NMI.
7. **Interrupts on.** Then **switch 20** (BIOS 0.5, PROPOSED): with the Console card there (its ID read twice) and its
   switch 20 up, "OO-2: switch 20 is up: Apple IIe mode", and [the launcher](#apple-iie-mode) with the first image
   there is, before the cards are started. With no image it says so and the boot goes on.
8. **The sound card** (`sound_init`, page 2): found by its ID (`$A3`, read twice), DP_MAGIC and its class (sound);
   reset (DP_CTRL's RESET), the BIOS's ring heads and tails zeroed, and READY waited for, 1 s at most. Up, it is
   marked so (`snd_on`) and the bell, BEEP, STOP and the splash's sound use it; not fitted, nothing is said; fitted
   but not READY, "sound: the card's firmware isn't up" and the boot goes on without it.
9. **The screen** (`video_init`, page 2):
   - The video card is found by its ID (`$93`), DP_MAGIC ("DP") and its class (video).
   - The BIOS waits for READY, resets the card, and frees its memory.
   - It allocates a palette (the 16 PC colours, written through the aperture) and the font. The font goes from
     flash page 3 to the card by DMA channel 1 (ASPACE FLASH, WIDE grants).
   - It allocates an 80×30 text surface, mapped through the aperture, and clears it.
   - It sets layer 0 to it and turns the display on.
   - It starts [the boot splash](#the-boot-splash), which covers the screen for 5 s while the boot goes on, and
     [its sound](#the-splashs-sound).

   If any of this fails, the BIOS says why on COM1 and goes on without the screen (or without the splash).
10. **The banner,** "OO-2 BIOS 0.6", on COM1 and the screen (behind the splash, until it ends).
11. **The card table** (page 2): modules 0-14 probed by their ID bytes at `+$07F` (`$FF` is an empty slot). Each card
    gets its module, its ID and its name. A protocol card (DP_MAGIC at `+$080`) also gets its class, its firmware
    version and its memory in 64 KB units.
12. **The monitor** (page 1, in slot 0).

**The console:**

- `putc` writes to COM1 (waiting for the transmitter) and, once `video_init` has succeeded, to the screen.
- The screen draws in the text layer's cells through the aperture: CR, LF and backspace, columns wrapping at 80.
- It scrolls by the layer's VSCROLL, not by copying: the top row is cleared and becomes the bottom.
- `getc` shows a cursor (`_`) while it waits.
- Keys come from two interrupts (COM1's receiver, and the USB card's KEY, its strobe cleared by KEYCLR), each into one
  64-byte ring that `getc` and `keyhit` read.
- Every wait for a device gives up after 1 s, on the bridge's millisecond counter.

**The other interrupts:**

- **BRK** prints "BRK at" and the address, then goes to the monitor.
- **NMI** (Pause/Break on the keyboard) stops the sound card's sounds (DP_CTRL's RESET, which keeps its handles),
  prints "Break at" and the address, then goes to the monitor. So Break stops the splash's sound.
- **The IRQ table's other entries,** the spurious one (15) among them, return at once.
- **COP and ABORT** return.
- **Emulation mode's vectors**, other than reset's, return.

## The monitor

Prompt `*`. A line of items, each a hex number or a command, as the OO-1's monitor reads them, at 24 bits. Keys from
COM1 and the USB keyboard alike; letters either case; backspace (or Delete) takes one back, Escape starts the line
again.

| Typed | Does |
|---|---|
| `FF0000` | examine one byte: `FF0000: 5C` |
| `1000.10FF` | dump `1000-10FF`, 16 bytes a row and their text; a key stops it |
| `.11FF` | dump on from where the last stopped |
| `2000: A9 00 6B` | deposit bytes from `2000` |
| `: 6B` | deposit on from where the last deposit ended |
| `2000 R` | run at `2000` by JML: native, A/X/Y 8 bits, D = 0, the data bank `2000`'s |
| `2000 C` | call `2000` by JSL; its RTL comes back to the monitor (native, its own D and data bank again) |
| `B` | read the SD card's boot sector into `$00FC00` by DMA, and dump it |
| `W 20000 2000 B0000` | the [flash update](#the-flash-update): write `2000` bytes of RAM from `20000` into the flash at offset `B0000` (page 11), asked first |
| `T`, `T F L A` | [the diagnostics](#the-diagnostics), asked first: quick; `F` full, `L` looping, `A` with the interactive tests, in any order |
| `I`, `I 2` | [Apple IIe mode](#apple-iie-mode) (BIOS 0.5, PROPOSED): the first image there is, or image 2; the image checked, then asked first |
| `?` | the commands |

**What `B` does** (`sd_boot`, page 3, through the far call):

- It checks the card's module (ID `$72`), that a card is present, and that it started.
- It reads the card's IDENTIFY sector by the CPU through the word port (DATAW), and says the card's size and whether
  its word port works.
- It reads LBA 0 by DMA channel 0: card to memory on demand, with WIDE grants when the word port works.
- A missing card, a card that doesn't start, an error or a timeout each gets its own message, never a hang:
  - "SD: no SD card module";
  - "SD: no card";
  - "SD: the card didn't start";
  - "SD: error NN";
  - "SD: the card didn't answer".

## The rules the code keeps

- Native mode throughout after the reset's first instructions.
- A, X and Y are 8 bits unless a routine says it widens them, with `.a8`/`.a16`/`.i8`/`.i16` written wherever they
  change (`.smart off`).
- D = `BIOS_DP`. The data bank is never relied on: memory and I/O are reached by long addresses or long pointers.
- Interrupt handlers and anything a vector reaches are in bank 0 RAM after the boot.
- Comments in plain words.
- `tmp` is the core's scratch, and `putc` changes it, so a page's code keeps its own variables in the direct page.

## The boot splash

design.md's ["Boot splash"](design.md#boot-splash), the ROM's side (`cards.s`'s `splash_start` and `splash_poll`).

**The image** is `splashgen.py`'s version 3, 31,795 bytes, which design.md's table describes: the OO-1's own,
unchanged (`splashgen.py` rebuilds it byte for byte). `splash.s` puts it at the start of flash page 8; the rest of the
page is erased. The emulator's `dpvideo` reads the same layout (its `raster::Splash`), so there is no format question.

**How the ROM starts it,** at the end of `video_init` (boot step 8), once the console's screen is up and before the
banner, by design.md's four steps:

1. READY: `video_init` has waited for it already.
2. MEM_ALLOC: handle 4 (`H_SPLASH`), 32 KB (`SPLASH_SIZE`).
3. MEM_WRITE of all 32 KB, fed by DMA channel 1 from flash offset `$080000` (ASPACE FLASH, WIDE, on demand), as the
   font is: the image and the page's erased bytes after it. No ROM slot, and no CPU time but the wait.
4. SPLASHSRC written with 4, then SPLASH's bit 0 with 1.

Then `spl_on`'s bit 7 is set, and the boot carries on: the banner, the card table and the monitor print behind the
splash, on COM1 at once and on the text layer, which shows when the splash ends. A step that fails prints "video: the
splash didn't start", and the boot goes on without it. An image that isn't valid (page 8 erased, say) shows nothing:
the card clears SPLASH at once.

**How its handle is freed:** by the monitor, while it waits for a key. Its `key` routine, with `spl_on` set, polls
for keys instead of waiting in `getc`, and between polls far-calls `splash_poll` (page 2), which reads SPLASH; once
it reads 0 (the 300 frames are over and the card shows its layers again), it frees handle 4 (MEM_FREE) and clears
`spl_on`. So the handle goes within a poll of the splash's end if the monitor is waiting, or at its next prompt if a
command runs meanwhile. The jump table's `getc` never touches the card, so a program that calls it isn't disturbed.
A program run by `R` or `C` while the splash plays may stop it (SPLASH written 0) or free everything; the monitor's
next poll then frees a handle that may already be gone, which the card refuses harmlessly.

**No skip key:** design.md names none; a program that wants the screen sooner writes SPLASH 0 (the sound plays on;
Break, or `BIOS_STOP`, stops it).

## The splash's sound

design.md's ["The splash's sound"](design.md#the-splashs-sound), the ROM's side (BIOS 0.4: `cards.s`'s `sound_load` and
`sound_play`, `bootsound.s`).

**The object** is `mkbootsound.py`'s version 1, 82,426 bytes: the OO-1's own boot sound (four bikes past, then the
stamp's push and thunk, gone by about 2.4 s), made from the same data, byte for byte. `bootsound.s` puts it from the start of flash page 9 on into
page 10; the rest of page 10 is erased. The card checks it (its header and CRC-32) at BOOT_LOAD's end.

**How the ROM loads it,** in `splash_start` once the image is on the video card, while `sound_init` found the card
up:

1. BOOT_LOAD (`$63`): handle 1 (`H_BOOTSND`), the object's length (`BOOTSND_SIZE`, from the link). Its REPLY opens
   the transfer.
2. The object by DMA channel 2 from the flash (ASPACE FLASH, WIDE, on demand, DP_CTRL's DRQ on), in two runs: 64 KB
   from `$090000`, then the rest (16,890 bytes) from `$0A0000`. No ROM slot, and no CPU time but the waits.
3. XFERDONE, status 0 (the card has checked the object). The handle is then the boot sound's, and `snd_on`'s
   `SND_BOOT` says so.

**How it starts with frame 0.** The video card latches SPLASH at the start of a vertical blank (line 480), the blank
in which the splash's frame 0 begins: dpvideo shows frame 0 from the next line 0. So after writing SPLASH 1,
`sound_play` waits for VIDEO_STATUS's VBLANK to be clear and then to rise (1 s at most each), the first rising edge
after the write, which is that blank, and sends BOOTSOUND (`$62`) with handle 1 at once. The card starts the sound
within its own start-up (about 20 ms, under two frames); ooe-6502's test finds the sound's first moment in frame 0.

**What fails quietly:** with no card, or the card not READY at `sound_init`, nothing is loaded and the splash is
silent. A load that fails prints "sound: the boot sound didn't load, status NN" (`FF`: no answer) and the splash
plays silent; a BOOTSOUND that fails prints "sound: the boot sound didn't start" and frees the handle. The boot goes
on in every case.

**How it stops:** by itself after about 2.4 s; by Break (the NMI resets the card's sounds); or by `BIOS_STOP`. Its handle
is freed with the splash's (`splash_poll`, MEM_FREE of handle 1), so the card's store is the program's after.

## The sound card

BIOS 0.4: the core's commands to the sound card (`core.s`, page 0, so they work from any page and under any slot):
`snd_send` puts a record on the card's command ring (`+$400`, 1 KB) as `dp_send` does the video card's, with the
wrap marker where it must; `snd_wait` reads the event ring (`+$800`, 2 KB) for a kind (REPLY, XFERDONE), passing over
others, 1 s at most; `snd_call` is the two. They run with D = `BIOS_DP` whatever the caller's, and keep the card's
ring positions in the BIOS's direct page (`snd_head`, `snd_tail`).

- **BEL** (`$07`) through `putc` goes to COM1 as before and, with the card up, sends BELL (the card's own bell sound);
  with no card, nothing more. The diagnostics' console doesn't ring it (stage 2 puts the BIOS's direct page back as the
  image has it, the card not up).
- **`BIOS_BEEP`** builds a BEEP record (800 Hz, A x 10 ms, volume 0: the card's default) and waits for its REPLY,
  not for the beep's end (its BEEP_DONE is left on the ring).
- **`BIOS_STOP`** sends DP_STOP.
- **Carry set** from both with no card up (`snd_on` clear), or when the card's REPLY isn't status 0 or doesn't come.

## Apple IIe mode

BIOS 0.5, stage A2: design.md's ["Entering it"](design.md#entering-it), the ROM's side (`cards.s`'s `apple_find` and
`apple_launch`, page 2). Like the OO-1's `$C806`, it takes an image number, 0-3, or `$FF` for the first image there
is.

**How it is started:**

| From | How | Status |
|---|---|---|
| A program, OODOS 2.x's | `BIOS_APPLE` (`$FF002C`), A the image | the spec's ("OODOS 2.x reaches it through the ROM"); the entry PROVISIONAL with the jump table |
| The monitor | `I`, or `I n`: the image checked first (a missing one is said, and the monitor goes on), then "Enter it? (Y/N)", since banks `$00-$05` are cleared and only a hard reset comes back | **PROPOSED** (BIOS 0.5): the spec names no command. `I` for the IIe: `A` is a hex digit, as `D` was for `T` |
| A reset | the Console card's switch 20 up: the first image there is, before anything else starts (boot step 7). START, or the reset button, with it still up enters the mode again: put it down to stay native | **PROPOSED** (BIOS 0.5): the spec names no switch. Beside the diagnostics' 16-19, as a PDP-11's boot options were switches |

**The image's check** (design.md's step 1). An image is there when its machine byte, at `IIE_ID_AT` (`$FBB3` as the
CPU sees it), is `IIE_ID` (`$06`): the IIe's own identification byte, the one the flash update checks before it
writes page 4. An erased image reads `$FF` there. The launcher reads it through slot 2 (page 4 shown, the slot's own
page put back after), and changes nothing else until one passes. With none: "Apple IIe: no IIe ROM in flash images
0-3 (page 4)", or "... in flash image n" for one asked by number, then back with carry set.

**The steps,** once the image passes, with "Apple IIe mode, image n: a hard reset (START, the reset button) comes
back" said first:

1. **The image** into `APPLE_ROM` (`$0EC000`): DMA channel 3, memory to memory, 16 KB from flash offset `$040000` +
   n × `$4000` (ASPACE's FLASH). The CPU waits while it runs.
2. **The character set:** the video card found (its ID, DP_MAGIC, its class), READY waited for (1 s), its rings
   reset; APPLE_CHARS with 8 KB, then MEM_WRITE's way: DMA channel 1 from flash offset `$050000` + n × `$2000` into
   DP_DATA, WIDE, on demand, and XFERDONE. With no video card: "Apple IIe: no video card; the IIe runs unseen"; with
   one not READY, or one that refuses it, a line that says so; the mode is entered either way.
3. **Quiet:** interrupts off; COM1 drained (its LSR's transmitter-empty bit, so the last line is out before the
   /RESET); the interrupt enables of COM1, COM2, the USB card (and its Pause/Break NMI), the SD card, the Console card
   and the DMA controller written 0; every channel aborted. The protocol cards are left to the /RESET, as the spec
   says.
4. **Banks `$00-$05` cleared:** channel 3, memory to memory with HOLD, from a 0 in page 2 (a flash offset), six runs
   of 64 KB (393,216 bytes, about 38 ms). Bank 0 holds the BIOS's direct page and stack, so from the first run the
   launcher uses neither: long addresses and registers only.
5. **The controller held idle** (CONTROL's master enable off), then **MODE's APPLE**: the bridge switches the map and
   the clock, drives AMODE and pulses /RESET, and the IIe starts from the image's reset vector.

**What a missing card does:** none stops the mode but the image. Without the Disk II the IIe finds no boot ROM in slot 6
and comes up in Applesoft; without the USB card it has no keyboard.

**Leaving:** a hard reset, START or the reset button, starts the BIOS afresh (the splash, the banner, the monitor);
nothing of the native machine survived.

## The flash update

`flash.s`, in page 1 with the monitor, reached by `W S L F`: write `L` bytes of RAM from `S` into the flash at offset
`F` (21 bits, the page in bits 20-16: page 11 is `B0000`). The source is RAM because BIOS 0.2 has no file reader
([open points](#open-points)): something else puts the image there first (the monitor's deposits, a program, the bus
spy).

**The flash's command set** is the emulator's model's (`flash.h`): two byte-wide chips side by side, the even and the
odd bytes, each with its own commands at chip addresses `$5555` and `$2AAA`, which a chip compares on A0-A14 alone. So
in any 64 KB page the even chip's command addresses are offsets `$AAAA` and `$5554`, the odd chip's one more. Its
smallest erase is a 4 KB sector of each chip: 8 KB of the flash.

**What it checks, before anything is erased.** Each refusal says why and changes nothing:

| Check | Refused with |
|---|---|
| `L` isn't 0, and `F + L` is inside the 2 MB | "nothing to write, or past the flash's end" |
| `F` starts an 8 KB sector | "the flash offset must start an 8 KB sector" |
| `S` to `S + L - 1` is the CPU's RAM (below `TOPMB`) and clear of bank 0's system area, `$00F800-$00FFFF`, where the direct page, the stack and the writer are | "the source must be RAM below F00000, clear of 00F800-00FFFF" |
| Pages 0-3, the BIOS: only all together, one write from offset 0 of at least 256 KB, its page 0 a BIOS's (a JML at `+0`, the jump table's first entry, and a reset vector at `+$FFFC` that isn't `$FFFF`) | "pages 0-3 are the BIOS: ..." |
| Page 4, the IIe ROM images: whole 16 KB images on their boundaries, each a IIe's (`IIE_ID`, `$06`, at `IIE_ID_AT`, its `$FBB3`) | "page 4 is the IIe ROM images: ..." |
| Page 5, their character sets: the page's first 32 KB (four of 8 KB) | "page 5 is the IIe character sets: ..." |
| Pages 6-7, the diagnostics: whole pages | "pages 6-7 are the diagnostics: whole pages" |
| Page 8, the splash's image: from the page's start, beginning `OOES` | "page 8 is the splash's image: ..." |
| Pages 9-10, the splash's sound: from page 9's start, beginning `OOBS`; page 10 only with page 9 in the same write | "pages 9-10 are the splash's sound: from page 9's start, an OOBS object" |
| Pages 11-31 | free: anything |

A write may cross pages; each page's part meets its page's rule. **Page 0's top 2 KB** is the system area's image,
which the boot copies into bank 0 and which jumps into the BIOS's code by its addresses, so it must always match the
code beside it. Page 0 is only ever written whole, as part of the BIOS's four pages, so its top 2 KB is always the new
BIOS's own: never the old one's left behind, and never erased alone.

**Then it asks:** "flash: erase and write 0B0000-0B1FFF from RAM 020000? (Y/N)". Anything but Y: "flash: not
written". A write of the BIOS asks again, saying what a power cut would do; only a second Y goes on.

**The writer** is copied into `SECBUF` (`$00FC00`, 446 of its 512 bytes) and run there by JSL, with interrupts off
and the USB keyboard's Pause/Break NMI off (the NMI's handler is in the ROM), because the flash can't be read while a
chip is busy: nothing that runs meanwhile may fetch from it. It reaches the flash, the bridge, the millisecond counter
and COM1 by long addresses; its variables are the direct page's and its stack bank 0's; it fetches nothing from the
flash. It:

1. sets ROMCTL's FLWE;
2. puts both chips back to reading: `$FF` (which ends a program sequence left half-sent, and programs nothing), then
   `$F0`;
3. erases every 8 KB sector the write touches, both chips at once;
4. programs each byte by its own chip (the unlock pair, `$A0`, the byte); a byte of `$FF` is left as the erase left
   it;
5. clears FLWE;
6. reads every byte back and compares it with the RAM.

It writes through slot 2, which nothing else uses, ROMPG2 set to each page in turn and put back to 3 after. Every
erase and program is polled until two reads in a row agree (the toggle bit stops), 1 s at most by the bridge's
millisecond counter. Then interrupts and the NMI come back, and it says "flash: written and verified", or what failed
and where: an erase that didn't finish, a byte that didn't program, a byte that doesn't read back.

**A write of the BIOS doesn't come back** to the monitor, whose page it may have changed. Verified, it jumps to
`BIOS_COLD`, and the new BIOS starts afresh (the splash again, the new banner). Failed, it tries again, three times in
all, then prints "flash: the BIOS's write failed; the flash needs the bus spy or a programmer" on COM1, from RAM, and
stops (STP).

**What is safe:**

- **Pages 4-31** never stop the boot: it reads pages 0-3 alone, and pages 8-10 only by DMA, where a bad image shows
  no splash and a bad sound is refused by the card (its CRC), and nothing worse. A power cut while one of them is written leaves that page part written; the next `W`
  writes it again.
- **Pages 0-3** are the window of risk. From the first erase until the last byte is programmed (about a second for
  BIOS 0.2, most of whose four pages are erased bytes the writer skips), a power cut or a reset leaves the machine
  unable to start. The way back is the bus spy (/BOOTSEL, and a RAM image that writes the flash with FLWE, as
  design.md's [bus spy](design.md#the-bus-spy) says), or the flash out of its socket and into a programmer with
  `bios-even.rom` and `bios-odd.rom`.

## Open points

**Decided by the owner on 2026-12-03, as recommended:** 1 (a FAT reader over the card's units, once OODOS 2.x's file
system is decided; until then images come into RAM by the bus spy or a program), 2 (the self-update as built; a
recovery strap is a question for the CPU card's next revision) and 3 (the rule for the Console card's software).

1. **The file reader.** Loading an image from the SD card into RAM for `W` needs a read-only file system reader in
   the ROM: FAT (what a PC writes, and what the OO-1's update read the IIe images from) or OOFS (OODOS 2.x's, if it
   has one by then). The card's MOUNT and LIST let a reader be small (the card walks the FAT); a reader of our own
   over raw sectors is larger but works on any card. **Recommendation:** once OODOS 2.x's file system is decided, a
   FAT reader over the card's units first, and `W` taking a file name in place of `S` and `L` (the size from the
   directory). Until then, images come into RAM by the bus spy or a program.
2. **Page 0's safety.** A self-update can leave the machine unable to start for as long as it runs.
   **Recommendation:** keep it as it is (asked twice, verified, retried), with the bus spy as its recovery, and for
   the CPU card's next revision consider a recovery strap: a jumper (or a key held at power-on) that makes the bridge
   show another page, say 31, as the fixed page, holding a small recovery ROM the update never writes. That is a
   bridge change, so it is the owner's and the CPU card's, not the ROM's.
3. **The Console card's breakpoint NMI** still reaches the CPU while the writer runs (only the USB card's Pause/Break
   is turned off), and its handler is in the ROM, so a breakpoint mid-write would wreck the write. Rare by hand;
   worth a rule in the Console card's software (no breakpoint while ROMCTL's FLWE is set) when it gets one.

## The diagnostics

<a id="what-r2b-inherits"></a>

**R2b (BIOS 0.3).** Pages 6 and 7; [diag.md's "As built"](diag.md#as-built-r2b-bios-03) is their record (the entry,
the pages, the sums, the figures, the times, the tests). What the BIOS keeps for them:

- **The entry** is page 0's: `reset_check` (switch 19), the monitor's `T`, and `BIOS_DIAG`. Each checks pages 6 and 7's
  headers first, then shows page 6 in slot 1 and page 7 in slot 2 and jumps to page 6's `$0010`.
- **They use the core's console** (`putc`, `puts`, `puthex`, `scr_out`) with their own direct page, whose `$00-$3F`
  are the core's variables there; nothing else of the BIOS. They own the machine: the drivers' variables, the key
  ring, the line and the stack in bank 0 are theirs while they run.
- **They end** by putting back what they changed, as /RESET leaves it, then `BIOS_COLD`.
- **The splash** may still be playing when they start: stage 0 resets the video card.
- **The flash update** writes pages 6-7 whole, so a diagnostics build can be tried by `W` without rewriting the BIOS
  (its sums then disagree with page 7's table only if the BIOS's pages change too).
- **The jump table** is still PROVISIONAL.
- **Pages:** 11-31 are free.
- **Stage 10** (BIOS 0.4) drives the sound card itself, by the protocol; stage 0 resets it with the other protocol
  cards, so a splash's sound still playing stops.
