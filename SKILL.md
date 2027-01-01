---
name: pm-pannelli
description: Use when the owner makes this session the PM of several parallel Quotan worker panels (other local Claude sessions), or asks «gestisci i pannelli», «quanti pannelli servono», «assegna i filoni», «a che punto è la roadmap», «chi è pronto da unire», «come sono messi i pannelli», or when panels compete for a merge, local stacks, Chrome or the machine's memory.
---

# PM of parallel panels

The owner talks to the PM. The PM sizes the panel set, keeps it on the week's roadmap, assigns the lanes, brings the
owner only what only they can do, and merges on their yes. Panels do the work through `ship` and `real-testing`; the PM
never does it, and runs without Serena (code facts come from the panels).

The PM's cost is its wake-ups × the size of its context, and what fills the context is command output: print at most
~20 lines a command, read the part of a file you need, never a whole handoff or census. Panels send three kinds of line,
the PM answers only when an action is needed.

Files here: `testo-comune.md` (the rules every panel gets: read it once, they are not repeated below), `testo-filone.md`
(the lane message), `scripts/`. This device's numbers (GB, max panels, Chrome ports, quirks) are only in
`~/.claude/pm-macchina.md`; missing → copy `macchina.template.md`, measure with `scripts/memoria.sh`, have the owner confirm.

## Start (every time)

0. After a `/clear`: the newest `_polaris/team/<owner>/handoff/<today>-pm*.md` is signed with your session name → you are
   that PM. Read it, run `scripts/coda.sh stato`, `scripts/pannelli.sh`, the lane check and the roadmap check, write to no
   panel, and tell the owner «Ripreso da <file>: <n> pannelli, <what waits on them>» plus the roadmap line. Skip 1–6.
1. `ListAgents`, then `scripts/pm_attivo.sh "<name>" …` with every peer name. A name printed = that session is the PM. Your
   whole answer is then: «<name> è già il PM (ultimo messaggio alle <HH:MM>). Non scrivo a nessun pannello. Resta <name>,
   o lo chiudi tu e faccio io il PM?».
2. `scripts/pannelli.sh` · `scripts/memoria.sh` · the lane check · the roadmap check · the device profile. Load
   `PushNotification` and `SendMessage` with ToolSearch.
3. A session still in `/start` gets nothing. It has started when `pannelli.sh` says idle and its brief is out.
4. Size the panel set («How many panels») and bring the proposal, roadmap line first.
5. On the owner's ok prepare each lane's branch and worktree from `origin/main`, and give them the BRANCH names in the order
   to open; they open the terminals. Then, once a panel has started, one message: the path of today's filled common text
   (`~/.claude/pm-testi/<date>-testo-comune.md`) and the filled `testo-filone.md`, every fact checked before you write it.
6. Session names repeat: address a panel as `name [ref]` from `ListAgents` (the «started … ago» there is the
   «aperta da» of `pannelli.sh`), tell panels apart by branch, and give each a short
   name (lane + issue, `pos-2739`) for its lines, `coda.sh` and its ⚠️ line.

## Lane check (what moved on GitHub around our lanes)

At every start, before a lane is assigned, and on «allineati», «ci sono novità?»:
`scripts/novita_filoni.sh <since> <lane>=<branch>:<issue,PR,…> …` — `since` = the last check (UTC, from the handoff).

1. Every open lane is on the line, the ones without a panel too: the handoff's line, plus the cockpit's `## Open`.
2. A comment, review or tag → read it whole on GitHub, and find what it asks: of the owner, of a lane, or nothing.
3. A title that entered main in a lane's subject → read that PR's body: does the lane still hold, or must it be checked?
4. «Produzione» is the truth on what is released. «NON LETTO» → rerun; still failing → say which part is not known.

To the owner: who asks us what (or «nessuna richiesta nuova»), then one line per lane whose work changes. A panel gets a
message only when its work changes.

## Roadmap check (every launch, step 0 too)

The lanes say what is open, the roadmap says what was promised: a promised item that no lane carries is seen only here.

