# The Clock: 10.23 MHz, the 65C816's Bus, and 3.3 V RAM #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point.
>
> **Rewritten for the OO-2 (batch 1 of the spec, 2026-12-02).** This was the OO-1's record of its 8.18 MHz clock
> (decided 2026-11-27, built 2026-11-28), with a closing section, "Later: 10.23 MHz and the 65816". That section is
> now the design, and the 8.18 MHz parts are the OO-1's history, kept by the history of this file and by oo-1
> v1.0.1, not here. What is left is the OO-2's clock record: the Si5351A's settings, the 65C816's bus timing and
> the read budget, which [design.md, "CPU and clocks"](design.md#cpu-and-clocks) states as decisions; and the three
> parts of the OO-1's design that carry over (the 3.3 V RAM card, the video card's aperture cache, the backplane at
> speed), for the batches that rewrite them.

The timing figures are estimates, made with design.md's assumed delays ([wait states and the read
budget](design.md#wait-states-and-the-read-budget)): tADS 30 ns, tDSR 10 ns, the north bridge 10 ns, 5 ns a
transceiver, a card's decode 10 ns (5 ns with the RAM card's CPLD), lane steering 5 ns, and the bank byte's latch
about 9 ns. Each part's datasheet and the bench are to check them.

## Goals ##

