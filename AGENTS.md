# Working on the OO-2

Short on purpose. These are the owner's working rules, which hold in every one of the project's repositories. The
longer notes behind them (the owner loop, testing, review, release, git) are in
`/home/codemonkey/workspace/sdlc-learnings/` on the owner's machine.

## The rules

- **Test in proportion to the change.** Size the work to what the change can break, not to a recipe. A content
  change (a README, a doc line, a demo) is edited, rebuilt where something carries it, checked by the one test that
  reads it or none, and pushed: no new guard test, no mutant, no full gate, no review round. Behaviour code gets
  the tests its files map to while it is built, one gate at the branch's end and one review round. A new test
  guards behaviour someone could plausibly break in real use; nothing pins incidental figures (free bytes, counts,
  a demo's pixels). The testing effort is what limits how fast work moves.
- **The triage gate.** Every review finding goes to the owner with a recommendation and gets a disposition (fix,
  dispute or accept) before anything is fixed. A finding is a proposal, not a work order.
- **Merge on the owner's word.** Push branches freely; a branch goes to main only when the owner says so, merged
  `--no-ff` from a worktree of its own, never in the owner's checkout. Deploys are the owner's call too.
- **Never force-push,** and never amend, rebase or stash what has been shared. A wrong commit message is put right
  in the next commit's message, not rewritten. Commit work in progress rather than stash it.
- **Commit messages in files** (`git commit -F msg.txt`), written in a scratch folder outside the repository,
  ending with the attribution line. `git add` names its paths.
- **Push to Gitea only** (`origin`, `git.tworivers`). GitHub is a mirror, synced by the owner's job.
- **Plans before big steps.** A step bigger than a fix starts as a plan file with numbered questions, each with a
  recommendation; the owner's answers are recorded at its end before anything is built.

## This repository

The OO-2 starts empty. What it takes from the OO-1 is chosen in the owner's kickoff from [PORTS.md](PORTS.md), and
ported with its history; a ported file is the OO-2's from then on. Nothing here links to, or builds from, the
sibling repositories ([README.md](README.md)).
