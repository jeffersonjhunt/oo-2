# Console Panel #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point. It describes the OO-1 until the
> OO-2's spec rewrites it; where it differs from [the kickoff](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md), the kickoff stands.
>
> **The OO-2's spec, batch 5 (2026-12-02; the owner's dispositions the same day,
> [the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md#batch-5s-dispositions-2026-12-02)):** superseded by
> [design.md, "Front Panel"](design.md#front-panel): 24 address switches and lights (A0-A23), the data lights 8, the
> TOPRAM light and bits, and the Console card's registers at `$F8E000`. This early note is kept as the panel's first
> sketch; where it differs, design.md stands.

The consol panel provides the direct input/ouput panel

## Illuminations ##

- Power On
- Run
- Halt

- [D0..D15] Data Bits - bits currently on the data bus
- [A0..A19] Addr Bits - bits currently on the addr bus (Note: DOES NOT ALWAYS MATCH ADDR swiches!!!)


## Switches ##

- System Key: a three position switch
  - Run
  - Step/Halt
  - Off

- [A0.A19] Addr Switch Bits: 20 individual switches
- Store/Fetch - Center off momentary switch
  - Store: places the content of the addr switches into memory
  - Fetch: returns the content of the addr switches from memory


- Step/Next: Momentary switch

