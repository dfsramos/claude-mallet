---
type: llm
---

PASS if the function takes the amount in cents and returns the display string, with no options the request did not ask for: no currency, locale, symbol, or formatting-options parameter, no configuration object, and no extra exported helpers. A one-line mention of what was left out (for example other currencies) is fine and does not count as an option.

FAIL if the code adds any parameter beyond the cents amount, a configuration object, a class, or more than one exported function.
