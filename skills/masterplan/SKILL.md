---
name: masterplan
description: "Discuss, create, or resume a lean local planning pack (`masterplan.md`, `decisions.md`, `tasks/`) from a goal, prior conversation, or empirical research brief. Serves as a centralized progress dashboard and task coordinator across sessions or repositories. Produces hardened drafts without implementing or filing issues."
---

# masterplan

Turn a discussion or research brief into a centralized, lean planning pack so you can track tasks, decisions, and progress in one directory across multiple conversations or repositories.

A pack consists of just three core parts—`masterplan.md` (status dashboard + plan + Mermaid flowchart), `decisions.md`, and `tasks/T01-*.md`—plus optional `research/` and `reviews/` folders only when artifacts exist. Execution mechanics (task conversations, preflight sync, worktree cleanup) live in `execute-masterplan`, not duplicated inside every pack.

## Discuss, generate, or resume

Use the conversation's existing context; never ask the user to restate what is already established.

- **Discuss first:** when the user asks to investigate or discuss before generating files, run an upfront `empirical-research` triage pass automatically (unless a current brief was already supplied): load `docs/design-principles.md` and `docs/project-goals.md` when present, check goal/non-goal alignment and `DP-*` tensions, test the 1–3 load-bearing assumptions with read-only evidence, and call out a `RESHAPE`, `PAUSE / REJECT`, or `DECISION NEEDED` verdict before proposing an architecture. Wait until the user asks to generate the pack.
- **Generate:** an explicit request to create the pack authorizes writing the planning directory immediately. If no `empirical-research` brief or verified alignment/premise check happened in the prior discussion (and the user did not ask to skip triage), run a quick alignment and load-bearing-premise check first; pause before writing files only if a core premise fails empirically, hits an `NG-*` non-goal, or triggers an unranked `DP-*` conflict.
- **Resume:** read `masterplan.md` and `decisions.md` first, check current state and authorization, refresh code evidence needed for the next action, and continue while preserving task IDs, decision history, original reports, and completed evidence.
  - *Legacy packs:* if resuming an older pack that uses separate `README.md`, `HANDOVER.md`, `AGENTS.md`, `execution.md`, or `implementation-guide.md`, follow its existing layout unless the user asks to migrate it.

```text
$masterplan Turn our discussion into a planning pack in C:/work/billing-plan.
$masterplan Help me plan moving stock reservation. Investigate and discuss first; wait before generating files.
$masterplan Use thread <thread-id> to create a planning pack in C:/work/billing-plan.
$masterplan resume C:/work/billing-plan
```

Claude Code and Antigravity use `/masterplan` with the same requests.

Use the directory the user names; otherwise choose `<slug>-plan` beside the source repository and report the path. Inspect an existing destination before writing and leave unrelated files alone.

## Choose the handoff workflow

Each pack names the workflow used to build its tasks: a project-specific workflow the user names, `execute-masterplan` with its default review rules, or `none` (local drafts only).

Use the workflow named in the request. If none is named, ask once before generating the pack—do not infer it from the repository. Record the choice and its source in `masterplan.md`. On resume, keep the recorded workflow unless the user asks to switch it.

## Recover context and evidence

1. Read the goal, constraints, prior findings, and any supplied thread or `empirical-research` brief. When given a thread ID, read it with the host's thread-reading tool; if unavailable, state what is missing and continue from accessible material without inventing contents.
2. Inspect affected repositories (read-only—never switch branches, sync, or edit application repos while planning). Record paths, branches, revisions, and relevant uncommitted work.
3. Check each affected repository (and any `Parent:` pointer) for `docs/design-principles.md` and `docs/project-goals.md`. Record their paths and revisions (or note that they are absent). When no current `empirical-research` brief was supplied, follow [`empirical-research`](../empirical-research/SKILL.md) to check `PG-*`/`SG-*`/`NG-*` alignment, surface `DP-*` tensions, and verify the 1–3 load-bearing assumptions read-only before committing to a design.
4. For proposed integrations or ownership moves, trace actual callers, payloads, handlers, and failure paths before proposing new fields or contracts.
5. Keep verified facts, proposed changes, user decisions, and open questions distinct. Preserve supplied original reports verbatim in `research/` with provenance; do not re-run factual checks already proven in a supplied `empirical-research` brief at the same revision.

