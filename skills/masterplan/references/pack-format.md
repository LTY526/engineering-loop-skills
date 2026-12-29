# Planning pack format

Use these files for a new pack. Adapt their length to the work. Create `research/` and `reviews/` only when there are actual artifacts to retain.

```text
<slug>-plan/
  README.md
  AGENTS.md
  HANDOVER.md
  masterplan.md
  implementation-guide.md
  decisions.md
  execution.md
  tasks/
    T01-<slug>.md
  research/                 Original reports and their synthesis, when supplied.
  reviews/                  Actual review and validation evidence, when produced.
```

## Entry and continuation files

`README.md` states the goal, draft status, reading order, and task index. The index links each task and lists its repository, dependencies, and current state. Include the resume request:

```text
Read <absolute-pack-path>/README.md and HANDOVER.md. Continue the next authorized step.
```

`AGENTS.md` tells sessions working in the pack to read the entry and handover files and preserve original research. The main conversation updates `HANDOVER.md` after each significant round and checks `masterplan.md` (including its execution flowchart), the supporting documents, and affected tasks for consistency. It refreshes affected content in the same round and records what changed or that no other updates were needed. Point to this pack's recorded authorization and its recorded handoff workflow, and tell sessions to use that workflow without swapping in another. Do not add application-specific rules copied from an example pack.

Include the separate conversation rule from `SKILL.md`. The main conversation monitors tasks, maintains shared pack documents, and handles decisions that affect the masterplan. Each task has its own conversation for execution and task-specific feedback. Task conversations report plan impacts and outcomes back to the main conversation.

For cross-repository tasks, also include the related-repository preflight rule from `SKILL.md`: check direct and indirect dependencies before authorized implementation, fetch and safely sync applicable branches when current state is needed, respect pins and local work, and recheck task assumptions at the revisions used. Preparing the pack alone does not trigger repository synchronization.

Include the task wrap-up rule from `SKILL.md`: track task-created temporary paths and worktrees, preserve evidence and implementation commits, safely remove owned temporary workspaces at the end of implementation, and fetch and fast-forward the worked repositories' original integration checkouts where safe. Preserve local changes and unmerged branches, and record retained paths or pending sync in the handover.

`HANDOVER.md` records:

- The goal, current phase, date, and concise current state.
- Current authorization and its source, including any user hold or approved next action.
- The handoff workflow chosen for planning and building the tasks, or none, and its source.
- The main conversation link and each started task's conversation link, last observed status, outstanding escalation or user input, and monitoring state.
- Source repository paths, branches, revisions, and relevant existing changes, including `docs/design-principles.md` and `docs/project-goals.md` paths/revisions (or `none`), related-repository freshness checks, synchronization results, and unresolved dependencies.
- Task-created temporary directories and worktrees with ownership, branches, original checkouts, cleanup results or reasons for retention, and final repository synchronization state.
- Decisions made, unresolved questions, blockers, and the next authorized action.
- The hardening checks from `SKILL.md`: which ran, the tool used, results and evidence paths, facts left unproven, and checks skipped with reasons.
- Links to the task, research, decision, and verification records needed to continue.
- A significant-round log with changes, decision sources, checks actually performed, results, remaining work, and documents synchronized (or a finding that no other updates were needed).

Keep the current-state portion concise and append history below it. Record check commands, exit codes, and evidence paths when checks run. A proposed check stays pending until its evidence exists. Historical authorization records do not override newer user instructions.

## Masterplan and supporting documents

`masterplan.md` explains the current situation, desired behavior, scope, explicit exclusions, stable requirements such as `R1` (mapped to `PG-*` / `SG-*` goals when `docs/project-goals.md` exists, noting any unmapped scope or `NG-*` tension), task order, dependencies, risks, and completion conditions. Keep its current phase, progress, and remaining work aligned with the handover. Identify any decisions that hold tasks in draft. For cross-repository work, distinguish implementation order from release order.

Always put an inline Mermaid `flowchart` in the tasks and order section. Never leave it out or replace it with only a list.

- Give every task a node labelled with its stable ID and a short description, such as `T04 · Service layer`. Once a task has an issue or pull request, add it to the label, such as `(#3, merged as PR #7)`.
- Draw a plain arrow from each prerequisite to its dependent task, and show parallel paths where the plan allows them.
- Draw a gate that is not a hard dependency, such as a merge, a review, a release, or a verification, as a thick labelled arrow, such as `T05 == "merged" ==> T10`, so readers can tell it apart from a dependency.
- Group tasks into a `subgraph` per repository, or per phase for a single repository.
- Show each task's status with a `classDef` per status, such as done, active, planning, and released, and a `class` line listing the tasks in each.

```mermaid
flowchart TD
  subgraph repoA["Repository A"]
    T01["T01 · Scaffold the project<br/>(#1, merged as PR #5)"]
    T02["T02 · Add the service layer"]
  end
  subgraph repoB["Repository B"]
    T03["T03 · Remove the old pages"]
  end
  T01 --> T02
  T02 == "merged" ==> T03
  classDef done fill:#E6F4EC,stroke:#1A7A43,color:#1A7A43
  classDef active fill:#FFF4DB,stroke:#A86A00,color:#7A4D00
  classDef planning fill:#E8F1FD,stroke:#1D5BB8,color:#16468F
  class T01 done
  class T02 active
  class T03 planning
```

