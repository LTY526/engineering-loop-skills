# Planning pack format

Keep every pack lean. Create `research/` and `reviews/` only when there are actual artifacts to retain.

```text
<slug>-plan/
  masterplan.md             Single coordination dashboard, plan, flowchart, task index, and round log.
  decisions.md              Material decisions, open questions, evidence, and explicit DP-*/NG-* overrides.
  tasks/
    T01-<slug>.md           Goal, scope, acceptance criteria, verification, and brief implementation plan.
  research/                 Optional: supplied reports or empirical-research briefs, kept verbatim.
  reviews/                  Optional: safety-fact proofs and independent review records.
```

## `masterplan.md`

`masterplan.md` is the one file to open to understand the plan and check live progress. Keep the **Status & handover** block at the top concise and append history to the **Round log** at the bottom.

Required sections:

1. **Status & handover** (top block):
   - Goal, current phase, date, and concise current state.
   - Current authorization and its source, plus the chosen handoff workflow (or `none`).
   - Source repositories: paths, branches, revisions, relevant local changes, and `docs/design-principles.md` / `docs/project-goals.md` paths and revisions (or `none`).
   - Conversation links: main conversation and each started task conversation with its live status and any pending user input.
   - Active temporary worktrees/paths (when running) and cleanup/sync state.
   - Open decisions / blockers and the next authorized action.
   - Copyable resume request: `Read <absolute-pack-path>/masterplan.md and decisions.md. Continue the next authorized step.`
2. **Problem, scope, and requirements**:
   - Current situation, desired behavior, scope, and explicit exclusions.
   - Stable requirements (`R1`, `R2`…) mapped to `PG-*` / `SG-*` goals when `docs/project-goals.md` exists (marking unmapped requirements or `NG-*` tensions explicitly).
   - Completion conditions across the combined result (and release order vs implementation order for cross-repo work).
3. **Tasks and order**:
   - Always include an inline Mermaid `flowchart` alongside a compact task table (ID, link, repo, depends on, status, issue/PR, task conversation).
   - Label nodes with ID and short description (plus issue/PR once created). Use `-->` for dependencies, `== "label" ==>` for gates (merge, release, verification), `subgraph` per repo or phase, and `classDef` for statuses (`done`, `active`, `planning`, `blocked`, `released`). Refresh the chart in the same round whenever tasks or statuses change.
4. **Hardening and risks**:
   - Hardening checks run, tools used, evidence paths in `reviews/`, facts left `unproven`, and checks skipped with reasons.
   - Key cross-cutting risks, rollout notes, or rollback considerations.
5. **Round log**:
   - Append-only entries recording date, changes made, decision sources, checks actually run (commands/exit codes/evidence paths), remaining work, and next action.

```mermaid
flowchart TD
  subgraph repoA["Repository A"]
    T01["T01 · Scaffold service<br/>(#1, merged as PR #5)"]
    T02["T02 · Add handler"]
  end
  subgraph repoB["Repository B"]
    T03["T03 · Wire client UI"]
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

## `decisions.md`

Assign stable IDs (`D01`, `D02`…). For each material decision record: question, viable alternatives, factual evidence (when checked), recommendation, status (`open` | `accepted` | `superseded`), decision maker/source, and affected tasks.

When a decision overrides a `DP-*` design principle or an `NG-*` non-goal, cite that ID, record the user's explicit override and rationale, and note whether the underlying principle or non-goal should be updated. Keep superseded decisions with links to their replacements.

## Task files (`tasks/T01-<slug>.md`)

Use stable local IDs (`T01`, `T02`… — not GitHub issue numbers). Title each task with an action verb, the exact component, and the change (e.g., `Add provider retry backoff to fulfillment worker`).

```markdown
# T01. <Action verb, exact component, and the change>

Status: draft | ready | in-progress | in-review | done | blocked
Repository: <path and remote if known>
Requirements: <R1, R2...>
Depends on: <T00 or none>
Open decisions: <D01 or none>
Issue / PR: <links once created, or none>
Conversation: <task conversation link once started, or none>
Issue fields: <only extra fields required by the recorded workflow; omit if none>

## Goal & scope

<The problem, intended behavior, included work, and explicit exclusions.>

## Acceptance criteria & verification

- [ ] <Observable behavior, linked to requirement ID.>

**Verification:** <Named automated checks, live checks, and any required human/device check or missing prerequisite.>

## Implementation plan

**Cross-repo prerequisites:** <Direct/indirect repo dependencies, branches or pinned revisions, and assumptions to recheck; or `none`.>

**Key files & units:**
1. **<Unit title>** — `<file/symbol>`: <brief change, failure/recovery path if relevant, and quick check>.
2. **<Unit title>** — `<file/symbol>`: <brief change and check>.

**Replan conditions & safety facts:** <Proven safety facts with evidence links, `unproven` assumptions, or observations that invalidate this approach.>
```

Keep the implementation plan brief—enough to judge the approach before building without turning into line-by-line pseudocode. When a recorded planning workflow creates formal specs or issues, link them in `Issue / PR` instead of maintaining a competing copy of approved criteria here.

## `research/` and `reviews/`

- **`research/`:** keep supplied original reports and `empirical-research` briefs verbatim, noting source, date, revision studied, and any later corrections.
- **`reviews/`:** store actual safety-fact proofs and independent review findings with reviewer identity, scope, and disposition. Never create empty records or claim independent review from self-review.
