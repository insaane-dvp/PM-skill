# Lane text — what this panel has to do

The one message a panel gets once its `/start` is over. The PM fills every `<…>` from the roadmap, the checkpoints and `gh`,
checking each fact first. English.

---

<pm-name> (PM): your lane today is <short name>, #<n> <3 words>.

FIRST read the whole common text, it applies to you: ~/.claude/pm-testi/<date>-testo-comune.md (write the full path)

Your short name: <short name>. Your lane: #<n> «<issue title>».

- Where: worktree <path, or «none yet: ask me for go setup»>, branch <name> (head <sha>, <k> behind origin/main), PR
  <#m, draft/ready, CI state, last receipt> or none.
- Where it stopped: <newest session log / handoff file and the branch it lives on>; next step it names: <one line>.
- Plan: <plan file, phase>; beads: <ids>.
- Order of your work: <1, 2, 3 … e.g. «finish and merge #A, then build B from main»>; a new brief before each new
  piece.
- Neighbours: <other panel → its lane → the files you share>; tell the PM before touching their files.
- Waiting on: <owner decisions, another lane's merge, Niccolò> or nothing.
- Staging: <your place in the queue, or «not needed: merge on the local real test»>. Heavy runs: coda.sh, no message.
- Your first brief's title line: «⚠️ <SHORT NAME> · #<N> <ISSUE TITLE IN CAPITALS>». Your PM lines carry
  «#<n> (<3 words>)»; the first one is «<short name>: PARTO #<n> (<3 words>) · <worktree> · <branch>».
