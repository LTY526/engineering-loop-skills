---
name: eli
description: "Explain a concept, feature, architecture, or piece of code at a chosen depth level (5, 10, 15, 20, or 25) and progressively deepen on follow-up calls without distorting facts. Applies unslop to final prose, expands opaque IDs inline (for example T05: brief description), and creates supporting visuals with diagram-design when a diagram clarifies the explanation."
---

# eli

Explain any concept, system, feature, or code path at a consistent depth level (`5`, `10`, `15`, `20`, or `25`), and let the user dial the level up on the whole topic or one specific part.

This skill is read-only toward application repositories. Never edit project source code or start implementation when invoked.

```text
$eli 5
$eli 10 How does the offline sync queue work?
$eli 20 Zoom into conflict resolution.
$eli 25 Walk through the retry state machine and failure modes.
```

Claude Code and Antigravity use `/eli` with the same requests.

## Workflow

### 1. Resolve the level and scope

Read [the level rubric](references/levels.md) and map the user's request to one of the five canonical levels:

- `5` (L1: core intuition)
- `10` (L2: working mental model)
- `15` (L3: system and architecture)
- `20` (L4: implementation and mechanics)
- `25` (L5: deep dive and internals)

Mapping rules:

- Accept `5`, `10`, `15`, `20`, `25`, or `L1` through `L5`.
- Map any other number to the nearest band (`<=7` -> `5`, `8..12` -> `10`, `13..17` -> `15`, `18..22` -> `20`, `>=23` -> `25`).
- If the user omits a number: default to `10` on the first explanation in a chat, or step up by `+5` (capped at `25`) when deepening a prior `eli` explanation.
- Check whether the user wants the whole topic or a specific sub-area (for example, `/eli 20 on token refresh`). Stay focused on the requested scope.

### 2. Verify facts before explaining

- When explaining code, features, or plans in a repository, inspect the actual files, symbols, or docs read-only first. Never guess behavior from filenames or memory.
- Separate verified behavior from unproven assumptions. If something cannot be verified from available files or context, state that plainly.

### 3. Draft at the exact target level

Follow the depth, vocabulary, and inclusion rules for the chosen level in [the level rubric](references/levels.md):

- **Never sacrifice factual accuracy at low levels.** Simplify by hiding layers and omitting secondary details, never by inventing a false mechanism or reversing cause and effect. If an important caveat is omitted at level `5` or `10`, add one short sentence noting what was left out for deeper levels.
- **No bare opaque IDs or shorthand.** Never write bare identifiers like `(T05)`, `D02`, `DP-03`, `SG-sync-01`, or `PR #14`. Always expand them inline with a brief plain-language gloss, such as `(T05: add token schema)` or `DP-03: fail loud on schema mismatch`, even on repeat mentions when the reader would otherwise have to scroll back.
- **Progressive deepening on follow-up calls.** When `eli` was already used earlier in this conversation at a lower level:
  1. Do not re-explain from scratch. Anchor in one or two sentences to what the earlier explanation established.
  2. Call out any simplification from the lower level that is now being unpacked (for example, "At level 5 we treated validation and saving as one step. In reality they run in two phases because...").
  3. Deliver the newly unlocked details for the whole topic or only the specific sub-area requested.

### 4. Add a visual with `diagram-design` when it helps

Ask first: would the reader understand this faster from a diagram than from clean prose or a small table? If no, skip the diagram.

When a diagram adds real clarity (flows, sequences, architectures, state transitions, layered boundaries, or zoomed-in subsystems):

- Use the installed `diagram-design` skill and follow its layout and complexity rules (choose the right semantic pattern and visual type, load its type reference, and stay within its complexity budget). Skip its interactive style-guide onboarding and pre-draw confirmation pauses during `eli`: reuse any existing project `.diagram-design` profile, otherwise use the active or default skin and render immediately in the same turn.
- Match diagram depth to the requested level:
  - `5`: 3 to 5 nodes, everyday plain labels, one clean flow.
  - `10`: 4 to 6 nodes showing main components and handoffs.
  - `15`: 5 to 8 nodes showing real subsystem names, data flow, or key branches.
  - `20` and `25`: detailed sequence, state machine, architecture, or paired overview plus zoomed detail covering contracts and failure paths.
- When deepening from an earlier `eli` call, upgrade or zoom the diagram to match the new level rather than repeating the earlier simple diagram.
- Display the visual properly for the host: inside T3 Code, pass the self-contained HTML to `html_preview` and then `html_render` so it renders inline (never write into the application repo unless asked; use a scratch or artifact path). Outside T3 Code, save and link the HTML file.
- If `diagram-design` is not installed in the current environment, fall back to a concise Mermaid diagram or compact table.

### 5. Edit final prose with `unslop`

Before delivering the answer, run the final explanation through `unslop`:

- When pstack's `unslop` skill is installed, load and apply its rules to the final prose.
- Otherwise apply these core rules directly:
  - Use sentence case headings, straight quotes, and no decorative emojis.
  - Use active voice, plain words (`use` instead of `utilize` or `leverage`), and one idea per sentence.
  - Cut AI filler and buzzwords (`crucial`, `delve`, `enhance`, `landscape`, `pivotal`, `showcase`, `underscore`, `it is important to note`, `in order to`).
  - Do not use em dashes, en dashes, or hyphens as dashes. Use periods or commas instead. Keep the inline ID format `(T05: brief description)` when citing identifiers.
  - Cut chatbot openers and closers (`Great question!`, `I hope this helps!`, `Let me know if...`).
  - Avoid abstract metaphor nouns (`substrate`, `scaffolding`, `paradigm`, `surface`, `flywheel`, `north star`) and personified code. At levels `5` and `10` only, one explicit, clearly bounded everyday analogy is allowed when literal wording alone still requires jargon, and you must state where the analogy stops.

## Output format

Keep the response structured and predictable across levels:

1. **Level header:** one short line naming the active level and scope (for example, `Level 10: offline sync queue` or `Level 20: conflict resolution in offline sync`).
2. **Explanation:** clear, unslopped prose tuned to the target level, with all IDs and terms glossed inline.
3. **Diagram** (only when helpful): rendered via `diagram-design` (or fallback).
4. **Omitted for deeper levels** (optional, 1 to 3 short bullets for levels `5` to `20`): concrete parts the user can ask to deepen next (for example, `Ask for /eli 15 or /eli 20 on retry ordering, conflict merging, or storage limits.`).
