---
name: static-checks
description: "Bootstrap, harvest, or audit stack-agnostic static checks, strict error-only linters, and custom logic invariants for a repository. Maintains scripts/check.sh and docs/static-checks.md so recurring bugs and review findings become deterministic build gates instead of prose. Use when setting up static checks from scratch, turning a review blocker or bug into a rule, or pruning noisy rules and lint suppressions."
---

# static-checks

Turn recurring bugs, safety red lines, and repeated code-review blockers into deterministic checks that fail the build automatically in seconds.

Agent instructions fade and AI reviewers can miss things; static checks run identically on every change at zero token cost. Keep judgment tradeoffs in [`design-principles`](../design-principles/SKILL.md) (`docs/design-principles.md`) and move every mechanical red line here.

## Core principles

- **Allow or block—zero warnings.** Both humans and AI agents ignore warnings when a build still passes. Every active rule must fail the build (`error`) or be removed.
- **Plain-English ownership.** The user does not need to read linter configs or code to approve rules. Present every proposed rule in one plain sentence with one short **bad example**, one short **good example**, and its false-positive risk.
- **Self-tested custom rules.** Every custom check in `scripts/check-invariants.*` must include a negative sample (proving it fails on bad code) and a positive sample (proving it passes on valid code) so a broken regex or script never silently passes everything.
- **Grow reactively, stay lean.** Start with standard strict defaults plus 3–5 concrete red lines, then add rules only after real bugs or repeated review mistakes. Delete noisy rules aggressively.

## Canonical files and scope

Inside a target repository:

- **Single check entrypoint:** `scripts/check.sh` — runs static checks first (fastest), then build/typecheck, then tests. Exits `0` only when every check passes.
- **Standard linter config:** the stack's native error-only config (e.g., `biome.json`, `.swiftlint.yml`, `ruff.toml`, `.golangci.yml`). See [stack defaults](references/stack-defaults.md).
- **Custom logic invariants:** `scripts/check-invariants.<ext>` (`.mjs`, `.py`, or `.sh`) plus its `--self-test` suite for repo-specific safety and architecture rules that standard linters cannot express.
- **Human-readable ledger:** `docs/static-checks.md` — concise table and entries (`SC-01`, `SC-02`, …) describing every active custom rule in plain English so the owner can review all rules in 30 seconds. See [the rule format reference](references/rule-format.md).

If a repository depends on a shared design system or parent checker (for example, a token drift checker in a sibling design repo), call that checker from `scripts/check.sh` rather than duplicating its logic.

### Optional MemPalace companion

Git-tracked scripts, configs, and `docs/static-checks.md` are always the canonical source of truth so isolated worktrees and subagents run the exact same checks without external tools. When MemPalace is available, you may mine past bug fixes or review corrections as *harvest candidates*, and mirror a brief pointer index after user-approved updates. If MemPalace and the repository disagree, the repository always wins.

## Modes

Follow the mode the user asks for. If they give a broad request, inspect the repository first (existing linters, `scripts/check.sh`, `docs/static-checks.md`, `docs/design-principles.md`) and recommend the right mode.

```text
$static-checks Bootstrap strict static checks for this repo.
$static-checks Harvest mechanical rules from our last masterplan and recent PR reviews.
$static-checks Turn this bug into a static check: auth tokens were written to UserDefaults instead of Keychain.
$static-checks Audit our rules for noisy false positives or lint suppressions.
```

Claude Code and Antigravity use `/static-checks` with the same requests.

### 1. Bootstrap (starting from zero)

Read [stack defaults](references/stack-defaults.md) and [rule format](references/rule-format.md) first.

1. **Inspect the repository:** detect all languages/stacks, existing build/test scripts, CI workflows, `docs/design-principles.md` (and any `Parent:` file), `docs/project-goals.md`, and any shared sibling checkers (such as design-token drift scripts).
2. **Draft a lean Day-1 proposal:**
   - **Standard strict defaults:** strict compiler/typecheck flags (warnings as errors where practical) + the stack's standard linter configured **error-only** (safety & correctness rules first; skip stylistic bikeshedding).
   - **3–5 mechanical red lines (including test hygiene):** translate only concrete, objective red lines already present in `docs/design-principles.md`, obvious data/security invariants, and 1–2 **test-hygiene rules** from [stack defaults](references/stack-defaults.md) (such as blocking `.skip`/`.only` tests or banning heavy internal mocking APIs outside a leaf-replay helper) into `SC-*` candidates. Never invent filler rules.
   - **Check execution & CI plan:** propose how `scripts/check.sh` orders checks (static checks → build → tests), note any shared-resource locking needed (such as a lockfile around a single iOS Simulator), and keep CI quota-aware (run fast static checks on cheap Linux CI or locally; avoid expensive macOS/simulator CI on private repos unless requested).
