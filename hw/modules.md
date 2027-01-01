# Modules for 6502 computer #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point. It describes the OO-1 until the
> OO-2's spec rewrites it; where it differs from [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md), the kickoff stands.
>
> **The OO-2's spec, batch 2 (decided by the owner 2026-12-02):** the pin-out's signals are the OO-2's, as
> [design.md, "Backplane Signals"](design.md#backplane-signals) has them: SYNC carries VDA and VPA both high;
> the spare RSV0 becomes /TOPRAM; RSV1 stays spare and BR0-BR2 stay reserved for the OO-1's bridged expansion bus.
> (Corrected 2026-12-02, the owner: the two CPUs of the kickoff's 19 are on one CPU card, not two, so the backplane
> carries nothing for them; batch 2's /ML, /BREQ2 and /BGNT2, which took RSV1, BR0 and BR1 for SMP, are undone.)
> The positions are still the owner's. The module ID list's memory rows are the OO-2's.
>
> **The OO-2's spec, batch 5 (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02)):** the module ID list is the
> OO-2's, with each card's ID byte ([design.md](design.md), each card's section); the chain and the notes name the
> flash, not ROM A and ROM B; the interrupt poll answers on D(ID) across D0-D15, as batch 2's poll registers (IRQL
> and IRQH) read it; and the Console card and the bus spy ask for the bus by RDY and are granted it by the CPU card's
> **external grant,** a cycle with /DMA and /IACK low and PS0-PS3 `0xE`, before they pull BE
> ([design.md, "Taking the bus"](design.md#taking-the-bus-the-cpu-cards-grant), batch 5's point 14). No contact is
> added: RSV1 stays spare.
>
> **The dual-816 CPU card (2026-12-26, oo-2 issue 55):** the RAM moves onto the CPU card, so the chain has no RAM card;
> module ID `0x0` is reserved for the inter-processor interrupt (the owner's D6); the north bridge is revision 6
> (`$D6`) and the DMA controller revision 5 (`$85`), in the card's FPGA ([design.md](design.md#the-dual-816-cpu-card)).
> The backplane's contacts don't change. The RAM card's rows stay, for the frozen kits `oo2/0.1` to `oo2/0.15`.

## Chain ##

CPU card (CPU, north bridge, clock, DS3231, DMA controller, the flash) -> RAM card -> the cards (serial, SD, video,
sound, USB, Disk II, Console, the OO-AP, later Ethernet) -> the bus spy

*(Dual-816, 2026-12-26: the CPU card (CPU 0 and CPU 1, the chipset FPGA with the north bridge and the DMA controller,
the RAM, the clock, the DS3231, the flash) -> the cards -> the bus spy. The chain above, with its RAM card, is the
frozen kits' machine.)*

*(2026-11-17, B6: the "LSD (Level Shift Driver)" element is dropped. The bus is 5 V only and every card meets it at
5 V, so no level shifting is needed between cards; a card with 3.3 V parts, such as the bus spy (an ESP32 in the OO-1's design) or an
RP2350 card, shifts its own levels on the card. The ROM is the CPU card's flash; the RAM is one card.)*

## Notes: ##

  - One clock: it is on the CPU card, and there is one backplane and one CPU card, so no clock needs a disable
    switch. *(2026-11-17, B6: was "only 1 active clock per stack", from the stacked-module days.)*
  - The bus carries 5 V only (decided, the owner, 2026-11-14). A card that needs 3.3 V or another voltage regulates
    it from the 5 V on the card. *(Replaces the 62-pin bus's +24 V, which every card regulated down.)*
  - /RESET may be pulled low by _any_ module, and that resets the system. Soft starts should go high after 100ms.
    - use a 100k resistor and 1uf cap to the 5 V rail, clamp /RESET high with a zener diode. *(2026-11-17, B6: the
      note is kept; "V~CC1~" is the bus's 5 V now.)*
  - Each module with registers has an ID (2^4), which the north bridge puts on PS0-PS3. More than one ID can be
    served by a physical card. The ID in most cases sets Chip Enable (CE) or Chip Select (CS) of the target using a
    decoder. Memory (the RAM card and the flash) has no ID: it answers by its address while /MEM is low.
    *(Batch 5: was "the RAM card, ROM A and ROM B", the OO-1's.)*


## Bus Pin Out ##

### 98-pin PCIe x8 card edge, keyed, 5 V only (proposed: a draft) ###

**Signals decided; every position is open, the owner's.** The connector is the 98-contact card edge that PCIe x8
slots use (decided, the owner, 2026-11-14), but the bus is the OO-1's own: the slot is shrouded and keyed so that no
other card fits. The shroud, its key and the socket's part number are the owner's. The table below is B6's draft
(2026-11-17): the signal list in it is decided; every pin number, the split between the sides and the placement of
the grounds are open, for the owner's board design.

Dir is seen from the CPU card. OUT: the CPU card drives it. IN: a card drives it. IN/OUT: both. OUT (master): the
master holding the bus drives it, which is the CPU card (the north bridge, or the DMA controller beside it), or the
Console card or the bus spy once it has taken the bus with BE, which it pulls only after it has asked by RDY and
seen the CPU card's external grant (/DMA and /IACK low, PS0-PS3 `0xE`). While the Console card or the bus spy holds BE, the
CPU card lets go of /WORD, /OE, /MEM and PS0-PS3 as well as the address, the data and RWB; a master that makes only
byte cycles, such as the bus spy, may leave /WORD to its pull-up. /IACK and /DMA stay the CPU card's. In the cycle
it pulls BE low, the Console card or the bus spy enables its own drivers, with /MEM and /OE high, RWB a read and
PS0-PS3 `0xE`, its ID. Before it releases BE, it drives /MEM and /OE inactive (high), RWB to read, PS0-PS3 to `0xF`
and /WORD high if it drives /WORD, for at least one cycle, so that the pull-ups only hold lines that are already
high. The DMA controller, on the CPU card, needs no such cycle when it releases BE: the CPU card drives the lines
again at once (B6, review rounds 2 and 3).

| Pin | Name | Dir | Description |
|---|---|---|---|
| A1 | GND | | ground |
| A2 | +5V | | power |
| A3 | +5V | | power |
| A4 | +5V | | power |
| A5 | GND | | ground |
| A6 | /RESET | IN/OUT | reset; open drain, pulled up; any card (the bus spy too) may hold it |
| A7 | /NMI | IN | non-maskable interrupt; open drain, pulled up; the USB card (Pause/Break) and the Console card (its breakpoint) pull it |
| A8 | /IRQ | IN | interrupt request; open drain, pulled up |
| A9 | AMODE | OUT | Apple II mode is active (the north bridge) |
| A10 | GND | | ground |
| A11 | /BOOTSEL | IN | boot from RAM, not ROM (the bus spy); open drain, pulled up |
| key | | | the key, between 11 and 12 |
| A12 | GND | | ground |
| A13-A16 | D0-D3 | IN/OUT | data, the byte lane; weak pull-ups on D0-D15 on the backplane; both polls, the interrupt poll and the DMA request poll, answer on D(ID) |
| A17 | GND | | ground |
| A18-A21 | D4-D7 | IN/OUT | data, the byte lane |
| A22 | GND | | ground |
| A23-A26 | D8-D11 | IN/OUT | data, the odd byte of a word cycle; both polls' IDs 8-B |
| A27 | GND | | ground |
| A28-A31 | D12-D15 | IN/OUT | data, the odd byte of a word cycle; both polls' IDs C-F |
| A32 | GND | | ground |
| A33 | RWB | OUT (master) | read/write; pulled up, so a cycle no master drives is a read, with /OE high |
| A34 | /OE | OUT (master) | read strobe; driven by whichever master holds the bus, as it drives RWB; pulled up |
| A35 | /WORD | OUT (master) | low on a word cycle (both lanes, at an even address), high on a byte cycle; pulled up, so a master that never drives it makes byte cycles (the bus spy, which makes only byte cycles, leaves it to the pull-up) |
| A36 | /MEM | OUT (master) | a memory cycle: memory decodes A0-A23 only while it is low; high on an I/O cycle, a poll and the DMA takeover; pulled up |
| A37 | GND | | ground, beside PHI2 |
| A38 | PHI2 | OUT | the CPU clock, 50% duty |
| A39 | GND | | ground, beside PHI2 |
| A40 | RDY | IN/OUT | ready; open drain, pulled up; the DMA controller's, and the Console card's and the bus spy's request for the bus (or a halt), which the CPU card passes to the CPU at a cycle boundary (a slow card uses /WAIT) |
| A41 | BE | IN/OUT | bus enable; open drain, pulled up; low floats the CPU (its address, data and RWB) and the north bridge's address drivers, and the DMA controller, the Console card or the bus spy then drives the bus; the DMA controller (on the CPU card) pulls it, and the Console card or the bus spy only after the CPU card's external grant ([design.md](design.md#taking-the-bus-the-cpu-cards-grant)) |
| A42 | /WAIT | IN | a slow card's wait states; open drain, pulled up (about 470 Ω, back up in about 26 ns, a quarter of the 97.8 ns cycle at 10.23 MHz: [clock-8mhz.md, the backplane at 10.23 MHz](clock-8mhz.md#the-backplane-at-818-mhz); when a card must pull it: [design.md](design.md#wait-states-and-the-read-budget)); the north bridge turns it into RDY for the CPU, and the DMA controller stretches its grant by it |
| A43 | SYNC | OUT | opcode fetch: the W65C816S's VDA and VPA both high (single step, the bus spy) |
| A44 | GND | | ground, beside OSC |
| A45 | OSC | OUT | the 14.31818 MHz master clock |
| A46 | GND | | ground, beside OSC |
| A47 | VPB | OUT | vector pull (the north bridge's vector rule) |
| A48 | TC | OUT | terminal count, with a transfer's last byte or word (the DMA controller) |
| A49 | /TOPRAM | OUT (master) | batch 2: this memory cycle is for the RAM under the top megabyte; the DMA controller pulls it for a channel whose space says so; pulled up |
| B1 | GND | | ground |
| B2 | +5V | | power |
| B3 | +5V | | power |
| B4 | +5V | | power |
| B5 | GND | | ground |
| B6 | BR0 | | reserved for a future bridged bus: routed to every slot, no card connects it |
| B7 | BR1 | | reserved, as BR0 |
| B8 | BR2 | | reserved, as BR0 |
| B9 | /DREQ | IN | a card's DMA request; one open-drain line all cards share, pulled up |
| B10 | GND | | ground |
| B11 | RSV1 | | spare: routed to every slot, no card connects it (batch 5 considered a grant line here, and grants by a cycle instead) |
| key | | | |
| B12 | GND | | ground |
| B13-B16 | A0-A3 | OUT (master) | address; A0-A6 are also a card's register select |
| B17 | GND | | ground |
| B18-B21 | A4-A7 | OUT (master) | address |
| B22 | GND | | ground |
| B23-B26 | A8-A11 | OUT (master) | address |
| B27 | GND | | ground |
| B28-B31 | A12-A15 | OUT (master) | address |
| B32 | GND | | ground |
| B33-B36 | A16-A19 | OUT (master) | address |
| B37 | GND | | ground |
| B38-B41 | A20-A23 | OUT (master) | address; A20-A23 are new on this bus (the 24-bit map) |
| B42 | GND | | ground |
| B43-B46 | PS0-PS3 | OUT (master) | module ID: the card of the I/O block; `0xD` on the CPU's memory cycle, `0x8` on DMA's own cycles, the card's in a fly-by grant, `0xE` while the Console card or the bus spy holds the bus; pulled up, to `0xF`, the idle bus's ID, never a card's, so a cycle no master drives selects no card's registers |
| B47 | GND | | ground |
| B48 | /IACK | OUT | the north bridge's interrupt poll (with /DMA low too: the DMA controller's request poll with PS0-PS3 `0x8`, or the external grant with `0xE`); pulled up |
| B49 | /DMA | OUT | the DMA controller's poll and grant cycles, and the external grant (with /IACK); in a DMA grant the card named on PS0-PS3 moves its data register; pulled up |

**The counts.** 68 lines (65 signals and BR0-BR2), 6 +5V, 23 GND and 1 spare: 98 contacts, 49 a side (batch 2, as
corrected; the OO-1's draft had 67 lines and 2 spares).

| | Side A | Side B | Total |
|---|---|---|---|
| lines (with BR0-BR2) | 34 | 34 | 68 |
| +5V | 3 | 3 | 6 |
| GND | 12 | 11 | 23 |
| spare (RSV1) | 0 | 1 | 1 |
| contacts | 49 | 49 | 98 |

**The draft's rules.**
- Power, then the slow lines, in the short segment (1-11): GND, three +5V and GND on each side, then /RESET, /NMI,
  /IRQ, AMODE and /BOOTSEL on side A, and BR0-BR2 and /DREQ on side B. RDY, BE and /WAIT, open drain but acting
  within a cycle, sit beside PHI2.
- Data on side A and address on side B, D0-D15 and A0-A23 in order, so a card routes straight.
- At most four lines between two grounds, on both sides. Every routed line counts, the spares and BR0-BR2 too, so a
  later use of them keeps the rule; a +5V contact doesn't count as a return, and neither does the key (each side
  has a ground at 10 and at 12).
- A ground on either side of PHI2 and of OSC, as the 62-pin bus had beside PHI2.
- What was left was spare, RSV0 and RSV1; batch 2 gives RSV0 to /TOPRAM, and RSV1 stays spare.
- **The six +5V contacts** carry a slot's whole current. Whether six are enough stands on the chosen connector's
  current rating per contact and the owner's budget for each of the 8 slots.

**Pull-ups on the backplane,** so that an empty slot leaves its lines in a known state, and a cycle that no master
drives (a BE handover, between one master letting go and the next driving) selects nothing: RDY, BE, /BOOTSEL,
/RESET, /NMI and /IRQ; /WAIT and /DREQ (open drain); weak ones on D0-D15, for both polls and for an unmapped read
(`$FF`, or `$FFFF` as a word); /WORD, /MEM, /DMA, /IACK and /OE, so that such a cycle selects no memory and makes no
poll; PS0-PS3, to `0xF`, the idle bus's ID, which no card is given, so that no card's registers answer it; and RWB,
so that it is a read, with /OE high. A0-A23 have no pull-ups and float then, which is harmless with nothing selected.
A pull-up alone raises a released line slowly on a loaded passive bus, many cycles at 10.23 MHz, so the Console card
and the bus spy leave none of the lines they drive to the pull-ups. In the cycle it pulls BE low, such a master
enables its own drivers, with /MEM and /OE high, RWB a read and PS0-PS3 `0xE`, its ID. Before it releases BE, it
drives /MEM and /OE inactive (high), RWB to read, PS0-PS3 to `0xF` and /WORD high if it drives /WORD, for at least
one cycle, and the pull-ups then only hold lines that are already high. /IACK and /DMA stay the CPU card's. The DMA
controller's release needs no idle cycle, since the CPU card drives the lines again at once (B6, review rounds 2
and 3).

**From the 62-pin bus.** Every 62-pin signal carries over but DRQ0-DRQ3 and /DACK0-/DACK3 (8 lines, replaced by
/DREQ and /DMA) and +24 V (5 V only). New: D8-D15, A20-A23, /MEM, /DMA, /DREQ, /WAIT, /WORD and BR0-BR2. The
62-pin table is no longer here: it is in the OO-1's design.md,
[the 62-pin bus, the first design's](https://github.com/jeffersonjhunt/oo-1/blob/v1.0.1/hw/design.md#the-62-pin-bus-the-first-designs). Signal details are in
[design.md](design.md#backplane-signals) and
[the new bus](design.md#the-new-bus-memory-by-address-dma-by-module-id-one-backplane).


## Modules Id List ##

| ID | Module | Where |
| --- | --- | --- |
| 0x0 | **reserved: the inter-processor interrupt** (IPI), the dual-816 card's (the owner's D6, 2026-12-26: [design.md](design.md#interrupts-on-the-dual-816-card)); no card takes it | the CPU card |
| 0x1-0x4 | free (with 0x0, once RAM A-D and ROM A; memory is selected by its address on the new bus); Ethernet takes one when its card is designed | |
| 0x5 | the OO-AP, the math coprocessor: ID byte `$51`, the device protocol's class 4 (the kickoff's 17; batch 5): [design.md](design.md#the-oo-ap), [expansion/ooap-design.md](expansion/ooap-design.md) | a slot |
| 0x6 | serial: COM1/COM2, LPT, the VIA; ID byte `$61` | a slot |
| 0x7 | mass storage (SD); ID byte `$72` (batch 5: the word port) | a slot |
| 0x8 | the DMA controller, ID byte `$84` (batch 2); `$85` on the dual-816 card, revision 5 (2026-12-26) | the CPU card |
| 0x9 | video (the device protocol; batch 4's) | a slot |
| 0xA | sound, revision 3 (the device protocol; batch 4's) | a slot |
| 0xB | USB, gamepads, game port and speaker; ID byte `$B2` (batch 5: the gamepads) | a slot |
| 0xC | Disk II controller; ID byte `$C1` | a slot |
| 0xD | the north bridge (registers); ID byte `$D5` (batch 2); `$D6` on the dual-816 card, revision 6 (2026-12-26); `$D7`, revision 7, revision 6 with the multiplier and divider (2026-12-31, from kit `oo2/0.17`) | the CPU card |
| 0xE | Console (the front panel); ID byte `$E2` (batch 5: 24-bit addresses) | a slot |
| 0xF | reserved: the idle bus's ID, the value PS0-PS3's pull-ups give a cycle no master drives; never a card's (B6). Once the clock's, which moved onto the CPU card, 2026-10-30 | |
| none | the RAM card, 16 MB, by address: `$000000-$EFFFFF` for the CPU, the top megabyte by /TOPRAM; eight 1M × 16 3.3 V SRAMs, 8 ns, behind translators on the 5 V bus ([design.md](design.md#the-ram-card)). **Superseded 2026-12-26:** on the dual-816 card the same parts are on the CPU card ([design.md](design.md#the-ram-on-the-dual-816-card)); the row stays for the frozen kits | a slot |
| none | the flash, 2 MB in 32 pages of 64 KB, 16 bits wide: page 0 at `$FF0000`, three slots at `$FC0000-$FEFFFF` ([design.md](design.md#the-roms-page-registers)) | the CPU card |
| none | the bus spy (a bus master, no registers; ESP32) | a slot |

- **The new bus (98 pins, 2026-11-14):** memory is selected by its address, so IDs 0x0-0x5 (once RAM A-D, ROM A
  and B) were freed; 0x5 is the OO-AP's, 0x0 the IPI's on the dual-816 card (2026-12-26), 0x1-0x4 stay free
  (Ethernet's among them); 0xF is the idle bus's, never a
  card's (B6): [design.md](design.md#the-new-bus-memory-by-address-dma-by-module-id-one-backplane).
- **On the OO-2** each card's registers are the first 128 bytes of its 4 KB block at `$F80000` + ID × `$1000`, its ID
  byte at +`$7F`; a protocol card (video, sound, the OO-AP, Ethernet) has the device protocol above them
  ([design.md](design.md#the-physical-map-on-the-new-bus)). The OO-1's windows and its earlier bridge and DMA
  revisions are gone (batch 2).
- **One backplane, no expansion chassis** (decided, 2026-11-14): 8 slots (the owner, 2026-11-22). The CPU card
  carries the CPU, the north bridge, the clock, the DS3231, the DMA controller and the flash. BR0-BR2 stay reserved,
  unassigned, for a bridged expansion bus; the OO-AP's discrete build uses none of them, its boards on a private
  ribbon (batch 5). Slow cards ask for wait states by /WAIT:
  [design.md](design.md#one-backplane-the-slots-and-the-reserved-pins).
