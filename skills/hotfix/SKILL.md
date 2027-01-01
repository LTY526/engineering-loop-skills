---
name: hotfix
description: "Run a single-change bug fix or small targeted change directly in the current conversation—no masterplan pack or GitHub issue required—while keeping the full quality loop: reproduce, scripts/check.sh, local UI proof, independent review with structured JSON receipt, pre-merge-gate.sh, opening a PR for review (or auto-merging when requested), and a static-checks harvest check."
---

# hotfix

Ship a single, tightly scoped fix or small change without the ceremony of a `masterplan` pack or GitHub issue, **without** dropping code-quality guardrails.

This skill reuses the exact same review standard ([`review-rules.md`](../execute-masterplan/references/review-rules.md)) and deterministic gate ([`pre-merge-gate.sh`](../execute-masterplan/scripts/pre-merge-gate.sh)) as `execute-masterplan`, collapsed into one fast single-chat loop.

```text
$hotfix Fix the crash when closing the empty filter sheet.
$hotfix Fix token refresh retry loop on 401; review with <model B>.
$hotfix Fix header alignment on iOS and auto-merge when the gate passes.
```

Claude Code and Antigravity use `/hotfix` with the same requests.

## When to escalate instead of hotfixing

Stop and suggest [`masterplan`](../masterplan/SKILL.md) (or [`empirical-research`](../empirical-research/SKILL.md)) if investigation reveals any of the following:

- The change splits into multiple dependent tasks or coordinated cross-repo changes.
- The fix requires breaking or revising a `DP-*` design principle or `NG-*` non-goal.
- The root cause is unclear and needs broader design tradeoffs before touching code.

## Precedence and authorization

Apply instructions in this order:

1. The user's explicit instructions for this fix.
2. The repository's required checks (`scripts/check.sh`, `docs/static-checks.md`, `docs/design-principles.md`, `docs/project-goals.md`).
3. This skill and [`review-rules.md`](../execute-masterplan/references/review-rules.md).

