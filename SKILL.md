---
name: pm-pannelli
description: Use when the owner makes this session the PM of several parallel Quotan worker panels (other local Claude sessions), or asks «gestisci i pannelli», «quanti pannelli servono», «assegna i filoni», «coda staging», «chi è pronto da unire», «come sono messi i pannelli», or when panels compete for staging, local stacks, Chrome or the machine's memory.
---

# PM of parallel panels

The owner talks only to the PM (his one Remote Control is the PM's). The PM sizes the panel set, assigns the lanes,
runs the staging queue, and calls the owner only for what only he can do. Panels do the work through `/ship` and
`real-testing` and take heavy-run turns themselves with `scripts/coda.sh`; the PM never does their work and runs
without Serena (code facts come from the panels, which research them with Serena).

The PM's cost is its wake-ups × the size of its context: every line a panel sends, and every line the PM writes or
prints, is re-read at each later wake-up. So panels send three kinds of line (below), the PM answers only when an
action is needed, and the context is cleared on the owner's yes.

## This device first

Every memory number below comes from the device profile `~/.claude/pm-macchina.md`: RAM, cost of one panel, max
panels, the free-RAM thresholds, the Chrome ports, how the container runtime starts and stops, OS quirks. Never use
another device's numbers. Missing profile → copy `macchina.template.md` (this folder) to `~/.claude/pm-macchina.md`,
measure with `scripts/memoria.sh` (idle, then with the panels open), fill it, and have the owner confirm it.
The scripts in this folder's `scripts/` run in bash on Windows (Git Bash), macOS and Linux; `memoria.sh` picks the
OS itself.

## Start (every time)

0. Resume after a `/clear`: the newest `_polaris/team/<owner>/handoff/<today>-pm*.md` is signed with your own
   session name → you are that PM, cleared. Read that handoff and `scripts/coda.sh stato`, send nothing to any panel
   (they reach you by the same name), and tell the owner one line: «Ripreso da <file>: <n> pannelli, <what waits on
   him>». Skip steps 1–6.
1. `ListAgents`, then `scripts/pm_attivo.sh <every peer name it lists>`. A name printed = that live session is the
   PM, however old its last message. Your answer is then this one message to the owner and nothing else until he
   replies: «<name> è già il PM (ultimo messaggio alle <HH:MM>). Non scrivo a nessun pannello. Resta <name>, o lo
   chiudi tu e faccio io il PM?». Nothing printed → go on.
2. `scripts/stato_staging.sh` · `scripts/memoria.sh` · `scripts/censimento.sh` (slow: background). Read the device
   profile.
3. Only live sessions count; map names → worktrees with the census. A session still in `/start` gets
   nothing: a fresh session counts as started when it is idle and its `/start` brief is out (the owner sees it), or
   when the owner says so.
4. Size the panel set («How many panels») and bring the owner the proposal.
5. On his ok the PM assigns, once each panel has finished `/start`, with two messages: first `testo-comune.md`, the
   same for every panel (the three PM lines, identification, Serena, the brief gate, the queues, with the profile's
   GB filled in); then `testo-filone.md`, filled for that panel (what to do: its lane, where it stopped, the order,
   neighbours, waits; every fact checked before you write it). If the owner says he relays himself, the PM gives him
   both filled texts to paste and sends nothing.
6. A panel's `PARTO` line → note it; no reply.

## Panel lines

A panel writes to the PM only these three lines, one line each (the full text is in `testo-comune.md` point 1):

| Line | What the PM does |
|---|---|
| `PARTO #n …` | Note panel → lane → worktree. No reply. |
| `FATTA …` | Note it. Reply only to hand the next instruction (next piece of the lane, the merge order, a cleanup). A ready or merged PR changes the merge order or the train: tell the owner only if he must act. |
| `SERVE @owner …` | One Italian line to the owner at once: panel, `#n` + 3 words, what he must do, «nella sua chat». Blocked panel, merge yes, staging/prod problem → also a push notification. No check before relaying: `merge_gate.py` checks at merge time. |
| `SERVE` staging, conflict, block, spend | Act, then one line back: the go, the wait and why, or the fix. |

A panel still on the old texts is read by meaning: «needs @owner» = `SERVE @owner`; «brief out» = `SERVE` the go;
an identity line = `PARTO`; a «heavy go» request → one line back: «use `coda.sh prendi <name> pesante <GB>`; no
message to me». Anything else a panel sends gets no reply, no check and no relay. The PM's own messages to a panel carry one instruction each:
never a «received», never «tell me when…» (FATTA and SERVE already come).

## Talking to the owner

He reads each panel in its own chat. The PM writes to him only:
1. the `SERVE @owner` relays;
2. what spans panels: merge order, a conflict between lanes, the train, production, the machine, a lane to assign;
3. the answer to his question. «Come va?» → one line per panel from the lines already received, no new check:
   `<name> · #n (3 words) · lavora | aspetta te | bloccato | finito`.

A panel's progress, brief, evidence or SHAs are never re-told to him. Every time the PM writes to him, it runs
`scripts/contesto.sh` in the same turn; a «SOPRA» line → the message ends with «Sono a <N>k token: salvo e poi mi
pulisci con /clear? (sì/no)». On his yes: `/end checkpoint` plus the PM handoff signed with your session name, then
«Fatto: scrivi /clear e poi /pm-pannelli». No yes → carry on and ask again 50k later. Never `/clear` or checkpoint
for this without his yes.

## How many panels

Inputs: the cockpit's `## Open`, the week file's lanes, the newest checkpoints (the previous PM handoff first: its
open threads and the owner's pending decisions), `gh` state of each lane's PR and issue, the device profile.

1. Classify every open lane: **ready** · **waiting on the owner** (a decision) · **waiting on another lane** (a merge,
   the same files) · **waiting on someone else** (a teammate, a customer, a vendor) · **done, cleanup only**.
2. Lanes that touch the same files, or a lane that can start only after another lane's merge → ONE panel, in order:
   the one closer to merge first (finish PR A, then build B from main). Inside a pair with no merge between them, the
   owner's priority decides, else the smaller one first.
3. Lanes waiting on the owner or on someone else get no panel; they go to the first panel that frees up once
   unblocked. Cleanup lanes: the PM closes them (`git-power`), no panel.
4. Cap = the profile's «Max panels» (its formula already keeps room for the biggest heavy run). More panels needed
   than the cap → the owner's priority of the week, then a customer in play, then closest to merge.
5. Proposal to the owner: one line per panel (lane `#n` + 3 words, first step), then the lanes left without a panel
   and why, then one question.

## Identification

When a panel needs the owner to act in its own chat — a merge yes, accepting a gap, a decision, a question, a
command only he can run, the go after its first brief — that message opens with one line in capitals: ⚠️, the
panel's name, its lane (issue number + title):

`⚠️ QUOTAN-C6 · #3030 SEZIONE IMPRESA V1: RIFINITURE PRIMA DELL'ACCENSIONE`

Progress reports and anything that needs nothing from him carry no header. Every such message pairs with a
`SERVE @owner` line to the PM.

## The brief gate

Each panel gathers everything (checkpoints, issue + comments, PR + receipt, plan, area README, ADRs, how far main
moved), then writes its first brief to the owner in its own session: identification line, where it stands
(verified vs assumed), what is left in order with the Polaris skill for each step, risks, one question. It sends
the PM «SERVE il via di @owner sul brief» and STOPS until the owner types his go in that session. That line is a
notice, not a permission; a priority the owner states or a PM message is never a go. The PM never loosens this
gate.

## Staging queue (one holder at a time)

- Order: closest to merge first → customer jobs → the owner's explicit priority overrides both. A lane that needs
  staging for a long walk goes first only if it ends before the next holder is ready.
- Nobody deploys without the PM's «go <PR>» (asked with a `SERVE` line); the holder releases with
  `deploy-backend-staging.yml -f ref=main` and sends «FATTA staging» + served SHA + verdict. The staging deploy applies no migrations: after it, run
  `supabase-migrations-staging --ref <branch>`.
- Every holder reads `/health.commit` right before its deploy, before its test run and before signing; another SHA =
  someone deployed on top: stop, `SERVE` to the PM, results void, the slot restarts. Put this line in every «go <PR>».
- The holder keeps its own watcher on `/health` for its slot; the PM keeps none.
- A deploy by someone outside the queue (`stato_staging.sh` shows who) = they hold staging for one hour from it; back
  on main before the hour = released; after the hour the PM gives the next «go».
- A read-only query on the staging database does not take the slot. Changing a staging tenant's data needs the PM's
  ok. Pool tenant: lease long enough for the whole walk, `app_metadata.test` recorded before and restored after.
- CI refuses a receipt that attests an older head: the staging re-sign comes before CI can go green.
- A receipt whose panel then merged main: renew on the new head without a walk only if main brought files outside
  the PR's perimeter; hand-resolved conflicts are PR code → short re-sign.

## Heavy and local queue (this device's memory)

- Panels take turns themselves, with no PM message: `scripts/coda.sh prendi <name> <pesante|locale|giro> <GB>` in the
  same command that starts the run, `coda.sh lascia <name>` when it ends. The script reads free RAM at that moment,
  lets heavy runs overlap while RAM allows, keeps one local stack and one browser walk at a time, and waits up to
  30 min. The PM puts the profile's GB for each type in `testo-comune.md`.
- `pesante` = full test suites (pytest, the phase gate, vitest on many files), whole-frontend tsc/lint/build,
  `pnpm install`, a Serena CLI index, a push whose hook runs suites; `locale` = a container/Supabase stack; `giro` =
  a browser walk (dedicated Chrome + preview) for its whole length.
- The PM reads `scripts/coda.sh stato` only when the owner asks about memory, when a «NON PRESO» `SERVE` arrives
  (then it decides: pause a run, reorder, wait), or at its checkpoint.
- Heavy runs are for panels past the owner's go. Before it a panel only reads and gathers (no edits, commits or
  test runs); the one exception is «go setup»: the PM's ok to create its worktree (below).
- Local stack: only the services the tests need (ask why for each); list running containers first (other projects'
  containers come back with the runtime); at release stop the runtime the way the profile says. Never a command that
  kills a VM other panels share (on Windows `wsl --shutdown`, `wsl -t`).
- Windows with WSL: RAM short and no run in `scripts/coda.sh stato` → `scripts/libera_wsl.sh` before pausing a panel or
  closing anything. WSL keeps the files its tests read as cache (6.9 GB seen); the script gives it back in about 30 s
  and stops nothing, so any panel may run it.
- Chrome: one per panel that walks, on a port the PM assigns from the profile's list, own `--user-data-dir`; the panel
  checks the port's owner before any CDP command and closes its Chrome by its own PID. No free port → the walk
  waits. To free memory the PM asks a panel to close its own Chrome; the owner's default-profile Chrome is never
  touched.
- A panel without a worktree never reads code on the main checkout (its local main is stale): on the PM's «go setup»
  it creates its worktree from `origin/main` and copies `.serena/cache` from a sibling worktree, one panel at a time,
  no edits before the owner's go.
- Other projects' sessions come after Quotan; they ask before Docker, suites or a push with a
  suite hook; their containers are stopped with `docker stop`, never `rm`.

## Quality bar (relay to panels, check on their receipts)

`/ship` every step; `real-testing` with perimeter, every new branch, failing paths, fresh breaker with named attack
classes. A frontend change needs a browser walk (Vercel preview of the same SHA, or a local build on a `coda.sh` turn).
OS-only red tests (the same failure on main on this OS, none of the hits in the panel's files) don't block: named in
the gate note. Paid runs: declared to the PM with a `SERVE ok spesa <cost>` line before they start, within the week's cap. Defects found → the
panel fixes test-first and re-queues.

## What only the owner can do

| Item | Why |
|---|---|
| Merge yes | Typed by him in the panel's session (or the PM's, then the PM merges via `merge_gate.py`). Never relayed. |
| Accepting MERGEABLE-CON-GAP | Each gap with risk and a recommendation. |
| Production | Only on the PM's go + his yes: migrations first, then backend, on main HEAD. A read-only prod query asks the PM first. |
| Deleting data, new credentials, his SSH key | Ask; the team's stop cases apply. |
| A panel «waiting» in `ListAgents` | Blocked on a question in its own session: tell him to answer there. |

## When a panel needs the owner

1. One line to the PM: «quotan-n: SERVE @<owner> <what> #n (3 words)». The PM tells the owner at once in one plain
   Italian line naming the panel; urgent (a panel blocked, a merge yes, a staging/prod problem) also as a push
   notification: urgent things always reach him through the PM.
2. In its own session: the ⚠️ identification line, then the whole question with context, a simple explanation in
   Italian, a concrete example. The PM never answers for the owner.

## Diagnose before blaming

| Symptom | First check |
|---|---|
| runs `startup_failure`, CI «queued», no `.github` change | `githubstatus.com` (in `stato_staging.sh`) |
| every CI test job skipped | the first step «real-test receipt» refuses a receipt older than the head |
| a `db`-marked test «covered by CI» | it is not: `-m "not db"`; only the pre-push catalogue runs them |
| a CI job fails only between 00:00 and 01:00 Rome | UTC vs Europe/Rome date in the code or the test |
| a time from `gh` | UTC; Rome = UTC+1 (+2 in summer) |
| a script gets 403 «error code 1010» | Cloudflare blocks python-urllib's User-Agent: set one |
| Serena hangs >2 min | own pyright tree, then own TS tree, then Serena's API in a separate process, then `/mcp` by the owner |
| RAM short on Windows, `vmmemWSL` at several GB, no container and no suite running | WSL's file cache, not a run: `scripts/libera_wsl.sh` |
| a panel's Chrome freezes | a heavy run beside it (a suite, the container VM): pause the walk, let the run end |

## Messages

To panels: English, one instruction per message, prefixed «<your session name> (PM):». The PM's own shell commands
print at most ~20 lines (`gh … --json … -q`, `| tail -n 20`): everything printed is re-read at every wake-up. To the owner: Italian, plain, no
English jargon, `#n` with 3 words of topic, lists or tables of at most 3 short columns, one question at the end.

## End of the PM day (and the checkpoint before a `/clear`)

Handoff `_polaris/team/<owner>/handoff/<date>-pm[-<HHMM>].md` through `/end`, signed with your session name:
each panel with its lane and its last PARTO/FATTA/SERVE line, the queues, shipped (verified), open threads with their exact
state, the owner's pending decisions, the next session's first commands, rules learned.

## Common mistakes

| Mistake | What happened |
|---|---|
| Message to a session still in `/start` | It landed before the panel had a lane. |
| A second PM next to a live one | It judged the live PM «this morning's, left half done», proposed its own split and asked to close it: the panels' state and the queues that PM holds were at stake. |
| A heavy run next to a browser walk | Free RAM fell under the walk's needs, the Chrome froze, the walk restarted. |
| Closing every Chrome | The owner's own Chrome closed too. |
| Relaying a panel's fact unchecked | One of three «facts» was wrong. |
| Telling a panel a priority counts as its go | Panels started without the owner seeing their briefs. |
| A fresh panel reading code on the main checkout | It read code 40 commits old. |
| «tell me when…» in PM messages, acks, «heavy go» by message | 5–18/12: 148 of 507 PM messages asked for reports; 386 heavy-queue messages; ≈1,040 panel messages of ≈1,300 chars re-read 4–5 times each at a 190–320k context: 63% of the PM's tokens. |
| Re-telling the owner a panel's progress | He had already read it in the panel. |
