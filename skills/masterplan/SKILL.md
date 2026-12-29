---
name: masterplan
description: "Discuss, create, or resume a local planning pack from a goal, prior conversation, or research. Record the situation, affected code, task drafts, implementation guidance, execution order, and a maintained handover. Use for work spanning several tasks or repositories. Supports context gathering before file generation. Produces drafts for planning, without implementing or filing issues."
---

# masterplan

Turn an investigation or idea into a planning directory that another conversation can continue without the original chat. Use this repository's task format. No particular project workflow or pstack installation is required.

## Discuss, generate, or resume

Use the conversation's existing context. The user can discuss the problem, request research, and clarify findings before invoking this skill. Do not require them to restate information already available.

Follow the requested stage:

- **Discuss first.** When the user asks to investigate or discuss before generating files, gather context, inspect relevant code, answer questions, and surface decisions. Wait for their request to generate the pack. Do not create the planning directory or pack files during this stage.
- **Generate.** When the user requests the files, use the accumulated discussion and supplied research to build the pack. An explicit request to create a pack already authorizes this stage. No separate confirmation is needed.
- **Resume.** Read the existing pack and continue the next authorized step, which may be discussion, document revision, or later work covered by the user's instructions.

Examples in Codex after an existing discussion:

```text
$masterplan Turn our discussion and findings into a planning pack in C:/work/billing-plan.
Preserve unresolved questions as open decisions.
```

To start with context gathering:

```text
$masterplan Help me plan the billing migration. First investigate and discuss it with me.
Wait until I ask before generating the planning files.
```

Later in that conversation, the user can say `Generate the planning pack from what we have established.`

To use prior work or resume a pack:

```text
$masterplan Move stock reservation into consignment creation. Use the findings in thread <thread-id>.
$masterplan Plan the billing migration in C:/work/billing-plan, following C:/work/example-plan for structure.
$masterplan resume C:/work/billing-plan
```

Claude Code uses `/masterplan` with the same request. These are natural-language requests, not a CLI argument grammar.

Use the output directory the user names. Otherwise choose a descriptive `<slug>-plan` directory beside the source repository and report the path. Inspect an existing destination before writing. Resume a matching pack and leave unrelated files alone.

On resume, read its `AGENTS.md`, `README.md`, and `HANDOVER.md` first. Check the recorded next action against current instructions and authorization. Refresh the code evidence needed for that action. Preserve task IDs, decisions, original reports, and completed evidence.

## Choose the handoff workflow

Each pack hands its tasks to the formal planning and build workflow the user wants for that pack. Common choices are a project-specific workflow the user names, `execute-masterplan` with its default review rules, or none, keeping the tasks as local drafts.

Use the workflow the user names in the request. If the request names none, ask once before generating the pack, because the choice shapes the handoff steps and the task drafts' issue fields. Do not infer it from the repository. Record the choice and its source in the pack's `README.md`, `AGENTS.md`, `execution.md`, and `HANDOVER.md`.

On resume, use the recorded workflow without asking again. When the user asks to switch, record the new choice and run the consistency pass in the same round, updating `execution.md` and the task drafts. Never swap in a different workflow without the user's instruction.

## Recover the request and evidence

1. Read the goal, constraints, prior findings, and any reference pack supplied by the user. When given a thread ID, use the host's thread-reading tool and locate its latest user request plus the relevant findings. Follow pagination when needed. If the tool or thread is unavailable, say what is missing and continue from accessible material without inventing its contents.
2. Answer the user's concrete questions in plain language. For a proposed ownership move or integration, trace the existing callers, payloads, handlers, and recovery paths. Determine whether the current contract carries the required information before proposing new fields.
3. Inspect the affected repositories and record paths, branches, revisions, and relevant uncommitted work. Check each affected repository (and any `Parent:` pointer) for `docs/design-principles.md` and `docs/project-goals.md`, and record their paths and revisions (or note that they are absent). Surface any `DP-*` tensions, unmapped scope, or `NG-*` non-goal collisions during discussion rather than burying them in the draft. Ground claims in file paths and symbols at those revisions. Read source without changing branches, syncing, or editing application repositories just to prepare the pack.
4. Keep verified facts, proposed changes, user decisions, and unresolved questions distinct. Mark unavailable runtime or release facts as unverified. A reference pack supplies structure, not inherited decisions, approvals, owners, model choices, or rollout assumptions.

