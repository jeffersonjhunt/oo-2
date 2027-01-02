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
it, and the diagnostics' NB4 is retired; the kit is `oo2/0.6`. BIOS 0.7 adds [the OS boot](#the-os-boot) (the owner,
2026-12-04: "start the ROM boot step"), OODOS 2.x's decision D7: `BOOT.BIN` from the SD card's FAT volume, called with
[a boot record](#the-boot-record), the monitor's `S`, and five of the jump table's entries [frozen at OODOS
2.0](#the-jump-table); the kit is `oo2/0.7`. BIOS 0.8 makes `BIOS_MONITOR` and `BIOS_APPLE` safe to call after a
booted system has taken bank 0 ([leaving to the ROM](#leaving-to-the-rom)); the kit is `oo2/0.8`. BIOS 0.9 fixes the
IRQ handlers, which didn't keep Y ([decision 32](#bios-09-y-kept)); the kit is `oo2/0.9`. BIOS 0.10 drives the USB
card's revision 3, `$B3`, whose Caps Lock is the card's own, read and set by KBCFG's bit 6
([decision 34](#bios-010-usb-caps)); the kit is `oo2/0.10` (superseded the same day). BIOS 0.11 takes the USB card
back at `$B2`, whose Caps Lock is now its firmware's feature (firmware 1.1, LOCKS), and takes every card at its
revision or later ([decision 37](#bios-011-usb-fw)); the kit is `oo2/0.11`. BIOS 0.12 fixes the monitor's dump,
which started again from `000000` after a dump to `FFFFFF` ([decision 41](#bios-012-dump-wrap)); the kit is `oo2/0.12`.
BIOS 0.13 is 0.12's code, for a kit whose machine file has the OO-AP's line ([decision 43](#bios-013-ooap)); the kit
is `oo2/0.13`. BIOS 0.14 and 0.15 are the same code again, for the USB card's firmware 1.2 and the video card's
firmware 1.1 in the machine file ([decisions 44](#bios-014-usb-fw12) and [45](#bios-015-video-fw11)); the kits are
`oo2/0.14` and `oo2/0.15`. BIOS 0.16 is for the dual-816 CPU card ([decision 46](#bios-016-dual-816)); the kit is
`oo2/0.16`. BIOS 0.17 takes the north bridge's revision 7
([decision 47](#bios-017-nb-rev7)); the kit is `oo2/0.17`. BIOS 0.18, the version `bios.inc` has now, is for the video
card's firmware 1.2 and the sound card's 1.1, both cards with 32 MB, in the machine file
([decision 48](#bios-018-cards-32mb)); the kit is `oo2/0.18`.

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

BIOS 0.7's (the owner, 2026-12-04, "start the ROM boot step", OODOS 2.x's decision D7 as recommended, in oodos's
[`hw/future/oodos2.md`](https://github.com/jeffersonjhunt/oodos/blob/4ac36893d4b4126351bb2aa6983ad13de7eb2b10/hw/future/oodos2.md); it ends decision 4's "no OS boot in R1"):

26. **The freeze:** the five entries OODOS 2.x uses, `BIOS_COLD`, `BIOS_MONITOR`, `BIOS_VERSION`, `BIOS_DIAG` and
    `BIOS_APPLE`, are frozen at OODOS 2.0; the rest stay the ROM's, PROVISIONAL ([the jump table](#the-jump-table)).
27. **The boot:** after the banner the ROM loads `BOOT.BIN` from the SD card's FAT volume through the card's MOUNT and
    LIST, as the OO-1's ROM booted OOLDR; a key skips it to the monitor ([the OS boot](#the-os-boot)).
28. **The boot record:** the ROM calls the loaded file with a 24-bit pointer to a record of a fixed, versioned layout,
    a length word first: the ROM's version, the RAM's size, the card table, the boot device and unit, the Console
    card's switches, whether the screen is up. OODOS treats it as advice, not state ([the boot
    record](#the-boot-record)).
29. What D7 left open is the ROM's, **PROPOSED** here with its reasons: the window and its key, the failures' words,
    where `BOOT.BIN` goes and how large it may be, the call's registers, the record's place and its bytes, and the
    monitor's command. The kit is `oo2/0.7`; the banner says "OO-2 BIOS 0.7". `oo2/0.1` to `oo2/0.6` stay as they are.

BIOS 0.8's (the owner, 2026-12-04, approving the open point OODOS's S2 raised: oodos's [`hw/future/s2-boot.md`](https://github.com/jeffersonjhunt/oodos/blob/2ca339765b8b4c90b0650880a84f21a685e61eef/hw/future/s2-boot.md#leaving-to-the-rom-an-open-point-for-oo-2),
"Leaving to the ROM"):

30. **`BIOS_MONITOR` and `BIOS_APPLE` after a take-over:** both copy the system area's image into bank 0 again, set
    IVBASE back, turn off the interrupt sources the BIOS doesn't serve, set the BIOS's stack and direct page, and arm
    COM1's and the USB keyboard's interrupts, as the cold boot does (one copy of that code, shared), before they go
    on; `BIOS_MONITOR` then starts the sound card and the screen again. `BIOS_APPLE` looks for its image first with
    no RAM of the BIOS's, so a refusal changes nothing the caller owns. The entries keep their addresses, registers
    and meaning ([leaving to the ROM](#leaving-to-the-rom)).
31. The kit is `oo2/0.8`; the banner says "OO-2 BIOS 0.8". `oo2/0.1` to `oo2/0.7` stay as they are.

<a id="bios-09-y-kept"></a>BIOS 0.9's (the owner, 2026-12-05, approving the fix of a bug found in the work on oocc,
whose test harnesses run programs under the ROM):

32. **The bug:** the vectored IRQ handlers' entry (`IRQ_IN`, `irq_serial` for COM1 and `irq_usb` for the USB card)
    saved A and X at 16 bits and D, then went to 8-bit registers (`SEP #$30`), which clears the high bytes of X and
    Y; Y was never saved, so the interrupted code got Y back with its high byte 0. An `MVN` or `MVP` can be
    interrupted between bytes and resumes from A, X and Y, with Y the destination: a key or a COM1 byte arriving
    mid-copy sent the rest of the copy to the wrong page, and any code holding a 16-bit Y was exposed. Only code
    running while the ROM's handlers are installed (the monitor and what it runs, before `BOOT.BIN` takes over)
    could meet it; OODOS 2.x installs its own handlers. **The fix:** the handlers keep A, X and Y at 16 bits, and
    D (`pha`, `phx`, `phy`, `phd` in; `pld`, `ply`, `plx`, `pla` and `RTI` out); P, the widths among it, comes back
    by `RTI`, and the data bank isn't used. The ROM's other entries were checked for the same fault and keep what
    the interrupted code needs, or never go back to it ([the rules the code keeps](#the-rules-the-code-keeps)).
33. The kit is `oo2/0.9`; the banner says "OO-2 BIOS 0.9". `oo2/0.1` to `oo2/0.8` stay as they are.

<a id="bios-010-usb-caps"></a>BIOS 0.10's (the owner, 2026-12-05, "as recommended": the USB card's revision 3,
[plans/usb-caps.md](https://github.com/jeffersonjhunt/oo-2/blob/6b3c43824683c97638d0314ef97d77b1adec3611/hw/plans/usb-caps.md) and design.md's [Caps Lock, revision 3](design.md#caps-lock-revision-3)).
**Decisions 34-36 were superseded on 2026-12-05 by BIOS 0.11 ([decisions 37-40](#bios-011-usb-fw)):** the owner, "a
firmware feature shouldn't spend an ID revision"; the card is `$B2` with firmware 1.1. Their text is kept as it was:

34. **The USB card is revision 3, `$B3`,** the only one the ROM drives, as each card has one revision in the ROM: the
    boot's key wait, the boot's set-up of the keyboard (step 6), the flash update's Pause/Break, the card table's
    name and the diagnostics' U1 (and stage 13's title) look for `$B3`. A revision 2 card (`$B2`) is a card the ROM
    doesn't drive, as an unknown ID is: no keyboard at the boot, U1 fails on its ID. *(Superseded 2026-12-05 by BIOS
    0.11, decision 37: the owner, "a firmware feature shouldn't spend an ID revision"; the card is `$B2` with
    firmware 1.1.)*
35. **KBCFG is written read-modify-write,** since its bit 6 is Caps Lock on revision 3 and a write sets it: the boot
    ORs in Pause/Break's NMI, the flash update clears and sets that bit alone, and Apple IIe mode's quiet step
    writes KBCFG with Caps Lock kept and the rest 0 (the layout US, Pause's NMI off, as before). Caps Lock is never
    written by the ROM, and the card drives its light; the ROM never wrote LEDS and doesn't now. *(Superseded
    2026-12-05 by BIOS 0.11, decision 39: the owner, "a firmware feature shouldn't spend an ID revision"; the card is
    `$B2` with firmware 1.1, Caps Lock in LOCKS.)*
36. The kit is `oo2/0.10`, its machine file's `usb` line `rev=3`; the banner says "OO-2 BIOS 0.10". `oo2/0.1` to
    `oo2/0.9` stay as they are, with `rev=2`. *(Superseded 2026-12-05 by BIOS 0.11, decision 40: the owner, "a
    firmware feature shouldn't spend an ID revision"; the card is `$B2` with firmware 1.1. Kit `oo2/0.10` is retired
    in ooe-6502 once nothing boots it.)*

<a id="bios-011-usb-fw"></a>BIOS 0.11's (the owner, 2026-12-05, "as recommended, build the redo":
[plans/firmware-versions.md](https://github.com/jeffersonjhunt/oo-2/blob/1cc53a5dc7d252a232af5ccad74060defad900c2/hw/plans/firmware-versions.md), its question 6; design.md's [a card's firmware version and
features](design.md#a-cards-firmware-version-and-features) and [the USB card's firmware](design.md#the-usb-cards-firmware)):

37. **The USB card at `$B2` or any later revision (`$B2`-`$BF`),** in the five places 0.10 changed: the boot's key
    wait, the keyboard's set-up (boot step 6), the flash update's Pause/Break, the card table's name and the
    diagnostics' U1 (stage 13's title "USB $B2, SERIAL $61, PANEL $E2"). A later board revision only adds, so the ROM
    drives it as revision 2. This replaces decision 34's "each card has one revision in the ROM". (bios.inc's
    `CARD_AT_LEAST` makes the test.)
38. **The card table names each card by its type and a revision at least the ROM's own** (cards.s's `names`): serial
    `$61`-`$6F`, SD `$72`-`$7F`, video `$93`-`$9F`, sound `$A3`-`$AF`, USB `$B2`-`$BF`, Disk II `$C1`-`$CF`, the
    Console card `$E2`-`$EF`, and likewise the DMA controller, the north bridge and the OO-AP. A card earlier than
    the ROM's is "unknown", as before.
39. **KBCFG stays read-modify-write** where 0.10 made it so (the boot ORs in bit 7; the flash update clears and sets
    bit 7 alone), which keeps bits 4-6 for the card's growth. The Apple IIe launcher's quiet step writes KBCFG 0 again
    (0.9's). **The ROM never touches LOCKS:** Caps Lock is as the card has it, on from power-up, through every reset.
    The ROM never wrote LEDS and doesn't now.
40. The kit is `oo2/0.11`, its machine file's `usb` line `rev=2 fw=1.1`; the banner says "OO-2 BIOS 0.11". `oo2/0.1`
    to `oo2/0.9` stay as they are, with `rev=2` and no `fw=` (the unversioned card).

<a id="bios-012-dump-wrap"></a>BIOS 0.12's (the owner, 2026-12-07, reporting the bug: "FFFFF0.FFFFFF start printing
data from 000000"):

41. **The bug:** the monitor's dump (`monitor.s`'s `dump`) ended a row when `m_step` said the dump was over, its
    address past the end or wrapped past `FFFFFF`, but then asked `m_after` again before the next row. After a
    dump's last byte at `FFFFFF` the address has wrapped to `000000`, which isn't past an end of `FFFFFF`, so the
    dump started again from `000000` and ran on until a key stopped it: `FFFFF0.FFFFFF`, `FFFFFF.FFFFFF`, any dump
    to `FFFFFF`. **The fix:** `m_step`'s carry alone ends the dump (kept through the row's text by `PHP` and `PLP`);
    the second `m_after` is gone. A key still stops a dump between rows, and a short last row's text still lines up
    under the others'. After a dump to `FFFFFF` the address is `000000`, so `.` goes on from `000000`. A deposit
    past `FFFFFF` (`FFFFFF: 01 02`) goes on at `000000`, as the address wraps: it was never a loop, and is kept.
42. The kit is `oo2/0.12`; the banner says "OO-2 BIOS 0.12". `oo2/0.1` to `oo2/0.11` stay as they are.

<a id="bios-013-ooap"></a>BIOS 0.13's (ooap's plan, APO2; the scope the owner agreed on 2026-12-19, "OO-AP scope
agreed"):

43. **The OO-AP in the machine file:** `machine/oo-2.machine`'s `ooap` line, a comment until now, is
    `ooap 5000-5FFF space=io name=ooap irq drq engine=hle hz=25000000`. The card is optional (the owner, 2026-12-06):
    the emulator fits it only when its OO-AP switch is on, and the switch is off by default, so module 5 is empty and
    the machine is 0.12's unless the card is asked for. The ROM's code is 0.12's; only the version moves, so the kit,
    `oo2/0.13`, has a version of its own. The banner says "OO-2 BIOS 0.13". `oo2/0.1` to `oo2/0.12` stay as they are.

<a id="bios-014-usb-fw12"></a>BIOS 0.14's (the owner, 2026-12-20, oo-2 issue 34: "Caps Lock is the keyboard's and the
computer's, not the USB card's"):

44. **The USB card's firmware 1.2 in the machine file:** the `usb` line is `rev=2 fw=1.2`, the card with no Caps Lock
    of its own ([design.md](design.md#the-usb-cards-firmware)): letters cooked by Shift alone, the Caps Lock key a
    key, LEDS's bit 1 only a light. The ROM never touched LOCKS or LEDS (decision 39), so its code is 0.13's; only
    the version moves, so the kit, `oo2/0.14`, has a version of its own. The banner says "OO-2 BIOS 0.14". `oo2/0.1`
    to `oo2/0.13` stay as they are.

<a id="bios-015-video-fw11"></a>BIOS 0.15's (the owner, 2026-12-20, oo-2 issue 36: bitmap 256's WIDE, a 320-wide 8-bit
picture doubled to fill the screen):

45. **The video card's firmware 1.1 in the machine file:** the `dpvideo` line is `fw=1.1`, the firmware with bitmap
    256's WIDE (CONFIG bit 3 on TYPE 3: 320 pixels across, doubled to 640; [design.md](design.md#bitmap-256-wide))
    and BANK surfaces (flags bit 2: held at a 64 KB bank's start; [design.md](design.md#bank-surfaces)), with
    DP_FEATURES's WIDE256 and BANK. The ROM never sets CONFIG bit 3 on a bitmap layer, so its code is
    0.14's; only the version moves, so the kit, `oo2/0.15`, has a version of its own. The banner says "OO-2 BIOS 0.15".
    `oo2/0.1` to `oo2/0.14` stay as they are.

<a id="bios-016-dual-816"></a>BIOS 0.16's (oo-2 issue 56, Dual-816 R1; the card is the owner's D1-D7 of 2026-12-26,
[design.md](design.md#the-dual-816-cpu-card)):

46. **The dual-816 CPU card:** the machine file is the card's ([design.md](design.md#the-dual-816-card-in-the-emulator)):
    `northbridge oo2 rev=6`, `dma ... rev=5` and CPU 1's `cpu w65c816s name=cpu1`, fitted only with the emulator's
    CPU 1 switch on (off by default, the owner's Q3), so the kit is `oo2/0.16` (Q7). The ROM:
    - **takes the card's chips** at their new revisions as well as the old: the card table names `$D6` and `$85`,
      and the diagnostics' NB1 and D1 take them, with STATUS's revision the ID's ([diag.md](diag.md#the-north-bridge-and-the-clock));
    - **tests CPU 1** in the diagnostics' NB9: started, seen counting, an IPI, LOCK0 shared with CPU 0; "not fitted"
      (SKIP) when SEEN doesn't come, and the run goes on;
    - **stops CPU 1** (`CPU1_STOP`, bios.inc: CPUCTL 0 on revision 6 or later, nothing on revision 5) before anything
      of its own runs where CPU 1 could be: at `BIOS_COLD`'s, `BIOS_MONITOR`'s and `BIOS_APPLE`'s start, before
      the system area (and for `BIOS_APPLE` the IIe's RAM) is written again; at the top of BRK's and NMI's entries,
      before anything is printed or the sound card quieted; on every way into the monitor (`monitor_entry`: BRK,
      NMI, a `BOOT.BIN` that comes back); and in
      the diagnostics' stage 0, as `BIOS_DIAG` may come from a system that left it running. Clearing RUN1 is the
      spec's way for the ROM ([design.md](design.md#cpu-1s-stop-and-the-locks)): CPU 1 is held in reset from its next
      cycle boundary and its locks are freed. A /RESET has already cleared CPUCTL, so on the boot's own path this
      changes nothing;
    - **its copies** (the Apple IIe image, the diagnostics' DMA) already waited for the terminal count, so they run
      unchanged alongside the CPU.

    The banner says "OO-2 BIOS 0.16". `oo2/0.1` to `oo2/0.15` stay as they are.

<a id="bios-017-nb-rev7"></a>BIOS 0.17's (oo-2 issue 74; the unit is the owner's eight decisions of 2026-12-31,
[design.md](design.md#revision-7-the-multiplier-and-divider)):

47. **North bridge revision 7, the multiplier and divider:** the machine file's north bridge is `northbridge oo2
    rev=7` (ID `$D7`), so the kit is `oo2/0.17`. The ROM:
    - **takes revision 7** as well as 5 and 6: the card table names `$D7`, and the diagnostics' NB1 takes it, with
      STATUS's revision 7 ([diag.md](diag.md#the-north-bridge-and-the-clock)); stage 7 is named "NORTH BRIDGE $D5,
      $D6, $D7";
    - **tests the unit** in the diagnostics' NB10: products, quotients and remainders at 16, 32 and 64 bits, both
      flags, the results past the width reading 0, and each CPU's own copy when CPU 1 is fitted; SKIP on revisions
      5 and 6;
    - **uses the unit nowhere else:** the BIOS's own arithmetic (the diagnostics' timing) stays in software, so the
      ROM runs the same on revision 6.

    The banner says "OO-2 BIOS 0.17". `oo2/0.1` to `oo2/0.16` stay as they are.

<a id="bios-018-cards-32mb"></a>BIOS 0.18's (ooe-6502 issue 185; the cards' 32 MB and the video firmware 1.2, the
owner, 2027-01-01, [design.md](design.md#scaled-columns)):

48. **The cards' firmware and memory in the machine file:** the `dpvideo` line is `fw=1.2 mem=32` (SCOLS) and the
    `dpsound` line `fw=1.1 mem=32` (long samples), so the kit is `oo2/0.18`. The ROM's one change: the diagnostics'
    sound self-test names its store "SOUND_T_STORE (THE STORE)", without a size, which is right on every kit (the
    owner, 2027-01-01). The banner says "OO-2 BIOS 0.18". `oo2/0.1` to `oo2/0.17` stay as they are.

## The build

`make -C backplane/bios` builds, from `core.s`, `monitor.s`, `boot.s`, `flash.s`, `cards.s`, `sd.s`, `splash.s`,
`bootsound.s`, `diag6.s` and `diag7.s` with `bios.cfg`:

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
  version 1, its lengths and its CRC-32 right, no more than 128 KB), and erased after it;
- the flash update's writer linked to run at `SECBUF` and no larger;
- the jump table (twelve entries) and the IRQ table are all JMLs, and the entries callers use at their addresses: the
  five frozen at OODOS 2.0, and `BIOS_BEEP` at `$FF0024` and `BIOS_STOP` at `$FF0028`;
- `BIOS_MONITOR`'s JML goes to `j_monitor`;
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
| 0 | `ROM_FIXED`, `$FF0000` | the core: the jump table, reset and the boot, the far call, the console (COM1 and the screen), the keys, the timeouts; at `$FFF800-$FFFFFF` the system area's image | 1,122 bytes of code and text, and the 2 KB image (BIOS 0.5: 4,028 bytes not `$FF` in all; BIOS 0.6: 4,014; BIOS 0.7: 4,123; BIOS 0.8: 4,569) |
| 1 | slot 0, `$FC0000` | the monitor and the flash update (`flash_update`), then the update's writer, which runs from `SECBUF`; the OS boot (`os_boot`, BIOS 0.7) | 2,929 bytes, and the writer's 446 (BIOS 0.7: 4,680 not `$FF` in all) |
| 2 | slot 1, `$FD0000` | the video card's console (`video_init`), the splash's start and end (`splash_poll`), the card table and the boot record's copy of it (`card_build`, BIOS 0.7); Apple IIe mode's launcher (`apple_find`, `apple_launch`, BIOS 0.5) | 1,729 bytes (BIOS 0.5: 3,260 not `$FF`; BIOS 0.7: 3,416; BIOS 0.8: 3,247, the image's check moved to page 0) |
| 3 | slot 1, `$FD0000` | the SD card (`sd_boot`; `boot_find` and `boot_load`, BIOS 0.7); the font at `$FD1000` (page offset `$1000`), which DMA reads from the flash | 636 bytes and the 4 KB font (BIOS 0.7: 5,299 not `$FF` in all) |
| 4-5 | none: DMA reads them, the launcher checks page 4 through slot 2 | erased (`$FF`) as built: the IIe images and their character sets, written by the flash update from the owner's files | |
| 6 | slot 1, `$FD0000` | the diagnostics' entry, stages 0-6 and their library ([diag.md](diag.md#the-pages)); the memory kernels, copied to `$00FB00` to run | 7,819 bytes, and the kernels' 597 |
| 7 | slot 2, `$FE0000` | the diagnostics' stages 7-14, the device protocol's library; the flash's sums at `$FEFFC0` | 17,117 bytes, and the 48-byte table (BIOS 0.6: 431 bytes fewer, NB4 and its 88-byte kernel gone) |
| 8 | none: DMA reads it | the boot splash's image (`splash.s`), linked at its flash offset, `$080000` | 31,795 bytes |
| 9-10 | none: DMA reads it | the splash's sound (`bootsound.s`), linked at its flash offset, `$090000`, on into page 10 | 82,426 bytes (BIOS 0.4) |
| 11-31 | | erased, free | |

Pages 2 and 3 are both linked in slot 1, so the drivers' slot is really switched. The monitor's `B` runs page 3 in
slot 1 and puts page 2 back after. The OS boot lives in page 1 for the same reason: it calls both driver pages, and
code in slot 1 can't far-call the other page of its own slot.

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

**Below the system area** the BIOS uses RAM only for the OS boot (BIOS 0.7): [the boot record](#the-boot-record) at
`$00F000-$00F3FF` (`BOOTREC`), and `BOOT.BIN` in bank `$01`. Both are rebuilt or reread at each boot, and both are
the booted system's to reuse once it has read them.

## The jump table

**Five entries are frozen at OODOS 2.0** (decision 26, OODOS 2.x's D7): `BIOS_COLD`, `BIOS_MONITOR`, `BIOS_VERSION`,
`BIOS_DIAG` and `BIOS_APPLE`, the ones OODOS 2.x uses to leave or to report the ROM. From OODOS 2.0 each keeps its
address, its registers and its meaning, and only grows, by the rule OODOS 2.x's interfaces keep ("interfaces only
grow", a caller testing a version with `>=`). OODOS 2.0 is released (tag `oodos-2.0`, the owner, 2026-12-05), so the
five are frozen now. **The rest are PROVISIONAL**
(decision 3): the BIOS's own entries for programs the monitor runs, changed freely, frozen or not as oo-2 chooses.
Each entry is four bytes (a JML) at `$FF0000`:

| Address | Name | Status | What |
|---|---|---|---|
| `$FF0000` | `BIOS_COLD` | **frozen at OODOS 2.0** | start again as at reset (the boot shadow aside) |
| `$FF0004` | `BIOS_MONITOR` | **frozen at OODOS 2.0** | the monitor, afresh, from either mode: the system area, IVBASE, the interrupts, the sound card and the screen set up again first, whatever a booted system did with them (BIOS 0.8: [leaving to the ROM](#leaving-to-the-rom)) |
| `$FF0008` | `BIOS_PUTC` | PROVISIONAL | A to the console, COM1 and the screen |
| `$FF000C` | `BIOS_GETC` | PROVISIONAL | wait for a key: A (COM1 or the USB keyboard) |
| `$FF0010` | `BIOS_KEYHIT` | PROVISIONAL | a key? carry set and A; carry clear if none |
| `$FF0014` | `BIOS_PUTHEX` | PROVISIONAL | A as two hex digits |
| `$FF0018` | `BIOS_FARCALL` | PROVISIONAL | the far call: `JSL`, then the target's 3-byte address and its flash page |
| `$FF001C` | `BIOS_VERSION` | **frozen at OODOS 2.0** | A the major version, X the minor |
| `$FF0020` | `BIOS_DIAG` | **frozen at OODOS 2.0** | the diagnostics, A the options (bit 0 the interactive tests, 1 the loop, 2 the full run), from either mode; never back, but with carry set when pages 6-7 hold none (R2b) |
| `$FF0024` | `BIOS_BEEP` | PROVISIONAL | a beep on the sound card: 800 Hz for A x 10 ms (A = 0: 250 ms), the card's default volume; it doesn't wait for the beep's end. Carry set: no card up, or the card refused it (BIOS 0.4) |
| `$FF0028` | `BIOS_STOP` | PROVISIONAL | stop every sound the card plays (DP_STOP): the beep, the bell, the splash's sound. Carry set: no card up, or refused (BIOS 0.4) |
| `$FF002C` | `BIOS_APPLE` | **frozen at OODOS 2.0** | [Apple IIe mode](#apple-iie-mode), A the image (0-3, or `$FF` the first there is); never back, but with carry set when there is no such image, having said so (BIOS 0.5); safe after a take-over, a refusal changing nothing of the caller's (BIOS 0.8: [leaving to the ROM](#leaving-to-the-rom)) |

R2a adds none: the splash and the flash update are the BIOS's own, reached from the boot and the monitor. R2b adds
`BIOS_DIAG`, the hand-off OODOS 2.x's `DIAG` will use. BIOS 0.4 adds `BIOS_BEEP` and `BIOS_STOP`, as the OO-1's
BIOS had them (its `$C818`: 800 Hz, A x 10 ms); like the rest they are PROVISIONAL. `BIOS_PUTC` of BEL (`$07`) rings
the card's bell ([the sound card](#the-sound-card)). BIOS 0.5 adds `BIOS_APPLE`, the ROM's entry into Apple IIe mode that
design.md's ["Entering it"](design.md#entering-it) has OODOS 2.x reach, as OODOS 1.x's `APPLE2` reached the OO-1's
`$C806`; frozen at OODOS 2.0 since BIOS 0.7, with `BIOS_COLD`, `BIOS_MONITOR`, `BIOS_VERSION` and `BIOS_DIAG`. BIOS 0.7
adds no entry: [the OS boot](#the-os-boot) is the ROM's own, reached from the reset and the monitor, and what it
hands the booted system is [the boot record](#the-boot-record), not an entry. BIOS 0.8 adds none either: it makes
`BIOS_MONITOR` and `BIOS_APPLE` safe to call once a booted system has taken bank 0 ([leaving to the
ROM](#leaving-to-the-rom)).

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
   - ROMCTL is cleared (no flash writes);
   - the timebase's tick interrupt (TBCTL's MSIE) and the millisecond mirror (MIRCTL's MIRE) off, their flags
     cleared (BIOS 0.8).
4. **DMA:** every channel aborted and its terminal count cleared, its interrupts off, the controller on. **The other
   interrupt sources** (BIOS 0.8): COM2's IER, the VIA's IER, the SD card's and the Console card's IEN, and the
   DP_IEN of each protocol card (any module whose DP_MAGIC reads "DP") written off, since the IRQ table's other
   entries only return and a source left on would interrupt for ever. A /RESET has turned them all off already; a
   program's `BIOS_COLD`, or `BIOS_MONITOR` and `BIOS_APPLE` after a take-over, may find them on. Steps 2-6 are one
   piece of code, which those entries share ([leaving to the ROM](#leaving-to-the-rom)).
5. **COM1:** set up as the OO-1's was (`SERSET`), with its receive interrupt on.
6. **The USB keyboard:** found by its ID (`$B2` or a later revision, BIOS 0.11); its pending interrupts cleared, its
   key interrupt on, and Pause/Break routed to NMI (KBCFG's bit 7 ORed in, its layout kept). Caps Lock (LOCKS) isn't
   touched.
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
10. **The banner,** "OO-2 BIOS" and its version (`bios.inc`'s `BIOS_TITLE`: "OO-2 BIOS 0.18" now), on COM1 and the screen (behind the splash, until it ends).
11. **The card table** (page 2): modules 0-14 probed by their ID bytes at `+$07F` (`$FF` is an empty slot). Each card
    gets its module, its ID and its name (by its type and a revision at least the ROM's, decision 38). A protocol card (DP_MAGIC at `+$080`) also gets its class, its firmware
    version and its memory in 64 KB units.
12. **[The OS boot](#the-os-boot)** (page 1, BIOS 0.7): `BOOT.BIN` from the SD card, loaded and called; it comes
    back here only if there is nothing to boot, a key asked for the monitor, or the read failed.
13. **The monitor** (page 1, in slot 0).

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
| `.11FF` | dump on from where the last stopped (after a dump to `FFFFFF`, from `000000`) |
| `2000: A9 00 6B` | deposit bytes from `2000` |
| `: 6B` | deposit on from where the last deposit ended |
| `2000 R` | run at `2000` by JML: native, A/X/Y 8 bits, D = 0, the data bank `2000`'s |
| `2000 C` | call `2000` by JSL; its RTL comes back to the monitor (native, its own D and data bank again) |
| `B` | read the SD card's boot sector into `$00FC00` by DMA, and dump it |
| `W 20000 2000 B0000` | the [flash update](#the-flash-update): write `2000` bytes of RAM from `20000` into the flash at offset `B0000` (page 11), asked first |
| `T`, `T F L A` | [the diagnostics](#the-diagnostics), asked first: quick; `F` full, `L` looping, `A` with the interactive tests, in any order |
| `I`, `I 2` | [Apple IIe mode](#apple-iie-mode) (BIOS 0.5, PROPOSED): the first image there is, or image 2; the image checked, then asked first |
| `S` | [the OS boot](#the-os-boot) on demand (BIOS 0.7, PROPOSED): `BOOT.BIN` from the SD card, as the reset's boot, but with no window unless the splash still plays |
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

## The OS boot

BIOS 0.7: OODOS 2.x's decision D7 (the owner, 2026-12-04, as recommended), the ROM's side (`boot.s`'s `os_boot` in
page 1; `sd.s`'s `boot_find` and `boot_load` in page 3; `cards.s`'s `card_build` in page 2; `core.s`'s `boot_call`).
D7 fixed that the ROM loads `BOOT.BIN` from the SD card's FAT volume through the card's MOUNT and LIST, after the
banner, that a key skips it to the monitor, and that the call carries a pointer to [the boot record](#the-boot-record).
What it left to the ROM is marked **PROPOSED** below, each with its reason. The OO-1's ROM is the precedent: it booted
`/BOOT.BIN` (OOLDR) the same way, mounted as unit 1 and read by DMA, after its splash, a key meaning the monitor.

**The order,** the reset's boot steps 10-13 ([the boot](#the-boot)):

1. The banner, then the card table, printed.
2. **`BOOT.BIN` found** (`boot_find`): the card checked as `B` checks it (its module, a card present, started up);
   then LIST of `/`, every sector of the listing read through DATAW and looked through for a file named `BOOT.BIN`
   (by the name the listing gives, its long name or its short one if it has none, in either case; a folder of that name doesn't count), whose length the listing gives;
   then its length checked; then MOUNT of `/BOOT.BIN` as unit 1, read-only.
3. **The window** (PROPOSED): "boot: BOOT.BIN, $nnnnnn bytes: a key for the monitor". It lasts while the boot splash
   plays (8 s at most; the monitor's way of freeing the splash's handles, `splash_poll`, runs meanwhile, so the video
   and sound cards' memory is free when the window ends), or 2 s at a reset with no splash. Any key on COM1 or the USB
   keyboard, already waiting or pressed in the window, ends it: "boot: a key: the monitor", the key used up, nothing
   loaded. Pause/Break works as ever (the NMI: the monitor). *Why:* the OO-1's way (its window was the splash, or about
   2 s without one), and the screen shows the booted system's first words rather than the splash.
4. **The load** (`boot_load`): the file's sectors of unit 1, from its LBA 0, into `BOOT_LOAD` (`$010000`) by DMA
   channel 0, in one run, WIDE grants (the card's ID `$72` means the word port works).
5. **The record** built at `BOOTREC` (`$00F000`), the card table walked again for it (`card_build`), and the RAM
   probed.
6. **The call** (`boot_call`, page 0): "boot: BOOT.BIN at 010000, called", then [the call](#the-call). If `BOOT.BIN`
   ever returns, "boot: BOOT.BIN came back", and the monitor afresh.

**What fails, and what it says** (PROPOSED wording). Each is said on a line that begins "boot: ", then the monitor;
none waits for a key or hangs (every wait gives up after 1 s):

| What | Said |
|---|---|
| no SD card module (its ID isn't `$72`) | `boot: SD: no SD card module` |
| no card in the slot | `boot: SD: no card` |
| the card doesn't start, or doesn't answer | `boot: SD: the card didn't start`, `boot: SD: the card didn't answer` |
| no FAT volume on the card (LIST's error 9, a damaged one too) | `boot: no FAT volume on the card` |
| no `BOOT.BIN` in the root (or MOUNT's error 8) | `boot: no BOOT.BIN on the card` |
| `BOOT.BIN` of 0 bytes | `boot: BOOT.BIN is empty` |
| `BOOT.BIN` over 64 KB | `boot: BOOT.BIN is over 64 KB` |
| any other error of LIST, MOUNT or the read | `boot: SD: error nn`, the card's ERROR in hex |
| a key in the window | `boot: a key: the monitor` |

Unlike the OO-1's power-on boot, which said nothing when there was no card or no `BOOT.BIN`, every case is said:
the brief asked for it, and a machine that doesn't boot should say why on the terminal.

**Where it goes, and how large** (PROPOSED): `BOOT.BIN` is read into bank `$01` from `$010000`, and may be 1 byte to
64 KB, the whole bank: one DMA run (COUNT 0 is 65,536), and code that never crosses a bank, since the 65C816's
program counter wraps within its bank. *Why there, not bank 0:* bank 0 below the system area is OODOS 2.x's pool
for every stack and direct page (OODOS 2.x's decision D3), so a loader in it would sit where its own kernel's stack is
about to go; bank `$01` is plain RAM that nothing uses at boot. A system larger than 64 KB is loaded by `BOOT.BIN`
itself (a loader, as OOLDR was the OO-1's), through the SD card's registers, which the record names.

### The call

PROPOSED, in OODOS 2.x's D1 form (native mode, 16-bit registers, a 24-bit pointer as A and Y):

- **`JSL $010000`**, `BOOT.BIN`'s first byte.
- **Native mode, A, X and Y 16 bits** (`REP #$30`), decimal mode clear.
- **A** the record's address's low 16 bits (`$F000`), **Y** its bank (`$0000`), **X** 0. A later ROM may move the
  record: a booted system takes its address from A and Y, never from `BOOTREC`.
- **D = `$0000`, the data bank `$01`** (`BOOT.BIN`'s own, so its absolute addresses reach itself).
- **The stack** the BIOS's, afresh: S just under `$00FF7F` (the call's three bytes pushed), 384 bytes in all. A
  system that wants more sets its own, in its pool.
- **Interrupts on,** the BIOS's handlers serving COM1's and the USB keyboard's keys, so the jump table's console
  entries work; the slots as at reset (`ROMPG0`-`ROMPG2` 1, 2, 3); DMA's controller on, every channel idle; the SD
  card idle, unit 1 still mounted (read-only); the video card showing the BIOS's console (text layer 0) if the screen
  is up, the splash over and its handles freed.
- **What `BOOT.BIN` may use while it still calls the ROM:** all RAM but bank 0's system area, `$00F800-$00FFFF`
  (the BIOS's direct page, its handlers, its stack and its IRQ table), and the record until it has read it. Once it
  has taken over (`SEI`, its own vectors and IVBASE), all of it.
- **The ROM's entries** take A, X and Y 8 bits ([how to call them](#the-jump-table)): `SEP #$30` first.
- **Leaving:** `BIOS_MONITOR`, `BIOS_COLD`, `BIOS_DIAG` or `BIOS_APPLE` (the frozen entries), whatever the system has
  done with bank 0 and the cards ([leaving to the ROM](#leaving-to-the-rom)), or `RTL`, which the ROM takes in any
  mode and width (the ROM's stack and system area still its own: a system that took them leaves by an entry):
  "boot: BOOT.BIN came back", and the monitor.

### Leaving to the ROM

BIOS 0.8 (decision 30). A booted system that has taken the machine (its own vectors, IVBASE table, direct page, code
or stack anywhere in bank 0's system area, any card set up its own way) may leave by any of the four frozen entries
that leave: it needs to put nothing back first. Call each as [the jump table](#the-jump-table) says (`JSL`, `SEP
#$30`); `BIOS_MONITOR` and `BIOS_COLD` from either mode, with interrupts on or off, any D and data bank, and S
anywhere in bank 0 (the `JSL` pushes three bytes there; the entries then set their own stack).

**What the ROM sets up afresh** (`core.s`'s `SYS_COPY` and `sys_init`, the cold boot's steps 2-6, shared):

- **Bank 0's system area,** `$00F800-$00FFFF`, copied whole from page 0's image: the BIOS's direct page (its
  variables zeroed: the key ring empty, the screen and the sound card marked down until they are started again), its
  handlers, the monitor's line, the key ring, the sector buffer, the stack, the IRQ table and the vectors. S `$FF7F`,
  D `$F800`; native mode, decimal clear.
- **The bridge:** IVBASE `$FF80`; ROMPG0-ROMPG2 1, 2, 3; ROMCTL 0; TBCTL's MSIE off, MIRCTL's MIRE off.
- **DMA:** every channel aborted, its terminal count and interrupt off, the master enable on. A transfer the system
  left running is ended.
- **Interrupts:** every source the BIOS doesn't serve off (the cold boot's step 4); COM1 set to 19,200 8-N-1 with its
  receive interrupt (`SERSET`: its FIFOs not emptied, so a key already typed is kept); the USB card's pending
  interrupts cleared, its key interrupt alone on, Pause/Break to NMI. Then interrupts on.
- **`BIOS_MONITOR` then** starts the console's cards as the boot does, but with no splash: the sound card reset
  (DP_CTRL's RESET: every sound stopped, its rings emptied; the bell, `BIOS_BEEP` and `BIOS_STOP` work again), and the
  screen made again (`video_init`: the card reset, so every register of its own 0, then `FREEALL`, the palette, the
  font, a cleared text layer 0, the display on). Then the monitor: "monitor: ? for its commands" and its prompt.
- **`BIOS_APPLE`** first looks for its image with no RAM of the BIOS's and nothing written but slot 2's page, put
  back (`iie_seek`, page 0, on the caller's stack: 16 bytes at most). With none it says so on COM1 alone, as the
  system left the line (not on the screen, which may be the system's), and returns with carry set: bank 0, IVBASE
  and the cards as the caller had them. With an image there, the system area and the interrupts as above, then the
  launcher ([Apple IIe mode](#apple-iie-mode)), which never comes back; if its DMA copy of the image fails (never on
  a working controller), it says so and the monitor starts as `BIOS_MONITOR`'s.

**What the ROM does not restore:**

- **RAM outside the system area:** bank 0 below `$F800` and every other bank are as the system left them, for the
  monitor to look at. The boot record at `$00F000` is not rebuilt (only a boot builds it). `BIOS_APPLE` clears banks
  `$00-$05` anyway, as the launcher always has.
- **The video card's memory:** `BIOS_MONITOR`'s `FREEALL` frees every handle, the system's surfaces with the BIOS's
  last ones; the screen is the BIOS's console again, cleared, not what was on it before the system or after. No
  splash.
- **The sound card's memory:** its handles and their sounds are kept (CTRL's RESET keeps card memory), unreferenced
  by the BIOS; a later boot's start of the card keeps them too.
- **The SD card:** as the system left it (units mounted stay mounted); `B` and `S` write UNIT, LBA, COUNT and CTRL
  afresh for each command, and `S` mounts `BOOT.BIN` again.
- **The protocol cards other than video and sound** (the OO-AP): their interrupts off, their work left running.
- **COM2, the LPT and the VIA:** their interrupt enables off (the LPT's own enable, its control register's bit 4, is
  never set by the BIOS and isn't written), and otherwise as left: baud rates, ports, the VIA's timers.
- **The Console card:** its IEN off; its breakpoint (BPADDR, BPCTRL), lights and switches as left.
- **The USB card:** beyond its IEN and KBCFG's bit 7, as left (Caps Lock, the mouse, the gamepads, the keyboard's
  other settings).
- **The real-time clock and the random source:** untouched.

`BIOS_COLD` was already safe (it copies the system area afresh, then boots), and is the same code now; `BIOS_DIAG`
takes over with no RAM assumed and sets up what it uses (its stage 0). `BIOS_VERSION` touches nothing.

### The boot record

**Version 1, frozen at OODOS 2.0** (the owner, 2026-12-05, open point 6 as recommended: it only grows, by its length
word, `RB_CARDS` and `RB_CARDSZ`; its place stays the ROM's own). At
`BOOTREC` (`$00F000`, room for 1 KB, `$00F000-$00F3FF`), rebuilt at every boot, little-endian. OODOS takes it as
advice, not state: it resets and starts each card itself. A reader walks the card table by `RB_CARDS`, `RB_NCARDS`
and `RB_CARDSZ`, never by fixed offsets past `$20`, and tests `RB_VER` with `>=`: a later version only adds, at the
header's end (moving the table, which `RB_CARDS` names) or at an entry's end (`RB_CARDSZ` larger), and gives a
reserved byte a meaning only with its version raised. bios.inc names every field (`RB_`, `RC_`, `RBF_`, `RCF_`).

| Offset | Size | Name | What |
|---|---|---|---|
| `$00` | 2 | `RB_LEN` | the record's length in bytes, this word included: `$20` + entries x `$28` |
| `$02` | 2 | `RB_VER` | the layout's version: 1 |
| `$04` | 1 | `RB_ROMMAJ` | the BIOS's major version (`BIOS_VERSION`'s A) |
| `$05` | 1 | `RB_ROMMIN` | its minor (`BIOS_VERSION`'s X) |
| `$06` | 1 | `RB_FLAGS` | bit 0 the screen is up (the BIOS's console on the video card's text layer 0); bit 1 the Console card is fitted (`RB_SWITCHES` are its); bit 2 the sound card is up (READY at the boot); the rest 0 |
| `$07` | 1 | | reserved, 0 |
| `$08` | 4 | `RB_RAM` | the CPU's RAM in bytes, from `$000000` up, as the ROM found it: `$F00000` (15 MB) on the standard machine |
| `$0C` | 1 | `RB_BOOTMOD` | the boot device's module: 7, the SD card |
| `$0D` | 1 | `RB_BOOTUNIT` | its unit: 0, the whole card, whose FAT volume holds `BOOT.BIN` |
| `$0E` | 1 | `RB_FILEUNIT` | the unit `BOOT.BIN` is mounted as, read-only and left mounted: 1 |
| `$0F` | 1 | | reserved, 0 |
| `$10` | 4 | `RB_LOAD` | where `BOOT.BIN` is: `$010000` |
| `$14` | 4 | `RB_SIZE` | `BOOT.BIN`'s length in bytes (the card's listing) |
| `$18` | 4 | `RB_SWITCHES` | the Console card's switches, SWR's three bytes (switch 0 in bit 0), then 0; all 0 with no Console card |
| `$1C` | 2 | `RB_CARDS` | the card table's offset from the record's start: `$20` |
| `$1E` | 1 | `RB_NCARDS` | its entries: one for each module 0-`$E` whose ID byte isn't `$FF`, in module order (the CPU card's own blocks, 8 and `$D`, among them) |
| `$1F` | 1 | `RB_CARDSZ` | an entry's size: `$28` |
| `$20` | | | the card table |

**A card table entry** (`$28` bytes), what the boot's card table prints:

| Offset | Size | Name | What |
|---|---|---|---|
| `$00` | 1 | `RC_MODULE` | the module, 0-`$E` |
| `$01` | 1 | `RC_ID` | its ID byte (`+$07F`) |
| `$02` | 1 | `RC_FLAGS` | bit 0 a protocol card (DP_MAGIC at `+$080`): `$03-$07` are its; the rest 0 |
| `$03` | 1 | `RC_CLASS` | its DP_CLASS (1 video, 2 sound, 3 network, 4 the OO-AP); 0 for a register card |
| `$04` | 2 | `RC_FWMAJ`, `RC_FWMIN` | its running firmware's version (DP_FWVER), major then minor |
| `$06` | 2 | `RC_MEM` | its memory in 64 KB units (DP_MEMSIZE) |
| `$08` | 32 | `RC_NAME` | the ROM's name for the ID, ASCII, NUL-padded, 31 characters at most ("SD card", "video", "unknown") |

**How the ROM measures the RAM:** each 64 KB bank's first byte, from bank 1 up to `TOPMB`, written `$55` and then
`$AA` and read back (a ROM byte read between, so a bus with nothing on it can't return the written value), then given
its old value again; the first bank that fails ends the count. The RAM under the top megabyte, which only DMA reaches,
isn't counted.

## The rules the code keeps

- Native mode throughout after the reset's first instructions.
- A, X and Y are 8 bits unless a routine says it widens them, with `.a8`/`.a16`/`.i8`/`.i16` written wherever they
  change (`.smart off`).
- D = `BIOS_DP`. The data bank is never relied on: memory and I/O are reached by long addresses or long pointers.
- Interrupt handlers and anything a vector reaches are in bank 0 RAM after the boot.
- An entry that returns to the code it interrupted keeps everything of that code's: the IRQ handlers save A, X and Y
  at 16 bits and D before they change a width, and `RTI` gives back P (BIOS 0.9, decision 32); the native COP and
  ABORT and every emulation-mode vector are a bare `RTI`. BRK and NMI in native mode never go back: they say where
  the CPU was and start the monitor afresh.
- Comments in plain words.
- `tmp` is the core's scratch, and `putc` changes it, so a page's code keeps its own variables in the direct page.

## The boot splash

design.md's ["Boot splash"](design.md#boot-splash), the ROM's side (`cards.s`'s `splash_start` and `splash_poll`).

**The image** is `splashgen.py`'s version 3, 31,795 bytes, which design.md's table describes: the OO-1's own,
unchanged (`splashgen.py` rebuilds it byte for byte). `splash.s` puts it at the start of flash page 8; the rest of the
page is erased. The emulator's `dpvideo` reads the same layout (its `raster::Splash`), so there is no format question.

**How the ROM starts it,** at the end of `video_init` (boot step 9), once the console's screen is up and before the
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
| A program, OODOS 2.x's | `BIOS_APPLE` (`$FF002C`), A the image | the spec's ("OODOS 2.x reaches it through the ROM"); frozen at OODOS 2.0 (BIOS 0.7), safe after a take-over (BIOS 0.8: [leaving to the ROM](#leaving-to-the-rom)) |
| The monitor | `I`, or `I n`: the image checked first (a missing one is said, and the monitor goes on), then "Enter it? (Y/N)", since banks `$00-$05` are cleared and only a hard reset comes back | **PROPOSED** (BIOS 0.5): the spec names no command. `I` for the IIe: `A` is a hex digit, as `D` was for `T` |
| A reset | the Console card's switch 20 up: the first image there is, before anything else starts (boot step 7). START, or the reset button, with it still up enters the mode again: put it down to stay native | **PROPOSED** (BIOS 0.5): the spec names no switch. Beside the diagnostics' 16-19, as a PDP-11's boot options were switches |

**The image's check** (design.md's step 1). An image is there when its machine byte, at `IIE_ID_AT` (`$FBB3` as the
CPU sees it), is `IIE_ID` (`$06`): the IIe's own identification byte, the one the flash update checks before it
writes page 4. An erased image reads `$FF` there. The launcher reads it through slot 2 (page 4 shown, the slot's own
page put back after), and changes nothing else until one passes. With none: "Apple IIe: no IIe ROM in flash images
0-3 (page 4)", or "... in flash image n" for one asked by number, then back with carry set. The check is `core.s`'s
`iie_seek` in page 0 (BIOS 0.8), which needs no RAM but the stack, so `BIOS_APPLE` makes it before it touches bank 0,
and says its refusal on COM1 alone.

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

**BIOS 0.7's (the OS boot), for the owner.** Each is built as recommended, marked PROPOSED in [the OS
boot](#the-os-boot), and changes only the ROM and the kit if answered otherwise.

4. **Where `BOOT.BIN` goes and how large.** Bank `$01`, 64 KB at most, called at its first byte. The other choices:
   bank 0 below the pool's top (the OO-1's way, `$1000`, but bank 0 is OODOS 2.x's pool for every stack), or several
   banks from `$010000` (a kernel loaded whole, several DMA runs, a larger limit, but code still can't run across a
   bank). **Recommendation:** as built; a system larger than a bank is loaded by `BOOT.BIN`, as OOLDR loaded OODOS.SYS.
5. **The call's registers.** D1's form: native, 16-bit A, X and Y, A and Y the record's 24-bit address, X 0, D 0, the
   data bank `BOOT.BIN`'s, interrupts on with the BIOS's handlers. **Recommendation:** as built; X stays 0 so a later
   ROM can give it a meaning (the record's version is in the record).
6. **The record's place and its freeze.** At `$00F000`, the bank 0 pool's top, below the system area; a booted system
   takes its address from A and Y. **Decided (the owner, 2026-12-05):** as recommended, frozen with OODOS 2.0.
   **Recommendation:** freeze the record's version 1 layout with the five entries at
   OODOS 2.0 (only growing, by its length word, `RB_CARDS` and `RB_CARDSZ`), and keep its place the ROM's own.
7. **The window.** While the splash plays (up to 5 s from the splash's start), else 2 s; any key. A switch to skip it,
   or to skip the boot altogether (as switch 20 enters the IIe), is possible. **Recommendation:** as built; a switch
   only if the owner wants a monitor-first machine without pressing a key.
8. **Saying "no card".** Every failure is said, the missing card and the missing `BOOT.BIN` too, where the OO-1 kept
   quiet about those two. **Recommendation:** as built (a machine that doesn't boot says why).
9. **The RAM count** probes a byte in each bank. A RAM card that mirrors a smaller array across the map would be
   counted whole; design.md's RAM card decodes each part by its address, so it can't. **Recommendation:** as built;
   if a RAM card or the bridge ever reports its size, read that instead.
10. **The monitor's command.** `S` (start, or the SD card): `B` is the boot sector's and `O` would be read as 0; A-F are
    hex digits. **Recommendation:** `S`.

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
- **The jump table:** `BIOS_DIAG` is one of the five entries frozen at OODOS 2.0 since BIOS 0.7; the rest are still
  PROVISIONAL ([the jump table](#the-jump-table)).
- **Pages:** 11-31 are free.
- **Stage 10** (BIOS 0.4) drives the sound card itself, by the protocol; stage 0 resets it with the other protocol
  cards, so a splash's sound still playing stops.
