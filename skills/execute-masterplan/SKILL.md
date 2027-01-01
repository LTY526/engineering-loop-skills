---
name: execute-masterplan
description: "Execute an approved masterplan pack from start to finish: one GitHub issue and one top-level conversation per task, built through the project's own workflow, independently reviewed, with plan-level problems returned to the main conversation. Use only when the user asks to run or continue executing a pack, not to create or revise one."
---

# execute-masterplan

Run the tasks of an existing planning pack. This conversation is the main conversation: it coordinates, tracks status, and handles changes to the plan. Each task is built in its own conversation.

This skill coordinates. The project's own workflow decides how a task is planned, built, reviewed, passed, and landed. The defaults here fill only the steps that workflow leaves undefined.

```text
$execute-masterplan C:/work/billing-plan
$execute-masterplan C:/work/billing-plan. Build with <model A> and review with <model B>.
$execute-masterplan C:/work/billing-plan. Run T03 and T04 only, and merge when they pass.
```

Claude Code and Antigravity use `/execute-masterplan` with the same requests.

## Precedence

Apply instructions in this order:

1. The user's explicit instructions for this run.
2. The project's required checks and the pack's recorded workflow.
3. This skill's defaults.

A general instruction, such as a round limit, does not waive a required check or approval. Only an explicit waiver from the user does. When a workflow rule and a default here conflict, follow the workflow and report the difference.

## Authorization

Invoking this skill on a pack authorizes, for the tasks in scope: creating or updating their issues, starting their conversations, creating branches and worktrees, committing, pushing task branches, and opening pull requests. The scope is every task in the pack unless the user names fewer. It does not approve open decisions in the pack.

Merge only when the user allows it for this run or the recorded workflow's own rules already permit it. Otherwise stop at a reviewed pull request with passing checks. Always ask before a deployment, a deletion of data, a force-push to a shared branch, a message to someone outside the run, or spending money, unless the user has already approved that specific action.

## Prepare the run

1. Read `masterplan.md`, `decisions.md`, and the task files in `tasks/` (for legacy packs that still use `AGENTS.md`, `README.md`, `HANDOVER.md`, or `execution.md`, read and maintain their existing layout). Note any `docs/design-principles.md`, `docs/project-goals.md`, `docs/static-checks.md`, `scripts/check.sh`, and repo-local verification skills (`.agents/skills/verify-*/SKILL.md`, `.claude/skills/verify-*/SKILL.md`, or `.codex/skills/verify-*/SKILL.md`) in each repository so each task brief carries them. If no pack exists, stop and suggest `masterplan`.
2. Read the instructions of the recorded planning and build workflow before starting any task. If the pack records none, ask once whether to name one or use the defaults here. If the recorded workflow is unavailable, stop and ask. Do not substitute another.
3. Note what the workflow already defines: issue format and statuses, branches, roles, checks, reviewers, passing criteria, round limit, merging, and completion. Do not repeat or replace those steps. List which defaults here fill the gaps.
4. Check the host: how it can start a conversation, whether conversations can message each other, and which models are available. Use the models the user or the pack names. Otherwise use the current model. If a named model is unavailable, say so and ask instead of switching.
5. Reconcile the pack with reality. Check existing issues, conversations, branches, and pull requests so a resumed run reuses them and keeps their review counts.
6. Record the authorization, merge rule, workflow, models, and conversation method in `masterplan.md` (Status & handover). Tell the user the task order, the tasks starting now, and anything holding the others.

## Choose the next tasks

A task can start when its prerequisites and gates are met and none of its open decisions remain. Run tasks side by side only when they do not change the same files, contracts, or shared resources. A task that needs a merged prerequisite waits for the merge. Report that wait instead of building on unmerged work, unless the pack plans for that.

Ask the user to settle an open decision that holds a task. Continue with tasks that do not depend on it.

Before starting a task with cross-repo dependencies, preflight the task repository and its related repositories: inspect branches, revisions, and local changes, fetch remotes, fast-forward safe clean checkouts where current branch state is needed, and respect explicit version pins or unpublished dependency commits. Preserve dirty, diverged, or active checkouts (use an isolated worktree or inspect fetched refs instead of resetting or stashing), recheck affected assumptions at the actual revisions, and record the revisions used in `masterplan.md`.

## Give each task an issue

Each task has one GitHub issue before its build starts. Reuse an existing one. Create it through the recorded workflow when that workflow owns issue creation, including any decision record, spec, or approval it needs first. That planning can run in the task's conversation.

