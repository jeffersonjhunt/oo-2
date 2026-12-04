# Plan: the OO-2's design spec

**Status: answered (2026-12-02); all six batches decided (the owner's dispositions below): the spec is complete.**
The kickoff ([hw/kickoff.md](../kickoff.md)) decided what the OO-2 is; the documents it starts from are ported
([PORTS.md](../../PORTS.md)). This plan says how the spec is written from them: where it lives, in what order, and
how each part is reviewed. The questions are at the end, each with a recommendation; the owner's answers are recorded
below them before any section is written.

## Where the spec lives

The ported [hw/design.md](../design.md) is rewritten in place, section by section, so its history carries on. A
section not yet rewritten keeps its OO-1 text under the port note. A rewritten section starts with
**"OO-2 (decided, date)"**. The register map is [backplane/bios/backplane.inc](../../backplane/bios/backplane.inc),
rewritten alongside: a section that defines registers changes the include in the same branch, so the two never
disagree.

What is OO-1 only is deleted when its section is rewritten, not kept beside the new text: the four 16 KB windows and
their registers, the window shadow, the 62-pin bus's record, DMA revision 1, the references to sound revision 2. The
history keeps them, and oo-1 v1.0.1 has them.

The spec says **what** a part does, not **which** part, as the owner set for the video and sound cards ("assume the
hardware can be built to support those specs"). The exceptions are parts that are the design: the W65C816S, the
Si5351, the DS3231 and the ES5503, and (batch 5's dispositions, its 5) the serial card's TL16C552A and W65C22S, whose
register layouts software depends on.

## The sections, in order

Each batch is one branch, written, then reviewed by the owner, then merged before the next starts, because each sets
what the next builds on. Batches 4 and 5 can be written side by side once batch 3 is merged.

| Batch | Sections | What each decides | Rewrites |
|---|---|---|---|
| **1. The frame** | Goals and overview | the kickoff, as the spec's opening: what the OO-2 is, its modes (native, Apple IIe, a SNES mode reserved) | Goals, Overview |
| | CPU and clocks | the W65C816S; 10.23 MHz from the Si5351, the Apple II domain at 1.02 MHz, the SNES domain reserved; native and emulation mode; the bank-byte latch; VDA and VPA to skip wait states; the machine file's clock lines | CPU and clocks; clock-8mhz.md's "Later" section becomes the design |
| | The memory map | 16 MB of RAM; the top 1 MB's layout (ROM, I/O, the 512 KB video aperture, what's left); bank 0 (vectors, direct page, stack); the boot shadow; where Apple IIe mode's 128 KB sits; the SNES mode's map reserved; how DMA reaches the RAM under the top megabyte | Memory, Physical memory, Native mode's windows (deleted), Future: a 65C816 |
| **2. The machine's core** | The bus | the new bus as is; the wait-state budget at 10.23 MHz; the reserved /ML pin and second bus-master slot | Backplane Signals, Module decode |
| | Interrupts | vectored IRQs, NMI, ABORT; per-CPU routing reserved | Interrupts |
| | The north bridge | rewritten for the 65C816: the timebase, the random number chip, the RTC; whether the common hole survives a flat map; mode switching; the boot ROM's shadow | North bridge registers, revisions 3 and 4, Real-time clock, Boot |
| | DMA | the eight-channel controller with 24-bit addresses, over 16 MB | DMA |
| **3. The device protocol** | One protocol for the smart cards | identification, the memory-size register, the command area, the event queue, DMA in and out, two firmware images; which cards take it (video, sound, Ethernet, the OO-AP; whether SD does) | new section |
| **4. The big cards** | Video | 8 MB; the 512 KB surface aperture and its contract; the register model; draw commands; Apple II modes; the SNES mode reserved | Video, video-rev2.md, video640.md, sprites640.md, video-card-hw.md |
| | Sound | 8 MB; revision 3 on the device protocol; MOD playback; the SNES sound reserved | Sound |
| **5. The other cards and modes** | Storage, serial, USB, console, bus spy | carried over, with what changes | Storage, Input and Ports, Front Panel |
| | Apple IIe mode | the IIgs-style mode on a 65C816 | Apple II Mode |
| | The OO-AP | its OO-2 port, as the math coprocessor | ooap-design.md's OO-2 parts |
| | The diagnostics | per card, from the same plan | diag.md |
| **6. Into the emulator** | Emulator | `oo-2.machine`; the 65C816 core's requirements; the device models to write; what the test API needs | Emulator |

Open Questions, at the end of design.md, is rewritten as batch 6 closes: the OO-1's become the OO-2's or go.

## How each batch is reviewed

These are documents, so the review is proportionate. I draft a batch; one check pass compares it with the kickoff and
the batches already merged, and lists any contradiction; the owner reads it and gives a disposition on each open point;
then merge. No test gates. Every new name in backplane.inc must appear in the batch's text, and every register in the
text must be in backplane.inc: a short check script, run by hand on each batch.

## The emulator in parallel

The 65C816 core in ooe-6502 depends only on the CPU (batch 1), not on the map or the cards. It can start once batch 1
is merged, alongside batches 2 to 5. It is ooe-6502's largest single piece of work, so starting it early shortens
the road to the OO-2 booting. It is tested against public 65C816 test suites, as the 6502 core is against Harte's and
Dormann's.

## Questions

1. **The spec is design.md, rewritten in place,** section by section, its history carried on. *Recommended* (the
   other way is a new file beside the ported one, which leaves two documents saying different things).
2. **OO-1-only material is deleted when its section is rewritten,** not kept beside the new text. *Recommended:* the
   history and oo-1 v1.0.1 keep it.
3. **The register map stays `backplane/bios/backplane.inc`,** rewritten section by section with the text. *Recommended:*
   the OO-2 still has a backplane, and the name keeps its history.
4. **The spec names what a part does, not the part,** except the W65C816S, the Si5351, the DS3231 and the ES5503.
   *Recommended.*
5. **Six batches in the order above,** each merged on the owner's word before the next; batches 4 and 5 side by side
   after 3. *Recommended.*
6. **The review:** a draft, one consistency pass against the kickoff and the merged batches, then the owner's read
   and dispositions; no test gates; the register-name check by hand. *Recommended.*
7. **The 65C816 core starts in ooe-6502 when batch 1 is merged,** tested against public 65C816 test suites.
   *Recommended.*
8. **Batch 1 starts now,** once these are answered. *Recommended.*

## The owner's answers

**2026-12-02, the owner: "as recommended, start batch 1".** Questions 1-8 are answered as recommended: design.md
rewritten in place; OO-1-only material deleted as its section is rewritten; the register map stays backplane.inc; the
spec names what a part does except the four named parts; six batches, each merged on the owner's word; the review
without test gates; the 65C816 core starts in ooe-6502 when batch 1 is merged; batch 1 starts now.

## Batch 1's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 1's sixteen open points (spec/batch1): every one as recommended, except point 3,
which is replaced.

1. The top megabyte: the aperture at `$F00000` (512 KB), I/O at `$F80000` (64 KB, 4 KB a module ID), 192 KB
   reserved, the ROM's region at `$FC0000` (256 KB). As recommended.
2. ROM B, the game cartridge, dropped; a later cartridge card takes the reserved range. As recommended.
3. **Replaced: the banked ROM.** Nothing leaves the ROM. The CPU card's flash is 2 MB, 32 pages of 64 KB;
   `$FF0000-$FFFFFF` is always page 0, the BIOS core (the vectors the boot shadow reads, the jump table, interrupt
   entry, the page switch); `$FC0000-$FEFFFF` is three 64 KB slots, each with a page register in the north bridge
   (batch 2). DMA reads any page directly. Code in a slot never switches its own slot out, cross-page calls go
   through the fixed page, and interrupt handlers never live in a slot; the flash tool and the emulator's flash
   model learn pages. The page-by-page layout is batch 2's or the ROM work's.
4. Bank 0's top 2 KB (`$00F800-$00FFFF`) the system's. As recommended.
5. The boot shadow: reads of bank 0 from the ROM at reset, writes to RAM, turned off by the ROM. As recommended.
6. OODOS 1.x programs in bank 0, one at a time. As recommended. *(Reversed by the owner, 2026-12-04: the OO-2 runs no OO-1 software; [the kickoff's 12](../kickoff.md#how-the-work-goes).)*
7. An OO-1 I/O view for 1.x programs left to OODOS E1 with batch 2. As recommended. *(Reversed by the owner, 2026-12-04: the OO-2 runs no OO-1 software; [the kickoff's 12](../kickoff.md#how-the-work-goes).)*
8. Apple IIe mode in the OO-1's banks (`$00-$05`, `$0E`), the bank byte ignored. As recommended.
9. DMA reaches the RAM under the top megabyte by a channel bit; batch 2 chooses the line. As recommended.
10. The SNES clock reserved on the Si5351A's PLL B and output 2. As recommended.
11. The SNES clock lines as comments in `oo-2.machine` until ooe-6502 has the domains. As recommended.
12. The 4:3 PHI2 shape kept at 10.23 MHz, the bank byte's setup to check. As recommended.
13. The corrected read budget (I/O about −6 ns, ROM about 39 ns; one wait state each). As recommended.
14. 16 MB of 8 ns SRAM: check the 2M × 16 grades, else eight 1M × 16 (batch 2). As recommended.
15. clock-8mhz.md cut to the OO-2's clock record. As recommended.
16. MOD playback stays in the sound card's first OO-2 firmware (the kickoff's 16); the kickoff's "None of these is in
    the first OO-2" now names it as the exception.

## Batch 2's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 2's twenty open points (spec/batch2): every one as recommended.

1. The north bridge's register map at `$F8D000`, the OO-1's offsets kept where they can be, ID `$D5`.
2. A module's 4 KB block: the OO-1's 128 bytes first, the ID byte at `+$7F`, A0-A11 decoded in full; `+$080-$FFF`
   left for batch 3.
3. The interrupt poll answers on D(ID) across D0-D15, as the DMA request poll does.
4. /TOPRAM, on spare RSV0, for the RAM under the top megabyte; the Console card and the bus spy may drive it too.
5. /ML on RSV1, and the second bus master's /BREQ2 and /BGNT2 on BR0 and BR1; BR2 stays reserved. **This gives up
   the OO-1's reserved bridged-expansion-bus contacts (BR0-BR2) for SMP:** a bridged expansion bus, if ever wanted,
   needs contacts of its own. The second bus-master slot is the one beside the CPU card.
   **Corrected 2026-12-02, the owner:** the dual CPUs (the kickoff's 19) are on one card, a dual-CPU card replacing
   the single CPU card, so point 5 is reversed: no SMP contacts, BR0-BR2 reserved for the bridged expansion bus
   again, RSV1 spare. The arbitration, the lock and the per-CPU interrupts are the CPU card's; the north bridge keeps
   `$40-$4F`.
6. Vectored IRQs in native mode only: IVBASE + 4 × ID, entry 15 spurious, fixed priority lowest ID first, no mask
   in the bridge; IRQWHO for emulation mode.
7. EMUCTL: IOVIEW, SYSRO and ABORT, 0 at every reset; their use is OODOS E1's. *(Removed 2026-12-04, the owner: EMUCTL is gone and `$03` is free.)*
8. The common hole dropped as a remap; its RO kept in kind as SYSRO. *(SYSRO removed 2026-12-04, the owner.)*
9. SYNC carries VDA AND VPA; VDA and VPA not on the backplane; VPB kept.
10. BOOTCTL's SHADOW can only be written to 0.
11. ROMPG0-ROMPG2 reset to pages 1, 2 and 3; ROMCTL's FLWE; a 16-bit flash; the page layout a starting point for
    the ROM work.
12. WAIT0-WAIT3 dropped: one fixed I/O wait state, more by /WAIT.
13. Aperture reads take one built-in wait state, writes none (batch 1's zero-wait hit changed); batch 4 may win it
    back on the card's RTL.
14. /WAIT sampled 28 ns before the PHI2 fall; a zero-wait cycle is stretched only by /WAIT held as a level before
    it. To check on the bench.
15. ABORTB driven by the bridge alone, for the system area's guard. *(Removed 2026-12-04, the owner: nothing drives ABORTB now; the pin is unused and reserved.)*
16. DMA: ASPACE and DSPACE at `$n3` and `$nB`, ID `$84`, COUNT kept at 16 bits, no built-in wait state but a
    flash read's.
17. The RAM card: eight 1M × 16 8 ns parts (no 8 ns 2M × 16 found, 2026-12-02).
18. The millisecond mirror (MIRCTL) and the tick hook's divider (TBDIV) carried.
19. TBSUB in native cycles, 0-10,227.
20. A SNES mode's way back (a hard reset, or an NMI the bridge takes) left to the SNES mode's design.

## Batch 3's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 3's twenty-two open points (spec/batch3): every one as recommended.

1. Video, sound, Ethernet and the OO-AP take the protocol; SD, USB, serial, the console and the Disk II stay
   register cards.
2. The rings live in the card's block, with a doorbell, not in host RAM fetched by DMA.
3. The block: the card's own registers at `+$000-$07F`, the protocol's at `+$080-$0BF`, a second queue reserved at
   `+$0C0-$0FF` and `+$100-$3FF`, the command ring (1 KB) at `+$400`, the event ring (2 KB) at `+$800`.
4. Identification: DP_MAGIC "DP", DP_VERSION, DP_CLASS, DP_VENDOR `$4F4F` and DP_DEVICE, 64 feature bits.
5. The command record: a 4-byte header (opcode, LEN, tag 1-255, QUIET and FENCE); opcodes `$00-$1F` common,
   `$20-$EF` the class's, `$FF` the wrap.
6. Ordering: one REPLY each, in order, room kept for it; one transfer open per card, a second one waits; XABORT a
   CTRL strobe.
7. The event record: an 8-byte header with the card's ms stamp; LOST in order when events drop.
8. Handles chosen by the host, 16 bits; offsets checked (`E_RANGE`).
9. Surfaces: handles with an aperture address; MEM_HOST hands one to the host, naming it hands it back; `E_APERTURE`.
10. /RESET and CTRL's RESET keep card memory and handles; FREEALL at OODOS's cold boot; FWRESTART empties it.
11. Firmware: an on-trial boot with fallback (FELLBACK), the `OOFW` header, the card working on during an update,
    the bus front end answering through a restart.
12. READY within 250 ms of power-on; the ROM waits up to 1 s.
13. Video's registers name surfaces by handle; the protocol's transfers replace PADDR/PSTEP (batch 4 decides the
    details).
14. Sound's typed loads become handles, its numbers kept in the class's ranges, JAM in its own codes (batch 4).
15. The OO-AP: scalar registers kept, jobs through the ring, vector memory as handles, its top-megabyte range dropped
    (batch 5).
16. Errors: `$01-$3F` the protocol's (sound's numbers kept, 10 not reused), `$40-$7F` the class's; a too-long command
    refused (`E_LENGTH`), a short one read with 0s.
17. Versioning: grow-only, in the house's way.
18. Multiple clients: OODOS owns the cards with one queue pair; a second CPU's pair reserved, not designed.
19. The class feature bits for sound and video (MOD, SNES reserved) proposed for batch 4.
20. The `DP_` names, offsets and values, and `IO_BLOCK`.
21. DMA channels: video 1, sound 2, the OO-AP 4 under OODOS, Ethernet's with its card.
22. The emulator implements the protocol once, as a base for the card models (batch 6).

## Batch 4's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 4's twenty-four open points (spec/batch4): every one as recommended.

1. The cards' IDs: video `$93`, sound `$A3`.
2. DP_DEVICE `$0093` and `$00A3`.
3. APBASE read-only and the card's: the aperture one 512 KB run of card memory; `$FFFF` on a card mapping by pages.
4. The pitch rule (width × bits, rounded to 16 bits); bitmap 640's rows 640 bytes; scrolls wrap at the surface.
5. Surface formats I1, I4, I8 and RGB444; `$80-$8F` for the SNES mode.
6. PAL, SPRTAB, SPRIMG, MAP, TILE and SPLASHSRC take handles; only a bitmap layer's MAP needs a surface of its
   format; SURFBAD.
7. Freeing a displayed handle: the name free at once, its memory kept until no latched register reads it.
8. Video's commands and numbers (SURF_, RECT_, the `$4x` draws, VSYNC, APPLE_CHARS), BLIT's and DRAWTEXT's
   flags, the features DRAW, APPLE and SNES.
9. No video class events in version 1.
10. The splash's image from system flash page 8 by DMA; batch 2's pages 9-11 free.
11. The IIe's character set by APPLE_CHARS, kept in the card's memory until FWRESTART.
12. A SNES mode would put `$2100-$213F` at the video block's `+$000-$03F` (reserved only).
13. No zero-wait aperture read promised; the one wait state stays.
14. video-card-hw.md's parts an example build, not the spec; the LFE5U-45F planned for the OO-2's card.
15. FWRESTART restarts the FPGA's soft core only; a new bitstream loads at power-on.
16. Sound's handles: a load needs a free handle; effects stay numbered; a stream's ring size explicit; the sample
    effect and the sample instrument carry a handle.
17. E_KIND `$41`; MEM_WRITE, MEM_FILL and MEM_COPY into a typed object refused.
18. READ clear on sound: MEM_READ refused.
19. INFO `$A0`, BOOTSOUND `$62`, revision 3's device commands onto the protocol's; features byte 3 TONE, SIDMODEL,
    FWUPDATE, MOD and SNES.
20. MOD by the firmware's mixer, not the ES5503; the four-channel ProTracker family and 15-sample files;
    MOD_PLAY's LOOP, NTSC and SMOOTH; MOD_POSITION and MOD_ENDED.
21. The SNES sound core reserved: `$9x`, the ports at `+$000-$003`.
22. video-rev2.md a stub; video640.md and sprites640.md deleted; video-card-hw.md rewritten.
23. clock-8mhz.md's video section moved into video-card-hw.md, a pointer left.
24. Batch 5 merges after batch 4 and resolves the header notes and its own video references.

## Batch 5's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 5's twenty-six open points (spec/batch5): every one as recommended. Point 14 came
out as a grant cycle on the bus's existing lines, not a new contact (below); points 16 and 22 meet batch 4's
DP_DEVICE rule, so the OO-AP's DP_DEVICE is `$0051`, its ID byte, as video's `$0093` and sound's `$00A3`.

1. The SD card at `$F87000`, still a register card, ID `$72`.
2. The SD word port: WIDE grants through DATA, DATAW at `$14-$15`, IDENTIFY's flag bit 2.
3. The Disk II at `$F8C000`, ID `$C1`; 5 native cycles a step, 320 a byte.
4. The serial card at `$F86000`, ID `$61`; /WAIT only for back-to-back accesses (the strobe's timing confirmed on
   the bench).
5. The TL16C552A and the W65C22S added to the named carried parts.
6. The USB card at `$F8B000`, ID `$B2`, with four gamepads (PAD0-PAD3, PADS, IEN bit 4).
7. The gamepads' bit order our own (the d-pad, then A, B, X, Y, L, R, Select, Start); a SNES mode translates.
8. `$C019` counted by the north bridge in the mode's own cycles; batch 4's Video text agrees.
9. Entering Apple IIe mode by the ROM's launcher: check, copy by DMA, zero-fill, quiet the cards, write APPLE.
10. The emulation-mode differences (read-modify-write on a soft switch among them): documented, nothing changed in
    the bridge.
11. No guard against XCE in Apple IIe mode, as on the IIgs.
12. The IIe images' names: IIE_PAGE, IIE_IMAGE_SIZE, IIE_CHARS_PAGE, IIE_CHARS_SIZE; IIE_CHARS_BLOCK gone.
13. The Console card at `$F8E000`, ID `$E2`, 24-bit addresses, the TOPRAM bits.
14. **The bus grant:** the Console card and the bus spy ask by RDY; the CPU card's arbiter grants by an **external
    grant** cycle, /DMA and /IACK low with PS0-PS3 `0xE` (/MEM high), outside a DMA take and a CPU's lock (MLB), and
    starts no take until RDY is released. The requesting master sees it on lines every slot has; it can't be taken
    for the DMA request poll (always `0x8`), a fly-by grant (/IACK high) or an idle cycle (/DMA and /IACK high, and
    the CPU card drives both at all times). So the proposed /XGNT is dropped and RSV1 stays spare; batch 2's text,
    the line table and modules.md's rows say so.
15. The bus spy's live trace needs a latch and a FIFO, or is taken step by step: its board design's choice.
16. The OO-AP's identity: `$F85000`, ID `$51`, DP_CLASS 4, 256 KB (DP_MEMSIZE 4); DP_DEVICE `$0051` by batch 4's rule.
17. The OO-AP's JOB command, `$20`, LEN 24.
18. The OO-AP's resident microcode as the protocol's firmware; overlays by UCLOAD, `$30`.
19. The OO-AP's own registers kept at their offsets, a TEXT buffer at `$40-$5F`; "OAP" dropped.
20. The OO-AP's class errors (`$40-$45`) and features (JOBS, OVERLAYS, DOUBLE reserved).
21. The OO-AP's discrete build on a private ribbon, using none of BR0-BR2.
22. DP_DEVICE numbered by a rule shared by the OO-2's own cards: batch 4 chose the ID byte, and the OO-AP follows.
23. Ethernet a placeholder: its ID, channel and DP_DEVICE with the card.
24. diag.md the OO-2's diagnostics plan, per stage and card; its detail the ROM work's.
25. NB_IRQ_SD, NB_IRQ_OOAP and NB_IRQ_CONSOLE; ID 5 added to Interrupts' priority list.
26. The Emulator section left for batch 6.

## Batch 6's dispositions (2026-12-02)

**The owner, 2026-12-02,** on batch 6's twenty open points (spec/batch6): every one as recommended. With them the six
batches are decided and the spec is complete. The random source's chip (its Q1) is decided too: the OO-1's ATECC608B,
kept in kind by the kickoff's 8.

1. `oo-2.machine`'s master is oo-2's `machine/oo-2.machine`, copied into each kit; ooe-6502 keeps a proof copy with
   its own test ROM until the first kit.
2. The kit `oo2/<version>/`, shaped as `oo1/1.0`: the whole 2 MB image, its halves, its labels, a MANIFEST; no card
   firmware; the IIe images the user's.
3. `space=io` as 4 KB blocks at `$F80000` under `northbridge oo2`, Apple IIe mode's `$C000` page moved past it; the
   OO-1 kit unchanged.
4. The flash in a `rom` space of its own, 21-bit offsets, reached by the bridge's pages and DMA's FLASH; the model
   sized by its line.
5. Eight `ram` lines, one a part, and `topram` on the part under the top megabyte.
6. New types `dpvideo`, `dpsound` and `ooap`; `rev=` for DMA 4, SD 2, USB 2 and the Console card 2.
7. Built-in wait states given by the bridge with each route, the CPU's and DMA's.
8. The core's item 4 (bank 0's route, the E pin) built with item 1; ABORT and the Debugger in M2.
9. ABORT as the chip does it: registers put back, the instruction's own address pushed, its other writes kept.
10. EXAM and DEP timeless while halted; the external grant and its idle cycle in the trace only.
11. No aperture misses modelled until the video card's RTL.
12. The protocol's base from `sound_card3`'s front end, `sound_fw`'s record handling shared; firmware slots kept across
    a power cycle.
13. The order of work: M1-M5, then the kit's ROM booting; sound, Apple IIe mode, the fault hooks and the OO-AP after.
14. "Done": the kit's ROM boots to its banner on the screen and COM1, finds the cards, takes the keyboard at its
    monitor and reads the SD boot sector.
15. The test API 0.2.0, additive; the fault overlays moved into it.
16. The fault hooks by diagnostic stage, built with the ROM's diagnostics.
17. The SNES domains reserved, with the scheduler's per-access cycle lengths noted.
18. Out of scope: the web page, the Mac client, the bus spy's model, timing inside a cycle.
19. Open Questions closed: the OO-1's answered or carried, the OO-2's six listed.
20. The whole-spec consistency findings fixed on spec/batch6.