**OO-2 (decided 2026-12-02, [the kickoff](kickoff.md)'s 2).**

- A W65C816S at **10.23 MHz** (10,227,272 Hz) in native mode, from the same Si5351A the OO-1 chose.
- **Apple IIe mode cycle-exact,** as on the OO-1 and the IIe: 65 cycles a line, 17,030 a frame, the long cycle
  kept.
- **No wait states on memory;** one on an I/O register's cycle and one on the ROM's, which the north bridge inserts.
- **The parts the OO-1 chose carry over:** the Si5351A, the 4:3 PHI2 shape and the early write strobe, the 3.3 V RAM
  card at 8 ns, the 5 ns decode, and the video card's aperture cache with /WAIT.

<a id="later-1023-mhz-and-the-65816"></a>

## The clock ##

**OO-2 (decided 2026-12-02).** One Si5351A on the CPU card (25 MHz crystal), one PLL with integer dividers for
both outputs, so they stay locked to each other:

| | The OO-2 |
|---|---|
| PLL A | **715.909 MHz,** 25 MHz × (28 + 7/11), exact |
| Output 0, the master, to the north bridge's divider | **÷10: 71.5909 MHz** (5 × 14.31818 MHz) |
| Output 1, OSC (the backplane's B30) | **÷50: 14.31818 MHz** |
| Native PHI2 | **÷7: 10.2273 MHz,** 97.8 ns (exactly 112,500,000 / 11 Hz; `HZ` = 10,227,272) |
| PHI2's shape | **4:3:** 55.9 ns high (4 ticks), 41.9 ns low (3 ticks) |
| Apple IIe mode | **÷70, every 65th cycle ÷80:** 977.8 ns and 1,117.5 ns, the same cycles to the nanosecond as the OO-1's ÷56 and ÷64 of 57.27 MHz |
| *Reserved: the SNES's master* | *PLL B at 859.0909 MHz, 25 MHz × (34 + 4/11), exact; output 2 ÷40: 21.47727 MHz* |

- **Nothing writes the Si5351A at power-on.** It is ordered NVM-programmed with the settings above, as the OO-1
  decided ([question 1](#open-questions)), and comes up with its outputs running. The OO-1's "Later" section had
  the bridge write a 10.23 MHz setting at reset beside the 8.18 MHz one; with one setting there is nothing to write.
- **The divider stays synchronous** in the north bridge, on the master, which it counts at 71.59 MHz. Changing mode
  is a change of divider at a cycle boundary, with no short pulse and no clock multiplexer. *To check* against the
  bridge's part, which stays open ([design.md](design.md#the-north-bridge)): the OO-1's ATF1508AS-7 was rated at about twice the OO-1's 57.27 MHz.
- **Write strobes end one master tick early.** The north bridge ends /WE (and any card's write strobe it qualifies)
  14.0 ns before PHI2 falls, from the master clock: the CPU holds its write data only a few nanoseconds after the
  fall, and a strobe gated by PHI2 would reach the memory later than that.
- **Why 4:3 still:** the low phase carries the address and the bank byte, the high phase the data. 41.9 ns low is
  enough for tADS (30 ns) and the bank byte's latch only just; *to check* against the W65C816S's sheet and on the
  bench ([below](#the-65c816s-bus-timing)). Both phases are above the part's 5 V minimum pulse widths.
- **The SNES's clock, reserved (decided 2026-12-02):** the Si5351A's second PLL and third output make it, exact, from the same
  crystal. *To check:* that the part ordered has three outputs (the 10-pin Si5351A does) and that its NVM can hold
  output 2 off until a SNES mode turns it on. Nothing uses it until there is a SNES mode.
- **The bridge's timebase counts OSC,** which doesn't change: the tick and its millisecond count as on the OO-1. In
  CPU cycles a millisecond is now about 10,227.3 (112,500 in 11 ms). The timebase is [design.md's](design.md#the-timebase).

## The 65C816's bus timing ##

**OO-2 (decided 2026-12-02,** the OO-1's "Later" section's figures; each *to check* against the W65C816S's
sheet).

- **The bank byte** (A16-A23 on D0-D7 while PHI2 is low) reaches the north bridge through the CPU card's latch
  about 9 ns after the low address. It is the last address bit to settle, so every path below that decodes by the
  bank byte loses those 9 ns.
- **The read transceiver turns on one master tick (14 ns) after PHI2 rises,** never at the rise: the CPU drives the
  bank byte about 10 ns into the high phase, and the transceiver turning on earlier would fight it.
- **VDA and VPA** let the north bridge make no bus cycle, and so insert no wait state, on a cycle that touches
  nothing (VDA and VPA both 0): [design.md](design.md#vda-and-vpa-no-waits-on-idle-cycles).

<a id="the-read-budget-at-818-mhz"></a>

## The read budget at 10.23 MHz ##

**OO-2 (decided 2026-12-02,** the kickoff's 2: 8 ns SRAM, the 5 ns decode, one I/O wait state).

| Path | The OO-1, 8.18 MHz, 6502 | **The OO-2, 10.23 MHz, 65C816** | So |
|---|---|---|---|
| Memory over the backplane: the slowest access time that fits | 47.2 ns | **about 14 ns** | 8 ns SRAM: about 6 ns to spare, no wait states |
| A card's register read (its CPLD): time to spare | 27.5 ns | **about −6 ns** | one I/O wait state: about 92 ns to spare |
| The ROM: the slowest access time that fits | 72.2 ns | **about 39 ns** | 55 ns flash, one wait state: about 137 ns |

- **Correction to the OO-1's "Later" table.** It gave 3 ns for a register read and 47.8 ns for the ROM: each is the
  8.18 MHz figure less the 24.4 ns shorter cycle, without the bank byte's 9 ns, which it took for memory only. On
  the OO-2 the I/O and the ROM are in the top megabyte and are found by the bank byte too, so each loses the 9 ns
  as well. The conclusion holds: one wait state each.
- **Memory:** no wait states with the 3.3 V RAM card at 8 ns ([below](#the-ram-card-33-v-sram)). 6 ns is a thin
  margin; the bench decides it. Missing it would mean a wait state on every memory cycle, which costs more than
  the clock gains.
- **I/O:** the north bridge inserts one wait state on every cycle to the I/O region, as its default. Slow cards
  (the RP2350 cards, the serial card) keep pulling /WAIT for more. The per-module wait registers (the OO-1's
  WAIT0-WAIT3) go (batch 2, decided 2026-12-02; [design.md](design.md#wait-states-and-the-read-budget)).
- **The ROM:** one wait state, on a 55 ns flash. The ROM runs at boot and in the modes and from the slots
  that call it ([design.md](design.md#the-banked-rom)); the system runs from RAM.
- **Only real cycles wait:** an internal cycle (VDA and VPA 0) never does.

## The RAM card: 3.3 V SRAM ##

**Decided for the OO-1 (2026-11-27); carried to the OO-2,** whose 10.23 MHz needs the 8 ns grade it was laid out
for. **Batch 2 (decided 2026-12-02):** the card is eight 1M × 16 parts, since no 8 ns 2M × 16 was found; the
check and the card's decode are [design.md's](design.md#the-ram-card). 5 V SRAM fast enough for this is legacy, with few suppliers;
3.3 V SRAM at 8-10 ns (ISSI's IS61WV family) is plentiful and cheaper. The bus stays 5 V; the card translates.

- **The part:** 1M × 16 (IS61WV102416, 2 MB), **8 ns grade** ([question 2](#open-questions)). **16 MB** is eight of
  them: the 2M × 16 family (IS61WV204816) was checked on 2026-12-02 and comes at 10 and 12 ns only
  ([question 10](#open-questions)).
- **Address and control in:** A0-A23, /MEM, RWB, /WORD and the byte lane into 3.3 V parts with 5 V-tolerant
  inputs: the card's decode CPLD (an XC9500XL-class part, [question 4](#open-questions); about 5 ns pin to pin, for
  the decode and the lane steering) and 74LVC245s for the SRAM's address lines. The buffers run in parallel with the
  decode, so they aren't on the critical path.
- **Data:** D0-D15 through a 74LVC16T245 (dual supply: true 5 V levels out to the bus), direction from RWB,
  enabled only on the card's own cycles.
- **The card's read path:** about 4.5 ns more than a 5 V chip driving the bus itself (the data translator), and
  about 5 ns less in the decode with a 5 ns CPLD instead of design.md's assumed 10 ns. The read budget above counts
  both.
- **Unchanged:** the card is plain 16-bit SRAM selected by address; the ROM stays on the CPU card at 5 V; byte and
  word cycles and the lane steering are as the OO-1's bus has them.
- **Check on the bench:** the 74LVC16T245's turn-on from its enable at 5 V on the B side, and the SRAM's tACE
  through the CPLD's chip select.

## The video card: the aperture cache and /WAIT ##

**Decided for the OO-1 (the owner, 2026-11-27): needed for 8.18 MHz, since the interleave doesn't fit; carried to
the OO-2,** whose kickoff keeps it (its 13b: "writes buffered, reads with wait states"). The figures below are the
OO-1's; at 10.23 MHz the interleave fits still less, and a cache hit is still answered with no wait states. Batch 4
(the video card) rewrites this with the card's 512 KB flat aperture, which has no slots. **Batch 2 (decided 2026-12-02):** at
10.23 MHz a miss can't pull /WAIT in time on a zero-wait cycle, so every aperture read takes one built-in wait state,
a hit answered within it ([design.md](design.md#wait-states-and-the-read-budget)); writes take none. It replaces
[the interleave](video-card-hw.md#the-interleave-zero-wait-aperture-reads).

**Why the interleave doesn't hold.** video-card-hw.md issues ACTIVE about 30 ns into the cycle, when the address
is valid at the CPU. It still has to cross to the card and be captured there:

| Step | ns from PHI2's fall |
|---|---|
| Address valid at the CPU | 30 |
| The north bridge's window bits (A16–A23 choose the aperture) | 40 |
| The CPU card's driver, the backplane, the card's 74LVC245 | about 51 |
| Captured on the card's 100.7 MHz clock (1–2 ticks) | about 60–70 |
| ACTIVE, 2 clocks, READ, CAS latency 2 | about 110 |
| Captured, out through the FPGA and the 74LVC16T245 | about 124 |
| The backplane, the CPU card's transceiver: **at the CPU** | **about 131** |
| Needed by: 7.16 MHz / 8.18 MHz | 129.7 / 112.2 |

At 7.16 MHz it is within about ±10 ns depending on where the card's clock edges fall: a bench question, not a
guarantee. At 8.18 MHz it is about 20 ns short. And at 8.18 MHz a cycle is about 12.3 card clocks: with about 6
kept for the CPU, an 8-word scanout burst no longer fits in the rest.

**The proposal:**

- **A read cache in block RAM:** 32 lines of 16 bytes (512 bytes; one 8-word SDRAM burst a line), tagged by card
  address. A hit is answered in about one card clock: data on the bus at about 75 ns, zero wait states at 8.18
  MHz and at 10.23. CPU reads of card memory are mostly in order (blits, save-under, scrolling), so a line hits
  about 15 times in 16; scattered single-pixel reads miss.
- **A miss pulls /WAIT** (the 74LVC07A already on the card). The card knows by about 65 ns; the north bridge
  needs RDY by about 112 ns. The arbiter gives a pending miss the next slot after the burst or refresh under way;
  the worst case is about two wait states. The line is then in the cache and the card lets /WAIT go.
- **Tags are card addresses,** not CPU addresses, so changing an aperture slot's mapping needs no flush.
- **Coherence.** Everything that writes card memory goes through the card: the aperture, the port, the Apple
  mirror, and later the draw commands and a copy engine. Each write updates a cached line that holds its address
  (write-update), so a hit is never stale. A miss's fetch waits for the posted writes to that line to drain, or
  merges them, so a write followed by a read of the same byte returns the write.
- **Posted writes stay,** in a FIFO (16–32 entries) that **combines** writes in order into bursts, so a port DMA
  of words costs one burst every 8 words, not a row open each. A full FIFO pulls /WAIT (rare: a CPU writes at most
  once every 4 cycles; a word DMA through the port, once a cycle).
- **The port's read-ahead stays** as it is: DMA reads come from block RAM.
- **No CPU window.** Scanout, refresh, the cache's fills and the FIFO share the SDRAM through the arbiter, not
  in step with PHI2. The card samples PHI2 only to find a bus cycle's edges. **The card no longer depends on the
  CPU's speed:** 7.16, 8.18 or 10.23 MHz, a 6502 or a 65816.
- **Apple II mode:** unchanged. The aperture is inert there; the snoop's writes are posted as now.

**The bandwidth budget, again.** Without the window the SDRAM gives about 170 MB/s (video-card-hw.md's own
figure), about 5.4 KB a line period (31.78 µs): **about 335 fetches of 16 bytes a line**, against 227 today.
Refresh takes about 3 of them, and the CPU's and DMA's traffic, combined into bursts, a few tens at most.

| From video-card-hw.md's table | Fetches a line | Today (227) | With the cache (about 300 left) |
|---|---|---|---|
| Two type 7 layers | 160 | fits | fits |
| Type 7, a tile layer and typical sprites | 159 | fits | fits |
| The worst-case sprites beside type 7 and a tile layer | 255 | **doesn't fit** | fits |

The headroom section's "without the interleave" column (8-bit to 1280×1024, 16-bit to 1080p-class) becomes the
normal case.

**Costs:** about 512 bytes of block RAM and a few hundred LUTs for the cache and the combining FIFO; a wait state
or two on a CPU read that misses.

**The emulator:** today the aperture has no wait states. Modelling the cache's misses (a miss costs the CPU two
cycles) would move tests with cycle budgets that read the aperture at random. **Decided ([open question
3](#open-questions)): the emulator doesn't model the misses until the video card's RTL exists**, and keeps the
aperture at no wait states till then; the RTL gives the real miss pattern to model.

<a id="the-backplane-at-818-mhz"></a>

## The backplane at 10.23 MHz ##

**Decided for the OO-1 at 8.18 MHz (2026-11-27); recomputed at 10.23 MHz by batch 2 (decided 2026-12-02),**
with no change: the figures below already hold at a 97.8 ns cycle. /WAIT's sample point and a card's time to pull it
are [design.md's](design.md#wait-states-and-the-read-budget). With 8 slots (about 16 cm at 20 mm pitch, about 80 pF a line):

- **/WAIT's pull-up: about 470 Ω,** which brings the line back up in about 26 ns after a card lets go, about a
  quarter of a 97.8 ns cycle. The north bridge samples /WAIT on the master clock, never through logic straight to
  RDY.
- **Series resistors (22-33 Ω) at the drivers** of PHI2, the write strobes and /DMA, with the CPU card at one end
  of the backplane. Full termination isn't needed at this length; the scope says if it is.
- **Grounds:** the draft pin-out's rule (at most four lines between grounds, a ground beside PHI2 and OSC) stands.

## Software ##

**OO-2 (decided 2026-12-02).** The rule the OO-1 ended with stays: **the clock is one constant.**

- **`HZ`** in [backplane.inc](../backplane/bios/backplane.inc) is 10,227,272, native mode's PHI2 in whole Hz. The ROM
  and OODOS 2.x count time from it alone: a delay loop's count, the cycles that stand for a millisecond or a frame.
- **The emulator's clock is the machine file's `clock` lines** ([design.md](design.md#the-machine-files-clock-lines)),
  not a constant in the code.
- **No clock figure is written as a number elsewhere.** The OO-1's `tools/clock_literals.py` enforced that; it is to
  port with the ROM ([PORTS.md](../PORTS.md)).
- **Unchanged:** Apple IIe mode's 1.0205 MHz, the IIe's 17,030 cycles a frame, and the ES5503's own clock, which is
  the chip's, as on the IIgs, not the CPU's.

The OO-1's table of the code that said 7.16 MHz, and of the documents changed with the switch to 8.18 MHz, is the
OO-1's history.

## Open questions ##

The OO-1's questions, decided by the owner on 2026-11-27, with what each is on the OO-2. They keep their numbers,
which other documents cite.

1. **Who programs the Si5351A at power-on?** *Carried:* **nothing.** It is ordered NVM-programmed, now with the
   10.23 MHz settings (and the SNES's PLL B with output 2 off, if the NVM can hold it so: to check).
2. **The RAM card's part.** *Carried:* **1M × 16, 8 ns grade.** How many, for 16 MB, is question 10.
3. **Does the emulator model the aperture cache's misses?** *Carried:* **not until the video card's RTL exists.**
4. **The decode CPLD on the RAM card (and the cards with registers).** *Carried:* **an XC9500XL-class part**, 3.3 V
   with 5 V-tolerant inputs, about 5 ns.
5. **The cache and /WAIT on the video card, and the 3.3 V RAM card.** *Carried:* decided, and needed all the more at
   10.23 MHz.
6. **TBSUB at 8.18 MHz.** *The OO-1's only.* **Batch 2 (decided 2026-12-02):** on the OO-2 TBSUB keeps counting native cycles
   since the tick, 0-10,227 ([design.md](design.md#the-timebase)).
7. **The I²C address.** *Carried, still to verify:* the Si5351A's usual address is `$60`, as is the ATECC608B's as
   shipped, and both are on the bridge's bus. Decided: check both datasheets, then order the Si5351A at another
   address (`$61`, say), with the ATECC608B left as shipped.
8. **Which north bridge revision carries the clock.** *The OO-1's only:* **batch 2 (decided 2026-12-02):** the OO-2's bridge,
   revision 5 (`$D5`), carries it ([design.md](design.md#the-north-bridge)).
9. **Does software need to know the clock?** *The OO-1's only:* OODOS 1.0 reports it in `FT_INFO`; OODOS 2.x's
   interface is oodos's.
10. **The RAM card for 16 MB (reopened by the OO-2).** The OO-1's question was which 1 MB part was fitted first. On
    the OO-2 it is how 16 MB of 8 ns SRAM is made: eight 2 MB parts, or four 4 MB parts if an 8 ns grade exists.
    **Decided (the owner, 2026-12-02):** check the 2M × 16 parts' speed grades and packages; take eight 1M × 16 if
    no 8 ns 2M × 16 is plentiful. **Checked by batch 2 (2026-12-02):** the 2M × 16 parts found are 10 and 12 ns, so
    eight 1M × 16 (decided 2026-12-02, batch 2's 17; [design.md](design.md#the-ram-card)).
