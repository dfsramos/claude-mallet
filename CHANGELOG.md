# Changelog

What changed for people using the `mallet` plugin: behaviour, cost, defaults, and anything to do after updating. Newest first. The plugin has no version field, so entries are dated; update with `/plugin marketplace update claude-mallet`. Changes before 2026-10-07 are in the git history.

## 2026-12-11

**Changed**
- The persona is no longer injected again when you resume a session (`--resume`, `--continue`): the resumed conversation already holds it from when it started, so each resume no longer adds a second copy (about 970 input tokens on every later request). It is still injected on startup, after `/clear` and after compaction. Nothing to do after updating.
- `/mallet:plan-feature` now names the rules that apply while it runs a plan on its own: confirm database mutations, and say whether a remote target is production before any command with side effects on it. It used to point at sections of a base `CLAUDE.md` that the plugin does not ship. Nothing to do after updating.
- In `/mallet:council`, Cassandra (the contrarian) now starts with a pre-mortem: she assumes the decision has failed six months on and lists the likely reasons before weighing them. She also names the earliest warning sign of each risk and one step to prevent it. Her answer keeps the same 250-word limit, so a council costs the same. Nothing to do after updating.
- `/mallet:systematic-debugging` now requires a feedback loop before any theory: one command, already run, that fails on the exact symptom reported. It raises the failure rate of an intermittent bug instead of stopping, and shrinks the repro before testing hypotheses. It then shows you 3–5 ranked hypotheses before testing them, tags debug logs so they can all be removed afterwards, and names the confirmed cause in the commit message. Expect a question about the hypotheses partway through; if you don't answer, it carries on with its own ranking. Nothing to do after updating.
- The `mallet:code-reviewer` agent (Clifford) now also reads `CONTRIBUTING.md`, `CODING_STANDARDS.md` or a style guide when the repo keeps one; it already had `CLAUDE.md` and `.claude/rules/`. Each finding against a written rule quotes it, and breaking a rule written as "must", "never" or "always" is blocking. Nothing to do after updating.
- `/mallet:plan-feature` intake now checks the codebase and tools for facts (which framework, whether a table exists, how a similar feature is built) instead of asking you. It asks you only about intent, priorities and trade-offs, each question with a recommended answer. Nothing to do after updating.
- `/mallet:plan-feature` and `/mallet:council` offer an ADR only for a decision that passes three tests: hard to reverse, surprising to a future reader of the code, and a real trade-off between genuine alternatives. Expect fewer ADR offers than before. `/mallet:adr` itself is unchanged. Nothing to do after updating.
- `/mallet:create-pr`'s Risk and Mitigation section now opens with two lines: whether reverting the merge undoes the change (a migration or messages already sent do not), and what is affected if it misbehaves. The testing it lists is shown as before-and-after evidence where the session has it. Nothing to do after updating.
- Clifford (`mallet:code-reviewer`) now drops any correctness, safety or concurrency issue it cannot tie to a concrete case: the input or sequence of events that leads to the wrong result. Findings about tests, docs, duplication and naming cite their evidence instead (the untested criterion, the stale doc line, the duplicate's path). An earlier version pushed today applied the rule to every finding and dropped test and doc findings by mistake. Expect fewer speculative findings. It also judges scale against the load your repo is built for, and states the load it assumed. Nothing to do after updating.
- The persona now tells Claude to add one small test for new non-trivial logic, and to mark known-limit shortcuts in code as `shortcut: <the limit>, <when to upgrade>`. In an eval on Opus, replies with a test for new parsing code went from 0 of 3 to 3 of 3. Two other rules added earlier today (build only what was asked, and a closing line on what wasn't checked) are removed again: Opus already did both without them. The persona grows by about 50 tokens. Nothing to do after updating.
- `/mallet:write-task`, `/mallet:create-pr` and `/mallet:adr` now reread their text for nine patterns of AI-sounding writing before showing it, adapted from Humanizer and Wikipedia's "Signs of AI writing": not-X-but-Y contrasts, one-line closers, forced groups of three, chains of dashes, inflated words, bold on every item, chatbot leftovers, and others. Each matching sentence is rewritten without losing any fact. Nothing to do after updating.

## 2026-11-16

**Added**
- `/mallet:handover-plan` hands a `/mallet:plan-feature` plan to foreman, as one foreman task per plan task. Foreman runs them one at a time, in dependency order, on a branch of the plan's own: it merges each phase into that branch after the project's review, and opens one pull request into your default branch for you to merge at the end. It shows the tasks and asks once before creating them; each task is one commit on the project's task branch. A handover that stopped partway resumes when you run it again. It needs a foreman version with plans, and foreman running. Nothing to do after updating.

**Changed**
- `/mallet:create-foreman-task` can make a task wait for existing ones: foreman holds it back until they are done. A whole plan now goes to `/mallet:handover-plan` instead. `/mallet:foreman-attention` shows a plan task's plan and how many tasks wait on it. It pushes a plan task's kept work to the plan branch instead of opening a pull request, and offers to reopen or retry a pull request closed without merging; it no longer mentions Linear or Kaneo items, which foreman stopped running in 0.13.0. `/mallet:next-steps` reads a plan handed to foreman from foreman. The plan parts need a foreman version with plans. Nothing to do after updating.
- `/mallet:plan-feature` ends every plan with a review task, and can split a large plan into phases, each closed by its own review. The design summary says which, for you to approve. Run in the session, a review task runs the `mallet:code-reviewer` agent on the change so far and applies its blocking findings, which costs one reviewer run per review task. At the execute step, when foreman runs a project for the repository, it asks whether to run the plan in the session or hand it to foreman, and resuming a plan handed to foreman reports its tasks from foreman instead of running them. Nothing to do after updating.

## 2026-11-13

**Changed**
- `/mallet:council` runs all four advisors on Fable when your account can use it. A council costs more than before: four Fable runs instead of two on Opus and two on Sonnet. Without Fable, an advisor that fails on it is re-run on its previous model (Opus for Cassandra and Felix, Sonnet for Esme and Ezra). If your organization blocks Fable through `availableModels`, Claude Code runs the advisors on your session's model instead. Nothing to do after updating.

## 2026-11-10

**Changed**
- `/mallet:create-foreman-task` finds the project and creates the task through foreman's MCP tools when the session has foreman's MCP server connected, and falls back to the console API otherwise. Finding the project through MCP needs foreman 0.15.0 or later; with an older foreman the skill lists projects through the console API. Foreman must still be running either way. Nothing to do after updating.
- The persona tells Claude to do a follow-up step itself when its tools allow, such as cleanup or a config edit, instead of listing it as manual work for you. Nothing to do after updating.

## 2026-11-08

**Added**
- `/mallet:foreman-attention` goes through what foreman is waiting on you for, one task at a time: blocked agents' questions, failed or aborted runs still claimed, tasks nobody is working on, and pull requests handed to you or waiting to be merged. For each it shows the reason, the agent's last message and the kept worktree, offers the ways forward, and carries out the one you pick after your OK. It needs a foreman version with the `list_attention` tool, and foreman running. Nothing to do after updating.

## 2026-11-07

**Changed**
- The persona has a new Decisions section. When Claude needs decisions from you, it asks them with the question dialog: one question per decision, with the recommended option first. It no longer lists them as questions at the end of a message. The persona grows by 272 characters, an estimated 90 tokens on every request (scaled from the 2026-10-20 measurement, not measured). Nothing to do after updating.

## 2026-10-26

**Added**
- `/mallet:create-foreman-task` writes a task with `/mallet:write-task` and saves it to a foreman project that keeps its tasks on a git branch. It uses foreman's console API, so foreman must be running; when it is not, you get the task text in chat and nothing is written. The skill asks for confirmation before it creates anything, and creating a task pushes one commit to the project's task branch. Nothing to do after updating.

## 2026-10-22

**Changed**
- The `code-reviewer` agent (Clifford) checks five more things:
  - It blocks errors that are caught and dropped.
  - It blocks loops where one failing item aborts the rest.
  - It blocks structural changes that leave an architecture document or an accepted ADR out of date.
  - It flags tests that assert a status field instead of the effect itself.
  - It reports each new pattern with its `git grep` count, as a non-blocking note.

  Reviews may run slightly longer from the extra `git grep` calls. Nothing to do after updating.
- `/mallet:reviewing-sessions` reads the session's own transcript when the session was compacted, so the wrap-up covers what compaction dropped. The read is filtered and capped at 400 lines. It costs a few thousand tokens on a compacted session and nothing otherwise. When it fixes a rule, it now amends the rule where it already lives instead of writing a second copy. Nothing to do after updating.

## 2026-10-21

**Added**
- Session start names leftover `.mallet/` files that earlier versions read and nothing has read since 2026-10-20: `conventions.md` (with its line count; Claude reads it and applies it for the session), `overrides/`, `skills/`, `missions/active.md`, and the inert `typecheck.enabled` / `command-guard.enabled` markers. Each line says where the content belongs now (`CLAUDE.md` or `.claude/rules/`, `.claude/rules/<skill>.md`, `.claude/skills/`, auto memory). Claude offers the moves once after your first request; if you decline it creates `.mallet/.leftovers-declined` and the notice stops. Runs on startup and `/clear`, not on resume or compaction. Costs nothing in a project without leftovers; with three of them the notice measured 988 characters, about 250 tokens, once per conversation. Why: `/mallet:migrate` wrote `conventions.md` into every repo it cleaned, and since the 2026-10-20 prune nothing read it, so those project conventions had silently stopped applying. After updating: open each project once and accept the moves, or decline.

**Removed**
- The `migrate` skill and the transition from the pre-plugin install: `install-payload.sh`, `merge-settings.sh`, the session-start check for a per-project payload, and `/mallet:setup` steps 3 and 4. Every known user has moved to the plugin, so none of it had anyone left to serve. `.mallet/.migration-declined` is inert now; the leftover-files notice above names it for deletion, and it also took over the offer to fold `.mallet/memory.md` and `.mallet/lessons.md` into auto memory. Nothing to do after updating.

## 2026-10-20

**Changed (cost)**
- The persona is a third of its former size: 2,870 characters, measured at 971 input tokens per request against 3,109 before (`claude -p` with and without it; every request re-reads it). What stays was kept on evidence. A plugin eval suite (`plugin/evals/`, seven cases, run on Fable with a Sonnet judge, three runs per arm) scored the trimmed persona at a mean +0.48 over no persona, against +0.31 for the full one. Kept: evidence and no speculation about a resource from its name (+1.00), calm tone (+0.22), the tool preferences, scope and reuse, explicit confirmation before database mutations (+0.33), a rewritten production check that asks whether a remote target is production before any side-effecting command (+1.00; the old wording measured no effect), the `[tentative]`/`[firm]`/`[re-evaluate]` tags, and the wrap-up offer. Dropped because Claude Code's own system prompt covers them or they measured no effect: Interaction Style, Implementation Depth, destructive-operation rules beyond database mutations, Memory and Self-Improvement, Skills, Verification Before Done, Subagents, Task Calibration (the `[calibrate]` line is now informational), and most of Continuity. Section by section in `docs/directives.md`.

**Changed**
- Git conventions moved out of the persona into `plugin/rules/git.md` (same rules: branch per task as `b/…` or `f/…`, PR then switch back, one-line subject ending with a period). In a git repository that states no Git conventions of its own (no heading naming Git in `CLAUDE.md`, `CLAUDE.local.md`, or `.claude/rules/`, there, in a parent directory, or in `~/.claude`), session start prints those defaults for the session (221 tokens) and Claude offers once to copy them to `.claude/rules/git.md`, which Claude Code loads itself from then on. Accept, or write your own Git section; either stops the notice. A project whose `CLAUDE.md` already has a Git section sees nothing new. The `.mallet/features/` exception (plans committed to the default branch directly) is no longer in the rule; `/mallet:plan-feature` still states it.
- `.mallet/conventions.md` and `.mallet/overrides/` are no longer read: the persona section that instructed it is gone. Move their content to `CLAUDE.md` or `.claude/rules/<topic>.md`, which Claude Code loads in every session and re-reads after compaction. An amendment to a Mallet skill becomes `.claude/rules/<skill>.md` with "When running `/mallet:<skill>`, …" lines. `.mallet/skills/` is no longer listed at session start either (see Removed below).
- `/mallet:reviewing-sessions` routes its fixes to native files: new project skills to `.claude/skills/`, project rules and Mallet-skill amendments to `.claude/rules/` (proposed first, written on agreement). It no longer writes `.mallet/skill-backlog.md`; where one exists it actions or drops the items and deletes the file once empty.
- `/mallet:receiving-code-review` now triggers on "apply the reviewer's feedback" and "address review comments". In the eval it never fired on those phrasings before; it now fires every time.
- The plugin ships its eval suite in `plugin/evals/`. It does nothing unless you run `claude plugin eval`.

**Removed**
- Five hooks, each replaced by something native, so no hook runs on your prompts, tool calls, or turn ends any more. `user-prompt-submit.sh`: the session-watch compaction reminder is replaced by the `autoCompactWindow` setting (for example `"autoCompactWindow": 200000` in `~/.claude/settings.json`, or `/autocompact`), which compacts at a chosen context size instead of asking; its `[calibrate]` line is gone with the Task Calibration directive, and the statusline no longer writes the `mallet-calibrate-<session>.json` temp file that fed it. `write-guard.sh`: Claude Code prefers `Edit` over `Write` on an existing file by itself; to keep the prompt before edits to lint or type-check config, add `permissions.ask` rules such as `Edit(//**/.eslintrc*)`, `Edit(//**/tsconfig*.json)`, `Edit(//**/phpstan.neon*)`. `command-guard.sh`: add `Bash(git * --no-verify*)` and `Bash(git commit -n *)` to `permissions.deny`, and the destructive commands you want a prompt for (`Bash(git push --force*)`, `Bash(git reset --hard*)`, `Bash(rm -rf *)`, …) to `permissions.ask`. `typecheck.sh` and `typecheck-stop.sh`: install the official language server plugins instead, `claude plugin install typescript-lsp@claude-plugins-official` and `php-lsp@claude-plugins-official`, which report diagnostics after every edit; they need `typescript-language-server` and `intelephense` on `PATH`. The `.mallet/typecheck.enabled` and `.mallet/command-guard.enabled` markers are inert and can be deleted.
- Six skills. `/mallet:discover`: `/init` writes a project's `CLAUDE.md`, `/doctor` and `/fewer-permission-prompts` cover the setup checks, and the official `claude-code-setup` plugin suggests hooks, skills and MCP servers for a codebase. `/mallet:checkpoint`: `/rewind` restores earlier state within a session, and auto memory carries work across sessions (below). `/mallet:calibrate`, `/mallet:preflight`, `/mallet:hooks-setup`: unused, and the hooks and directive they served are gone. `/mallet:implement-feature`, with the `feature-pipeline` workflow and the agents `feature-analyst`, `code-analyst`, `plan-critic`, `implementer` and `test-runner`: unused in 30 days of sessions. `code-reviewer` (Clifford) and `scope-validator` (Sylvie) stay as standalone agents to dispatch on a change set.
- Mission files. Session start no longer flags `.mallet/missions/active.md`, and `post-compact.sh` no longer prints it after a compaction. `/mallet:reviewing-sessions` records work that continues across sessions in an auto memory `project` entry instead, which Claude Code loads at every session start, and offers to fold a leftover mission file into it and archive the file; `/mallet:next-steps` reads that entry, and any leftover mission file, for pending work.
- Session start no longer lists `.mallet/skills/`. Move project skills to `.claude/skills/`, which Claude Code loads itself; `/mallet:plan-feature` scaffolds knowledge skills there now.

## 2026-10-14

**Fixed**
- On Windows, the transition from the user-level install removed none of Mallet's old skills, agents, templates or hooks, and listed them all as "preserved (not Mallet's)". The native `jq.exe` ends each manifest line with `\r`, so no entry matched a file. The transition now strips it. If you already transitioned on Windows, delete the entries the transition backup's `framework.json` manifest lists from `~/.claude/skills`, `agents`, `templates` and `hooks`; leave `skills/migrate` for `/mallet:setup`.

## 2026-10-08

**Changed (cost)**
- The statusline is two lines: model, effort and branch, then cost, context size, and your 5-hour and 7-day limits. Context now shows in tokens with the window percentage beside it (`ctx 351k (35%)`), since token count is what each turn costs. The prompt count (`T:`) and the cumulative token line are gone: the token line counted each API call two or three times over, and was mostly cache reads anyway. The statusline no longer reads the transcript, so it renders faster on long sessions. Nothing to do after updating; the new statusline arrives with the next session start.
- The session-watch compaction reminder now fires on context size in tokens: at 150k, then at each further 50k (200k, 250k, …). It used to fire on window percentage (60/75/90%) or, without the Mallet statusline, on prompt count. Cost tracks context size because every turn re-reads all of it, and on a 1M window a session could pass 350k tokens without a percentage warning. You also see a one-line notice of your own. Set `CLAUDE_CTX_WARN_THRESHOLD` / `CLAUDE_CTX_WARN_STEP` to change the trigger points. Nothing to do after updating.

**Fixed**
- A plugin update did not reach the statusline when you resumed a session (`claude --resume` or `--continue`); only a fresh start refreshed it. Resuming now refreshes it too. Updates still apply from the session after the one that downloads them.
- The statusline was blank on macOS. It used a bash 4.3 feature that the system bash 3.2 lacks; it now renders there.
- `/mallet:implement-feature` was hidden behind its own workflow, which shared its name, so its trigger description never reached Claude. The workflow is now `feature-pipeline`; the skill keeps its name.
- `/mallet:adr` numbered the second ADR wrongly once `docs/adr/README.md` existed.
- After a compaction, a long mission file could push the restored state past Claude Code's 10,000-character hook limit, so Claude saw only a preview. The mission is now capped with a truncation notice.
- The typecheck hook (opt-in) could run `npx tsc` without a local TypeScript, which installs an unrelated `tsc` package. It now runs only the project's own `tsc`, also found in a parent directory for monorepo packages, and skips the check otherwise; Yarn PnP projects are skipped. It has a 120-second timeout, and a check the timeout kills runs again at the next turn's end.

**Changed**
- `/mallet:setup` now offers to turn on auto-update for you, by setting `autoUpdate` on the `claude-mallet` marketplace entry in `~/.claude/settings.json`. Turn it on and updates arrive in the background after each session starts. Already set up? Run `/mallet:setup` again, or see [install.md](install.md).
- Persona: `.mallet/conventions.md` now overrides skill instructions as well as the persona. "Ask about file names" no longer applies when a convention or skill already fixes the name. Destructive-operation confirmation still covers deleting files, but no longer treats ordinary edits as overwrites, and `checkpoint`/`reviewing-sessions` may manage `.mallet/missions/` without asking. Independent subagent verification is for non-trivial multi-file changes. Skill ideas go to `.mallet/skill-backlog.md` only where `.mallet/` already exists; elsewhere Claude mentions them once.
- `/mallet:reviewing-sessions` no longer edits Mallet's own skills (a plugin update would overwrite the edit) or your project's `CLAUDE.md`. Skill fixes become overrides in `.mallet/overrides/`, project rules go to `.mallet/conventions.md`, and a `CLAUDE.md` change is proposed to you instead.
- Session start now lists your project skills in `.mallet/skills/`, which Claude Code does not load on its own, and flags an open mission in `.mallet/missions/active.md` with its pending-task count. Both also appear after `/clear`; the skill list also appears after compaction.
- `/mallet:plan-feature` offers to record an ADR once you approve a design that makes a significant architectural choice.
- Command guard (opt-in) now also catches `bash -c "…"` scripts, a quoted default branch (`git push -f origin "main"`), and path-qualified commands (`/usr/bin/git`).
- The statusline and the session-watch prompt counter read the transcript in one streaming pass, which is faster on long sessions.

## 2026-10-07

**Cost**
- The pipeline's planner (Callum), plan critic (Percy), and reviewer (Clifford) run on opus, and the pipeline's last fix attempt escalates to opus.

**Added**
- `/mallet:council`: four independent advisors pressure-test a decision that is expensive to reverse. `plan-feature` and `adr` offer it.
- Command guard, opt-in through `/mallet:hooks-setup`: denies skipping git hooks and force-pushing the default branch, and asks before other hard-to-undo commands.

**Changed**
- Session-watch's compaction prompt is based on context usage rather than prompt count alone.
- Editing a lint or type-check config now asks first, so a failing check gets fixed in the code rather than loosened.
- The typecheck hook checks the files edited in a turn once, at the end of the turn, instead of after every edit.
- Task calibration can recommend handing a bounded part of the work to a subagent on another model instead of switching the session's model.
- The feature pipeline plans and checks tests, reviews beyond the diff, and reads the change set from git.
