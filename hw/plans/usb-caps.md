# Plan: the USB card's Caps Lock (revision 3)

**Status: SUPERSEDED (2026-12-05) by [plans/firmware-versions.md](firmware-versions.md).** The owner: "a firmware
feature shouldn't spend an ID revision". The card stays `$B2`; Caps Lock is its firmware 1.1's feature (bit 0 of
`USB_FWFEAT`), read and set through a new register, LOCKS at `$08`, not KBCFG's bit 6; the ROM is BIOS 0.11, kit
`oo2/0.11`. Questions 1 and 3 hold as decided; 2, 4 and 5 are replaced ([below](#superseded)). The record is kept as
it was written.

**Status as written: decided (the owner, 2026-12-05, "as recommended"); built on `feat/usb-caps`.** The questions are below,
each with its recommendation, then the owner's answer. The spec is [design.md's USB card](../design.md#the-usb-card)
and [Caps Lock, revision 3](../design.md#caps-lock-revision-3); the ROM's part is [bios.md's decisions
34-36](../bios.md#bios-010-usb-caps).

## The problem

The USB card (module `0xB`, revision 2, `$B2`), carried from the OO-1, keeps Caps Lock as its own state:

- on at power-up, as a IIe is usually left;
- toggled by the keyboard's Caps Lock key;
- never readable: no register gives it;
- never shown: the lights are LEDS (`$05`, write-only), which /RESET sets to 0, and the card never drives them itself.

So from power-up the Caps Lock light is dark while Caps Lock is on, and no program can know or set Caps Lock. The
context: OODOS 2.x's keyboard and the C programs built with oocc read the card's cooked characters, which come as
capitals from power-up; OODOS 2.0's books say the lights are only lights and no call sets Caps Lock, and its freeze
record lists "Setting Caps Lock" as deferred, blocked by the card.

## Questions

1. **The card drives Caps Lock's light itself, from its own state:** lit at power-up, toggled with the key, as a PC
   keyboard's controller does it. The light can then never disagree with the state. *Recommended* (the other way, the
   card's state readable and software keeping the light, leaves the light wrong whenever no software is looking: at
   power-up, under the ROM, in Apple IIe mode).
2. **A KBCFG bit reads Caps Lock's state and, written, sets it: bit 6.** *Recommended:* KBCFG is the keyboard's
   setting register already, and the one OODOS 2.x saves at an open and puts back at the close, so Caps Lock is put
   back with it. Bits 4-5 stay free beside the layout's bits 0-3 (the layout can grow to six bits); bit 6 sits by
   bit 7, the other keyboard setting that isn't the layout. A write sets Caps Lock, so software changes KBCFG
   read-modify-write; the ROM, the only writer besides OODOS, does from BIOS 0.10. (Considered and not recommended:
   a strobe bit, bit 5, that a write must set for bit 6 to be taken, so a whole-byte write couldn't change Caps
   Lock. It protects writers that don't read first, and there are none on the OO-2 once the ROM reads first; it
   costs a second bit, and a saved byte put back would no longer put Caps Lock back.)
3. **LEDS keeps Num Lock (bit 0) and Scroll Lock (bit 2) as software's;** its Caps Lock bit (1) is ignored, now
   reserved: write 0. *Recommended:* the card has no meaning for Num Lock or Scroll Lock, so they stay lights.
4. **The card's revision is raised, `$B2` to `$B3`,** so software can tell the card whose Caps Lock it can read and
   set. *Recommended*, as each earlier change to a card's registers raised its ID's low digit.
5. **The ROM: BIOS 0.10, kit `oo2/0.10`.** The ROM checks the USB card's ID in five places (and names it in the
   card table) and writes KBCFG whole in four, so it changes: it drives `$B3` (each card has one revision in the
   ROM), and writes KBCFG read-modify-write. It never wrote LEDS. *Recommended:* a new BIOS and a new kit, as 0.9
   was made; the kit's machine file has `usb ... rev=3`. The kits `oo2/0.1` to `oo2/0.9` stay, with `rev=2`, and
   ooe-6502 keeps revision 2's model for them.
6. **OODOS 2.x follows as an addition under its 2.0 freeze:** the input group's `IN_CONFIG` gains Caps Lock, the
   group's interface version 2 to 3, its entries "Since OODOS 2.x"; growth only. That is oodos's work, with its own
   proposals there. *Recommended.*

## The owner's answer

**2026-12-05, the owner: "as recommended".** Questions 1-6 are answered as recommended: the card drives Caps Lock's
light from its own state; KBCFG's bit 6 reads and sets Caps Lock; LEDS keeps Num Lock and Scroll Lock, its bit 1
reserved; the card is revision 3, `$B3`; BIOS 0.10 and kit `oo2/0.10`; OODOS follows as an addition. Built on three
branches, none merged: oo-2's `feat/usb-caps` (this record, the spec, BIOS 0.10), ooe-6502's `feat/usb-caps` (the
card's model, the kit), oodos's `feat/caps-lock` (the input group's version 3). They merge in that order.

<a id="superseded"></a>
## Superseded (2026-12-05)

The same day, before any release used it, the owner withdrew revision 3: Caps Lock is in the card's controller
firmware, and nothing on the board changed, so it shouldn't have spent one of the ID's sixteen revisions; and the
change left the released OODOS 2.0, which takes only `$B2`, without its keyboard on the new card.
[plans/firmware-versions.md](firmware-versions.md) redoes it, decided as recommended (the owner, 2026-12-05):

- **Question 1 holds:** the card drives Caps Lock's light from its own state.
- **Question 2 is replaced:** Caps Lock is LOCKS's bit 0 (`$08`), present when the firmware's feature bit 0 says so;
  KBCFG's bit 6 is reserved again. Older software writes KBCFG whole (BIOS 0.9, OODOS 2.0's input group), and on a
  `$B2` card that write would have set Caps Lock: the "no such writers" reasoning held only while the card had an ID
  older software didn't drive.
- **Question 3 holds,** with the firmware: LEDS's bit 1 is ignored only on firmware with Caps Lock.
- **Question 4 is replaced:** the card stays `$B2`; its firmware reports 1.1 and feature bit 0 at `+$07C-$07E`.
- **Question 5 is replaced:** BIOS 0.11 and kit `oo2/0.11` (hw/bios.md, decisions 37-40); kit `oo2/0.10` is retired.
- **Question 6 holds:** OODOS 2.1 finds Caps Lock by the feature bit, its input group's API unchanged.