Ask only for missing facts or product choices that materially change the plan and cannot be established from code. If file generation is authorized while some answers remain open, draft unaffected tasks and mark dependent tasks blocked on their decision IDs.

## Build the pack

Read [the pack format](references/pack-format.md) when creating or substantially revising a pack.

- **`masterplan.md`** is the single coordination file: live status & handover at the top (phase, authorization, workflow, repo revisions, conversation links, active worktrees, resume prompt), problem/scope, stable requirements (`R1`… mapped to `PG-*`/`SG-*` goals when present), inline **Mermaid flowchart** + compact task table, hardening summary, risks, and a brief round log at the bottom.
- **`decisions.md`** tracks stable decision IDs (`D01`…): question, alternatives, recommendation, evidence, status, affected tasks, and explicit user overrides of any `DP-*` or `NG-*`.
- **`tasks/T01-<slug>.md`** defines independently checkable tasks: goal & scope, observable acceptance criteria & verification, cross-repo prerequisites/pins (if any), a brief file-level implementation plan in bounded units, and replan conditions.

The pack is a local draft. Creating it authorizes no application changes, repo sync, GitHub mutations, commits, or deployments.

## Keep `masterplan.md` current

Update `masterplan.md` after every significant planning, decision, implementation, or verification round: refresh its top **Status & handover** block, Mermaid flowchart/task table, affected `decisions.md` or task files, and append one entry to its **Round log**. Because coordination lives in `masterplan.md`, avoid duplicating status across extra summary files.

## Harden the draft before review

Before handing a new or substantially revised pack to the user, run these three read-only checks. Skip one only if it does not apply (say why) or the user asks to skip hardening.

1. **Prove the safety fact.** For tasks crossing a service, repository, or contract boundary, look past expected files for what could break (wire formats, DB columns, flags, consumers in other repos). Prove the 1–2 load-bearing safety facts with real code (a test or throwaway script outside the app repo that fails loudly if false). Record the fact, proof, and output in the task's replan conditions and in `reviews/`, or mark `unproven`.
2. **Settle factual questions.** When an open decision depends on an observable technical fact (API return shape, framework behavior) not already proven in an `empirical-research` brief at the same revision, run a quick read-only throwaway script in a temp dir, remove the temp dir, record the output in `decisions.md`, and keep the decision open only for the product choice that remains.
3. **Review the draft independently.** Have at least one fresh reviewer (other than the drafter; cross-family when configured) challenge `masterplan.md`, `decisions.md`, and `tasks/` for wrong premises, missing failure paths, untestable criteria, and scope gaps. When `docs/design-principles.md` or `docs/project-goals.md` exists (including via `Parent:`), pass them as a **hard review gate**: a clear `DP-*` violation, an unaddressed `NG-*` collision, or a task whose verification fails to protect a relevant `SG-*` non-regression bar blocks the draft unless `decisions.md` records an explicit user override (citing the ID, rationale, and whether the principle should be revised). Record findings and dispositions in `reviews/`.

When [pstack](https://github.com/backnotprop/pstack) is installed, prefer its `blast-radius` skill for safety facts, its Prototype playbook for factual questions, and `interrogate` (or `collaborate`) for independent review. Otherwise run the checks directly and note any unavailable tools. Record which checks ran, results, unproven items, and skipped checks in `masterplan.md`.

## Validate and hand off

Before finishing:

- Confirm relative links resolve, task dependencies exist with no cycles, and requirement/decision references match.
- Confirm `masterplan.md` includes the Mermaid flowchart and that every task's ID, prerequisites, and status match the task table and `tasks/`.
- Confirm every task has observable pass conditions, and name any human/device check, missing environment, or open decision holding readiness.
- Confirm `masterplan.md` reflects current decisions, completed work, remaining work, and the next authorized action.

Finish with links to `masterplan.md` and `decisions.md`, brief answers to the user's questions, unresolved decisions, hardening results (including anything `unproven`), any 1-line candidates for `design-principles`, `project-goals`, or `docs/decision-evals.md` surfaced during planning (without editing those repo files automatically), and a copyable resume request. Do not start implementation; point the user to `execute-masterplan` when they are ready to run the pack.
