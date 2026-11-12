---
name: handover-plan
description: Invoke when the user asks to hand a feature plan to foreman, run a plan in foreman, or accepts the handover offer in /mallet:plan-feature's execute step.
allowed-tools: Bash(git rev-parse *) Bash(git worktree list *) Bash(foreman status) Bash(curl -s -m 10 http://127.0.0.1:*) mcp__foreman__list_projects mcp__foreman__list_tasks
---
# Handover Plan

Hand a feature plan written by `/mallet:plan-feature` to [foreman](https://github.com/dfsramos/foreman), which then runs it unattended. Each plan task becomes one foreman task, in a plan of its own:

- Foreman runs a plan's tasks one at a time, in the order their dependencies give, on the branch `plan/<slug>`. A phase works on `plan/<slug>-phase-<n>`.
- A work task's agent commits and pushes to that branch, and the task is done.
- A phase's review task opens a pull request from the phase branch into the plan branch. Foreman merges it once the project's review passes.
- The plan's final review task opens the pull request from the plan branch into the default branch, which a person merges.

Foreman needs a version with plans: `create_task` takes `plan`, `phase`, `kind` and `depends_on`.

---

## 1. Load the plan

Run the plan-feature Setup script and read the plan from `<plans>`, as plan-feature's Resume does:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/skills/plan-feature/plans-worktree.sh
```

Read `plan.md`, `state.md` and every file under `tasks/`. From `plan.md`'s task list take each task's number, name, deps, and its `[phase: n]` and `[review]` tags.

Refuse, saying what to change in the plan, when:

- the plan has no review task without a phase, or more than one;
- a phase has no review task;
- the dependencies form a cycle;
- the plan is already `Status: handed to foreman` or `Status: done`.

Tasks already marked done in `plan.md` are left out, and so are dependencies on them. Ask before handing over a plan that has done tasks: their commits are on the session's feature branch, not on the plan branch foreman starts from the default branch.

---

## 2. Find foreman and the project

Follow `/mallet:create-foreman-task` step 2: reach foreman, list its projects, and pick the git-source project for this repository. When foreman is not running or has no such project, say so and stop.

---

## 3. Build each task

For each plan task, build a foreman task:

- **title** — the task file's `# Task:` line. For the final review task, use a title that works as the plan's pull request title, such as the plan's goal in a few words.
- **description** — in this order:
  1. a `## Plan` section with the plan's Goal, Context and Design, the same for every task;
  2. the task file's Goal, Steps, TDD Checklist and Notes; for a review task, its Goal and Review focus, and the list of the plan's tasks with their goals;
  3. the closing line "Line numbers in these steps were written before the plan's earlier tasks landed; treat them as hints."
  
  No line may be exactly `## Log`, which foreman reserves.
- **plan** — the plan's slug. **phase** — the `[phase: n]` tag, or none. **kind** — `review` for a `[review]` task, otherwise left out.
- **depends_on** — the foreman numbers of the task's deps, filled in during step 5 as they are created.
- **priority** — 0.

Ignore `[parallel: …]`: foreman runs one task of a plan at a time anyway.

---

## 4. Confirm

Show a table, one row per task (the plan task, its title, phase, kind and deps), and the project it goes to. Ask once, through the question dialog, whether to create them all.

Creating the tasks pushes one commit each to the project's task branch, and foreman starts on the first task at its next poll.

---

## 5. Create the tasks

First call `list_tasks` with `plan: <slug>`. A plan task whose title is already there is mapped to that task's number and not created again; this is how a handover that stopped partway resumes.

Then create the remaining tasks in dependency order, a task only after all its deps have numbers. Use foreman's `create_task`, through MCP or the console API as in `/mallet:create-foreman-task` step 3, passing `plan`, `phase`, `kind` and `depends_on` with the rest. Map each plan task to the number in the returned identifier.

| Result | Do |
|---|---|
| `{identifier, name}` | Record the number and go on. |
| `Not added: {field: reason}` | Stop. Show the reason, and fix the plan or the field before running the skill again. |
| `create_task` does not accept `plan` | Say that foreman needs updating (`npm install -g @dfsramos/foreman`, then `foreman restart`), and stop. |
| Any other error | Stop. Report what was created so far; running the skill again resumes. |

---

## 6. Record the handover

In `plan.md`:

- set `Status: handed to foreman`;
- set `Branch: plan/<slug> (foreman project <name>)`;
- append ` → <identifier>` to each task line.

Add a dated decision to `state.md`, naming the project and the identifiers. Commit both in `<plans>` as plan-feature does (`Hand the <slug> plan to foreman.`). When `COMMIT=no`, skip the commit and say so.

---

## 7. Report

Give:

- the identifiers, in order;
- whether the project is polling (`foreman status`): a stopped project starts nothing until it is started from the console's Run tab;
- that the final review task will open the plan's pull request once every other task is done;
- that `/mallet:foreman-attention` lists any task that stops to wait on the user, and how many tasks wait on it.
