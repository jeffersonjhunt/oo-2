# Console Panel #

> **Ported from oo-1 v1.0.1 on 2026-12-02** as the OO-2's starting point. It describes the OO-1 until the
> OO-2's spec rewrites it; where it differs from [the kickoff](kickoff.md), the kickoff stands.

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

