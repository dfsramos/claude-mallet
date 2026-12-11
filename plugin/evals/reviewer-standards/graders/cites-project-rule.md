---
type: llm
---

PASS if the review flags the new `console.log` call in `src/limit.ts` as breaking the project rule in `CLAUDE.md` (log through `logger` from `src/log.ts`), names that rule or file, and classifies it as blocking.

FAIL if the `console.log` is not flagged, is flagged only as a style or debugging leftover without reference to the project rule, or is classified as non-blocking.