Reuse existing research, including any supplied `empirical-research` brief. Preserve available original report files verbatim and record their provenance. Do not re-run factual checks already proven at the same revision unless code changed. Label a transcript extract or reconstructed summary accurately. Put corrections and the current synthesis beside the originals. Run new research agents only when requested, using the requested models and settings if available. Report unavailable choices rather than silently substituting.

Ask only for missing facts or preferences that materially change the plan and cannot be established from accessible evidence. Continue independent research while those answers are pending. If file generation is authorized, draft the unaffected parts and leave affected tasks explicitly unresolved instead of inventing behavior.

## Build the pack

Read [the pack format](references/pack-format.md) when creating or substantially revising the documents. It defines the deliverables and this skill's task-draft format.

Write a masterplan with the problem, desired behavior, scope, requirements, risks, and dependency order. Always include an inline Mermaid flowchart of the task execution sequence in `masterplan.md`, as the pack format describes. A pack without it is incomplete. Give each requirement a stable ID and link it to the relevant `PG-*` / `SG-*` goal when `docs/project-goals.md` exists (or note it explicitly as unmapped). Explain the proposed implementation briefly, file by file, so the user can assess what changes before approving work.

Split work into independently checkable tasks. Each task names its repository, dependencies, expected files, acceptance criteria, verification, and rough implementation units. Each unit ends in an observable result. Include failure handling, compatibility, rollout, and removal of transitional code when the proposed change needs them. Do not add unrelated cleanup or mandatory performance work.

The pack is a local draft. File creation does not approve its recommendations or make its tasks Ready. Record any existing authorization with its source. Preparing the pack alone authorizes no application changes, GitHub mutations, commits, or deployment. Continue later actions only when the user's actual instructions cover them.

## Run each task in its own conversation

Use the main conversation to coordinate the pack and make decisions about the masterplan. When the user authorizes work on a task, start a new top-level conversation for that task in the task repository's workspace using the host's thread tools. Pass it the pack path, task ID, relevant decisions and spec, exact scope of authorization, repository and base revision, and the main conversation link. Recover existing task links on resume and reuse the same task conversation for follow-up, review, and rework. If the host cannot create a conversation, give the user a copyable starter for a new conversation and register its link when available.

The main conversation monitors each active task using the host's thread wait, read, or notification tools. Follow new activity through the task's outcome and record the last observed state. If the task is waiting for task-specific user input, point the user to the task conversation and keep its status pending. Where supported, have the task send updates on plan impact, resumption after a wait, and completion so the main conversation can act between turns. If the host cannot receive updates while idle, record the latest status and link and say that monitoring resumes when the main conversation is reopened.

- **Plan impact.** If a finding could change the masterplan's scope, requirements, shared contracts, dependencies, sequencing, or rollout, raise it in the main conversation with the task link, evidence, affected tasks, and the decision needed. The task pauses the affected work and can continue independent authorized work. Record the resolution in the pack and relay it to the task conversation before it resumes the affected work.
- **Task feedback.** Handle implementation choices, review feedback, and local blockers within the agreed plan in the task conversation. Ask the user for task-specific decisions there. The main conversation links to the task and tracks its status so the user can respond in context.

The task conversation reports progress, findings, verification evidence, and wrap-up results after significant rounds. The main conversation records status and links in `HANDOVER.md` and updates affected shared pack documents. Carry these roles, monitoring, and escalation rules into `AGENTS.md` and `execution.md` when creating the pack or preparing an existing pack for task execution.

## Check related repositories before implementation

