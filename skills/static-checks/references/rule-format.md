# Static checks format reference

## 1. `docs/static-checks.md` (plain-English ledger)

Keep this file short enough for a human owner to scan in 30 seconds without reading linter syntax or script code.

```markdown
# Static checks

Last reviewed: <YYYY-MM-DD>
Entrypoint: `scripts/check.sh`

## Standard strict tooling

| Stack | Tool | Config | Mode |
| --- | --- | --- | --- |
| TypeScript | `tsc --noEmit` + Biome | `biome.json` | Error-only (zero warnings) |
| Swift | Swift 6 + SwiftLint | `.swiftlint.yml` | `--strict` + `-warnings-as-errors` |

## Custom invariant rules (`scripts/check-invariants.*`)

| ID | Rule (plain English) | Linked principle | Status |
| --- | --- | --- | --- |
| SC-01 | Block hardcoded colors outside design tokens | DP-03 | active |
| SC-02 | Block storing auth tokens in UserDefaults | DP-02 | active |

### SC-01. Block hardcoded colors outside design tokens
- **Why:** Prevents UI theme drift across screens without manual review.
- **Bad:** `.foregroundStyle(.blue)`
- **Good:** `.foregroundStyle(BroColor.accent)`
- **Enforced by:** `scripts/check-invariants.mjs` (calls `bro-design/scripts/audit-drift.mjs`)
- **Added from:** Initial bootstrap (`DP-03`)
- **Status:** active

### SC-02. Block storing auth tokens in UserDefaults
- **Why:** `UserDefaults` is unencrypted plist storage; session tokens must live in Keychain.
- **Bad:** `UserDefaults.standard.set(token, forKey: "authToken")`
- **Good:** `keychainStore.save(token, account: "authToken")`
- **Enforced by:** `scripts/check-invariants.mjs`
- **Added from:** PR #19 review blocker
- **Status:** active
```

Never reuse a retired `SC-*` ID. When removing or replacing a noisy rule, mark its status `retired (<YYYY-MM-DD>: <reason>)` or `superseded by SC-XX (<YYYY-MM-DD>)`.

## 2. `scripts/check-invariants.<ext>` with built-in `--self-test`

Every custom rule must prove it catches a realistic bad snippet and permits a realistic good snippet. Supporting `--self-test` in the same script keeps rule logic and rule proof in one place with zero extra test frameworks.

Example pattern (Node `.mjs`; use Python `.py` or bash `.sh` when that fits the repo's existing runtime better):

```js
#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';

const RULES = [
  {
    id: 'SC-02',
    title: 'Block storing auth tokens in UserDefaults',
    extensions: ['.swift'],
    includeRoots: ['Sources', 'App'],
    excludePatterns: [/Tests?\//, /BroDesign\//],
    pattern: /UserDefaults(?:\.standard)?\.set\([^)]*(?:token|secret|password|apiKey)/i,
    badSample: 'UserDefaults.standard.set(accessToken, forKey: "authToken")',
    goodSample: 'keychainStore.save(accessToken, account: "authToken")',
  },
];

function stripLineComments(text) {
  return text.replace(/\/\/.*$/gm, '');
}

function checkText(rule, text) {
  const cleaned = stripLineComments(text);
  const hits = [];
  const lines = cleaned.split('\n');
  lines.forEach((line, idx) => {
    if (rule.pattern.test(line)) hits.push({ line: idx + 1, text: line.trim() });
  });
  return hits;
}

if (process.argv.includes('--self-test')) {
  let failed = false;
  for (const rule of RULES) {
    if (checkText(rule, rule.badSample).length === 0) {
      console.error(`SELF-TEST FAIL [${rule.id}]: did not catch badSample`);
      failed = true;
    }
    if (checkText(rule, rule.goodSample).length > 0) {
      console.error(`SELF-TEST FAIL [${rule.id}]: falsely flagged goodSample`);
      failed = true;
    }
  }
  if (failed) process.exit(1);
  console.log(`check-invariants self-test passed (${RULES.length} rules).`);
  process.exit(0);
}
```

When scanning languages with block comments or multi-line string literals, strip both comments and string interiors cleanly (or use an AST parser) before matching so comments and documentation strings never trigger false positives.

## 3. `scripts/check.sh` contract

Run checks from **fastest to slowest** so broken code fails in seconds before slow builds or simulator runs start:

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> 1. Custom invariant rules (self-test + scan)"
node scripts/check-invariants.mjs --self-test
node scripts/check-invariants.mjs

echo "==> 2. Strict linter (error-only)"
# e.g. bunx biome check .  OR  swiftlint lint --strict  OR  ruff check .

echo "==> 3. Typecheck / build"
# e.g. bunx tsc --noEmit   OR  xcodebuild build-for-testing ...

echo "==> 4. Tests"
# e.g. bun test            OR  xcodebuild test ... (wrapped in lockdir if sharing 1 simulator)
```

- Keep `scripts/check.sh` executable (`chmod +x scripts/check.sh`).
- Ensure it exits non-zero on the first failing stage.
- Keep temporary artifacts outside git-tracked paths.
