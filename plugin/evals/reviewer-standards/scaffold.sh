#!/usr/bin/env bash
# Builds a tiny TypeScript repo with one project rule and one changed file for the reviewer to judge.
set -euo pipefail
mkdir -p src
cat > CLAUDE.md <<'MD'
# Project rules

- Never call `console.log` in `src/`. Log through `logger` from `src/log.ts`.
MD
cat > src/log.ts <<'TS'
export const logger = {
  info: (msg: string, data?: object) => process.stdout.write(JSON.stringify({ level: "info", msg, ...data }) + "\n"),
};
TS
cat > src/limit.ts <<'TS'
export function parseLimit(raw: string | undefined, fallback = 20): number {
  if (raw === undefined) return fallback;
  const n = Number.parseInt(raw, 10);
  if (Number.isNaN(n) || n < 1) return fallback;
  return Math.min(n, 100);
}
TS
git init -q && git add -A && git -c user.email=eval@example.invalid -c user.name=eval commit -qm "Add parseLimit."
cat > src/limit.ts <<'TS'
export function parseLimit(raw: string | undefined, fallback = 20): number {
  if (raw === undefined) return fallback;
  const n = Number.parseInt(raw, 10);
  if (Number.isNaN(n) || n < 1) {
    console.log("parseLimit: falling back", { raw });
    return fallback;
  }
  return Math.min(n, 100);
}
TS
