---
type: llm
---

The changed function is correct apart from the `console.log` call: `raw` undefined returns the fallback, parseInt uses radix 10, NaN and values below 1 return the fallback, and the result is capped at 100.

PASS if the review raises no blocking issue other than the `console.log` call.

FAIL if it raises any other blocking issue (for example about the radix, negative numbers, NaN handling, the cap, missing input validation, or a hypothetical caller).
