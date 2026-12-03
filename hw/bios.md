# The OO-2's ROM BIOS

**Roadmap C6, stages R0 and R1 (the plan approved by the owner, 2026-12-03, "as recommended").** This is the design
note for the BIOS in [`backplane/bios/`](../backplane/bios/): its layout, its PROVISIONAL jump table, its boot and its
monitor. The machine is [design.md](design.md)'s: this note says only what the BIOS does with it. R1 ends at the
kickoff's "done" ([design.md, "The order of work"](design.md#the-order-of-work), item 6). The splash, the flash
update and the diagnostics are R2's ([what R2 inherits](#what-r2-inherits)).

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

## The build

`make -C backplane/bios` builds, from `core.s`, `monitor.s`, `cards.s` and `sd.s` with `bios.cfg`:

- **`bios.rom`**: the whole 2 MB flash, its 32 pages of 64 KB in order;
- **`bios.rom.lbl`**: its labels from ld65 `-Ln`, at 24-bit addresses (`al FF0000 .BIOS_COLD`);
- **`bios-even.rom` and `bios-odd.rom`**: the 16-bit flash's two 1 MB halves, the even and the odd bytes
  (`romsplit.py`, the OO-1's).

`make check` builds them with any ca65 or ld65 warning an error. Then `romcheck.py` checks:

- the size;
- pages 4-31 erased and pages 0-3 written;
- the jump table and the IRQ table are all JMLs;
- the reset vector is the label `reset`;
- the font is in page 3 at its label;
- the halves interleave to the image.

`BUILD=dir` puts it all in another folder.

[`tools/make_kit.py`](../tools/make_kit.py) writes the kit (design.md, ["The kit"](design.md#the-kit)) into an
ooe-6502 checkout: `oo2/<version>/` with the machine file, the four images, the font's licence, and a MANIFEST of
sha256 sums naming the oo-2 commit it was built from. It refuses a tree with changes not committed unless `--dirty`.

## The layout

| Page | Linked at | What | Used (R1) |
|---|---|---|---|
| 0 | `ROM_FIXED`, `$FF0000` | the core: the jump table, reset and the boot, the far call, the console (COM1 and the screen), the keys, the timeouts; at `$FFF800-$FFFFFF` the system area's image | 1,138 bytes of code and text, and the 2 KB image |
| 1 | slot 0, `$FC0000` | the monitor | 1,022 bytes |
| 2 | slot 1, `$FD0000` | the video card's console (`video_init`) and the card table | 1,504 bytes |
| 3 | slot 1, `$FD0000` | the SD card (`sd_boot`); the font at `$FD1000` (page offset `$1000`), which DMA reads from the flash | 636 bytes and the 4 KB font |
| 4-31 | | erased (`$FF`); design.md's plan: 4-5 the IIe images, 6-7 the diagnostics, 8 the splash's image | |

Pages 2 and 3 are both linked in slot 1, so the drivers' slot is really switched. The monitor's `B` runs page 3 in
slot 1 and puts page 2 back after.

**Bank 0's system area** (`$00F800-$00FFFF`, `BANK0_SYS`). Page 0's top 2 KB is its image, linked at its bank 0
addresses, and the boot copies the whole of it at once:

| Bank 0 | What |
|---|---|
| `$F800-$F8FF` | the BIOS's direct page (`BIOS_DP`): its variables, zero in the image (101 bytes used) |
| `$F900-$FAFF` | the code that must be in bank 0: RTI, the BRK and NMI entries, the IRQ handlers, the key ring's `ring_put` |
| `$FB00-$FB7F` | the monitor's input line |
| `$FB80-$FBBF` | the key ring (64 bytes), filled by the interrupts |
| `$FC00-$FDFF` | a sector's buffer (`SECBUF`): `B` reads LBA 0 here |
| `$FE00-$FF7F` | the stack, from `$FF7F` down |
| `$FF80-$FFBF` | the IRQ vector table at IVBASE's reset value: 16 JMLs, one for each module ID |
| `$FFC0-$FFDF` | free |
| `$FFE0-$FFFF` | the vectors: native COP, BRK, ABORT, NMI, IRQ; emulation mode's, RESET read through the shadow |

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
   is page 0's `$FFFC`. `reset` goes native and jumps long into `cold` in `ROM_FIXED`.
2. **The system area:** one `MVN` copies page 0's top 2 KB into `$00F800-$00FFFF`, with the shadow still on, since
   writes go to RAM. Then BOOTCTL is written 0 (the shadow off), S is set to `$FF7F` and D to `$F800`.
3. **The bridge:**
   - IVBASE is set to `$FF80` (the table just copied);
   - ROMPG0-ROMPG2 are set to 1, 2 and 3;
   - ROMCTL is cleared (no flash writes);
   - EMUCTL is cleared.
4. **DMA:** every channel aborted and its terminal count cleared, the controller on.
5. **COM1:** set up as the OO-1's was (`SERSET`), with its receive interrupt on.
6. **The USB keyboard:** found by its ID (`$B2`); its pending interrupts cleared, its key interrupt on, and
   Pause/Break routed to NMI.
7. **Interrupts on.**
8. **The screen** (`video_init`, page 2):
   - The video card is found by its ID (`$93`), DP_MAGIC ("DP") and its class (video).
   - The BIOS waits for READY, resets the card, and frees its memory.
   - It allocates a palette (the 16 PC colours, written through the aperture) and the font. The font goes from
     flash page 3 to the card by DMA channel 1 (ASPACE FLASH, WIDE grants).
   - It allocates an 80×30 text surface, mapped through the aperture, and clears it.
   - It sets layer 0 to it and turns the display on.

   If any of this fails, the BIOS says why on COM1 and goes on without the screen.
9. **The banner,** "OO-2 BIOS 0.1", on COM1 and the screen.
10. **The card table** (page 2): modules 0-14 probed by their ID bytes at `+$07F` (`$FF` is an empty slot). Each card
    gets its module, its ID and its name. A protocol card (DP_MAGIC at `+$080`) also gets its class, its firmware
    version and its memory in 64 KB units.
11. **The monitor** (page 1, in slot 0).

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
- **NMI** (Pause/Break on the keyboard) prints "Break at" and the address, then goes to the monitor.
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

## What R2 inherits

- **The splash** (design.md's page 8):
  - The text console is up before the banner, so the splash fits between `video_init` and the banner.
  - Its image comes from flash by DMA, as the font does (`font_dma`, ASPACE FLASH).
  - Its sound waits for the sound card's model (design.md's order of work, item 7).
- **The flash update:**
  - ROMCTL's FLWE and the flash's command set, run from RAM (bank 0 or the stack area), since the flash can't be
    read while it is being written.
  - The far call and the page layout above are what it rewrites.
  - Keep page 0's top 2 KB the system area's image.
- **The diagnostics** (pages 6-7, [diag.md](diag.md)):
  - They get the far call, the console, the timeouts and the card probe.
  - Their stages want the fault hooks of design.md's ["Fault injection"](design.md#fault-injection-for-the-diagnostics).
- **The jump table** is PROVISIONAL: R2 may add entries after `$FF001C` or change them, until OODOS 2.x freezes them.
- **Pages:** slot 2 is unused; pages 4-31 are free but for design.md's plan above.
