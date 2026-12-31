---
name: design-principles
description: "Create, refine, harvest, or evaluate durable engineering and product design principles for a repository. Use to capture recurring tradeoff rules, conflict priorities, and lightweight decision evals in docs/design-principles.md and docs/decision-evals.md. Do not use for one-off feature decisions or code-style lint rules."
---

# design-principles

Maintain the durable tradeoff rules that guide decisions across discussions, empirical research, masterplans, and independent reviews.

A design principle is a **tie-breaker**, not a slogan. Start small (3–7 real principles is enough on day one) and grow the file from real decisions and corrections.

## Canonical files and scope

- **Principles:** `docs/design-principles.md` inside the repository.
- **Decision evals:** `docs/decision-evals.md` inside the repository (optional until you have real past dilemmas to test).

Read [the format reference](references/format.md) when creating or substantially revising either file.

For a multi-repo product (such as a backend repo and a client app repo), a repository's `docs/design-principles.md` may declare `Parent: <path-or-repo-ref>` pointing to a shared product-level `design-principles.md`. Read the parent file first; local principles extend or override parent principles only when they say so explicitly.

### Optional MemPalace companion

Git-tracked markdown is always the canonical source of truth so principles stay diffable, auditable, and readable by isolated subagents and worktrees without external tools.

When MemPalace is available:

- **Inbound (harvesting):** you may search MemPalace for recent project decisions, rejections, and recurring corrections as *candidates* to propose.
- **Outbound (index mirror):** after the user approves edits to `docs/design-principles.md`, you may mirror a concise pointer (repo path, revision, and one-line principle index) into MemPalace, superseding any older mirror entry, so cold-start sessions outside the repository know the principles exist.
- **Conflict rule:** if MemPalace and `docs/design-principles.md` disagree, the git-tracked markdown always wins.

Never require MemPalace or fail when it is unavailable.

## Modes

Follow the mode the user asks for. If they give a broad request, inspect `docs/design-principles.md` first and recommend the right mode.

```text
$design-principles Bootstrap design principles for this repo with a short tradeoff interview.
$design-principles Harvest candidate principles from our recent masterplans and git history.
$design-principles Add a principle about never adding background queues unless a benchmark proves sync latency fails.
$design-principles Run decision evals and show where our principles are vague or conflicting.
```

Claude Code and Antigravity use `/design-principles` with the same requests.

### 1. Bootstrap or refine

1. Read existing `docs/design-principles.md` (and any `Parent:` file), `README.md`, and recent architectural decisions or docs if present.
2. When bootstrapping, ask 4–6 sharp tradeoff questions grounded in the repository's real architecture and recurring tensions. Do not invent filler principles to make the file look thorough.
3. Enforce the **tradeoff test** on every principle:
   - State an explicit preference: **Prefer X over Y**, or **Never X in favor of Y**.
   - If the opposite sounds obviously foolish (such as "write clean code" or "avoid bugs"), reject it or rewrite it into the actual tension.
   - Include **Except when** (the concrete escape hatch) and a realistic **Anti-example** (what a violation looks like in this repo).
   - Assign a stable ID (`DP-01`, `DP-02`, …). Never reuse a retired ID; mark replaced entries `Superseded by DP-XX` or `Retired` with the date and reason.
4. Keep the **Conflict priority** section up to date so agents and reviewers know which principle wins when two pull in opposite directions—and escalate unranked collisions to the user instead of cherry-picking.
5. Show the proposed diff and wait for the user's approval before writing or committing `docs/design-principles.md`.

### 2. Harvest candidates

Use this after a `masterplan`, an `execute-masterplan` run, or a cluster of PRs to turn lived corrections into durable rules.

1. Read `docs/design-principles.md` (and any `Parent:` file) so you do not propose duplicates.
2. Inspect the supplied sources: recent `decisions.md` files, `reviews/`, git log or PR comments, and optionally MemPalace entries for the project.
3. Extract only **recurring** or **cross-cutting** tradeoffs—skip one-off implementation details and bug fixes.
4. Present each candidate with:
   - Proposed `DP-*` wording (tradeoff, escape hatch, anti-example),
   - Evidence (which decision, review, or correction surfaced it),
   - Whether it adds a new principle, sharpens an existing one, or reveals a priority conflict,
   - Optional candidate dilemma to add to `docs/decision-evals.md`.
5. Wait for the user to approve, edit, or drop each candidate before editing any file.

### 3. Evaluate principles (`eval`)

Principles only grant autonomy if models actually make the same decisions you would make when reading them.

1. Read `docs/design-principles.md`, `docs/project-goals.md` (if present), any `Parent:` files, and `docs/decision-evals.md`. If `docs/decision-evals.md` has no cases yet, help the user add 3–5 real past dilemmas from their project first.
2. For each eval case (or the subset the user names), strip out the recorded `Expected choice`, `Expected citations`, and `Why`. Give **only** the principles file(s), goals file(s) if present, and the neutral `Scenario` + `Options` to a fresh isolated subagent with no inherited conversation.
   - Instruct the subagent to pick one option (or report `ESCALATE` if an unranked collision or missing principle blocks a call), cite the exact `DP-*` / `PG-*` / `SG-*` IDs that drove its choice, and explain its reasoning in 3–5 sentences.
   - Do not hint at the expected answer or leak the author's preference.
   - If isolated subagents are unavailable in the host, say so instead of self-evaluating in the same conversation that read the answers.
3. Compare each verdict against the recorded ground truth and classify every mismatch:
   - **Vague principle:** the subagent cited the right principle to justify the wrong option.
   - **Missing principle:** the user's real tie-breaker is not written down yet.
   - **Unranked collision:** two principles pulled in opposite directions with no precedence rule.
   - **Stale eval:** the subagent followed the current principles faithfully and the user's own preference has evolved.
4. Report the pass rate, every mismatch with its diagnosis, and exact proposed edits to `docs/design-principles.md` (or `docs/decision-evals.md`). Wait for user approval before editing.

## Rules

- Keep `docs/design-principles.md` short enough to read in full (typically 5–15 active principles). If it grows bloated, propose merging or retiring low-signal entries instead of appending endlessly.
- Keep lint, formatting, and static safety rules in linters, type checks, and tests—not here; use [`static-checks`](../static-checks/SKILL.md) to bootstrap and grow those mechanical gates.
- Never silently edit `docs/design-principles.md` or `docs/decision-evals.md` while working on an unrelated feature. Propose candidates and let the user decide.