Without such a workflow, create the issue from the task's issue draft in the task's repository. Keep local pack paths, private details, and secrets out of it. Record the issue link in the task file and the pack.

## Start the task conversation

Start a new top-level conversation in the task repository's workspace, isolated in its own worktree unless the workflow manages that itself. Use the first option available:

1. The host's tool for creating conversations.
2. The current harness's own way to start a separate session, if it accepts a prompt and can be resumed later.
3. A copyable starter prompt for the user to open.

Do not replace a task conversation with a subagent unless the user agrees. The task conversation can use subagents for its own building and review.

Fill in [the task brief](references/task-brief.md) and send it as the opening prompt. Record the conversation's link or session ID in `masterplan.md`. Use the same conversation for follow-up and rework. If it cannot be resumed, start a replacement with the same brief, the current state, and the current review count.

## Follow progress

Task conversations report to the main conversation when they finish or meet a plan-level problem. Where the host supports messages between conversations, use them. Otherwise the task writes its status as an issue comment and the main conversation reads it when resumed. Tell the user at the start of the run when monitoring cannot continue between turns.

- **Task-level matter.** Implementation choices, review findings, and local blockers within the agreed plan stay in the task conversation. The user answers questions there. The main conversation shows that the task is waiting and links to it.
- **Plan-level problem.** Anything that could change scope, requirements, shared contracts, dependencies, order, or rollout comes to the main conversation, as does reaching the review limit. The task pauses the affected work.

## Check, build, and review

Use the recorded workflow's rules for these steps. Where it defines reviewers, passing criteria, or a round limit, use them and add no second review. Where it leaves a step undefined, use [the default review rules](references/review-rules.md).

Those defaults check the task before building, require proof that the change works, use one fresh independent reviewer, and allow at most three reviews with two fix rounds between them. Reaching a limit never counts as passing.

## Handle a plan-level problem

1. Read the evidence and check it against the code and the pack. Find which other tasks share the failed assumption, and pause those.
2. Give the user the problem, its effect on the plan, the options, and one recommendation. Do not change scope or requirements without their decision.
3. Record the decision in `decisions.md`, update the affected pack documents, and send the result to each affected task conversation before it resumes.
4. A replanned task keeps its earlier review history. Its count restarts only when the user approves a changed approach. Renaming the task, refiling the issue, or changing the worker does not restart it.

## Finish a task

When a task reports completion, do not rely on prose summaries to verify readiness. Run the deterministic pre-merge gate shipped with this skill (`scripts/pre-merge-gate.sh` beside this `SKILL.md`) before accepting or merging the pull request:

```bash
bash <path-to-skill>/scripts/pre-merge-gate.sh \
  --repo <task-worktree-path> \
  --pr <pr-number> \
  --review-json <pack-dir>/reviews/<task-id>-r<round>.json
```

The gate mechanically blocks on: a review receipt whose `headSha` does not match the pull request's live head on GitHub, a non-passing verdict or exceeded round limit, unwaived gaps, unauthorized edits to linter configs/`scripts/check.sh`/lint suppressions, evidence files accidentally committed to git, missing local visual proof when UI files changed, failing GitHub CI checks, or a failing `./scripts/check.sh`. Return any gate failure to the task conversation—never waive a gate failure without explicit user approval.

When UI files changed, display the local before/after visual proof directly to the user in chat (without uploading or committing media to GitHub) so they can confirm the change at a glance.

Then follow the merge rule for this run. After a merge, confirm it landed and run wrap-up: keep local evidence and reachable commits, stop task-owned processes, safely remove task-owned worktrees (`git worktree remove`) and temp paths without forcing removal over unmerged or unrelated work, and fetch/fast-forward original integration checkouts when safe (record any retained workspace or pending sync). Update `masterplan.md` (status, flowchart, task table, and round log) and affected task files in the same round, then start the tasks this one unblocked.

Only the main conversation edits shared pack documents. This avoids conflicting updates from tasks running side by side.

## Stop and report

Stop when every task in scope is complete, or when all remaining work waits on the user, a merge, or something outside the run. Before reporting the whole plan complete, check the masterplan's completion conditions across the combined result. Passing tasks alone do not prove they work together.

Report what landed, what is ready to merge, what is waiting and on whom, what remains unproven, any targeted `PG-*` / `SG-*` goals ready for a post-run check-in via `project-goals`, any repeated review or replan friction worth harvesting into `design-principles` or `docs/decision-evals.md`, any repeated mechanical review blockers or escaped bugs worth turning into deterministic rules via `static-checks`, and a copyable request to resume the run. Link each issue, pull request, and conversation.
