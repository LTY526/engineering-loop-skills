---
name: planning
description: "Turn an idea into a codebase-grounded spec and ADR, review and repair the plan, walk the user through it, then create a Ready GitHub issue once they approve. Explain unfamiliar platform constraints in terms the developer knows. Never writes production code."
---

# planning

Turns a raw idea into two committed files plus one Ready GitHub issue that only ever *points*
at those files. This skill never touches production code — it produces a reviewed decision
and spec the user has understood and approved, or an unresolved plan with no issue.

Order is fixed and enforced: **the reviewed files are available on `origin/main` before an issue
is labeled Ready.** `build` branches from that ref; a local commit alone does not make its spec
available to the next session.

## Files

- **ADR** — `docs/decisions/<NNNN>-<slug>.md`: the decision and why, alternatives considered,
  consequences. `<NNNN>` = one past the highest existing number in `docs/decisions/` (`0001` if
  none exist).
- **Spec** — `docs/specs/<slug>.md`: goal, acceptance criteria (a checklist, each item concrete
  and testable), scope-out (what this deliberately does not cover).

## Steps

1. **Learn the developer's context once.** Use what the user already said. Otherwise, ask how
   familiar they are with this project's language/platform and which languages or frameworks
   they prefer for architectural analogies. If they want this remembered, save those facts and
   explanation preferences in the personal developer context file: in Codex,
   `$CODEX_HOME/developer-context.md` (default `~/.codex/developer-context.md`); in Claude
   Code, `~/.claude/developer-context.md`. Read it on later planning runs.
   An absent profile or unanswered question does not stop planning. The profile changes how
   findings are explained, never the technical standard used to review the plan.

2. **Confirm the goal, then ground and draft.** Before drafting, restate in a few plain
   sentences the problem, who it serves, and what done looks like, and let the user correct
   it. Ask only questions that only the user can answer and that change what gets built;
   implementation details are yours. If the idea is too vague to restate, interview the user
   (or suggest a grilling skill if one is installed) before drafting.

   If the user supplies a masterplan pack, read its README, HANDOVER, selected task, linked
   decisions, and relevant research. Treat task criteria and implementation guidance as drafts;
   recheck claims against current code. Carry requirement IDs, dependency links, and the source
   pack/task location into the spec as continuation context.
   Update its HANDOVER after significant rounds, including a blocked review or pending approval.
   Once the formal docs and issue exist, link them from the pack. The reviewed spec becomes the
   build contract. Remaining pack tasks stay drafts. The pack can come
   from `masterplan` or be written by hand; it does not require another planning workflow.

   Read the relevant code and existing docs. Docs may be missing or written late; use the
   code and verified platform constraints as the evidence available now. Treat the user's rough implementation idea as a proposal unless they state
   it as a requirement. Draft both files from that evidence. Write them to disk but do **not**
   commit yet.

   If the user brings an exploration branch or handoff, read its note and prototype diff.
   Carry confirmed user decisions into the ADR/spec; mark unresolved ideas as open. Check
   technical claims against the current code. The prototype is evidence, not automatically
   the chosen architecture. Add the branch and commit to the spec when its code may be reused.

3. **Independent review.** Dispatch a fresh subagent with isolated context (Claude Code:
   non-fork `Agent`; Codex: `spawn_agent` with `fork_turns="none"`). It must not inherit
   this conversation. Give it the user's feature goal and constraints, with
   tentative implementation ideas marked as tentative, plus the two file paths and any
   exploration handoff/ref. Do not supply the drafter's preferred verdict. Tell it to
   read the files and relevant code itself:

   > Check whether the spec can be built without inventing behavior and each acceptance
   > criterion is checkable. Do not redesign. A finding blocks only if it is one of: a false
   > premise, a criterion nobody can check, two clauses (or a clause and the goal) that
   > contradict, or behavior the builder would have to invent. Each blocker cites its evidence
   > (file:line, command output, or both conflicting clauses) and the smallest repair,
   > preferably a deletion or a move to scope-out. Anything else, including improvements,
   > uncited concerns and new ideas, is a note and never blocks. Return READY, REVISE (with
   > blockers), or USER DECISION (a product trade-off that evidence cannot settle).

