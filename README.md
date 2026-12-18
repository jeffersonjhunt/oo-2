The One Off Two (OO-2)
======================

The OO-2 is the OO-1's successor, and a fresh start. It is a new machine with its own repository, not a revision of
the OO-1: the OO-1 is frozen at 1.0, and the OO-2 takes from it only what is chosen and ported here.

**Status: designed, and running in the emulator; the boards aren't built.** This repository was made on 2026-12-01, when the 6502 project was split. The
owner's kickoff (2026-12-02, [its record](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/kickoff.md)) decided what the OO-2 is: a W65C816S at 10.23 MHz with
16 MB of RAM, Apple IIe mode kept, the OO-1's bus and cards carried over. The chosen documents are ported ([PORTS.md](PORTS.md)), and the design
spec is written: [hw/design.md](hw/design.md), with its register map in `backplane/bios/backplane.inc`, decided in six
batches ([the plan](https://github.com/jeffersonjhunt/oo-2/blob/81428f8e14f82c60e81204d4cd5f6b849d8fe193/hw/plans/spec.md)). The emulator runs the OO-2 (ooe-6502), and the ROM BIOS is here:
`backplane/bios/` ([hw/bios.md](hw/bios.md); its version is `bios.inc`'s), the machine file `machine/oo-2.machine`,
and the kits `oo2/<BIOS version>` they make for the emulator (`tools/make_kit.py`), which ooe-6502 carries: the
newest is the one the site's emulator and the Mac app run. OODOS 2.x runs on it.

## Where its parts come from

- **The hardware** is ported from [oo-1](https://github.com/jeffersonjhunt/oo-1): its design record (`hw/`), the
  ROM BIOS and `backplane.inc` (`backplane/`), the machine file. A chosen file comes here with its history
  (`git filter-repo`), and from then on it is the OO-2's and changes here. Nothing here links to oo-1's files or
  builds from them.
- **The operating system** is [oodos](https://github.com/jeffersonjhunt/oodos): OODOS 1.x stays the OO-1's, and
  OODOS 2.x, for the OO-2, is developed and released on oodos's main. OODOS 2.x takes the OO-2's register map from this
  repository.
- **The emulator** is [ooe-6502](https://github.com/jeffersonjhunt/ooe-6502), the One Off Emulator for 6502. The
  OO-2 runs on it from the kits this repository makes, and its tests use ooe-6502's testing API.

## The sibling repositories

| Repository | What |
|---|---|
| [oo-1](https://github.com/jeffersonjhunt/oo-1) | the One Off One: its hardware design, ROM BIOS and Technical Reference, frozen at 1.0 |
| [oodos](https://github.com/jeffersonjhunt/oodos) | One Off DOS: OODOS, OOLIB, OOUI, GW-BASIC, and the Programmer's and User's Guides |
| [ooe-6502](https://github.com/jeffersonjhunt/ooe-6502) | the emulator, its WebAssembly build and the web app |
| [6502](https://github.com/jeffersonjhunt/6502) | the archive: the whole project until the split |

Working here? Read [AGENTS.md](AGENTS.md) first.

## Licence

MIT ([LICENSE](LICENSE)). The One Off Endeavors logo and the splash image made from it are not: all rights
reserved ([TRADEMARKS.md](TRADEMARKS.md)).

[THIRD-PARTY.md](THIRD-PARTY.md) lists the third-party material here: what, from where, under which licence, in which
folder.

The One Off names and logos (OO-2 and the rest) are trademarks of One Off Endeavors, LLC, not under the
licence: [TRADEMARKS.md](TRADEMARKS.md).
