# `eli` level rubric

Use these five canonical levels so explanations stay consistent across sessions and scale cleanly when the user dials the level up.

| Level | Alias | Target reader | What to include | What to leave out | Diagram budget (when helpful) |
| --- | --- | --- | --- | --- | --- |
| `5` | L1 | Complete newcomer to the concept | The problem it solves, the single core mechanism, and the visible outcome in everyday words. At most one bounded everyday analogy if literal words still require jargon, with a plain note on where the analogy ends. | Code symbols, file paths, protocol names, edge cases, internal tuning, and multi-layer plumbing. | 3 to 5 nodes, plain everyday labels, one straight flow. |
| `10` | L2 | Familiar with basic software concepts, new to this feature | Main moving parts, how inputs turn into outputs step by step, and essential domain terms defined on first use. | Exact file paths, code syntax, concurrency races, and low-level error handling. | 4 to 6 nodes showing main components and handoffs. |
| `15` | L3 | Working developer learning the system | Real subsystem boundaries, responsibilities, data shapes, key design tradeoffs, the main happy path, and the 1 to 2 most important failure or edge cases. Real module or component names with inline descriptions. | Line-by-line code walk-throughs and minor implementation details. | 5 to 8 nodes (flowchart, sequence, layer stack, or data flow). |
| `20` | L4 | Engineer ready to modify or review the code | Concrete files, types, functions, state transitions, wire or storage contracts, ordering and error paths, and why this design beats alternatives. | Exhaustive corner-case proofs or low-level runtime internals unrelated to the requested scope. | Detailed sequence, state machine, or architecture diagram, or a zoomed diagram of the requested subsystem. |
| `25` | L5 | Deep dive and internals | Full mechanics, invariants, subtle failure modes, concurrency or consistency guarantees, performance and memory characteristics, exact code-level walkthrough, and open risks or unproven assumptions. | Filler summaries of basics already covered at lower levels. | Paired overview plus zoomed detail diagram, or multi-layer diagram showing invariants and failure paths. |

## Factual integrity rule

Lowering the level changes **resolution**, never **truth**:

- Omit whole layers cleanly rather than replacing them with inaccurate stories.
- If a component is asynchronous, stateful, or lossy, do not describe it as instantaneous, stateless, or guaranteed.
- When an analogy is used at level `5` or `10`, immediately state the exact point where the real system differs.

## Inline reference rule

Never assume the reader remembers opaque IDs or shorthand from earlier messages or documents.

- Bad: `After T05 finishes, D02 blocks the web build unless DP-03 is waived.`
- Good: `After (T05: add shared token schema) finishes, (D02: keep app-specific theme presets) blocks the web build unless (DP-03: fail loud on schema mismatch) is waived.`

## Deepening rule

When the user raises the level in the same conversation:

1. Start with a 1 to 2 sentence anchor to what was already covered.
2. Explicitly unpack any simplification that was collapsed at the lower level.
3. Spend 80% or more of the response on the newly unlocked layer or the specific part the user named.
4. Upgrade or zoom the diagram if a visual helps explain the deeper layer.
