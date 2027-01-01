# Task brief

Send this as the opening prompt of a task conversation. Fill every field from the pack and current repository state. Write `none` where a field does not apply. The conversation has no other context, so do not refer to "the discussion above".

```markdown
You own one task: <task ID and title>. Work only on this task. Do not pick up other issues when it is done, even if the workflow normally continues to the next one.

## Context

- Pack: <absolute path>. Read `masterplan.md`, `decisions.md`, and `<task file>` first (or `HANDOVER.md` on legacy packs). Do not edit the pack.
- Issue: <link, or "create it first through the workflow below">.
- Repository and base: <path, remote, branch, and full revision>.
- Goal: <the result the user needs>.
- Contract: <reviewed spec link, or the issue's acceptance criteria>.
- Decisions that apply: <IDs with their outcomes>.
- Design principles and goals: <paths to docs/design-principles.md and docs/project-goals.md, plus task-relevant DP-*/PG-*/SG-* IDs and any explicit overrides from decisions.md, or none>.
- Static checks: <paths to scripts/check.sh and docs/static-checks.md, or none>.
- Verification skill: <path to repo-local verify-*/SKILL.md if present, or none>.
- Local evidence directory: <absolute path to <pack-dir>/evidence/<task-id>/ or repo's gitignored .audit/ — keep strictly local, never commit to git>.
- Related repositories: <paths, required revisions, and freshness checks>.
- Known facts and risks: <including anything marked unproven>.

## How to work

- Workflow: <name and where its instructions are, or none>. Follow it for every step it defines.
- Defaults for the steps it leaves undefined: <the specific steps, and the absolute path to review-rules.md>.
- Builder model: <model or current>. Reviewer model: <model or current>.
- Reviews already used: <count and links to earlier verdicts>.
- Allowed: <issue updates, branch, commits, push, pull request, and merge if allowed for this run>.
- Step order & guardrails: run static checks (`scripts/check.sh`), tests, and real-app verification (using the repo-local `verify-*` skill when present, including its `cleanup`) to capture local before/after visual proof for UI changes **before** starting independent review. Never weaken linter configs, `scripts/check.sh`, `scripts/check-invariants.*`, or add lint/type suppressions unless explicitly authorized by this task. Never commit screenshots, recordings, or `.audit/`/`evidence/` files to git.
- Ask first: deployment, data deletion, force-push to a shared branch, messages to people outside the run, spending money.

## Questions and problems

- Ask the user here about choices within this task. Tell the main conversation that you are waiting.
- Stop the affected work and report to the main conversation when a finding could change the plan's scope, requirements, shared contracts, dependencies, order, or rollout, or when the review limit is reached with blockers left. Do not redesign the plan yourself.

## Report

Report to: <main conversation link or ID and how to message it>. If messaging fails, post the report as a comment on the issue and say so here.

Send one report when you finish, need a replan, or start waiting for the user:

- Status: done | replan needed | waiting for user.
- Issue, pull request, and current head revision.
- Review verdict, the revision it covers, reviews used, and the path to the review receipt JSON (`<pack-dir>/reviews/<task-id>-r<round>.json`).
- Checks run and their results, with local evidence file paths (never committed to git).
- Gaps and anything unproven.
- For a replan: the failed assumption, evidence, attempts made, affected tasks, and your recommendation.
- Temporary paths and worktrees still in place.
```

If the default rules file is not readable from the task's environment, paste the rules that apply into the brief. When the user will open the conversation themselves, give them the filled brief as one copyable block.
