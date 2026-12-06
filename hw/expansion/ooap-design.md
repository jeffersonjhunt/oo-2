# The OO-AP's design: moved to ooap

**Moved on 2026-12-06** (ooap's AP2; this pointer is oo-2's APO1). The OO-AP's design document now lives in its own
repository, **ooap**, as [`docs/design.md`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md),
brought there with its history (`git log --follow docs/design.md` in ooap) and rewritten for the OO-2. What ooap
owns, and what stays here, is [ooap's plan, section 2](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#2-what-ooap-owns-and-what-stays-elsewhere).

**What stays in oo-2** is the machine's side: module 5, the ID byte `$51`, DP_CLASS 4 and DP_DEVICE `$0051`
([design.md, "The OO-AP"](../design.md#the-oo-ap)), the machine file's `ooap` line, the ROM's card list and
diagnostics stage 11 ([diag.md](../diag.md)), and `backplane.inc`'s module-level names. The rest of the `OOAP_`
names are hand-written in `backplane.inc` for now, matching ooap's contract (a); the ROM takes them from ooap's
generated `ooap.inc`, pinned to a release, at APO3, when its diagnostics first use the card's registers.

The text as it stood here, the OO-1's design with the OO-2's batch 5 notes, is in oo-2's history: this file at
`b5e8f56`, the last commit before the move.

## Where each part went

In ooap, at [`main`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main):

| This file's section | Now |
|---|---|
| Overview and goals | [design.md, "Overview and goals"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#overview-and-goals) |
| Historical model | [design.md, "Historical model"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#historical-model) |
| System architecture | [design.md, "System architecture"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#system-architecture) |
| Number formats | [design.md, "Number formats"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#number-formats); the format codes in [contract (a)](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md#formats) |
| Datapath | [design.md, "Datapath"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#datapath) |
| Microcode and sequencer | [design.md, "Microcode and sequencer"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#microcode-and-sequencer) |
| Vector memory and job descriptors | [design.md, "Vector memory and jobs"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#vector-memory-and-jobs); JOB's fields and the job operations in [contract (a)](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md#the-classs-commands) |
| Host interface | [design.md, "Host interface"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#host-interface), and every register, bit and number in contract (a), [`contracts/host.md`](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/contracts/host.md) |
| Backplane attachment | the card's side: [design.md, "On the bus"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#on-the-bus); the machine's side (the module, its window, interrupts and DMA): [design.md, "The OO-AP"](../design.md#the-oo-ap), here |
| Host software | [design.md, "Host software"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#host-software); which repository builds what: [the plan, section 6](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#6-the-milestones-by-repository) |
| Game workloads: Wolfenstein 3D and DOOM | [design.md, the same heading](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#game-workloads-wolfenstein-3d-and-doom) |
| Implementation path | [design.md, "Implementation path"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#implementation-path) |
| Verification and debug | [design.md, "Verification and debug"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#verification-and-debug) |
| Discrete build parts list (estimate) | [design.md, the same heading](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#discrete-build-parts-list-estimate) |
| Open questions and decisions for review | [design.md, "Open questions and decisions"](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/design.md#open-questions-and-decisions); the open ones in [the plan, section 9](https://git.tworivers:9443/jeffersonjhunt/ooap/src/branch/main/docs/plan.md#9-questions-for-the-owner) |

The card's emulator spec moved the same way: [ooap-emulator-spec.md](ooap-emulator-spec.md).