3. **Present in plain English and wait for approval:** show each standard preset and each proposed `SC-*` rule with:
   - One-sentence plain-English rule,
   - Linked `DP-*` / `SG-*` ID (if any),
   - One short **Bad example** (blocked) and one short **Good example** (allowed),
   - False-positive risk (`low` / `medium`) and how it avoids false positives.
4. **Implement approved checks:**
   - Add the error-only linter config and custom `scripts/check-invariants.<ext>` with `--self-test`.
   - Run `--self-test` and confirm every custom rule fails on its bad fixture and passes on its good fixture.
   - Run the checks against the repository. If existing code has violations, fix safe mechanical violations cleanly (or pause and ask if a large legacy cleanup needs its own task/scope).
   - Wire everything into `scripts/check.sh` (static checks first, fail-fast) and create `docs/static-checks.md`.
   - Verify `./scripts/check.sh` exits `0` cleanly on the repository before finishing.

### 2. Harvest (turn bugs or review blockers into rules)

Use this after a masterplan run, a PR review, or an escaped production bug.

1. Read `docs/static-checks.md`, existing linter configs, and `scripts/check-invariants.*` so you do not propose duplicates.
2. Inspect the supplied sources: recent PR review findings, `decisions.md`, bug reports, git log, or MemPalace entries.
3. **Filter strictly:**
   - Skip judgment tradeoffs, product taste, and one-off requirements—route recurring tradeoffs to `design-principles` instead.
   - Keep only repeatable patterns that a deterministic check (compiler flag, standard linter rule, or small invariant script) can catch reliably with low false-positive risk.
4. Present each candidate in plain English:
   - Proposed `SC-*` ID (or standard linter rule name),
   - Plain-English rule and where it came from (bug, PR, or review blocker),
   - One short **Bad example** and one short **Good example**,
   - False-positive risk and enforcement mechanism (standard linter vs. `check-invariants`).
5. Wait for the user to approve, narrow, or drop each candidate before editing files.
6. For each approved rule: implement it, add negative + positive self-tests, verify `--self-test` and `./scripts/check.sh` pass, and update `docs/static-checks.md`.

### 3. Audit and prune

Use this periodically or whenever agents complain about friction from existing checks.

1. Verify `scripts/check.sh` runs static checks before slower builds/tests and exits non-zero on failure.
2. Verify standard linter configs have **zero warning-level rules** (everything active is `error`).
3. Run `scripts/check-invariants.* --self-test` to confirm every custom rule still catches its negative sample.
4. Scan the codebase for lint-suppression comments (e.g., `eslint-disable`, `biome-ignore`, `swiftlint:disable`, `@ts-ignore`, `# noqa`, `# type: ignore`, `#[allow(`) and list each occurrence with file, line, and whether an explicit justification exists.
5. Inspect recent PRs or git history for rules that caused repeated false positives or workarounds.
6. Report findings and propose concrete edits: narrow a rule, retire a noisy rule (`Status: retired` in `docs/static-checks.md`), or remove an unjustified suppression. Wait for user approval before editing.

## Rules

- Never weaken or disable an existing rule, linter config, or `scripts/check.sh` during unrelated feature work to make a build pass. Guardrail changes require explicit user approval.
- Keep `docs/static-checks.md` concise and readable without code knowledge. Never reuse a retired `SC-*` ID; mark replaced or removed rules `retired` or `superseded by SC-XX` with the date and reason.
- Prefer AST/token-aware checks or comment/string stripping over raw line-by-line regexes whenever a regex would match comments, string literals, or test fixtures.
- Exclude generated build outputs and vendored dependencies (`node_modules`, `.build`, `DerivedData`, `dist`, `.venv`, `target`) consistently across all checks.