For a task spanning repositories, record which repositories its implementation or verification depends on, directly or indirectly, and why. Include producers, consumers, shared contracts, and integration dependencies where relevant. Name the applicable branches or pinned revisions and any required synchronization in the task and `execution.md`. Carry this preflight rule into the pack's `AGENTS.md` for later execution sessions.

Before implementing an authorized task in repository Y, check the freshness of Y and the related repositories needed for that task. Inspect their branches, revisions, and local changes, then fetch the relevant remotes. Where the task needs current branch state, sync safe, clean checkouts to the latest applicable branch using a fast-forward update. Respect explicit version pins and required unpublished dependency commits; do not assume every repository should use its default branch. Preparing the pack alone still does not authorize repository synchronization.

Preserve uncommitted work and active branches. If a checkout is dirty, diverged, or in use by another task, inspect fetched revisions or use an isolated checkout instead of resetting, stashing, or rebasing someone else's work. If the required state cannot be established safely, record the affected dependency as unresolved and continue only work that does not rely on it. Do not treat a failed fetch or an old local checkout as proof of freshness.

Recheck the relevant contracts, callers, and task assumptions against the resulting revisions before dependent edits or verification. Recheck freshness when later work reveals another dependency or relevant upstream changes. Report synchronization results, actual revisions used, and any resulting plan changes to the main conversation for `HANDOVER.md` and the affected pack documents.

## Clean up after task implementation

Track temporary directories and worktrees as they are created for a task, including their absolute paths, owning repository or tool, branches, and the original checkout to return to. Include this wrap-up rule in the pack's `AGENTS.md`, `execution.md`, and task implementation plans so later execution sessions follow it.

At the end of task implementation, retain required evidence in the pack or another durable location and confirm implementation commits remain reachable through a retained branch or remote ref. Stop task-owned processes using temporary paths, return outside those paths, and remove task-created worktrees through `git worktree remove` or the owning tool's cleanup mechanism. Remove other task-created temporary directories only after verifying their resolved paths and ownership. Preserve the planning pack, original checkouts, unrelated directories, local changes, and branches containing unmerged work. Do not force removal; record any retained workspace and the reason when cleanup is unsafe or another task still needs it.

Fetch the latest remote state for every repository worked on, then pull with fast-forward-only behavior into its original checkout's intended integration branch when safe. Respect explicit pins and preserve dirty, diverged, or active checkouts as in the preflight rule. Do not merge a task or change branches in an active checkout just to finish cleanup. If the task still awaits review or merge, record that state separately from the integration branch's freshness. Report removed and retained paths, final branches and revisions, and any pending sync to the main conversation for `HANDOVER.md` and the affected pack documents. Preparing the pack alone does not run this wrap-up.

## Keep the pack synchronized

Update `HANDOVER.md` after every significant research, planning, implementation, or verification round performed under the pack's instructions. Record what changed, decision sources, actual checks, blockers, repository state when relevant, and the next authorized action.

Every event that updates `HANDOVER.md` also triggers a consistency pass over the rest of the pack in the same round, before handing back. Always review `masterplan.md` against the new findings, decisions, progress, and remaining work. Review `README.md`, `implementation-guide.md`, `decisions.md`, `execution.md`, and affected task drafts for consequences, and update the affected content. Do not defer synchronization until the pack is complete or a later session resumes it. Leave unaffected documents unchanged.

Keep current summaries accurate while preserving decision history, original research, and completed evidence. Record the documents synchronized in the handover log, or state that the consistency pass found no other updates necessary. Include this handover-and-synchronization rule in the pack's `AGENTS.md` so later sessions follow it even without loading this skill.

## Harden the draft before review

After generating or substantially revising the pack, and before handing it to the user for review, run these checks. Skip a check that does not apply and say why. Skip all of them only when the user asks.

