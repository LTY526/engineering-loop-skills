# Design principles and decision evals format

## `docs/design-principles.md`

Keep the file concise so any session, reviewer, or subagent can read it in full without searching or summarizing.

```markdown
# Design principles

Parent: <optional path or repo ref to shared product principles; omit if standalone>
Last reviewed: <YYYY-MM-DD>

## Conflict priority

When two principles pull in opposite directions, resolve in this order:
1. <Highest-priority group or IDs, e.g. Data safety and correctness (DP-01, DP-02)>
2. <Next tier, e.g. Simplicity and local operability (DP-03, DP-04)>
3. <Lowest tier, e.g. Convenience and ergonomics (DP-05)>

If two principles in the same tier conflict, or a proposed change requires breaking a principle outside its escape hatch, stop and escalate to the user as an explicit decision.

## Principles

### DP-01. <Short imperative title>
- **Tradeoff:** Prefer <X> over <Y>.
- **Why:** <One or two sentences explaining the durable reason in this project.>
- **Except when:** <Concrete condition that permits choosing Y.>
- **Anti-example:** <A realistic violation a reviewer can recognize immediately.>
- **Status:** active

### DP-02. <Short imperative title>
- **Tradeoff:** Prefer <X> over <Y>.
- **Why:** <Durable reason.>
- **Except when:** <Concrete escape hatch.>
- **Anti-example:** <Realistic violation.>
- **Status:** active
```

When retiring or replacing a principle, keep its ID in place under a `## Retired` section (or change `Status:` to `superseded by DP-XX (<YYYY-MM-DD>)`) so historical `decisions.md` and `reviews/` links stay intact.

## `docs/decision-evals.md`

Store 5–10 real dilemmas from the project's history. Write each `Scenario` and `Options` neutrally so the scenario does not telegraph the expected answer when stripped for evaluation.

```markdown
# Decision evals

Real past tradeoffs used to test whether `docs/design-principles.md` (and `docs/project-goals.md`) steer a fresh agent to the same decision the owner makes.

## EVAL-01. <Short dilemma title>
- **Context / Scenario:** <Neutral description of the situation, constraints, and facts available at the time.>
- **Options:**
  - **A:** <Viable option A>
  - **B:** <Viable option B>
  - **C:** <Optional viable option C>

<!-- Evaluator ground truth: strip everything below this line before sending to the test subagent. -->
- **Expected choice:** <A | B | C | ESCALATE>
- **Expected citations:** <DP-01, SG-sync-01, etc.>
- **Why:** <One or two sentences explaining why this was the right call.>
- **Source:** <Commit, PR, masterplan decisions.md ID, or date.>
```
