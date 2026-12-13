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

## Where work is tracked

- **Plans, designs, decisions and the backlog live in Gitea, not in this repository.** Each piece of work is an
  issue in the repository whose code it changes, on the OOCS project board, with its scope, who it's assigned to,
  what it waits on (its dependencies) and its milestone. A long design is a page in the oocs wiki, linked from its
  issue. The owner's decisions are recorded in the issue, quoted, with the date. Finished plans are listed in the
  wiki's archive index; git history keeps them.
- **This repository keeps what belongs with the code:** the code and its tests, the README and CHANGELOG, the
  guides and references, the specs and frozen interfaces, and this file.
- **A branch names its issue** (`feat/123-short-name`), and its pull request says `Closes #123`. `main` is
  protected: the owner merges pull requests, as merge commits, and is the only one who pushes to it.
- New issues use the templates in `.gitea/ISSUE_TEMPLATE/`.

## This repository

The OO-2 starts empty. What it takes from the OO-1 is chosen in the owner's kickoff from [PORTS.md](PORTS.md), and
ported with its history; a ported file is the OO-2's from then on. Nothing here links to, or builds from, the
sibling repositories ([README.md](README.md)).

- **The register map and the spec change together.** A change that defines registers changes
  [`backplane/bios/backplane.inc`](backplane/bios/backplane.inc) and [hw/design.md](hw/design.md) in the same branch,
  and every name in one is in the other's text. The exception is the `OOAP_` names past the module's own (`OOAP`,
  `OOAP_ID`, `OOAP_ID_V1`, `OOAP_DEVICE`): they are ooap's contract (a), its `contracts/host.md`, not design.md's
  ([design.md, "The OO-AP"](hw/design.md#the-oo-ap)).
