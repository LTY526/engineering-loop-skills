---
name: send-to
description: "Send an idea, decision, or change proposal from a side chat (e.g. /btw, /side) or separate thread to its parent chat or another target chat without implementing it in the source chat. Works inside T3 Code (direct thread messaging) and outside T3 Code (copy-paste handoff prompt). The receiving chat runs empirical-research and checks how the ask fits into any active masterplan (planning or mid-execution) before editing code or pack files."
---

# send-to

Move an actionable idea from a side chat (`/btw`, `/side`) or separate conversation into the parent chat—or any other target chat—so the receiving chat triages it through `empirical-research` and checks how it fits into an active `masterplan` before anyone edits code or mutates a plan.

This skill is strictly read-only on both ends until the user approves the next step in the receiving chat.

```text
$send-to
$send-to Check whether dark-mode tokens should be part of this UI pass.
$send-to billing-refactor
```

Claude Code and Antigravity use `/send-to` with the same requests.

## Choose mode

- **Sender mode** (default when invoked by the user in a side chat or separate chat): distill the discussion, resolve the target chat, and deliver the handoff without editing repository or pack files.
- **Receiver mode** (when an incoming `send-to` payload arrives via cross-thread messaging or a pasted prompt): run `empirical-research`, check this chat's masterplan state, recommend how the ask fits, and wait for user approval.

---

## Sender mode (source chat)

### 1. Stay strictly read-only

Never edit application files, update planning packs, commit, create GitHub issues, or start implementing in the source chat.

### 2. Distill the discussion

Read [the intake template](references/intake-template.md) and extract only the durable signal from the current conversation:

- **Ask:** separate the user's underlying goal from any tentative implementation approach discussed.
- **Preferences & decisions already stated:** constraints or calls the user already made here so the receiving chat does not re-ask them.
- **Facts already verified here:** exact file paths, symbols, git revisions, and command outputs checked in this chat (or `None verified yet`). Keep verified facts distinct from `unproven` assumptions.
- **Open questions / worries:** risks, scope questions, or tradeoffs raised in the discussion.
- **Source provenance:** current chat/thread link or ID (if available) and inspected repo path, branch, and `HEAD` SHA (if inspected).

### 3. Resolve the target chat

Follow this priority order strictly—never silently guess among unrelated threads:

1. **Explicit target named by the user** (a thread link, thread ID, or chat title): target that chat. If a title search returns multiple plausible matches, show the candidates and ask the user to pick.
2. **No target named, and this chat has a known parent chat** (for example, a `/btw`, `/side`, or child chat whose prompt or host metadata identifies its parent thread): default to the parent chat.
3. **No target named, and this is a separate or standalone chat (no known parent):**
   - If the host can list conversations/threads (such as `t3_thread_list` in T3 Code), list the top recent candidate chats for the current project (citing each thread `link` verbatim when available), include an option to output a copy-paste prompt instead, and **ask the user which chat to target**.
   - If the host has no conversation-listing tool, do not guess—proceed to the universal copy-paste delivery path below (or ask if the user wants to specify a target).

### 4. Deliver the handoff (inside or outside T3 Code)

Fill in [the intake template](references/intake-template.md) so the payload is self-contained even if the receiving chat runs in a different model or harness.

- **Inside T3 Code (when `t3_thread_send` is available):**
  1. Check the target thread's current status (via `t3_thread_list` if not already known).
  2. Send via `t3_thread_send`:
     - If the target thread is active or in-flight (`preparing`, `queued`, `starting`, `running`, or `waiting`), use `mode: "queue"` (never `steer` or `restart`, so an active turn or mid-execution masterplan is not disrupted).
     - If the target thread is settled/inactive (`idle`, `completed`, `interrupted`, `failed`, `cancelled`, or `rolled_back`), use `mode: "auto"` so it starts promptly.
  3. Confirm in the source chat with the target thread's `link` verbatim, whether the handoff was started or queued, and a 2–3 bullet summary of what was sent. Do not poll or wait unless the user asks.
- **Other hosts with a direct cross-chat messaging tool:** use the host's non-interrupting message-delivery tool with the same filled-in template, applying the same target-resolution rules above.
- **Outside T3 Code / no direct cross-chat messaging tool available (universal fallback):**
  - Output the complete filled-in intake prompt inside a single fenced markdown block ready to copy and paste into the parent or target chat.
  - Note briefly that direct messaging is unavailable in this environment and confirm no files were modified.

