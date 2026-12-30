# Handoff intake template

Use this structure for both direct thread delivery (e.g., `t3_thread_send`) and the copy-paste fallback outside T3 Code. Keep every section concise and factual so the receiving chat can triage immediately without re-asking settled questions.

```markdown
## Incoming handoff — triage before acting

Do **not** implement this yet or edit repository/masterplan files before getting approval.
Follow the `send-to` skill (Receiver mode) and `empirical-research`:
1. Run `empirical-research` against `docs/design-principles.md`, `docs/project-goals.md`, and current repo state (reuse the verified facts below if the repo is still at the same revision).
2. Detect whether this chat is outside a masterplan, mid-planning, or mid-execution, and evaluate how this ask fits.
3. Return the verdict, masterplan-fit recommendation, and options, then wait for user approval.

### Source
- Origin: <side chat / thread link or description>
- Repo / branch / revision: <path, branch, HEAD SHA, or "not inspected">

### Ask
- **Goal:** <underlying problem or outcome the user wants>
- **Tentative approach discussed:** <approach discussed in source chat, or "open">

### Preferences & decisions already stated
- <user constraints or calls made in source chat, or "None">

### Facts already verified in source chat
- <exact file paths, symbols, commands/outputs, or "None verified yet">

### Open questions / worries
- <risks, tradeoffs, or unknowns raised in source chat, or "None">
```