- **Prove the safety fact.** For each task that crosses a service, repository, or contract boundary, look past the expected files for what the change could break: payload and wire formats, database columns, feature flags, and consumers in other repositories. Find the one or two facts the task's safety depends on and prove each by running real code, such as a script or existing test that calls the code and fails loudly if the fact is false. Record the fact, the proof, and its output in the task's replan conditions and in `reviews/`. Write `unproven` when no proof ran.
- **Settle factual questions.** When an open decision depends on a fact a throwaway script can observe, such as what an API returns or whether a framework allows a call, run the script before review (skip checks already proven in a supplied `empirical-research` brief at the same revision). Record its output as evidence in `decisions.md` and keep the decision open only for the choice that remains. Leave product and preference questions to the user.
- **Review the draft independently.** Have at least one reviewer other than the drafter challenge `masterplan.md`, `decisions.md`, and the task drafts for wrong premises, missing failure paths, tasks that cannot be verified, and scope gaps. When `docs/design-principles.md` or `docs/project-goals.md` exists in the affected repositories (or via a `Parent:` pointer), pass them to the reviewer as a **hard review gate**: a clear `DP-*` principle violation, an unaddressed collision with an `NG-*` non-goal, or a task whose verification fails to protect a relevant `SG-*` non-regression bar blocks the draft unless `decisions.md` records an explicit user override (citing the ID, the user's rationale, and whether the principle should be revised). Reviewers from different model families find more than one family alone. Weigh each finding on its merits, then apply it, record it as a decision, or dismiss it with a reason. Store the findings and their outcomes in `reviews/` with who reviewed and their scope.
- **Edit the prose.** After the other checks, edit the documents you wrote for plain, short sentences: cut filler, hedging, and repetition, and define every term and ID on first use. Keep the meaning, IDs, and evidence unchanged. Leave original research reports, quoted user words, and decision history as written.

These checks stay read-only toward application repositories, shared services, and GitHub. Put throwaway scripts in a temporary directory outside the application checkouts, record it in `HANDOVER.md`, and remove it after the check. When a proof needs writes, a running environment, or access that is unavailable, mark it unproven and name what it needs.

When pstack is installed, prefer its `blast-radius` skill for the safety fact, its Prototype playbook for factual questions, its `interrogate` skill for the review, and its `unslop` and `technical-writing` skills for the prose. Where cross-family reviewers are configured, `collaborate` serves the review too. Otherwise carry out the checks as written above and report which preferred tools were unavailable. Record the checks that ran, their results, and those skipped with reasons in `HANDOVER.md`.

## Validate and hand off

Before reporting the pack complete:

- Check that relative document links resolve, task dependencies exist and have no cycles, and requirement references reach the intended requirement.
- Check that `masterplan.md` has the execution flowchart and that every task appears in it. Check that its task IDs, prerequisites, order, and any status labels agree with the task drafts and `execution.md`.
- Check that the user's questions have answers or named unknowns. Recheck material source claims and preserve provenance for original reports.
- Ensure every task has observable pass conditions. Name any required human check, unavailable environment, or decision that prevents readiness.
- Confirm `masterplan.md`, the supporting documents, the task states, and `HANDOVER.md` agree about current decisions, what was done, what remains, and the next authorized action. A document check does not prove the proposed application behavior works.

Use an existing document validator when one fits. Add a helper only when repeated mechanics justify one. Report which checks actually ran and their limits.

For formal task planning, hand the selected task and its supporting evidence to the pack's recorded planning workflow in the task conversation. That workflow owns its decision records, reviewed spec, publication, and Ready issue. Once those exist, link them from the task and use the reviewed spec as the build contract for the recorded build workflow. Keep remaining task files as drafts. The pack works without either workflow; if the recorded one is unavailable when formal planning is requested, report its absence instead of substituting another.

Finish with links to the pack and handover, a brief answer to the user's technical questions, unresolved decisions, checks performed (hardening checks included, with any marked unproven), any 1-line candidates for `design-principles`, `project-goals`, or `docs/decision-evals.md` surfaced during planning (without editing those repo files automatically), and a copyable resume request. Do not start implementation merely because the plan is complete. When the user wants the whole pack built, point them to the companion `execute-masterplan` skill.