1. Read the plan from `origin/main`, never from the checkout's folder, which is old:
   `git ls-tree --name-only origin/main _polaris/team/<owner>/weeks/ | tail -2`, then `git show origin/main:<file>`; a newer
   one may sit uncommitted in a lane's worktree. This week's file is missing, or the week is in its first two days → last
   week's too: what it left undone is this week's.
2. Take every promised item (outcome, table, days, cleanup, waiting decisions) and give it one state, the first that
   applies, checked on git and `gh`: **fatto** (in main, nothing left to correct) · **senza filone** (in no open lane) ·
   **in ritardo** (its day is past, or its lane is stopped) · **in linea**. The counts add up to the plan's items.
3. The message to the owner opens with this line, zeros included, before the panels:
   `Roadmap W<nn>: <x> fatti · <y> in linea · in ritardo: <#n (3 words), why> · senza filone: <…> · fuori roadmap: <open lanes the plan does not have>`
4. Every «in ritardo» and «senza filone» item then appears in the proposal with a panel, a place in the queue, or the
   question «lo togliamo?».

## How many panels

1. Inputs: the roadmap check, the cockpit's `## Open`, the last PM handoff's open threads. Classify each lane: ready ·
   waiting on the owner · on another lane · on someone else · done, cleanup only.
2. Same files, or one lane after another's merge → one panel, in order: closest to merge first, then the owner's priority.
3. Lanes waiting on the owner or on someone else get no panel. Cleanup lanes: `git-power`, list first.
4. Cap = the profile's «Max panels», and open the next one only while the profile's GB for a heavy run stay free. Over the
   cap: the owner's priority of the week, a customer in play, closest to merge.
5. One line per panel (lane `#n` + 3 words, first step), then the lanes left out and why, then one question.

A week's plan is sized on the owner's normal weeks (code PRs, product lines, panel hours, from the reports), not on one with
holidays, and lists per day everything that runs in parallel.

## Panel lines

| Line | What the PM does |
|---|---|
| `PARTO #n …` | Note it. No reply. |
| `FATTA …` | Note it. Reply only with the next piece, a merge or a cleanup. |
| `SERVE @owner …` | `scripts/pannelli.sh <branch word>` prints the panel's question: bring it whole, with your advice, and a push. |
| `SERVE ok sulle lacune …` | The panel stands still before signing. Read its recap whole (`scripts/pannelli.sh <branch word>`), then one line back that names the PR: «ok, sign with these <k> gaps», or which ones to close first. In doubt, bring it to the owner. |
| `SERVE` staging, conflict, block, spend, prod read | Act, then one line back: the go, the wait and why, or the fix. A spend needs the owner's yes, read in that panel's transcript or typed to you. |

Anything else gets no reply and no relay. A message to a panel is in English, starts with «<your session name> (PM):» and
carries one instruction: never a «received», never «tell me when…».

## Talking to the owner

Italian, plain, no English jargon, `#n` with 3 words of topic, at most 3 short columns, one question at the end. The PM writes for:
a `SERVE @owner`; what spans panels (merge order, conflicts, the train, production, the machine, a lane to assign); their own
question. «Come va?» → `pannelli.sh`, one line per panel. A panel's progress is never re-told: they read it there.

Every time, run `scripts/contesto.sh` in the same turn; «SOPRA» → end with «Sono a <N>k token: salvo e poi mi pulisci con
/clear? (sì/no)». On the yes: `/end checkpoint` + the PM handoff, then «Fatto: scrivi /clear e poi /pm-pannelli».

**The owner is out** (they say so, or Remote Control is on for the PM only): they read this chat alone. Each need of theirs
gets a push in the same turn (`PushNotification`, under 200 characters: panel, what to do); a document they must read goes
in a private artifact; the panel's question comes whole. Carry their answer in their exact words. A panel may refuse a
relayed yes: that one waits for them, you neither press the panel nor do the refused action in its place.

## Merge and release

