---
name: empirical-research
description: "Front-door triage for a new ask, feature idea, or architectural proposal before planning. Evaluates the idea against docs/design-principles.md and docs/project-goals.md, checks the riskiest assumptions empirically with read-only evidence, and returns a proceed, reshape, pause, or decision-needed brief. Do not use to edit application code or generate a masterplan."
---

# empirical-research

Test a new ask or idea against your design principles, your project goals, and real evidence **before** spending time drafting a masterplan or writing code.

This skill is strictly read-only toward application repositories, GitHub, and shared services.

```text
$empirical-research Should we add a local SQLite cache for provider search results?
$empirical-research Vet this idea before we start a masterplan: move fulfillment matching into a background worker.
$empirical-research Check whether external subtitles can reuse the existing playback pipeline without breaking iOS seek latency.
```

Claude Code and Antigravity use `/empirical-research` with the same requests.

## Workflow

### 1. Frame the ask

Restate the proposed idea, the underlying problem it claims to solve, and the assumed approach in 2–4 plain sentences. Keep the user's goal separate from their tentative implementation idea.

### 2. Load durable judgment context

1. Check each affected repository for `docs/design-principles.md` and `docs/project-goals.md`. Follow any `Parent:` pointer to shared product-level files. Record exact paths and revisions.
2. When MemPalace is available, optionally search it for prior related attempts, rejections, or lessons in this project. Treat recalled notes as hints to verify against current code—never as overriding canonical docs.
3. If `docs/design-principles.md` or `docs/project-goals.md` does not exist yet, note that in one short line and continue with technical triage. Do not pad the brief with empty alignment sections or push to bootstrap those files unless the user asks.

### 3. Check alignment with goals and principles

Before investigating solutions, test whether the idea belongs in the project at all:

- **Goals (`PG-*`, `SG-*`):** Which stated project or subsystem goal does this advance? If it advances none, say so plainly.
- **Non-goals (`NG-*`):** Does it collide with an explicit non-goal?
- **Principles (`DP-*`):** Which principles support the idea, and which ones does it tension against or break? Check `Conflict priority` when two principles collide.

### 4. Test the load-bearing assumptions empirically

Identify the 1–3 factual assumptions that, if false, would kill or materially reshape the idea (such as actual call paths, payload fields, data volumes, latency bottlenecks, platform API limits, or existing subsystem behavior).

Check each assumption with **real, read-only evidence**:

- Read the actual files, callers, schemas, and tests at the current revision (never extrapolate from filenames or memory).
- Inspect real logs, git history, or authoritative platform documentation when relevant.
- When a question depends on runtime behavior or performance, run a small throwaway script or benchmark in a temporary directory outside the application checkout, record the exact command and output, and remove the temporary directory afterward.
- When an assumption cannot be checked in the current environment (missing credentials, physical device, live service), mark it explicitly as `unproven` and name what is needed to verify it.

Keep **verified facts**, **unproven assumptions**, and **tradeoff judgments** strictly distinct.

When [pstack](https://github.com/backnotprop/pstack) is installed, use its narrow read-only skills selectively when they match the assumption under test: `how` for runtime flow, ownership, or layering; `why` for the commit/PR rationale behind existing behavior; `benchmark-checklist` before reporting any measured latency, memory, or speedup number; the Prototype playbook for a quick throwaway feasibility script; and `blast-radius` only when changing a shared contract or boundary is the primary risk. Skip heavyweight multi-agent skills (`interrogate`, `arena`, `swarm`) during triage so it stays fast. Otherwise run the checks directly.

### 5. Deliver the verdict brief

Present a short, structured brief directly in chat so back-and-forth discussion stays fast:

- **Verdict** — choose exactly one:
  - `PROCEED`: advances a stated goal (or an acknowledged new goal), fits principles, and load-bearing assumptions held up. Ready for discussion or `masterplan`.
  - `RESHAPE`: the goal is valid, but the proposed approach conflicts with a `DP-*` principle or an empirical finding. Give the concrete reshaped option.
  - `PAUSE / REJECT`: advances no goal, hits an `NG-*` non-goal, violates a `DP-*` principle without compelling upside, or a core premise failed empirically.
  - `DECISION NEEDED`: a real product tradeoff, missing goal, or unranked `DP-*` collision that evidence alone cannot settle. Lay out the viable options, their tradeoffs, and one recommendation.
- **Goal alignment:** mapped `PG-*` / `SG-*` IDs, any `NG-*` collision, or `unmapped` (omit when `docs/project-goals.md` is absent and already noted above).
- **Principle check:** supporting `DP-*` IDs and any tensions or violations citing `Conflict priority` if relevant (omit when `docs/design-principles.md` is absent and already noted above).
- **Empirical evidence:** each load-bearing assumption, what was checked (file paths/symbols, commands, outputs), and what remains `unproven`.
- **Principles / goals follow-up:** when the repo uses `docs/design-principles.md` or `docs/project-goals.md` and this triage exposed a missing principle, an unranked collision, a missing subsystem metric, or a strong candidate for `docs/decision-evals.md`, flag it in one line without editing those files.
- **Recommended next step:** e.g., discuss the open tradeoff, proceed to `masterplan`, or drop the idea.

### 6. Preserve for `masterplan` when requested

Do not create files unless the user asks to save the brief or hands it into a `masterplan`. When saved into a planning pack's `research/` directory, keep the brief verbatim with date, repository paths, and revisions so `masterplan` can reuse its verified facts without repeating the checks.

## Rules

- Never modify application repositories, commit changes, create GitHub issues, or start building.
- Do not turn triage into a full masterplan. Stop as soon as the verdict and its supporting evidence are clear.
- Challenge weak premises directly and plainly. Polite agreement defeats the purpose of the gate.