4. **Resolve the review — one repair, one re-review, then stop.** Check each blocker against
   the code; drop any whose evidence does not hold. Repairs shrink the plan: delete, narrow,
   or move to scope-out. Add a requirement only when the user asks. Send the re-review only
   the previous blockers and the file diff; it reports each as resolved or not, and a new
   finding blocks only if the repair itself caused it. There is no third round.

   **If blockers remain after the re-review, or the verdict is USER DECISION, stop.** Commit
   nothing and create no issue. Give the user one plain-language report: what the plan tried,
   why it is stuck, the evidence, and one verdict chosen by what the remaining blockers are:
   - **Needs more context**: code and docs cannot settle it (an unknown requirement, an
     unstated constraint, a product choice). List the exact questions to answer.
   - **Fix a part**: blockers sit in specific clauses and the goal still holds. Name each
     clause, what is wrong with it, and a suggested rewrite. If the part is not central, offer
     to ship the rest with that part as a named follow-up.
   - **Reconsider the idea**: the goal's own premise is false, it conflicts with a hard
     constraint, or the same premise failed twice. Cite that evidence; taste is not enough.

   Recommend the next step and wait for the user before planning again.

   For every material finding shown to the user, explain unfamiliar terms in ordinary language;
   when useful, add a brief analogy from their familiar language/framework and say where the
   analogy stops. Name what the cited file or symbol does, rather than giving its name alone.
   Preserve the reviewer's underlying concern, but do not forward its raw wording as the only
   explanation. If the user explicitly overrules a validated blocker, append a
   `## Verifier objections (overruled by user)` section to the spec with the objection and the
   user's decision. Do not turn optional suggestions into scope without the user's direction.

5. **Walk the user through the plan and get approval.** On READY, or after the resolved
   review, explain in plain language before committing:
   - what will change, in the user's terms;
   - each decision that had a real alternative: the choice, the runner-up, and why;
   - where the plan departs from the user's original idea, and why;
   - each acceptance criterion as one plain sentence, since these are the build's contract;
   - what is out of scope.

   Wait for explicit approval. A requested change that alters the plan's substance goes back
   through step 4's re-review; a wording fix does not.

   **Once approved**, commit the reviewed files:
   ```
   git add docs/decisions/<n>.md docs/specs/<slug>.md
   git commit -m "Add ADR <NNNN> and spec for <slug>"
   git status --porcelain docs/decisions docs/specs
   ```
   Publish them through the repository's normal push or PR/merge flow. If publication awaits
   review, keep the plan pending and do not create or label an issue Ready yet. Once published,
   fetch `origin/main` and confirm both paths can be read from it before creating the issue:
   ```
   git fetch origin main
   git show "origin/main:docs/decisions/<n>.md"
   git show "origin/main:docs/specs/<slug>.md"
   gh issue create --title "<short specific title>" --label ready --body "<see format below>"
   ```

6. **Never build.** If asked to also implement it, decline — hand off to `build` instead. This
   skill's formal output is two committed files and one issue (or an unresolved plan with no
   issue), plus continuation updates to a supplied masterplan pack.

## Issue body format

The issue is a pointer, not a duplicate of the files:

```
## Spec docs touched
- docs/decisions/<NNNN>-<slug>.md
- docs/specs/<slug>.md

## Summary
<one or two sentences — what this is, for the reader who won't open the files>
```

## ADR file format (`docs/decisions/<NNNN>-<slug>.md`)

```
# <NNNN>: <decision title>

## Decision
<what was decided>

## Why
<the reasoning / problem it solves>

## Alternatives considered
- <alternative> — <why not>

## Consequences
<what this commits us to>
```

## Spec file format (`docs/specs/<slug>.md`)

```
# <slug>

## Goal
<why this exists, one or two sentences>

## Acceptance criteria
- [ ] <testable criterion>
- [ ] <testable criterion>

## Scope-out
- <deliberately not covered>
```
