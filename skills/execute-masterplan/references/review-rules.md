# Default review rules

Use these rules only for steps the recorded workflow leaves undefined.

## Before building

Have a fresh reader who did not write the task check it against the current code:

- Are the facts it relies on still true at the base revision?
- Can each acceptance criterion be tested, or is a named person assigned to judge it?
- Can the steps be built as written?

Settle an unclear detail when the criteria allow only one reading, and record that reading. Return a false assumption or an untestable criterion to the main conversation before writing code. This check does not count as a review round.

## Proof from the builder

- Run the repository's deterministic check command (`scripts/check.sh` or equivalent static checks, strict linter, build, and tests) **before** requesting independent review so reviewer attention is never spent on mechanical errors.
- Do not modify linter configs, `scripts/check.sh`, `scripts/check-invariants.*`, or add lint/type suppression comments to make a check pass unless the task contract or user explicitly authorizes guardrail changes.
- For a behavior change, run the same check on the base and on the finished change. It must fail on the base because the behavior is missing, not because the test cannot load, and pass on the change.
- Exercise the change in the real application or tool where one is available. If the repository has a repo-local verification skill (such as `.agents/skills/verify-*/SKILL.md`), use it to launch the real app, verify the user journey and persistence, save proof artifacts, and run its cleanup step.
- For UI changes, capture **before and after** screenshots (or a short recording for motion/interaction changes) in the local evidence directory (`<pack-dir>/evidence/<task-id>/` or a gitignored `.audit/` / `.evidence/` folder). Keep visual proof strictly local—**never commit images, videos, or `.audit/`/`evidence/` files to git**—so the coordinator can show them directly to the user without consuming GitHub repository or Actions quota.
- Run the tests for the changed code and what depends on it. Leave the full suite to CI when CI runs it.
- Keep new tests lean and behavioral: prefer real-app or leaf-replay tests over mocked unit tests, delete or replace obsolete tests rather than endlessly appending, and summarize each new test in 1 plain-English line naming the real failure it catches.
- Fix causes, not symptoms. Justify any changed test expectation against the original requirement.
- Name anything that could not be run as a gap. A gap is never a pass.

## The reviewer

Use one independent reviewer per round: a fresh session or subagent that did not build the change. The same model is fine. Use a different one when the user or the pack names it.

Give the reviewer the task's goal and acceptance criteria, any cited `docs/design-principles.md` and `docs/project-goals.md` (along with explicit overrides from `decisions.md`), any repo-local `verify-*/SKILL.md` path, the original base, the exact revision to judge, the diff, how to run the checks, and where the local evidence is. On a later round, add the last reviewed revision and the earlier blockers. Leave out the builder's reasoning and conclusions.

If no independent reviewer can be started, report the review as missing. The builder's own check does not replace it.

The reviewer:

1. Checks every acceptance criterion against the original requirement, not a version changed to fit the build.
2. Reruns the important evidence instead of trusting the report.
3. Breaks the main behavior on purpose in a disposable copy and confirms a test fails.
4. Tries an input or failure case the builder did not supply, and checks side effects and what must stay unchanged.
5. Looks for hardcoded answers, weakened or skipped tests, swallowed errors, mocks that bypass the behavior, low-signal test bloat (tautology/mock-echo tests, tests asserting static strings or enum labels, or internal mocking where a real app/leaf-replay boundary exists), and unauthorized edits to linter configs, `scripts/check.sh`, or newly added lint/type suppression comments. If a PR adds more than 200 lines of tests and more than 4× the production diff, check that every test catches a distinct real failure that would pass if the fix were reverted; otherwise block until trimmed.
6. Checks callers and nearby behavior, and confirms local before/after visual proof actually demonstrates the change whenever UI files changed. On a later round, compares the fix with the last reviewed revision.

For changes to data, access, money, migrations, or concurrency, the same reviewer also tests a realistic failure path, such as a partial write, a retry, or a denied user.

## What blocks

Block on:

- An unmet requirement or a failed required check.
- A clear violation of a cited design principle (`DP-*`) or subsystem non-regression bar (`SG-*`), unless the pack's `decisions.md` records an explicit user override.
- Low-signal test bloat: tautology/mock-echo tests, tests that still pass when the fix is reverted, or internal mocking that bypasses an available real-app or leaf-replay boundary.
- A regression with real consequences, compared with the base.
- A credible risk to data, access, or money, even when it is rare.
- Instructions made wrong by the change that could cause actual harm.

A claimed defect needs a reproduction or a failing check to block. A credible serious risk that cannot safely be reproduced can block on a concrete code path showing how it is reached. Label anything less certain as a hypothesis, and investigate it when the possible harm is serious.

Style, preferences, optional hardening, and minor defects are notes. They never block, and never justify another round by themselves. Group findings that share a cause. Reopen a settled finding only on new evidence.

## Verdict

The verdict is `PASS`, `PASS with notes`, or `FAIL`. It names the exact revision reviewed, the checks run with their results, each blocker with its evidence, and any gaps.

End every verdict with a machine-readable JSON receipt (saved to `<pack-dir>/reviews/<task-id>-r<round>.json` and/or embedded as a fenced `json` block in the PR/issue verdict) so `scripts/pre-merge-gate.sh` can verify the verdict mechanically without LLM discretion:

```json
{
  "task": "T01",
  "round": 1,
  "verdict": "PASS",
  "headSha": "<full-40-char-commit-sha>",
  "checksVerified": ["scripts/check.sh"],
  "evidenceFiles": [
    "/abs/path/to/pack/evidence/T01/before.png",
    "/abs/path/to/pack/evidence/T01/after.png"
  ],
  "gaps": []
}
```

Use full local absolute paths for `evidenceFiles` (empty array `[]` when no local media/proof files apply) and never commit those files to git.

Nobody turns a `FAIL` into a pass for the same revision. If the builder shows that a blocker is mistaken, the reviewer reconsiders it on the evidence and issues the corrected verdict. Any later change to the reviewed diff needs a new verdict. A clean merge of the base branch that leaves the task's diff unchanged does not, but required checks must pass on the new head.

## Rounds

Allow at most three reviews with two fix rounds between them:

`review 1 → fix → review 2 → fix → review 3 → stop`

- Send all confirmed blockers together as one fix round.
- A CI failure caused by the change after a passing review uses the next fix round and needs a new review.
- An interrupted review, an environment failure, or a corrected mistaken verdict does not use a round.
- After review 2, fixes address blockers only and add no new scope.
- Record each verdict and its round number on the issue or pull request. The count continues across resumed conversations, new workers, and refiled issues.

If review 3 fails, stop. Treat it as a fundamental problem with the task or plan, keep the branch, and report the remaining blockers, the attempted fixes, and a recommendation to the main conversation.
