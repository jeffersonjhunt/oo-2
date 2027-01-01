# Working on the OO-2

Short on purpose. These are the owner's working rules, which hold in every one of the project's repositories. The
longer notes behind them (the owner loop, testing, review, release, git) are the owner's own, kept outside
the repositories.

## The rules

- **Test in proportion to the change.** Size the work to what the change can break, not to a recipe. A content
  change (a README, a doc line, a demo) is edited, rebuilt where something carries it, checked by the one test that
  reads it or none, and pushed: no new guard test, no mutant, no full gate, no review round. Behaviour code gets
  the tests its files map to while it is built, one gate at the branch's end and one review round. A new test
  guards behaviour someone could plausibly break in real use; nothing pins incidental figures (free bytes, counts,
  a demo's pixels). The testing effort is what limits how fast work moves.
- **The triage gate.** Every review finding goes to the owner with a recommendation and gets a disposition (fix,
  dispute or accept) before anything is fixed. A finding is a proposal, not a work order.
- **Merge on the owner's word.** Push branches freely; a branch goes to main as a pull request the owner merges.
  Deploys are the owner's call too.
- **Never force-push,** and never amend, rebase or stash what has been shared. A wrong commit message is put right
  in the next commit's message, not rewritten. Commit work in progress rather than stash it.
- **Commit messages in files** (`git commit -F msg.txt`), written in a scratch folder outside the repository,
  ending with the attribution line. `git add` names its paths.
- **Push to Gitea only** (`origin`). GitHub is a mirror, synced by the owner's job.
- **Plans before big steps.** A step bigger than a fix starts as a design issue (a long design as an oocs wiki page)
  with numbered questions, each with a recommendation; the owner's answers are recorded on the issue before anything
  is built.

## How work is run

- This repository follows the rules across the OOCS repositories in the oocs repository's `AGENTS.md`, and the
  **sdlc skill** (code-monkeys, 1.6.0 or later) with these settings:

  <!-- sdlc:begin -->
  tracker: gitea
  release.model: train
  roles.coordinator: claude-coord
  roles.builder: claude-builder
  skill.min_version: 1.6.0
  setup.roles: coordinated
  setup.hub: oocs
  setup.model: none
  setup.accepted: 2026-12-25
  <!-- sdlc:end -->

  `setup.hub: oocs`: what OOCS is, how its work reaches the owner and what it uses of the machine are in the
  oocs repository's `AGENTS.md`, and are not repeated here.

- **Work is tracked on the OOCS project board in Gitea:** each piece of work is an issue in the repository whose
  code it changes, a long design is a page in the oocs wiki, and the owner's decisions are quoted on the issue.
  `main` is protected: the owner merges pull requests.
- **This repository keeps what belongs with the code:** the code and its tests, the README and CHANGELOG, the
  guides and references, the specs and frozen interfaces, and this file.
- New issues use the templates in `.gitea/ISSUE_TEMPLATE/`.

## Testing: in proportion to the change

The rule is the first of *The rules* above. What it means here:

- **The gate, once, at a branch's end:** `make -C backplane/bios check`, for a change under `backplane/`. It builds
  the BIOS with any ca65 or ld65 warning an error, then runs `romcheck.py` on the image
  ([hw/bios.md](hw/bios.md), "The build"). It takes seconds.
- **A change to what the BIOS does** also runs ooe-6502's kit tests (`test_oo2_kit_*`, one for a kit, and `test_oo2_diag`) against a kit
  written from the branch by [`tools/make_kit.py`](tools/make_kit.py), before it merges: the tests of the BIOS
  running live there, not here, and oocs's `AGENTS.md` has shared code run its dependants' suites.
- **The design documents, a README, a doc line:** content. Read your own diff; nothing to run.

## This repository

The OO-2 started empty (2026-12-01). What it took from the OO-1 was chosen in the owner's kickoff (2026-12-02) from
[PORTS.md](PORTS.md), and ported with its history; a ported file is the OO-2's from then on. Nothing here links to, or builds from, the
sibling repositories ([README.md](README.md)).

- **The register map and the spec change together.** A change that defines registers changes
  [`backplane/bios/backplane.inc`](backplane/bios/backplane.inc) and [hw/design.md](hw/design.md) in the same branch,
  and every name in one is in the other's text. The exception is the `OOAP_` names past the module's own (`OOAP`,
  `OOAP_ID`, `OOAP_ID_V1`, `OOAP_DEVICE`): they are ooap's contract (a), its `contracts/host.md`, not design.md's
  ([design.md, "The OO-AP"](hw/design.md#the-oo-ap)).
