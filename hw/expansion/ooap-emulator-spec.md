# The OO-AP's emulator spec: moved to ooap

**Moved on 2026-12-06** (ooap's AP2; this pointer is oo-2's APO1). The OO-AP's emulator spec now lives in its own
repository, **ooap**, as [`docs/spec.md`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md),
brought there with its history (`git log --follow docs/spec.md` in ooap). It is the card's spec for every build now,
the model in ooe-6502, the FPGA card and the discrete card, not the emulator's alone; the emulator's own notes (its
files, its machine-file options, its debugger and suites) are ooe-6502's. What ooap owns, and what stays here, is
[ooap's plan, section 2](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#2-what-ooap-owns-and-what-stays-elsewhere).

**What stays in oo-2** is the machine's side: module 5, the ID byte `$51`, DP_CLASS 4 and DP_DEVICE `$0051`
([design.md, "The OO-AP"](../design.md#the-oo-ap)), the machine file's `ooap` line, the ROM's card list and
diagnostics stage 11 ([diag.md](../diag.md)), and `backplane.inc`'s module-level names. The rest of the `OOAP_`
names are hand-written in `backplane.inc` for now, matching ooap's contract (a); the ROM takes them from ooap's
generated `ooap.inc`, pinned to a release, at APO3, when its diagnostics first use the card's registers.

The text as it stood here is in oo-2's history: this file at `b5e8f56`, the last commit before the move.

## Where each part went

In ooap, at [`main`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main):

| This file's section | Now |
|---|---|
| 0. Read this first | [spec.md, section 0](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#0-read-this-first) |
| 1. Scope of this pass | [spec.md, section 1, "Scope"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#1-scope) |
| 2. Machine wiring | the card's side: [spec.md, section 2, "The card on the bus"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#2-the-card-on-the-bus); the machine file's `ooap` line: oo-2's `machine/oo-2.machine` (ooap's plan, APO2); the model's wiring: ooe-6502 |
| 3. Timing model | [spec.md, section 3, "Timing"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#3-timing) |
| 4. Register block (`$F85000`-`$F8507F`) | [spec.md, section 4, "The card's own registers"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#4-the-cards-own-registers), and every register and bit in contract (a), [`contracts/host.md`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md#the-cards-own-registers) |
| 5. Number formats | [spec.md, section 5](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#5-number-formats) |
| 6. Scalar commands (CMD) | [spec.md, section 6](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#6-scalar-commands); the opcodes in [contract (a)](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md#scalar-commands) |
| 7. Jobs | [spec.md, section 7, "Jobs and overlays"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#7-jobs-and-overlays); JOB, UCLOAD and the job operations in [contract (a)](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md#the-classs-commands) |
| 8. The microcode engine | [spec.md, section 8](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#8-the-microcode-engine) |
| 9. Toolchain | [spec.md, section 9, "The toolchain and the `.MC` file"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#9-the-toolchain-and-the-mc-file); the tools are ooap's `tools/` |
| 10. Debugger and tracing | [spec.md, section 10, "Debug and the trace"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#10-debug-and-the-trace); the debugger's commands: ooe-6502 |
| 11. Tests | [spec.md, section 11](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#11-tests); the suites' names and labels: ooe-6502 |
| 12. Milestones | [spec.md, section 12](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#12-milestones), and every repository's in [the plan, section 6](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#6-the-milestones-by-repository) |
| 13. Decisions to bring to the owner, not make alone | [spec.md, section 13, "Decisions"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/spec.md#13-decisions), and the open questions in [the plan, section 9](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#9-questions-for-the-owner) |

The card's design document moved the same way: [ooap-design.md](ooap-design.md).
