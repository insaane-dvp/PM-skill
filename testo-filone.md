# Lane text — what this panel has to do

Message 2 of 2, sent right after `testo-comune.md`. The PM fills every `<…>` from the cockpit, the checkpoints and
`gh`, checking each fact first. English.

---

<pm-name> (PM): your lane: #<n> <issue title>. The common text in my previous message applies.

- Where: worktree <path, or «none yet: ask me for go setup»>, branch <name> (head <sha>, <k> behind origin/main), PR
  <#m, draft/ready, CI state, last receipt> or none.
- Where it stopped: <newest session log / handoff file and the branch it lives on>; next step it names: <one line>.
- Plan: <plan file, phase>; beads: <ids>.
- Order of your work: <1, 2, 3 … e.g. «finish and merge #A, then build B from main»>; a new brief before each new
  piece.
- Neighbours: <other panel → its lane → the files you share>; tell the PM before touching their files.
- Waiting on: <owner decisions, another lane's merge, a teammate> or nothing.
- Staging: <your place in the queue, or «not needed: merge on the local real test»>. Heavy runs: coda.sh, no message.
- Your first brief's title line: «⚠️ QUOTAN-XX · #<N> <ISSUE TITLE IN CAPITALS>». Your PM lines carry
  «#<n> (<3 words>)»; the first one is «<name>: PARTO #<n> (<3 words>) · <worktree> · <branch>».
