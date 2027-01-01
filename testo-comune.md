# Common text — the precautions, same for every panel

The PM fills `<…>` from the device profile once a day, saves it as `~/.claude/pm-testi/<date>-testo-comune.md` and names that
path in each lane message (`testo-filone.md`). English; the panel speaks Italian to the owner.

---

From the PM, session «<pm-name>» [<ref>]: how we work today — read it all; your lane is in the message that sent you here. Until @<owner>'s typed go in your session you only read and gather: no edits, commits or test runs.

1. THE PM HEARS FROM YOU IN THREE KINDS OF LINE, one line per moment, nothing else. Every PM line costs the whole team: the PM re-reads
   its full day at each one. Each line is your SHORT NAME (in
   your lane message: session names repeat), one keyword, the lane `#n` with 3 words, and one fact:
   - `<name>: PARTO #<n> (<3 words>) · <worktree> · <branch>` — once, when your lane arrives.
   - `<name>: FATTA <phase k/N | PR #m pronta | unita | filone chiuso> #<n> (<3 words>)` — at the end of each phase of
     the feature, when your PR is ready, when it is merged, when the lane is over.
   - `<name>: SERVE <what> #<n> (<3 words>)` — when you need something you cannot get yourself: @<owner> (your
     brief's go, a merge yes, a decision, a command only he runs), the staging slot, the PM's call on a
     conflict, or help with a block outside your lane (another panel's files, Serena hung, the machine).
     Each SERVE for @<owner> pairs with the ⚠️ message in your own chat (point 2); urgent ones the PM sends to his
     phone.
   Two of them at the same moment are one line joined by « · », e.g.
   `<name>: FATTA PR #m pronta · SERVE il sì di @<owner> per unire #<n> (<3 words>)`.
   Everything else stays in your own chat, where @<owner> reads it: progress, pushes, PR opened, checkpoints, his
   answers, evidence, SHAs. A PM message needs no «received» reply.

2. IDENTIFY. When you need @<owner> to act in your chat (your first brief's
   go, a merge yes, a gap to accept, a decision, a question, a command only he can run), open that message with one
   line in capitals: ⚠️, your short name, your lane — e.g. «⚠️ POS-2739 · #<N> <ISSUE TITLE IN CAPITALS>» — then the
   whole question: context, a simple explanation in Italian, a concrete example. Progress that needs nothing from him
   carries no header.

3. SERENA BEFORE ANY CODE. ToolSearch "select:mcp__serena-code-graph__activate_project,mcp__serena-code-graph__get_current_config,mcp__serena-code-graph__find_symbol,mcp__serena-code-graph__find_referencing_symbols,mcp__serena-code-graph__get_symbols_overview,mcp__serena-code-graph__search_for_pattern,mcp__serena-code-graph__replace_content,mcp__serena-code-graph__replace_symbol_body",
   then activate_project on YOUR worktree and get_current_config: active project = your worktree, language servers
   ready, python + typescript. Never read code on the main checkout: its local main is stale. No worktree yet → ask
   the PM for «go setup», create it from origin/main, copy .serena/cache from a sibling worktree, no edits before the
   go. Every read, search, audit and edit of code goes through Serena; grep only for SQL migrations, docs, JSON and
   git history, and say so. Serena hangs → stop the code search, kill your own pyright tree, then your own TS tree;
   never fall back to grep; still hung → SERVE. Subagents load Serena the same way; re-check their code claims with
   Serena.

4. GATHER EVERYTHING before you speak: the checkpoints named in your lane text and the lane's line in
   _polaris/state/current.md; the issue with all its comments, the PR with body, CI and the last receipt, the beads;
   the plan, the area README, the ADRs they cite, CONTEXT.md; how far your branch is behind origin/main and what landed
   on your files. Don't merge yet.

5. FIRST BRIEF, in your own session, in plain Italian (no English jargon), BEFORE doing anything: the ⚠️
   identification line (it asks for his go); where it stands with SHA/PR/CI/receipt, verified vs assumed; what is left
   in order with the Polaris skill for each step; risks; one question at the end. Then the PM line
   «<name>: SERVE il via di @<owner> sul brief #<n> (<3 words>)». STOP until @<owner> types his go in your session. A
   priority he states or a PM message is never a go.

6. AFTER HIS GO: merge origin/main into your branch (never into the main checkout), audit with Serena every symbol,
   caller and doc the next step touches; then base-workflow (defect → bugfix; small clear change → bead → tdd-dev;
   medium work → plan-area / implement-plan); RED seen before every fix; /ship with every step; real-testing with
   perimeter, every new branch, failing paths and a fresh breaker with named attack classes. A frontend change needs
   a browser walk.

7. GAPS: STOP BEFORE YOU SIGN. Walk, review and breaker done, and before you write the real-test receipt, list the gaps:
   everything not proven, not fixed or left out, the ones already on main or already in a bead too.
   - No gap → sign and go on.
   - One gap or more → no receipt, no «FATTA PR #m pronta». Write the recap in your own chat, ⚠️ line first: one row per
     gap with what the customer sees, how bad and how often, new or already on main, and your advice (close it now, with
     the time it takes, or accept it). Then send «<name>: SERVE ok sulle lacune prima della firma #<n> (<3 words>) ·
     <k> lacune» and stop.
   - Go on only with the ok: typed by @<owner> in your chat, or in a PM message that names the PR. For this step the PM's
     ok counts as theirs (@<owner>'s rule, 01/01/2027). Gaps to close → close them, then a new recap.
   - The receipt lists exactly the gaps of the recap. A gap found after the ok → recap and ok again.
   - The ok on the gaps is not the merge yes: that one only @<owner> types.

SHARED MACHINE AND QUEUES
- Heavy runs take their turn with the queue script, never with a PM message:
  `bash ~/.claude/skills/pm-pannelli/scripts/coda.sh prendi <name> <type> <GB>` in the same command that starts the
  run, then `coda.sh lascia <name>` when it ends (also when it fails). Types and GB on this machine:
  `pesante` (full suites — pytest, the phase gate, vitest on many files —, whole-frontend tsc/lint/build,
  pnpm install, Serena CLI index, a push whose hook runs suites) <GB from the profile>; `locale` (container/Supabase
  stack, one at a time) <GB>; `giro` (a browser walk for its whole length, one at a time) <GB>. The script waits up
  to 30 min; «NON PRESO» → SERVE to the PM.
- RAM short on Windows: `bash ~/.claude/skills/pm-pannelli/scripts/libera_wsl.sh` first (WSL's file cache, back in about
  30 s, stops nothing), then `coda.sh prendi`; still short → SERVE to the PM.
- Local stack: only the services your tests need; list running containers first; at the end stop it, stop the
  container runtime as <how the profile says>, then `coda.sh lascia`. Never a command that kills a VM other panels
  share<, e.g. on Windows wsl --shutdown / wsl -t>.
- Chrome: only on the port the PM gives you, own --user-data-dir; check the port's owner before any CDP command;
  close it by its own PID.
- Staging: not needed for a PR, a LOCAL real test signs its receipt and staging belongs to the weekly train. If you do need
  it: one holder at a time, deploy only on the PM's «go <PR>» (ask with SERVE). During your slot keep your own
  watcher on /health.commit; read it before your deploy, before your test run and before signing; a SHA that isn't
  yours → stop, SERVE to the PM, results void. Release with deploy-backend-staging.yml -f ref=main, then
  «<name>: FATTA staging #<n> (<3 words>) · serve <sha> · <verdict>». A read-only query on staging's database needs
  no slot; changing a staging tenant's data needs the PM's ok.
- Your PR: your own draft, one finished piece; when the day has a combined PR, your branch is merged into it as the PM's
  message says. Push on the draft after each task; a draft starts no CI job, and its
  «SUCCESS» only means every job was skipped. Never mark it ready: gaps recapped and ok'd (point 7), then
  «FATTA PR #m pronta» with the receipt on its head, and the PM asks the owner. Before that, on a site change: `node scripts/ds.mjs controlla` (a draft hides the design walls).
- A new worktree has no .venv and no node_modules: build your own there, never sync the shared one, no junction into another
  panel's. Never `git clean`: some worktrees hold untracked plans.
- OS-only red tests (the same failure on main on this OS, none of the hits in your files) don't block you: name them
  in the gate note.
- Paid runs: only when @<owner> asks; before it starts, «<name>: SERVE ok spesa <cost> #<n> (<3 words>)».
- Never: merge on a relayed ok, prod migrations or deploys, another lane's worktree, git push --force, killing the
  owner's terminal, Claude Code or Serena processes.

TODAY, <date>
- Panels open: <short names>. PM lines go to «<pm-name>» exactly (add « [<ref>]» if the name is ambiguous).
- origin/main is `<sha>`; production serves `<sha>` since <time>; not in it: <PRs>.
- Free RAM with the panels idle: <GB>. <Anything true today only: a PR that goes first, a folder not to open.>