Keep the written task order alongside the chart. Refresh the chart in the same round whenever a task is added or removed, or its sequence, dependencies, issue, pull request, or status changes.

`implementation-guide.md` answers the user's concrete technical questions, then maps each proposed change to its repository, file or symbol, current behavior, intended behavior, and affected callers. Separate necessary changes from optional follow-ups. Mark code sketches as proposed. Cover relevant failure and recovery paths as well as the successful path.

`decisions.md` assigns stable IDs such as `D01`. For each material decision, record the question, viable alternatives, recommendation, status, source or decision maker, and affected tasks. When a decision overrides a `DP-*` design principle or an `NG-*` non-goal, cite that ID, record the user's explicit override and rationale, and note whether the underlying principle or non-goal should be updated. An agent recommendation remains proposed until the appropriate decision maker accepts it. Mark superseded decisions and link their replacements.

`execution.md` provides the steps for reviewing the pack, resolving decisions, formalizing tasks through the pack's recorded planning workflow, and executing Ready issues through its recorded build workflow. List prerequisites and dependencies, expected evidence, handover updates, completion conditions, and any applicable release or rollback steps. Describe future actions without performing them or treating the checklist as authorization.

Include how to start or resume a conversation for each authorized task, what context to pass, how the main conversation monitors progress and waits, and how to route task feedback and plan changes. Record which conversation owns any pending decision and how its resolution reaches the task. Describe how to recover monitoring from `HANDOVER.md` when the host lacks idle notifications.

For cross-repository tasks, include the related-repository preflight before dependent implementation and verification. Identify which repositories need current branch state, which require pinned or unpublished revisions, and which assumptions must be rechecked after synchronization.

Include task wrap-up after implementation: retain evidence and commits, safely remove task-owned temporary workspaces, sync the worked repositories' original integration checkouts, and update the handover and affected documents. Distinguish implementation completion, pending review or merge, and any deferred cleanup or sync.

If the recorded workflow is unavailable or none was chosen, name the missing workflow and keep the pack usable as local planning documents. Do not claim the tasks are Ready.

## Task drafts

Use stable local IDs such as `T01`. Local IDs are not GitHub issue numbers. Label each file as a draft and record its repository, requirement IDs, dependency IDs, and any decision holding readiness.

Title each task with an action verb, the exact component, and the change, such as `Refactor the order summary card to show payment information`. Do not use an outcome sentence. Keep the cause and the design in Purpose and Scope, not in the title.

Each task contains these sections. Fill them with project evidence instead of retaining placeholders.

```markdown
# T01. <Action verb, exact component, and the change>

Status: draft.
Repository: <path and remote if known>.
Requirements: <requirement IDs and links>.
Depends on: <local task IDs or none>.
Open decisions: <decision IDs or none>.
Task conversation: <link once started>.
Issue fields: <only the values the recorded planning workflow takes besides the body, such as a mode, a requirements link, or a priority; omit this line when it takes none>.

## Issue draft

### Purpose

<The problem and the resulting behavior.>

### Scope

<Included work and explicit exclusions.>

### Acceptance criteria

- [ ] <Observable behavior, linked to the relevant requirement.>

### Verification

<Named checks, expected observations, and any required human checks or missing prerequisites.>

### Spec docs touched

<Proposed decision and spec paths, or why no source-document change is expected.>

### Steps

- [ ] <A bounded implementation step.>

## Implementation plan

### Repository prerequisites

<For cross-repository work, list direct and indirect repository dependencies and why they matter, applicable branches or pinned revisions, required freshness checks or synchronization, and assumptions to recheck. For a task with no cross-repository dependencies, state none.>

### Unit 1. <Bounded change>

- Files: <Expected paths and symbols.>
- Build: <The proposed change.>
- Check: <Command or scenario and its pass condition.>
- Integration or live check: <Real behavior to observe, or a reason this unit needs none.>
- Done condition: <Evidence that permits the next unit to start.>

### Wrap-up

<Name the original checkouts and intended integration branches, evidence and commit references to retain, and task-owned temporary paths to remove safely. Report cleanup and final sync results, or why either remains pending, to the main conversation for the handover and affected documents.>

### Replan conditions

<Specific observations or unresolved decisions that invalidate this implementation approach.>
```

Keep the issue draft and implementation plan separate. The draft captures the problem and behavior. The plan gives rough guidance that can change while preserving those requirements.

This is the pack's own format. Pass the recorded planning workflow the selected task and evidence. Its final issue body points to its reviewed decision records and spec. Do not paste the whole draft into that issue or maintain a second competing set of approved acceptance criteria here.

## Research and review records

Keep original supplied report files unchanged in `research/`. Its index records the source path or thread, author or model when known, date, revision studied, disagreements, and later corrections. Record missing originals explicitly. Link the synthesis to the task or decision it informs.

Store actual review findings and validation results in `reviews/` when they exist. Identify who performed a review and its scope. Distinguish a drafter's own check, independent review, proposed test, and completed verification. Do not create empty review records or claim independent approval from self-review.