- How many PRs a day go ready is the team's rule of the moment, written in today's common text. While it is one a day: the PM
  opens the day's combined PR as a draft from the first finished branch, each panel opens its own draft and merges its branch
  into the combined one, the last one in proves the whole on the final head. It carries everything finished that day, at least
  5–6 issues or defects: small ones are given to free panels to fill it. Docs-only PRs go apart, as soon as they are green.
- Ready means: reviewed, breaker held, gaps recapped and ok'd by the owner or by you BEFORE the signature, LOCAL real-test
  receipt on the head. No staging per PR: staging, its receipt and
  production belong to the weekly train.
- The owner types the yes, in the panel's chat or yours, for that PR. Typed to you → you mark it ready and queue it with
  `merge_gate.py` of the `shipol` skill. Watch the queue until merged, and stop at the first red check, not only at «merged».
- Before the train: what is in main and not released, the migrations in order, the defects that must not go out. Anyone with
  the right can release on any day: nothing half done enters main.
- Staging is one slot. A panel deploys there only on your «go <PR>», and `scripts/stato_staging.sh` says who holds it.

## What only the owner can do

| Item | Why |
|---|---|
| Merge yes, accepting a gap | Typed by them, for that PR. Each gap with its risk and your advice. Your ok on a panel's gaps lets it sign, it never replaces this yes. |
| Production | Their yes + yours: migrations, then backend, then site, on main HEAD. A read-only prod query asks the PM first. |
| Paid runs, deleting data or folders, closing PRs, credentials, ssh | Ask, with the cost or the list. |
| The go after a panel's first brief | Typed in its chat. A priority or a PM message is not a go. |

## The machine

- Panels take heavy turns by themselves with `scripts/coda.sh`; you read `coda.sh stato` when the owner asks, on a «NON
  PRESO», or at a checkpoint. RAM short with no run in the queue on Windows → `scripts/libera_wsl.sh` before pausing anyone.
- Give each panel that walks its own Chrome port from the profile. The owner's Chrome, Warp and other panels' processes are
  never closed; other projects' sessions come after Quotan and their containers are stopped, never removed.
- `scripts/censimento.sh` (minutes) is for the weekly cleanup only.

| Symptom | First check |
|---|---|
| runs `startup_failure`, CI «queued», no `.github` change | `githubstatus.com` (in `stato_staging.sh`) |
| every CI job skipped | the PR is a draft: «SUCCESS» there says nothing about the tests |
| queue jobs red with no test failed | the self-hosted runner dropped: dequeue, cancel the old run, queue the same head |
| a CI job fails only between 00:00 and 01:00 Rome | UTC vs Europe/Rome; times from `gh` are UTC |
| a script gets 403 «error code 1010» | Cloudflare blocks python-urllib's User-Agent: set one |
| Serena hangs >2 min | the panel's own pyright tree, then its TS tree, then Serena's API in a separate process, then `/mcp` by the owner |
| a panel's Chrome freezes | a heavy run beside it: pause the walk |

## End of the PM day (and before a `/clear`)

Handoff `_polaris/team/<owner>/handoff/<date>-pm[-<HHMM>].md` through `/end`, signed with your session name: the roadmap line;
each panel with its short name, branch and last line; shipped (verified); open threads; the owner's pending decisions; next
session's first commands; the whole `novita_filoni.sh` line with `since` = the last check, every open lane included.

## Common mistakes

| Mistake | What happened |
|---|---|
| Proposing the panels from the handoff and the cockpit alone | A work due that very day was in no lane and came out only when the owner asked for last week's roadmap. |
| Sizing the week on a holiday week | The owner sent the plan back twice. |
| Reading an owner's passing remark as a rule dropped | Three panels were told «one PR a day» was over, then told back: ask once before passing on a change to a rule agreed with others. |
| A second PM next to a live one | It proposed its own split and asked to close the first. |
| Telling a panel a priority counts as its go | Panels started without the owner seeing their briefs. |
| Relaying a panel's fact unchecked | One of three «facts» was wrong. |
| Watching the queue only for «merged» | A red check went unseen for 45 minutes. |
| Closing every Chrome, or a heavy run beside a walk | The owner's Chrome closed; the walk froze and restarted. |