Invoking `hotfix` authorizes: creating a fix branch or worktree, editing code for the fix, running checks and local verification, running independent review, committing on the fix branch, pushing the fix branch, and opening a pull request against the base branch once review and the local pre-merge gate pass (when the repository has a remote and a PR tool or `gh` is available; skip pushing/PR if the user asks to stay local-only or there is no remote). Merge to the base branch **only** when the user explicitly requests auto-merge/merging (or when already authorized by the repo's workflow) and after the PR gate and required CI checks pass. Always ask before deploying, deleting data, force-pushing a shared branch, or spending money.

## Workflow

### 1. Inspect context and isolate the branch

1. Check the repository's current branch, working tree, and recent commits. Read `docs/design-principles.md`, `docs/project-goals.md`, `docs/static-checks.md`, `scripts/check.sh`, and any repo-local verification skill (`.agents/skills/verify-*/SKILL.md`, `.claude/skills/verify-*/SKILL.md`, or `.codex/skills/verify-*/SKILL.md`) if present (including any `Parent:` doc).
2. Work on a dedicated `hotfix/<slug>` branch (or isolated worktree if the main checkout is dirty or active) branched from the target base (typically `main`). Never commit directly to `main` before review and the gate pass.
3. Choose a strictly local, untracked directory for visual proof and review receipts—either a gitignored `.audit/` or `.evidence/hotfix-<slug>/` folder, or `${TMPDIR:-/tmp}/hotfix-<slug>/`. **Never commit evidence, `.audit/`, or receipt files to git.**

### 2. Reproduce first and fix the root cause

1. For a bug or behavior change, reproduce the failure on the base revision first (a failing test or observable command/app check that fails because the bug exists, not because the harness failed to load). When a repo-local `verify-*` skill exists and the change is user-visible, use it to reproduce the bug and capture **before** visual/state proof on base (then run its cleanup).
2. Implement the minimal root-cause fix. Keep scope tight—do not refactor unrelated code.
3. Do not weaken linter configs, `scripts/check.sh`, `scripts/check-invariants.*`, or add lint/type suppression comments to make checks pass unless the user explicitly approves it.

### 3. Run static checks, tests, and local proof BEFORE review

1. Run `./scripts/check.sh` (or the repository's static checks, strict linter, build, and tests). Fix every failure before calling the reviewer so review tokens are never spent on mechanical errors.
2. Confirm the reproduction check from Step 2 now passes. When a repo-local `verify-*` skill exists, use it to drive the changed user journey on the real app, verify behavior/persistence, save **after** proof artifacts into your gitignored `.audit/` or local evidence directory, and run its cleanup.
3. If UI files changed (and no `verify-*` skill already captured them), capture **before and after** screenshots (or a short recording for motion/interaction bugs) in your local untracked evidence directory.
4. Commit the clean fix on the hotfix branch so the reviewer judges a real, immutable commit SHA (`HEAD`).

### 4. Run independent review

1. Launch **one fresh non-fork reviewer subagent** with no inherited conversation (use a different model if the user named one). If no isolated reviewer is available, report the missing review instead of self-approving.
2. Follow [`../execute-masterplan/references/review-rules.md`](../execute-masterplan/references/review-rules.md): pass the goal/reproduction, cited `DP-*`/`PG-*`/`SG-*` docs, any repo-local `verify-*/SKILL.md` path, base ref, exact commit SHA, diff, how to run checks, and local evidence paths—leave out the builder's conclusions.
3. Have the reviewer write its verdict and structured JSON receipt to `<local-evidence-dir>/review-r<round>.json`:
   ```json
   {
     "task": "hotfix-<slug>",
     "round": 1,
     "verdict": "PASS",
     "headSha": "<full-40-char-commit-sha>",
     "checksVerified": ["scripts/check.sh"],
     "evidenceFiles": [
       "/abs/path/to/before.png",
       "/abs/path/to/after.png"
     ],
     "gaps": []
   }
   ```
4. Respect the 3-round cap (`review 1 → fix → review 2 → fix → review 3 → stop`). If blockers remain after review 3, stop, keep the branch, and report to the user.

### 5. Run the deterministic pre-merge gate and open the PR

Before pushing, opening the PR, or merging, run [`../execute-masterplan/scripts/pre-merge-gate.sh`](../execute-masterplan/scripts/pre-merge-gate.sh):

```bash
# 1. Gate the local hotfix branch before pushing / opening the PR:
bash <path-to-skills>/execute-masterplan/scripts/pre-merge-gate.sh \
  --repo <repo-or-worktree-path> \
  --base-ref <base-branch> \
  --review-json <local-evidence-dir>/review-r<round>.json

# 2. Gate the open GitHub PR (required before auto-merging):
bash <path-to-skills>/execute-masterplan/scripts/pre-merge-gate.sh \
  --repo <repo-or-worktree-path> \
  --pr <pr-number> \
  --review-json <local-evidence-dir>/review-r<round>.json
```

If the gate exits non-zero, fix the cause and re-run review/gate—never waive a gate failure without explicit user approval.

Once the local gate passes (and unless the user explicitly asked for local-only or the repo has no remote), push `hotfix/<slug>` and automatically open a PR targeting `<base-branch>` with:
- Root cause and minimal fix summary,
- Before/after reproduction evidence and verification check results,
- The independent reviewer's verdict and machine-readable JSON receipt (never commit local media or receipt files to git).

### 6. Show proof, auto-merge (only if requested), and close the loop

1. If UI files changed, display the local before/after screenshots or recording directly in chat (never upload/commit media to git).
2. If the user explicitly asked to merge / auto-merge (or the repo's workflow authorizes it), wait for required PR CI checks to complete, run `pre-merge-gate.sh --repo <path> --pr <pr-number> --review-json <local-evidence-dir>/review-r<round>.json`, and merge only when the gate exits `0`. Otherwise, leave the verified PR open for the user's review.
3. End with a concise report:
   - Branch, commit SHA, and PR link (plus merge status if auto-merged),
   - Root cause and minimal fix summary,
   - Checks run, review verdict/round, and `pre-merge-gate.sh` result,
   - One-line close-the-loop prompt: whether this bug is worth turning into a permanent rule via [`static-checks`](../static-checks/SKILL.md) Harvest (or a `DP-*` candidate via `design-principles`).