---

## Receiver mode (target chat)

When a handoff arrives (delivered by `t3_thread_send`, another host tool, or pasted manually by the user), stay read-only and complete these four steps before editing any code or pack files:

### 1. Run `empirical-research`

Follow [`empirical-research`](../empirical-research/SKILL.md) on the incoming ask:

- Load `docs/design-principles.md` and `docs/project-goals.md` (and any `Parent:` pointer) when present.
- Check `PG-*`/`SG-*`/`NG-*` alignment and `DP-*` tensions (including `Conflict priority`).
- Test the 1–3 load-bearing assumptions with real, read-only evidence. Reuse facts already verified in the handoff at the same repo revision without repeating those checks; re-verify only if the revision moved or a claim is missing evidence.
- Choose one verdict: `PROCEED`, `RESHAPE`, `PAUSE / REJECT`, or `DECISION NEEDED`.

### 2. Detect current masterplan state

Inspect this conversation's history and any active `<slug>-plan/masterplan.md`, `decisions.md`, and `tasks/` associated with this chat (or beside the repository when clearly the active pack for this thread). Classify the chat into exactly one state:

- **State A — No active masterplan:** standalone discussion, pre-planning, or ad-hoc work.
- **State B — Mid-planning:** discussing, drafting, or revising a `masterplan` pack that has not started execution.
- **State C — Mid-execution:** `execute-masterplan` is actively running or partially completed (some tasks merged/completed, in-flight, or pending).

### 3. Evaluate how the ask fits

- **If State A (No active masterplan):**
  - Recommend the right next step based on the `empirical-research` verdict: start `/masterplan` (multi-file/architectural work), handle as a bounded direct change (small, low-risk, aligned), or drop/defer it.
- **If State B (Mid-planning):**
  - Compare the ask against the draft pack's scope, `R#` requirements, `decisions.md`, and `tasks/`. Recommend one option:
    1. **Absorb into current pack** — name the exact requirements, decisions, and tasks to add or amend before finalizing.
    2. **Keep separate (follow-up pack)** — valid idea, but orthogonal to the current pack's scope; avoid bloating the plan.
    3. **Reshape / reject** — per `empirical-research`.
- **If State C (Mid-execution):**
  - Read `masterplan.md` and affected `tasks/` to map completed, in-flight, and pending tasks. Check whether any in-flight task conversation shares affected files, contracts, or assumptions. Recommend one option:
    1. **Plan-level course-correction** — invalidates an in-flight or upcoming task's premise, contract, or goal. Name the affected task IDs; once the user approves, follow [`execute-masterplan`](../execute-masterplan/SKILL.md) (*Handle a plan-level problem*): pause affected tasks, record the decision in `decisions.md`, update affected pack docs, and notify affected task conversations.
    2. **Append as a new task** — fits the current pack's goals and boundaries cleanly without disrupting completed or in-flight work. Name the proposed task slot, prerequisites, and scope.
    3. **Defer to a follow-up pack / issue** — valid idea, but orthogonal to the current execution wave; finish the current pack first rather than churning active work.
    4. **Reshape / reject** — fails `empirical-research`, collides with `NG-*`, or violates `DP-*`.

### 4. Report and wait for user approval

Present one concise intake brief:

- **Empirical-research verdict** (`PROCEED`, `RESHAPE`, `PAUSE / REJECT`, or `DECISION NEEDED`) with goal alignment, principle check, and verified vs. `unproven` evidence.
- **Masterplan state detected:** `none`, `mid-planning (<pack-path>)`, or `mid-execution (<pack-path> — completed / in-flight / pending summary)`.
- **Fit recommendation & options:** concrete impact on tasks/files and one clear recommendation.

Stop and wait for the user's decision before editing application code, modifying `masterplan.md`/`decisions.md`/`tasks/`, pausing tasks, or launching new work.

## Rules

- Never implement changes in the source chat when `send-to` is invoked.
- Never silently guess a target chat when running in a standalone thread with no known parent.
- Never interrupt (`steer` or `restart`) a running target thread during delivery; queue the handoff instead.
- Never mutate code, pack files, or in-flight tasks in Receiver mode without explicit user approval.
