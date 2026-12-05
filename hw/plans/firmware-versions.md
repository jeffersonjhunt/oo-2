# Plan: firmware versions and feature bits for the register cards, and the USB card's Caps Lock redone

**Status: DECIDED (the owner, 2026-12-05: "as recommended, build the redo").** All fourteen questions are decided as
recommended; [the owner's answers](#the-owners-answers) are at the end. The questions keep their text in
[their own section](#questions-for-the-owner), each marked with its answer. Units U0-U4 are built on branches; U5 (the
tag and the card's upload) is the owner's.

It replaces the way [plans/usb-caps.md](usb-caps.md) carried Caps Lock (a new hardware revision, `$B3`) and keeps
what that plan decided about Caps Lock itself: the card's own state, its light driven by the card, software able to
read and set it.

## Why the redo

**The owner, 2026-12-05:** Caps Lock is in the USB card's controller **firmware**. Nothing on the board changed, so it
shouldn't have spent a hardware revision. The ID byte's revision nibble allows only 16. The change also made the
released OODOS 2.0 (build 16, tag `oodos-2.0`, which accepts only `$B2`) lose its keyboard on the new card.

What the owner wants:

- the ID byte stands for the hardware: the card's type and its board's revision;
- a card with firmware reports a firmware version and feature bits;
- software uses a feature only when the firmware says it has it;
- when OODOS meets something it doesn't know, it says so plainly at boot and carries on with what it knows ("USB card
  firmware 1.1: Caps Lock control needs OODOS 2.1 or later"; "sound card revision 4: this OODOS drives revision 3").

The owner approved this approach (the recommendation of 2026-12-05) and asked for it to be planned in detail:

1. The ID byte means the hardware: a new revision only for a board change.
2. A firmware version and feature bits beside the ID byte on the register cards that have firmware, as `DP_FWVER`
   does for the protocol cards.
3. OODOS drives a card by its type and hardware revision, and uses a feature only when the firmware reports it. At
   boot it says when a card or its firmware is newer than it knows, and keeps going.
4. The USB card goes back to `$B2`, with a firmware version and a Caps Lock feature bit.
5. OODOS 2.1 checks the feature bit, not the revision; OODOS 2.0 keeps finding the keyboard on the new firmware.

### What is merged now, and what is released

| Repository | Merged | Released? |
|---|---|---|
| oo-2 | main `56d71a6` (`feat/usb-caps`: hw/design.md's revision 3, plans/usb-caps.md, BIOS 0.10 in hw/bios.md decisions 34-36, backplane.inc's `USB_ID_V3` and `USB_KB_CAPS`, `machine/oo-2.machine`'s `rev=3`); `921d3d1` (`docs/card-revisions`: "A card's revision only adds", hw/design.md's module decode) | nothing; no release of oo-2 depends on 0.10 |
| ooe-6502 | main `a7cbaa0` (`feat/usb-caps`: `UsbCard` revision 3, kit `oo2/0.10`, `test_oo2_kit_10` and `_carried`, test_usb's cases, `Session::has_pads() >= 2`, the test map) | no: the OO-2 page (W1-W3) embeds kit `oo2/0.9` |
| oodos | main `1e44508` (`feat/caps-lock`: OODOS 2.1 build 18, the input group's interface 3, `ICB_CAPS`, `ICW_CAPS`, `ICC_ON`, `ICC_NONE`, `kb_usbid` taking `$B2`-`$BF` with Caps Lock from `$B3`, test/oo2/kit.h, hw/future/caps-lock.md, hw/future/release-2.1.md) | **no**: not tagged and no card uploaded. (oodos's AGENTS.md calls 2.1 "the current release"; that wording is put right in [U3](#the-units-in-order)) |

So nothing released uses `$B3`, KBCFG's bit 6 or BIOS 0.10. Only OODOS 2.0 and the kits `oo2/0.1`-`oo2/0.9` are out.

## The method

- **No history is rewritten:** no force-push, rebase, amend or stash. Every change goes forward as new commits on new
  branches off each repository's main, merged `--no-ff` on the owner's word, in the order [below](#the-units-in-order).
- What 2026-12-05's merges decided and this plan supersedes stays in the records with a note saying it was superseded,
  when, and why (in the owner's words above). Nothing is deleted from them: plans/usb-caps.md, hw/bios.md's decisions
  34-36, oodos's hw/future/caps-lock.md and release-2.1.md.
- Each repository's own rules hold: oo-2's and oodos's AGENTS.md, and ooe-6502's (kits committed as built, the
  fixtures never named, proportional tests, one gate per branch, one review round per behaviour branch).

## The convention: what a register card reports beside its ID byte

### Which cards have firmware

"Firmware" means the card's program that can change without changing the board. In hw/design.md's words, "the card's
logic, whatever implements it", when that logic is a program in the card's own flash.

| Card | ID | What answers the bus | Firmware? | Where its version is |
|---|---|---|---|---|
| USB | `$B2` | an RP2350 running TinyUSB, its front end answering the bus | **yes** | **new:** `+$07C-$07E` (this plan) |
| SD | `$72` | an RP2350, IDE-style registers | **yes** | IDENTIFY's sector, `$006-$007` (the emulator's firmware is 0.2); `+$07C-$07E` with its next firmware ([Q2](#q2)) |
| Video | `$93` | the device protocol's front end | yes | `DP_FWVER`, `DP_FEATURES` (unchanged) |
| Sound | `$A3` | the same | yes | the same |
| The OO-AP | `$51` | the same | yes | the same |
| Serial | `$61` | a small CPLD and the TL16C552A | no: fixed logic | the ID byte only |
| The Console card | `$E2` | a small CPLD | no | the ID byte only |
| The Disk II | `$C1` | a CPLD with the PROMs socketed | no | the ID byte only |
| DMA | `$84` | the CPU card's logic | no | the ID byte only |
| The north bridge | `$D5` | the CPU card's CPLDs or FPGA (the part is still open) | no field update is designed, so no | the ID byte, and STATUS's bits 7-4 |

A CPLD's or an FPGA's configuration that goes out only with the board is part of the board: changing it is a board
revision. If the bridge's FPGA ever gets a field update, it takes this convention then (deferred, [below](#deferred-and-dropped)).

**Whether `+$07C-$07E` are free** on each register card today (hw/design.md's tables):

| Card | `+$07C` | `+$07D` | `+$07E` |
|---|---|---|---|
| USB | free (reads `$FF`) | free | free |
| SD | free | free | free |
| Serial | free | free | free |
| The Console card | free | free | free |
| The Disk II | free | free | free |
| The north bridge | free | free | free |
| DMA | free | free | **CONTROL** |

DMA has no firmware and keeps CONTROL at `$7E`. Its `$7C` reads `$FF`, so a reader that goes by the rule below
stops at `$7C` and never reads CONTROL as features. On the protocol cards these three bytes are part of the card's
own registers, and a reader doesn't look there (it finds `DP_MAGIC` first).

### The registers (DECIDED, [Q1](#q1))

In a register card's first 128 bytes, under the ID byte:

| Offset | Name (backplane.inc) | Access | What |
|---|---|---|---|
| `+$07C` | `IO_FWMAJ` | read | the running firmware's major version, 0-254. **`$FF`: the card has no version registers** (its firmware predates them, or it has no firmware) |
| `+$07D` | `IO_FWMIN` | read | its minor version, 0-255; meaningful only when `IO_FWMAJ` isn't `$FF` |
| `+$07E` | `IO_FWFEAT` | read | bits 0-6: the firmware's features, numbered by each card type (1: it has it); bit 7 `IO_FWF_MORE`, reserved, 0. Meaningful only when `IO_FWMAJ` isn't `$FF` |
| `+$07F` | `IO_ID` | read | the card's type and **board** revision, as now |

Writes to the first three are ignored. `IO_FW_NONE` = `$FF`.

**How software reads them:**

1. The ID byte at `+$07F`: `$FF` is an empty slot. Its high nibble is the card's type, its low nibble the board's
   revision.
2. `DP_MAGIC` at `+$080`: "DP" is a protocol card, whose firmware is `DP_FWVER`'s and `DP_FEATURES`'s. `$FF $FF`
   is a register card: go on.
3. `IO_FWMAJ`: `$FF` means no version and no features (take the features as 0). Otherwise `IO_FWMAJ.IO_FWMIN` is the
   version and `IO_FWFEAT` the features.
4. Use a feature only when its bit is set. Show the version; don't make decisions by it.

**Why `$FF` means "none", not 0:** on every card today an offset with no register reads `$FF` (the data lines'
pull-ups: hw/design.md, module decode). So firmware written before this convention, and cards with no firmware,
already read as "none" with no change to any of them. 0 is a real major version: the SD card's firmware reports 0.2
in IDENTIFY. A firmware's major version therefore stops at 254.

**Why one feature byte, with bit 7 kept back:** seven features per card type is plenty for now. If a card's firmware
needs an eighth, it sets bit 7 and gives `+$07B` a meaning as `IO_FWFEAT2`, with the same rule. A reader that knows
only `IO_FWFEAT` is unaffected. Without bit 7 to say so, `+$07B`'s `$FF` on older firmware would read as "every
feature".

**The rules that go with them** (hw/design.md, beside "A card's revision only adds"):

- **The firmware only adds,** as the protocol's versioning does. A later firmware keeps every register, bit and value
  of the one before with its meaning. It adds only in reserved space (a register at an offset that read `$FF`, a bit
  that read 0), and **every addition has a feature bit**. A new register is present only when its feature bit is
  set; otherwise it reads `$FF` and drops writes, as before. Software checks the bit, never the register.
- **A firmware never needs a new board revision,** and a new board revision may need a new firmware: the ID byte
  changes only with the board.
- **On a card whose front end is its firmware's** (the USB and SD cards: the RP2350 answers the bus), the firmware
  can add registers. On a card whose registers are a CPLD's, only the board can.

### What this does to the ID rule (hw/design.md's module decode)

The bullet "A card's revision only adds" (`921d3d1`) is rewritten, keeping its rule and changing what a revision is.
Proposed text:

> - **The ID byte is the hardware** (the owner, 2026-12-05): its high nibble is the card's type, its low nibble the
>   board's revision, raised only when the board changes (a part, the logic in a CPLD or an FPGA that ships with the
>   board, a connector). A change to a card's firmware never raises it: the firmware reports its own version and
>   features (the firmware's version and features, below it). **A board revision only adds:** a later revision keeps
>   every register, bit and value of the one before with its meaning, adding only in what was reserved or behind a
>   bit software sets. So software accepts "revision *N* or later" (`>=`, never `=`), drives a later revision as the
>   one it knows, and says so. A change that can't keep a meaning is a new card type, or goes to the owner first.
>   *(The USB card's Caps Lock was first made revision 3, `$B3`, on 2026-12-05, and withdrawn the same day before any
>   release: a firmware feature shouldn't spend one of a card's sixteen revisions, and the change left OODOS 2.0
>   without a keyboard on the new card. It is the USB firmware's 1.1 feature; the card is `$B2`.)*

## The USB card: `$B2`, firmware 1.1, Caps Lock a feature

### The firmware's versions (DECIDED, [Q4](#q4))

| Firmware | `+$07C-$07E` | What it does |
|---|---|---|
| (unversioned) | `$FF $FF $FF` | revision 2's card as the kits `oo2/0.1`-`oo2/0.9` model it: Caps Lock the card's own, on at power-up, never readable; LEDS's bit 1 is Caps Lock's light |
| **1.0** | `$01 $00 $00` | the same, with the version registers: the first firmware under this convention |
| **1.1** | `$01 $01 $01` | **feature bit 0, `USB_FW_CAPS`:** Caps Lock in the open (below) |

### Caps Lock under feature bit 0 (DECIDED, [Q3](#q3): its own register, not KBCFG's bit 6)

What [usb-caps.md](usb-caps.md)'s questions 1-3 decided about Caps Lock stays as decided. What moves is where it is
read and set:

- **The card drives Caps Lock's light itself, from its own state:** lit at power-up, toggled with the key, set by
  LOCKS. The light can never disagree with the state (usb-caps.md's question 1).
- **`$08` LOCKS (new, `USB_LOCKS`), read/write:** bit 0 `USB_LK_CAPS`, Caps Lock: read, 1 when it is on; written,
  sets it, and the light with it. Bits 1-7 are reserved (read 0, write 0), kept for Num Lock's and Scroll Lock's
  state if a later firmware ever acts on them. Without the feature, `$08` reads `$FF` and drops writes, as now.
- **KBCFG is as revision 2 had it:** bits 0-3 the layout, bit 7 Pause/Break's NMI, bits 4-6 reserved (write 0).
  Bit 6 is no longer Caps Lock.
- **LEDS keeps Num Lock (bit 0) and Scroll Lock (bit 2) as software's.** With the feature, its bit 1 is ignored: the
  light is the card's (usb-caps.md's question 3, kept). Without it, bit 1 is the light, as on revision 2.
- **/RESET leaves Caps Lock and LOCKS,** as before: they are the host's.
- **The ID byte stays `$B2`** with every firmware.

**Why LOCKS and not KBCFG's bit 6.** Under bit 6, a whole-byte write to KBCFG sets Caps Lock. Software that predates
the feature writes KBCFG whole, and on a `$B2` card it would now meet the new firmware: BIOS 0.9's boot writes `$80`,
its Apple IIe launcher and flash update write 0, and OODOS 2.0's input group puts KBCFG back whole at its close
([what 2.0 does](#what-20-does)). usb-caps.md's question 2 turned down a strobe bit because
"there are none [such writers] on the OO-2 once the ROM reads first". That held only while the card had a new ID
that older software didn't drive. On `$B2`, those writers exist. A register they have never heard of can't be
changed by them.

### backplane.inc

- Added: `IO_FWMAJ`, `IO_FWMIN`, `IO_FWFEAT` (`$07C`-`$07E`, beside `IO_ID`), `IO_FW_NONE` (`$FF`), `IO_FWF_MORE`
  (`$80`); `USB_FWMAJ`, `USB_FWMIN`, `USB_FWFEAT` (USB + those); `USB_FW_CAPS` (`$01`); `USB_LOCKS` (`USB + $08`),
  `USB_LK_CAPS` (`$01`).
- `USB_ID_V2` is the card's ID again, its "replaced" note taken off.
- `USB_ID_V3` and `USB_KB_CAPS` removed. Nothing released names them; oodos's copy is refreshed in U3.
- `USB_LED_NUM`, `USB_LED_SCROLL` and `USB_KB_LAYOUT` kept. LEDS's comment gives bit 1's two meanings.
- SD: the registers' names are added when its firmware takes them ([Q2](#q2)).

<a id="what-20-does"></a>

## What OODOS 2.0 does on the new firmware

The released 2.0 (build 16) checks `USB_ID` for `$B2` exactly. It writes KBCFG only at the input group's close
(putting back the byte its open saved) and in `IN_CONFIG`'s layout (`KBCFG AND $F0 OR layout`, keeping bits 4-7). It
writes LEDS from `IN_CONFIG`'s `ICB_LEDS`, bit 1 included. It never writes KBCFG at boot (kbd.s leaves it to the
ROM). The ROM writes KBCFG whole in BIOS 0.9: `$80` at the boot's keyboard set-up, 0 in the Apple IIe launcher's
quiet step, 0 then `$80` around a flash update. BIOS 0.10 and 0.11 read-modify-write it.

**What the user sees with 2.0 on a `$B2` card with firmware 1.1:**

| | With LOCKS (recommended) | With KBCFG's bit 6 (as approved on 2026-12-05) |
|---|---|---|
| The keyboard at boot | found: "Keys: COM1 and the USB keyboard…" | the same |
| Caps Lock from power-up, BIOS 0.11 (the kit with firmware 1.1) | on, and lit | on, and lit |
| The same, with BIOS 0.9 (a real machine whose ROM wasn't updated) | on, and lit | **off at every boot** (BIOS 0.9 writes `$80`) |
| Entering Apple IIe mode, BIOS 0.9 | as the user left it | **off** (the launcher writes 0): IIe software expecting capitals gets lower case |
| A program holding the input group | Caps Lock as the user sets it | the same until the close, which **puts Caps Lock back** to what it was at the open, undoing the user's own presses meanwhile |
| `IN_CONFIG` setting the layout | Caps Lock untouched | untouched (bits 4-7 kept) |
| `IN_CONFIG` setting LEDS's bit 1 | the light doesn't follow it (it is Caps Lock's own); read back as set, as 2.0 keeps it | the same |
| Setting Caps Lock | not offered (2.0 doesn't know it), as on firmware before | the same |
| A boot line about the firmware | none: 2.0 doesn't know the registers | none |

With LOCKS, everything works as it did on the unversioned card, except that the Caps Lock light is now right and
LEDS's bit 1 no longer lights it. That is acceptable ([Q5](#q5)). With KBCFG's bit 6 it is mostly acceptable on the
kit, but an older ROM turns Caps Lock off at boot and on entering Apple IIe mode, and 2.0's input group undoes the
user's Caps Lock at its close. Those two are the design question the owner asked about. LOCKS answers both, and so
would an enable bit beside bit 6 ([Q3](#q3)'s options).

## The ROM: BIOS 0.11 (DECIDED, [Q6](#q6))

BIOS 0.10 is merged and in kit `oo2/0.10`, so its number is taken. A corrected 0.10 would make two different ROMs
called 0.10. The ROM goes forward as **BIOS 0.11**, kit `oo2/0.11`:

- **The USB card at `$B2` or any later revision (`$B2`-`$BF`)** in the five places 0.10 changed: the boot's key wait
  (core.s), the keyboard's set-up (core.s, step 6), the flash update's Pause/Break (flash.s), the card table's name
  (cards.s) and the diagnostics' U1 (diag7.s) with stage 13's title ("USB $B2, SERIAL $61, PANEL $E2"). A later
  revision only adds, so the ROM drives it as revision 2. This replaces decision 34's "each card has one revision in
  the ROM".
- **The card table names each card by its type and a revision at least the ROM's own** (cards.s's `names`): serial
  `$61`-`$6F`, SD `$72`-`$7F`, video `$93`-`$9F`, sound `$A3`-`$AF`, USB `$B2`-`$BF`, Disk II `$C1`-`$CF`, the
  Console card `$E2`-`$EF`. A card earlier than the ROM's is "unknown", as now. (DECIDED, part of Q6; it can be
  left out without touching the rest.)
- **KBCFG stays read-modify-write** where 0.10 made it so (the boot ORs in bit 7; the flash update clears and sets
  bit 7 alone). With Caps Lock in LOCKS that is harmless, and it keeps bits 4-6 for later growth. The Apple IIe
  launcher's quiet step goes back to writing KBCFG 0 (0.9's), since bit 6 no longer needs keeping.
- **The ROM never touches LOCKS:** Caps Lock is as the card has it: on from power-up, through every reset.
- The banner "OO-2 BIOS 0.11"; `BIOS_MINOR` 11; bios.inc's history line.
- **hw/bios.md:** decisions 34-36 keep their text, each with a note: "Superseded 2026-12-05 by BIOS 0.11 (decisions
  37-40): the owner, 'a firmware feature shouldn't spend an ID revision'; the card is `$B2` with firmware 1.1." New
  decisions 37-40: the card at `$B2`-`$BF`; names by type and minimum revision; KBCFG and LOCKS as above; the kit
  `oo2/0.11`. The intro paragraph and boot steps 6 and 10 follow.
- **hw/diag.md's U1:** "the USB card's ID, `$B2` or a later revision (BIOS 0.11; `$B3` in BIOS 0.10 alone)".

## ooe-6502: the model, the kit, the tests

### `UsbCard` (DECIDED, [Q7](#q7), [Q8](#q8))

- **A firmware option on the `usb` line: `fw=1.0` or `fw=1.1`**, beside `rev=`. Without `fw=`, the card is what
  the kits `oo2/0.1`-`oo2/0.9` have: `+$07C-$07E` and `$08` read `$FF`. So no earlier kit's behaviour changes.
  `fw=` is taken with `rev=2` only (the OO-1's revision 1 has no such firmware).
- **Firmware 1.1:** `IO_FWFEAT`'s bit 0; LOCKS at `$08`; the light from the state; LEDS's bit 1 ignored for the
  light; KBCFG masked `$8F` as on revision 2, its bit 6 not Caps Lock.
- **Revision 3 (`rev=3`, `ID_V3`, KBCFG's bit 6):** kept while kit `oo2/0.10` is, then removed with it
  ([U4](#the-units-in-order), if the owner agrees: Q7). The kit rule "old kits keep their
  revisions" is the reason to keep it until then. `Session::has_pads()`'s `>= 2` stays either way.
- The file header's history: revision 3 withdrawn, firmware 1.0 and 1.1 added; `@version` 0.4.0.

### Kit `oo2/0.11`, not a replaced `oo2/0.10` (DECIDED, part of [Q7](#q7))

Kits are committed as built and frozen: each MANIFEST says so, and `check_kit.py` holds every file to its sum. So
`oo2/0.10` isn't edited. The new kit is **`oo2/0.11`**: BIOS 0.11 from oo-2's U1 commit, made by oo-2's
`tools/make_kit.py`, with the machine file's line
`usb B000-B07F space=io name=usb irq rev=2 fw=1.1   # ID $B2: four gamepads; firmware 1.1, the card's own Caps Lock`.

### The tests

Only what someone could plausibly break in real use:

- **test_usb:** firmware 1.1 reads `$01 $01 $01` at `$7C-$7E` and the ID stays `$B2`. Without `fw=`, they and `$08`
  read `$FF`. With 1.1, LOCKS reads and sets Caps Lock and its light, and /RESET leaves it. **The guard for 2.0 and
  BIOS 0.9:** with 1.1, whole-byte writes of KBCFG (`$00`, `$80`, `$FF`) leave Caps Lock as it was. That is the
  property that keeps older software safe, and the one a later change could plausibly undo. Revision 3's cases stay
  until U4.
- **test_oo2_kit_11** (oo2/0.11): Caps Lock on and lit from power-up through the boot, and LOCKS untouched by the
  ROM; off, set through LOCKS, kept off through START (kit 10's two cases, moved to LOCKS); then test_oo2_kit_09's
  cases, as each kit test carries the one before. **test_oo2_kit_11_carried:** test_oo2_kit_04's cases on it.
- **test_oo2_diag** moves to `oo2/0.11` (U1 at `$B2`).
- The labels table and `tools/test-map.txt` for the new suites and `oo2/0.11/`.
- No mutants. The KBCFG guard fails plainly if Caps Lock moves back into KBCFG.

### The website plan (docs/plans/oo2-web.md)

**No effect.** The page embeds kit `oo2/0.9` (W1's decision 6, the owner, 2026-12-05): an unversioned card at `$B2`
with OODOS 2.0's card, which is exactly what it was. W3's Display note ("Caps Lock on from power-up, kit 0.9's USB
card, revision 2") stays true. Moving the page to `oo2/0.11` is a re-vendor with its own check (the plan's own
words), deferred, [below](#deferred-and-dropped). If it is ever done, 2.0's card keeps its keyboard there, and that
is the point of this redo. Nothing in W1-W3 names `$B3` or kit `oo2/0.10`.

## oodos: 2.1 reshaped

### The Caps Lock addition, by the feature bit (DECIDED, [Q9](#q9))

- **kbd.s's `kb_usbid`** keeps taking `$B2`-`$BF` (revision 2 or later: unchanged from build 18).
- **A new `kb_usbcaps`:** Z clear when the card's `USB_FWMAJ` isn't `$FF` and `USB_FWFEAT` has `USB_FW_CAPS`. It
  replaces input.s's two `cmp #USB_ID_V3`.
- **input.s:** Caps Lock read and set through `USB_LOCKS`, not KBCFG. The open saves LOCKS when the feature is there,
  and the close or the owner's end puts it back, so a program's Caps Lock still goes back with the rest
  (caps-lock.md's behaviour, kept). KBCFG is saved and put back as 2.0 does.
- **The input group's interface stays 3,** its API unchanged: `ICB_CAPS`, `ICW_CAPS`, `ICC_ON`, `ICC_NONE`. Only
  their meaning's wording moves from "revision 3 or later" to "a USB firmware with Caps Lock (feature bit 0;
  firmware 1.1 or later)". Without the feature, `ICW_CAPS` is `E_NODEV` and the fill gives `ICC_NONE`, as build 18
  does on `$B2`.
- **oo2/backplane.inc and oo2/bios.inc** refreshed from oo-2's U1 commit (MANIFEST's source line).

### The cards' revisions: "this revision or later" (DECIDED, [Q10](#q10))

Today's checks are exact but for the USB card's:

| Card | Where | Today (main, build 18) | Proposed (2.1) |
|---|---|---|---|
| USB | kbd.s `kb_usbid`, input.s | `$B2`-`$BF` | the same |
| Sound | sound.s:155 | `$A3` only; otherwise "sound: the card isn't revision 3, the one OODOS drives" and no sound | `$A3`-`$AF`, driven as revision 3 |
| SD | sd.s:80 | `$72` only; otherwise silently no SD driver | `$72`-`$7F`, driven as revision 2 |
| Serial | serial.s:187 (COM2), time.s:258 (the VIA's timer 1) | `$61` only; otherwise `E_NODEV` | `$61`-`$6F` |
| Video | video.s | none: the boot record's protocol class | the same, plus the revision line below for `$94`-`$9F` |

Under the rule (a board revision only adds), "revision *N* or later" is right. An exact check turns a compatible
board into a missing card, which is what happened to 2.0 on `$B3`. Accepting a later revision changes nothing on the
hardware 2.0 drives, so it is growth under the 2.0 freeze.

<a id="the-boot-lines"></a>

### The boot lines (DECIDED, [Q11](#q11))

One shared kernel routine, called by each driver at its start-up and printed with `k_puts` (COM1 and the screen),
before the shell's prompt, once a boot, and only when something is newer than this OODOS knows:

- **A later board revision:** `<card> revision <n>: this OODOS drives revision <m>` (the owner's own form). For
  example: `sound card revision 4: this OODOS drives revision 3`, `USB card revision 3: this OODOS drives revision
  2`. Then the driver goes on and drives it as revision *m*.
- **Firmware features this OODOS doesn't know:** `<card> firmware <maj>.<min>: features $<hh> need a later OODOS`,
  `$hh` being the bits set that it doesn't know. For example: `USB card firmware 1.2: features $02 need a later
  OODOS`. The card is driven with what OODOS knows.
- The card names: "USB card", "SD card", "serial card", "sound card", "video card".
- **No line** for a card or firmware older than OODOS's newest (that is the normal case, and an unversioned USB card
  just has no Caps Lock), or for a card not fitted (the existing lines say so, unchanged).
- **The owner's example "USB card firmware 1.1: Caps Lock control needs OODOS 2.1 or later" can't be printed by the
  OODOS that would need to print it.** 2.0 can't change, and an OODOS that knows what Caps Lock is would use it. So
  an OODOS names what it doesn't know only by its bits, and says it needs a later OODOS. (The ROM could name features
  it knows that the booted OODOS doesn't. That is deferred, [below](#deferred-and-dropped).)
- Which bits an OODOS "knows" is a mask per card type in the kernel: the feature bits named in its backplane.inc
  (`USB_FW_CAPS` for 2.1). For the protocol cards, decided in [Q11](#q11): the same check on `DP_FEATURES` (the
  protocol's bytes 0-1 and the class's bytes, against the bits backplane.inc names) and on `DP_VERSION` (`protocol
  version 2: this OODOS knows 1`).

### The version and the release (DECIDED, [Q12](#q12))

- **Build 19, released as OODOS 2.1 build 19.** Build 18 is on main as "OODOS 2.1 build 18" but was never tagged or
  uploaded. Build numbers are never reused, so the reshaped 2.1 is build 19, with `OSVF_DEV` clear. It is the
  release itself, so there is no separate release bump (2.0's precedent was dev 15 then release 16; here there is no
  development build between). The alternative, dev 19 then release 20, costs a build for nothing.
- **hw/future/release-2.1.md rewritten:** what 2.1 adds (Caps Lock by the firmware's feature bit; every card at its
  revision or later; the boot lines), and what it fixes. The "2.0 finds no USB keyboard on a revision 3 card" fix
  goes: with `$B2` kept, 2.0 has no such problem. A note keeps build 18's story: built on `$B3` and withdrawn before
  release, with the owner's reason.
- **hw/future/caps-lock.md:** a "Redone (2026-12-05)" section at its head (by the feature bit, through LOCKS, the
  card `$B2`). Its PROPOSED choices 1-7 stay, choice 1 now reading "an unversioned card, or firmware 1.0".
- **The books:** the Programmer's Guide's `IN_CONFIG` entry (`03-function-reference.md`: `ICW_CAPS` "on a USB card
  whose firmware has Caps Lock", `ICC_NONE` "the firmware has no Caps Lock") and `07-devices.md` (the USB card's
  firmware and feature bit; every card at its revision or later; the boot lines). The User's Guide's
  `01-starting.md` (the boot lines, with the two examples). `03-commands.md`'s `VER` text if it names the BIOS (0.11).
- **oodos's AGENTS.md:** "2.1, the current release" becomes "2.1, being prepared; 2.0 the current release" until the
  tag.
- **The tag `oodos-2.1` and the card's upload** stay the owner's, after U3 merges ([U5](#the-units-in-order)).

### The tests

- **test/oo2 boots `oo2/0.11` by default** (CMakeLists.txt and kit.h). kit.h's `usb_rev()` becomes `usb_fw()` (the
  `usb` line's `fw=`), and `usb_at_least(3, …)` becomes "needs USB firmware 1.1".
- **test_oo2_dev:** the Caps Lock cases (`kc`) on firmware 1.1 through LOCKS. On an unversioned card (kit `oo2/0.9`,
  `OO2_KIT`): `ICC_NONE` and `E_NODEV`. A 2.0-shaped program's `IN_CONFIG` leaves Caps Lock alone.
- **The boot lines:** one case for each kind on the USB card. The revision line comes from the kernel's known
  revision patched down (`$B2` then looks later), and the features line from the known-features mask patched to 0
  (firmware 1.1's bit 0 then looks unknown), as build 18's tests patched `kb_usbid`. One routine serves every card,
  so the USB card's cases cover it. No new test API is needed.
- **test_oo2_shell, _boot, _call, _monitor:** the version lines (2.1 build 19, ROM BIOS 0.11).
- **OODOS 2.0 on the new firmware, checked once (DECIDED, [Q13](#q13)):** a worktree at `oodos-2.0`, its own
  test/oo2 suites built against ooe-6502's U2 build with `OO2_KIT=oo2/0.11`. Expected: they pass, apart from lines
  that name the ROM's version (2.0's tests predate kit.h). Each other failure is read and reported, not fixed
  (2.0 is frozen). The run's result goes in release-2.1.md. With W3's `tools/fetch_oo2_card.py` merged, the released
  card's image can be booted on `oo2/0.11` the same way, once, as a second check.
- The branch's gate: `tools/check.sh` with `OOE_6502_BUILD` naming ooe-6502's U2 build.

## The units, in order

Each unit is one branch off its repository's main, gated and reviewed by that repository's rules, and merged on the
owner's word in this order, since each builds on the one before.

| # | Repository, branch | What | Gate | Merges after |
|---|---|---|---|---|
| U0 | oo-2 `docs/firmware-versions-plan` | this plan, with the owner's answers recorded | none (content) | the owner's answers |
| U1 | oo-2 `feat/usb-fw` | the design (the ID rule rewritten; the firmware convention; the USB card at `$B2` with firmware 1.1 and LOCKS; the emulator rows; the machine file `rev=2 fw=1.1`), backplane.inc, BIOS 0.11, hw/bios.md (34-36 superseded, 37-40), hw/diag.md, plans/usb-caps.md's superseded note, modules.md checked | `make -C backplane/bios check`; one review round | U0 |
| U2 | ooe-6502 `feat/usb-fw` | `UsbCard`'s `fw=`; kit `oo2/0.11` from U1's commit; test_usb, test_oo2_kit_11 and `_carried`, test_oo2_diag on 0.11; labels and test map | the mapped suites per commit; `tools/check.sh changed main` once; one review round | U1 |
| U3 | oodos `feat/usb-fw` | 2.1 reshaped: LOCKS by the feature bit, every card at its revision or later, the boot lines, build 19, the books, the records, AGENTS.md's wording, oo2/ refreshed; tests on `oo2/0.11`; 2.0's one-time check recorded | `tools/check.sh` (on U2's build); `make -C docs check` if the books' examples move; one review round | U2 |
| U4 | ooe-6502 `chore/retire-kit-0.10` (only if Q7 says so) | kit `oo2/0.10` removed with its suites (`test_oo2_kit_10`, `_carried`), `UsbCard`'s revision 3 and test_usb's cases for it, `rev=` back to 1-2; the test map | the mapped suites; `tools/check.sh changed main` | U3 (oodos no longer boots 0.10) |
| U5 | oodos (no branch) | the tag `oodos-2.1` on U3's merge; the card built and uploaded to S3 as `oo-2/oodos/2.1/` | the owner's word | U3 |

Main after merges, ooe-6502: if U2 and U4 land with no gate between, `tools/check.sh changed <the last gated main>`
once (ooe-6502's rule for two or more branches).

## Questions for the owner

Each was PROPOSED with its recommendation; each is now decided as recommended (the owner, 2026-12-05).

<a id="q1"></a>1. *Decided as recommended (the owner, 2026-12-05).* **The registers: `+$07C` FWMAJ, `+$07D` FWMIN, `+$07E` FWFEAT** (bits 0-6 the card type's
   features, bit 7 reserved to extend into `+$07B`), read-only, on every register card with firmware. `$FF` at
   `+$07C` means no version registers. *Recommended:* it matches `DP_FWVER`'s order, sits beside the ID byte where a
   probe already reads, and needs no change to any card or firmware that came before, since they read `$FF` there
   already. 0 can't mean "none", because the SD card's firmware is 0.2.
<a id="q2"></a>2. *Decided as recommended (the owner, 2026-12-05).* **Which cards: the USB card now; the SD card under the same convention, its registers deferred to
   its next firmware (0.3);** serial, the Console card, the Disk II, DMA and the bridge have no firmware, so their
   ID byte is all they report. *Recommended:* the SD card already reports its version in IDENTIFY and has no feature
   to report, so adding its registers now would be a model change, a kit line and tests for nothing new. When its
   firmware first adds something, it takes the registers.
<a id="q3"></a>3. *Decided as recommended (the owner, 2026-12-05).* **Caps Lock's register: LOCKS at `$08`** (bit 0 Caps Lock), present with feature bit 0, KBCFG's bit
   6 reserved again. *Recommended* over (a) KBCFG's bit 6 as approved on 2026-12-05, where a whole-byte write from
   older software (BIOS 0.9, OODOS 2.0's input group) sets Caps Lock, and (b) bit 6 with an enable bit (bit 5 written
   1 for bit 6 to be taken), which protects older writers but still spends KBCFG's spare bits and makes the save and
   put-back two steps. LOCKS is out of reach of every older writer, and Caps Lock is still read, set, saved and put
   back by 2.1.
<a id="q4"></a>4. *Decided as recommended (the owner, 2026-12-05).* **The USB firmware's numbering: 1.0 the first with the version registers and no features; 1.1 Caps
   Lock (feature bit 0, covering LOCKS and the card's own light).** *Recommended:* as the owner's example has it
   ("firmware 1.1: Caps Lock"). 1.0 gives the emulator a versioned card without the feature, for 2.1's `ICC_NONE`
   path. The unversioned card stays the kits' before `oo2/0.11`.
<a id="q5"></a>5. *Decided as recommended (the owner, 2026-12-05).* **On firmware 1.1, LEDS's bit 1 is ignored and the card lights Caps Lock from its state, whoever
   wrote LEDS,** OODOS 2.0's programs included. *Recommended:* the light is then always right. Before, it was dark
   from power-up while Caps Lock was on, and a 2.0 program that set bit 1 could only make the light wrong. OODOS keeps
   reporting `ICB_LEDS` as set, as caps-lock.md's choice 4 decided. (The other way, LEDS's bit 1 driving the light
   until software first writes LOCKS, adds a hidden state to the card for no user's gain.)
<a id="q6"></a>6. *Decided as recommended (the owner, 2026-12-05).* **BIOS 0.11, not a corrected 0.10;** the USB card at `$B2`-`$BF` in all five places; the card
   table naming each card by its type and a revision at least the ROM's; KBCFG read-modify-write kept, the Apple IIe
   launcher writing 0 again; LOCKS never written by the ROM. *Recommended:* 0.10 is merged and in a kit, so the
   number is taken. The rest follows the rule that software takes a card's revision or later. The card table's
   names are separable if the owner wants the ROM's change smaller.
<a id="q7"></a>7. *Decided as recommended (the owner, 2026-12-05).* **Kit `oo2/0.11` beside `oo2/0.10`, then `oo2/0.10` retired (U4) once oodos no longer boots it:**
   its folder, its two suites and the model's revision 3 removed in a new commit, and `$B3` free again for the USB
   board's next real revision. *Recommended:* kits are never edited, so 0.11 is new. But keeping 0.10 forever would
   either spend `$B3` (the thing this redo avoids) or leave a kit whose `rev=3` means something the board's real
   revision 3 won't. Kit 0.10 was never released: no OODOS release, no page and no card used it. Its files stay in
   ooe-6502's history at `a7cbaa0`. This is a removal, so it is named here for the owner first (ooe-6502's rules).
   The other way: keep 0.10 and its model, and the USB card's next board revision is `$B4`.
<a id="q8"></a>8. *Decided as recommended (the owner, 2026-12-05).* **The model takes `fw=1.0|1.1` on the `usb` line; no `fw=` is the unversioned card; the test API
   unchanged.** *Recommended:* every earlier kit's machine file keeps meaning what it meant, and OODOS's tests reach
   the unknown-feature path by patching the kernel's mask, as build 18 patched `kb_usbid`, not by a new API.
<a id="q9"></a>9. *Decided as recommended (the owner, 2026-12-05).* **OODOS 2.1 finds Caps Lock by `USB_FWFEAT`'s bit 0 and uses LOCKS; the input group stays
   interface 3, its API unchanged.** *Recommended:* nothing a 2.1 program sees changes from build 18 except which
   cards offer Caps Lock. Interface 3 has never been released, so there is no reason to raise it again.
<a id="q10"></a>10. *Decided as recommended (the owner, 2026-12-05).* **Every card OODOS 2.1 drives is taken at its known revision or later** (sound `$A3`-`$AF`, SD
   `$72`-`$7F`, serial `$61`-`$6F`, USB `$B2`-`$BF`) and driven as the revision it knows. *Recommended:* the rule
   says a later board revision only adds, and an exact check is what took 2.0's keyboard away. release-2.1.md left
   this open ("not changed in 2.1, since it would change what 2.0 does on those cards"). It changes nothing on any
   card 2.0 drives.
<a id="q11"></a>11. *Decided as recommended (the owner, 2026-12-05).* **The boot lines, worded as [above](#the-boot-lines):** `sound card revision 4:
   this OODOS drives revision 3`; `USB card firmware 1.2: features $02 need a later OODOS`. Printed once each at the
   driver's start-up, only for something newer than OODOS knows. The same check runs on the protocol cards'
   `DP_FEATURES` and `DP_VERSION`. *Recommended:* plain, short and in the owner's form. The firmware line names bits
   because an OODOS can't name a feature it doesn't know. The protocol cards' check uses the same routine, so it
   costs a few bytes and gives the owner's "says so plainly" to every card.
<a id="q12"></a>12. *Decided as recommended (the owner, 2026-12-05).* **OODOS 2.1 is build 19, released as such (build 18 withdrawn, never tagged).** *Recommended*
   over dev 19 plus release 20, since nothing would sit between them.
<a id="q13"></a>13. *Decided as recommended (the owner, 2026-12-05).* **2.0 on the new firmware is checked once, not by a permanent test:** 2.0's own suites from its
   tag on kit `oo2/0.11`, the result recorded. The permanent guard is test_usb's (whole KBCFG writes leave Caps Lock
   on firmware 1.1). *Recommended:* 2.0 is frozen and its source never changes. What could break 2.0 later is the
   card's model, and test_usb guards that at the register where it would break.
<a id="q14"></a>14. *Decided as recommended (the owner, 2026-12-05).* **The superseded records keep their text with a note** (plans/usb-caps.md's status line and a
   "Superseded" section; hw/bios.md's 34-36; design.md's history note; oodos's caps-lock.md and release-2.1.md), each
   quoting the owner: "a firmware feature shouldn't spend an ID revision". *Recommended:* the history stays readable
   where it was written, as the house keeps decisions.

## Deferred and dropped

**Deferred** (an addition after this redo; none of it is built):

- **The SD card's version registers:** with its next firmware (0.3), when it has a feature to report (Q2). Not built.
- **The bridge's firmware:** if its FPGA ever gets a field update, it takes `+$07C-$07E`. Blocked by the bridge's
  part, still open in hw/design.md.
- **The boot record carrying a register card's firmware** (`RC_FWMAJ`/`RC_FWMIN` filled for register cards, a flag
  bit, `RB_VER` 2): an addition after; not built. OODOS reads the card itself.
- **The ROM showing firmware versions** in its printed card table and the diagnostics' U1, and naming features the
  booted OODOS doesn't know: an addition after; not built.
- **A firmware update path for the register cards** (the protocol cards have FW_BEGIN and FW_COMMIT; the USB and SD
  cards have none designed): not built.
- **OODOS showing the cards' firmware** (in `VER` or a card listing): an addition after 2.1; not built.
- **The OO-2 page moving to kit `oo2/0.11`:** a re-vendor with its own check, the web plan's rule. Not built. The
  page stays on `oo2/0.9`.
- **An e2e of the released 2.0 card on `oo2/0.11` on the page:** blocked by the page's kit (above) and W3's merge
  (`tools/fetch_oo2_card.py` is on `feat/oo2-web-w3`, not main).
- **Num Lock's and Scroll Lock's state in LOCKS** (its bits 1-2, kept for them): not built; no use for them yet.

**Dropped:**

- **The USB card's revision 3, `$B3`, as Caps Lock's carrier:** a firmware feature shouldn't spend one of the card's
  sixteen revisions, and it took OODOS 2.0's keyboard away (the owner, 2026-12-05).
- **KBCFG's bit 6 as Caps Lock** (if Q3 is answered as recommended): on a `$B2` card, older software's whole-byte
  writes would set it.
- **BIOS 0.10's "each card has one revision in the ROM"** (decision 34): it turns a compatible later board into a
  missing card.
- **OODOS 2.1 build 18 as the release:** built on `$B3`; never tagged or uploaded.
- **Kit `oo2/0.10` and the model's revision 3** (if Q7 is answered as recommended): never released, and keeping them
  would spend `$B3`. Their history stays.
- **OODOS 2.1's "fix" for 2.0 on a revision 3 card:** with the card at `$B2` there is nothing to fix.

## The owner's answers

The owner, 2026-12-05: "as recommended, build the redo". Each of the fourteen is **decided as recommended (the owner,
2026-12-05)**:

1. Q1: decided as recommended (the owner, 2026-12-05). `+$07C` FWMAJ, `+$07D` FWMIN, `+$07E` FWFEAT, `$FF` at
   `+$07C` for none.
2. Q2: decided as recommended (the owner, 2026-12-05). The USB card now; the SD card's registers with its next
   firmware (deferred, not built).
3. Q3: decided as recommended (the owner, 2026-12-05). **Caps Lock is in a new register, LOCKS at `$08`** (bit 0
   `USB_LK_CAPS`), present with feature bit 0; **not KBCFG's bit 6**, which is reserved again. This changes the
   choice approved earlier the same day (KBCFG's bit 6), because older software writes KBCFG whole.
4. Q4: decided as recommended (the owner, 2026-12-05). Firmware 1.0 the first with the version registers; 1.1 Caps
   Lock, feature bit 0.
5. Q5: decided as recommended (the owner, 2026-12-05). On firmware 1.1 the card lights Caps Lock from its state;
   LEDS's bit 1 is ignored for the light.
6. Q6: decided as recommended (the owner, 2026-12-05). BIOS 0.11, the card table's names by type and minimum
   revision included.
7. Q7: decided as recommended (the owner, 2026-12-05). **Kit `oo2/0.11` beside `oo2/0.10`, then kit `oo2/0.10` and
   the emulated USB revision 3 retired** (U4) once oodos no longer boots 0.10; `$B3` is free again for the board's
   next real revision. The removal is the owner's word, given here.
8. Q8: decided as recommended (the owner, 2026-12-05). `fw=1.0|1.1` on the `usb` line; the test API unchanged.
9. Q9: decided as recommended (the owner, 2026-12-05). 2.1 finds Caps Lock by `USB_FWFEAT`'s bit 0 and uses LOCKS;
   the input group stays interface 3.
10. Q10: decided as recommended (the owner, 2026-12-05). Every card at its known revision or later.
11. Q11: decided as recommended (the owner, 2026-12-05). The boot lines as worded, the protocol cards'
    `DP_FEATURES` and `DP_VERSION` check included.
12. Q12: decided as recommended (the owner, 2026-12-05). OODOS 2.1 is build 19, released as such.
13. Q13: decided as recommended (the owner, 2026-12-05). 2.0 checked once on kit `oo2/0.11`, the result recorded.
14. Q14: decided as recommended (the owner, 2026-12-05). The superseded records keep their text with a note.
