---
name: project-goals
description: "Define, refine, and review how success is measured for a project and its subsystems. Use to maintain durable outcomes, measurable targets, non-regression invariants, and explicit non-goals in docs/project-goals.md. Do not use for per-feature task lists, roadmaps, or sprint backlogs."
---

# project-goals

Define how success is measured for the overall project and each of its subsystems so new asks, empirical research, and masterplans can be judged against real outcomes instead of plausible-looking code.

Start with the 2–4 subsystems that matter most right now. Expand as new subsystems become critical.

## Canonical file and scope

- **Goals:** `docs/project-goals.md` inside the repository.

Read [the format reference](references/format.md) when creating or substantially revising the file.

For a multi-repo product, a repository's `docs/project-goals.md` may declare `Parent: <path-or-repo-ref>` pointing to a shared product-level `project-goals.md`. Project-level goals (`PG-*`) can live in the parent while subsystem goals (`SG-*`) live in each repository.

### Optional MemPalace companion

Git-tracked `docs/project-goals.md` is always canonical so metrics, targets, and non-goals stay auditable and readable by isolated subagents and worktrees.

When MemPalace is available:

- **Inbound:** you may search MemPalace for recent post-run notes, user frustrations, or scope rejections as candidates for goals or non-goals.
- **Outbound:** after the user approves edits to `docs/project-goals.md`, you may mirror a short pointer (repo path, revision, and active `PG-*` / `SG-*` / `NG-*` index) into MemPalace, superseding any older mirror entry.
- **Conflict rule:** if MemPalace and `docs/project-goals.md` disagree, the git-tracked markdown always wins.

Never require MemPalace or fail when it is unavailable.

## Modes

```text
$project-goals Bootstrap project and subsystem goals for this repo via a quick interview.
$project-goals Add subsystem goals for the sync and subtitle-matching subsystems.
$project-goals Review our goals after the external-fulfillment masterplan and refresh baselines.
```

Claude Code and Antigravity use `/project-goals` with the same requests.

### 1. Bootstrap or refine

1. Read existing `docs/project-goals.md` (and any `Parent:` file), `README.md`, and key subsystem boundaries in the codebase.
2. Ask focused questions to clarify:
   - What top-level outcomes make the project succeed (`PG-*`)?
   - Which subsystems exist today, and what single failure or metric matters most in each (`SG-<subsystem>-*`)?
   - What are we explicitly **not** optimizing for right now (`NG-*`)?
3. Enforce measurability on every goal:
   - Name **how it is measured**: an exact command, benchmark, telemetry query, property/invariant test, or named human/device check.
   - Separate the **target** (what counts as improvement) from the **non-regression bar** (what a change must never break).
   - Record **Current baseline** only from actual observed measurements (with date and command/source). Write `unmeasured` when no measurement exists—never invent or estimate baselines.
   - Assign stable IDs (`PG-01`, `SG-<subsystem>-01`, `NG-01`). Never reuse retired IDs; mark obsolete entries `Retired` or `Superseded` with date and reason.
4. Show the proposed diff and wait for user approval before writing or committing `docs/project-goals.md`.

### 2. Post-run check-in (refresh baselines)

Use this after a `masterplan` or `execute-masterplan` run lands to close the feedback loop.

1. Read `docs/project-goals.md` and identify the `PG-*` / `SG-*` entries the completed work aimed to move or protect.
2. Run the recorded measurement commands where available and safe (read-only), or inspect real verification evidence from the completed run.
3. Report:
   - Which metrics moved, which stayed flat, and which remain `unmeasured` (with what is needed to measure them),
   - Any goal that turned out to be unmeasurable or measuring the wrong thing,
   - Any newly exposed non-goal (`NG-*`) or subsystem that now needs its own `SG-*` entry.
4. Propose targeted updates to `docs/project-goals.md` and wait for user approval before writing.

## Rules

- Keep `docs/project-goals.md` about **outcomes, measurements, and invariants**—never turn it into a feature wishlist or task backlog.
- Non-goals (`NG-*`) are as important as goals: they give `empirical-research` and `masterplan` reviewers clear grounds to reject scope creep.
- Never silently edit `docs/project-goals.md` during unrelated work. Propose updates and let the user approve them.
