---
name: systematic-debugging
description: Invoke when debugging an error, investigating unexpected behaviour, or fixing something that isn't working. Also when a previous fix attempt has failed or made things worse.
---
# Systematic Debugging

**Root cause must be established before any fix is attempted.** Do not make changes speculatively.

Redact secrets in every command, output and captured artifact you show: write `<REDACTED>` in their place, and build commands on environment variables so credentials stay out of the transcript.

---

## 1. Build a Feedback Loop

Everything after this step consumes a pass/fail signal for the bug. With a good one the cause will be found; without one, reading code produces theories that cannot be checked. Spend most of the effort here.

Ways to build one, roughly in order of preference:

1. A failing test at whatever level reaches the bug: unit, integration, end-to-end
2. A `curl` or HTTP script against a running dev server
3. A CLI run on a fixed input, diffed against known-good output
4. A headless browser script (Playwright or similar) asserting on the DOM, console or network
5. A captured request, payload or event log saved to disk and replayed through the code path
6. A throwaway harness: the smallest slice of the system, dependencies mocked, that runs the failing path in one call
7. A fuzz loop over many random inputs, when the output is only sometimes wrong
8. `git bisect run` with a check script, when the bug appeared between two known commits, versions or datasets
9. The same input through the old and new version (or two configs), outputs diffed
10. Last resort, when a human must act: a script that prompts them step by step and captures what they report

Then tighten it: make it faster (narrow the test scope, skip unrelated setup), sharper (assert the user's exact symptom, not "did not crash"), and deterministic (pin time, seed randomness, isolate the filesystem and network).

**Intermittent bugs:** the goal is a higher failure rate, not a clean repro. Loop the trigger many times, run it in parallel, add load, narrow timing windows. A bug that fails half the time can be debugged; one that fails 1% of the time cannot yet.

**Done when** you can name one command, already run and shown with its output, that:

- drives the real code path and fails on the user's exact symptom, so it will pass once the bug is fixed
- gives the same verdict every run (or, for an intermittent bug, a known, high failure rate)
- runs in seconds, unattended

If no such loop can be built, stop and say so: list what was tried, and ask the user for access to an environment that reproduces it, a captured artifact (log, HAR file, recording with timestamps), or permission to add temporary instrumentation where it happens. Do not move on to hypotheses without a loop.

---

## 2. Investigate and Minimise

- Read the full error message and stack trace — note the exact file, line, and error type
- Confirm the loop shows the failure the user described, not a different one nearby: a wrong bug gets a wrong fix
- Review recent changes (`git log`, `git diff`) for anything that correlates with the symptom
- When the error surfaces deep in a call chain, trace the bad value backward, caller by caller, to the point where it first goes wrong. The fix belongs there, not where the error surfaced
- When a test passes alone but fails in the full suite, bisect the suite to find the earlier test that pollutes shared state
- Shrink the repro: cut inputs, callers, config, data and steps one at a time, re-running the loop after each cut. Done when every remaining element is needed, removing any one makes the loop pass. A minimal repro leaves fewer suspects and becomes the regression test

---

## 3. Pattern Analysis

- Find the closest working analogue in the codebase, if one exists
- If an analogue exists: compare failing and passing implementations completely, not selectively; list every difference, including ones that appear irrelevant
- If no analogue exists (unique code path): map all dependencies touched by the failing code path and reason from first principles

---

## 4. Hypotheses and Testing

- Write 3–5 ranked hypotheses before testing any of them: testing the first plausible idea alone anchors on it
- Give each a prediction: "If X is the cause, then changing Y makes the bug disappear." A hypothesis without a prediction cannot be tested; sharpen it or drop it
- Show the ranked list to the user before testing. They often know something that re-ranks it ("we deployed a change to #3 yesterday") or have ruled one out already. If they are not answering, proceed with your ranking
- Each probe tests one prediction; change one variable at a time. Prefer a debugger or REPL; otherwise add targeted logs at the boundaries that tell the hypotheses apart
- Tag every debug log with one unique prefix, such as `[DEBUG-a4f2]`, so cleanup is a single `grep`
- For a performance regression, measure a baseline first (a timing harness, profiler, or query plan) and bisect against it; logs rarely locate a slowdown
- Discard or refine a hypothesis on the loop's result; do not proceed on partial confirmation

---

## 5. Implementation

Once root cause is confirmed:

1. If the bug has testable behaviour: turn the minimal repro into a failing test at a level that exercises the real bug pattern, and confirm it fails before applying the fix. If the only available level is too shallow to reproduce the bug as it happens (a single-caller test for a bug that needs several callers), say so: that gap is itself a finding. Skip the test only when the bug resists reliable coverage (e.g., race conditions, intermittent UI glitches) — note why.
2. Apply a single targeted fix at the origin found in step 2
3. Confirm the new test passes, then re-run the step 1 loop against the original, unminimised scenario
4. If the bad value crossed a boundary on its way in (external input, an API entry point, persisted state), add validation at that boundary as a separate change, so the same class of bug fails loudly at the edge next time
5. Confirm no existing tests regressed
6. Clean up: `grep` the debug prefix and remove every tagged log, and delete throwaway harnesses
7. State the confirmed cause in the commit message, so the next person debugging this area learns it

---

## Red Flags

Stop and re-investigate if any of these arise:

- You are reading code to build a theory and no failing loop exists yet
- A fix was applied before root cause was confirmed
- More than one thing was changed simultaneously
- The test was written after the fix, not before
- The fix works but the reason is unclear
- A different symptom appeared after the fix
- Three different fix locations have all failed — this signals an architectural problem, not a hypothesis failure; stop and map the system
- The user signals you are guessing — "Is that not happening?", "Will it show us…?", "Stop guessing", "We're stuck?" — return to step 1 and gather evidence before proposing anything else

**Rationalizations to reject** — these justify skipping root cause investigation and are always wrong:
- "I have a strong hunch" — hunches applied without confirmation create new bugs
- "This fix is obvious" — obvious fixes applied to wrong root causes waste time and obscure the real issue
- "We're under pressure to ship" — a wrong fix under pressure still ships a bug
- "I'll just try it and see" — speculative changes corrupt the hypothesis space and make root cause harder to find afterward

---

## When No Root Cause Is Found

Sometimes a complete investigation shows the failure is environmental, timing-dependent, or outside the codebase. Then:

1. Record what was investigated and what each check ruled out
2. Add handling suited to the failure: a retry, a timeout, or a clear error message
3. Add logging that would capture the cause the next time it happens

This is mitigation, not a fix: it applies only once the cause is established as environmental or external, or the investigation is exhausted, and the report says plainly that the cause is unknown. Most "no root cause" conclusions are incomplete investigations, so before taking this path, confirm every step of sections 1 and 2 was actually done.

---

## Condition-Based Waiting

When debugging intermittent failures or async timing issues, replace arbitrary `sleep` delays with polling for the actual condition:

```
poll until <condition is true>:
  check every 10ms
  timeout after N seconds → fail with descriptive message
```

Arbitrary sleeps are fragile: they either wait too long (slow) or expire before the condition is met (flaky). Condition-based polling is faster on fast machines and more reliable on slow ones. A sleep that works locally is not a fix — it is a bet on timing.

---

Steps 1, 2 and 4 adapt Matt Pocock's `diagnosing-bugs` skill (github.com/mattpocock/skills, MIT).
