# Engineering Loop Skills

Nine reusable skills that pair a durable judgment and guardrail layer (design principles, measurable project goals, deterministic static checks, and front-door empirical research) with cross-chat handoffs, leveled explanations, single-change verified hotfixes, and multi-task planning and execution in GitHub repositories. The skill files use the shared `SKILL.md` format and run in Codex, Claude Code, or Antigravity.

- [`design-principles`](skills/design-principles/SKILL.md) maintains durable tradeoff rules (`DP-*`) in `docs/design-principles.md`, harvests candidates from past decisions, and tests them with lightweight dilemma evals in `docs/decision-evals.md`.
- [`project-goals`](skills/project-goals/SKILL.md) defines how success is measured for the overall project (`PG-*`), each subsystem (`SG-*`), and explicit non-goals (`NG-*`) in `docs/project-goals.md`.
- [`static-checks`](skills/static-checks/SKILL.md) bootstraps, harvests, and audits stack-agnostic error-only linters, custom self-tested logic invariants (`SC-*`), `scripts/check.sh`, and a plain-English `docs/static-checks.md` ledger so recurring bugs and review blockers fail the build deterministically.
- [`empirical-research`](skills/empirical-research/SKILL.md) runs front-door triage on a new ask or idea before planning: checks alignment against principles and goals, tests the riskiest assumptions with read-only evidence, and returns a proceed, reshape, pause, or decision-needed brief.
- [`send-to`](skills/send-to/SKILL.md) sends an idea or decision from a side chat (`/btw`, `/side`) or separate thread back to its parent chat (or another chosen chat) without implementing it locally; the receiving chat runs `empirical-research` and checks how the ask fits into any active `masterplan` (mid-planning or mid-execution) before editing code or pack files. Works inside T3 Code (direct messaging) and outside T3 Code (copy-paste prompt).
- [`eli`](skills/eli/SKILL.md) explains a concept, feature, or code path at a chosen depth level (`5`, `10`, `15`, `20`, or `25`), deepens progressively on follow-up calls without distorting facts, expands opaque IDs inline (such as `T05: brief description`), runs final prose through `unslop`, and draws supporting visuals via `diagram-design` when helpful.
- [`hotfix`](skills/hotfix/SKILL.md) runs a single-change bug fix or small targeted change directly in the current conversation—no `masterplan` pack or GitHub issue required—while keeping the full quality loop (`scripts/check.sh`, local UI proof, independent review, `pre-merge-gate.sh`, automatic PR creation for review or opt-in auto-merge, and a `static-checks` harvest check).
- [`masterplan`](skills/masterplan/SKILL.md) turns a goal, discussion, or research brief into a lean centralized planning pack (`masterplan.md`, `decisions.md`, `tasks/`) with a Mermaid progress flowchart, brief implementation plans, and independent review gated against your principles and goals.
- [`execute-masterplan`](skills/execute-masterplan/SKILL.md) runs an approved planning pack from start to finish, with one GitHub issue and one conversation per task, independent review, a limit on review rounds, and a deterministic `pre-merge-gate.sh` check before landing pull requests.

## How the loop fits together

```text
docs/design-principles.md + docs/project-goals.md + scripts/check.sh (static-checks)
                                    │
                  ┌─────────────────┴─────────────────┐
                  ▼ (single small fix, no issue)      ▼ (feature / multi-task)
               hotfix                         empirical-research ◄── send-to
     (reproduce → check.sh & local proof              │
      → review → pre-merge-gate.sh)                   ▼
                  │                              masterplan (discuss → draft → harden)
                  │                                   │
                  │                                   ▼
                  │                          execute-masterplan
                  │                (build → check.sh & local proof → review → pre-merge-gate.sh)
                  └─────────────────┬─────────────────┘
                                    ▼
   post-run check-in ──► refresh project-goals + harvest design-principles & static-checks
```

Git-tracked markdown in `docs/` is always the canonical source of truth so principles, goals, and evals stay diffable, auditable, and readable by isolated subagents and worktrees. For multi-repo products, a repo's doc can declare `Parent: <path-or-repo-ref>` pointing to a shared product-level file. When MemPalace is available, `design-principles`, `project-goals`, and `empirical-research` can optionally use it to mine candidate lessons and mirror a short pointer index—if MemPalace and the markdown ever disagree, the markdown wins.

## Seed principles, goals, and static checks, then triage new asks

Start small—3 to 7 sharp tradeoff principles, 2 to 4 critical subsystems, and strict error-only defaults plus 3 to 5 mechanical red lines are enough on day one. Grow them reactively as real decisions, bugs, and corrections happen, and periodically run decision evals and static-check audits.

```text
$design-principles Bootstrap design principles for this repo with a short tradeoff interview.
$project-goals Bootstrap project and subsystem goals for this repo.
$static-checks Bootstrap strict static checks for this repo.
$empirical-research Vet this idea before we start a masterplan: add a local cache for provider search.
```

After a masterplan or execution run lands, close the loop:

```text
$project-goals Review our goals after the billing masterplan and refresh baselines.
$design-principles Harvest candidate principles from C:/work/billing-plan/decisions.md and recent PRs.
$static-checks Harvest mechanical rules from recent PR review blockers and escaped bugs.
$design-principles Run decision evals and flag vague or conflicting principles.
```

## Hand off from a side chat or separate thread

When an idea comes up in a side chat (`/btw`, `/side`) or a separate conversation, invoke `send-to` so the source chat stays read-only and routes the distilled context to the right target chat:

```text
$send-to
$send-to billing-refactor
```

If no target is named, `send-to` defaults to the parent chat when one is known, and asks you to pick when running in a standalone chat. Inside T3 Code it delivers directly (`queue` if the target is running, `auto` if idle); outside T3 Code it outputs a self-contained copy-paste prompt. The receiving chat runs `empirical-research`, checks whether it is outside a masterplan, mid-planning, or mid-execution, and waits for your approval before touching code or pack files.

## Explain at a chosen depth and deepen on demand

When exploring a new concept, feature, or code path, invoke `eli` with one of five consistent levels (`5`, `10`, `15`, `20`, or `25`), then dial the level up on the whole topic or a specific part:

```text
$eli 5
$eli 10 How does the offline sync queue work?
$eli 20 Zoom into conflict resolution.
```

`eli` stays read-only, simplifies by hiding layers without distorting facts, expands opaque IDs inline (`T05: brief description`), runs final prose through `unslop`, and creates supporting visuals with `diagram-design` when a diagram clarifies the explanation.

## Ship a single-change hotfix without a masterplan

For a quick bug fix or small targeted change that does not need a planning pack or GitHub issue, invoke `hotfix` directly in your current chat:

```text
$hotfix Fix the crash when closing the empty filter sheet.
$hotfix Fix header alignment on iOS; review with <model B> and auto-merge when the gate passes.
```

`hotfix` isolates the work on a `hotfix/<slug>` branch, reproduces the bug on base, runs `scripts/check.sh` and captures local before/after UI proof before calling one fresh independent reviewer, verifies the commit with [`pre-merge-gate.sh`](skills/execute-masterplan/scripts/pre-merge-gate.sh), automatically opens a PR for review (or auto-merges when explicitly requested), and asks whether the bug should become a permanent `static-checks` rule.

## Use masterplan as your main entry point

You do not need to invoke the three judgment skills one by one for each feature. Once `docs/design-principles.md` and `docs/project-goals.md` exist in a repo, `masterplan` reads them automatically—and when no prior `empirical-research` brief was supplied, it runs the upfront `empirical-research` triage pass during discussion (or checks unverified alignment and load-bearing premises before drafting). Use standalone `empirical-research` when you want to vet a half-baked idea before deciding whether to plan it at all.

Keep your usual discussion (or an `empirical-research` brief) before generating files, or invoke `masterplan` at the start of the discussion and defer file generation. It reuses context already discussed and skips checks already proven at the same revision.

```text
$masterplan Turn our discussion and findings into a planning pack.
Preserve unresolved questions as open decisions.
Create it in C:/work/my-feature-plan.
```

You can also invoke it at the start of the discussion and defer file generation:

```text
$masterplan Help me plan moving stock reservation into consignment creation.
First investigate and discuss it with me.
Wait until I ask before generating the planning files.
```

Later in that conversation, ask to generate the files:

```text
Generate the planning pack from what we have established.
```

In a new conversation, point it to a previous thread, research brief, or local documents. Resume an existing pack with:

```text
$masterplan resume C:/work/my-feature-plan
```

Before you review a draft, `masterplan` hardens it with read-only checks (safety-fact proofs, throwaway factual scripts, and independent review using [pstack](https://github.com/backnotprop/pstack) skills when installed) that treat `DP-*` violations, unaddressed `NG-*` collisions, and missing `SG-*` non-regression verification as blockers unless `decisions.md` records your explicit override.

## Run a masterplan from start to finish

Once you have reviewed the pack, start the run in the conversation you want to use for coordination:

```text
$execute-masterplan C:/work/my-feature-plan
```

It gives each task a GitHub issue and its own conversation, passes relevant principles and goals in the task brief, and starts tasks as their prerequisites finish. Small questions stay in the task's conversation. Problems that could change the plan come back to the main one.

Tasks follow the planning and build workflow recorded in the pack, including its review and passing rules. Where that workflow leaves a step undefined, the skill's [default review rules](skills/execute-masterplan/references/review-rules.md) apply: run `scripts/check.sh` and capture local before/after visual proof (for UI changes, never committed to git) before review, use one independent reviewer who emits a structured JSON receipt, allow at most three reviews with two fix rounds between them, and pass [the deterministic pre-merge gate](skills/execute-masterplan/scripts/pre-merge-gate.sh) before landing.

One model is enough. To use different models, name them in the request:

```text
$execute-masterplan C:/work/my-feature-plan. Build with <model A> and review with <model B>.
```

The run stops at reviewed pull requests unless you allow merging or the recorded workflow already does. If your agent cannot open conversations itself, it gives you a prompt to paste into each new one.

## Install

Copy or symlink the skill folders you want under `skills/` into the skills directory for your agent. Include their supporting files and directories:

| Agent | Personal skills | Project skills | Invoke |
| --- | --- | --- | --- |
| Codex | `$CODEX_HOME/skills/` (default `~/.codex/skills/`) | `.codex/skills/` | `$design-principles`, `$project-goals`, `$static-checks`, `$empirical-research`, `$send-to`, `$eli`, `$hotfix`, `$masterplan`, `$execute-masterplan` |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` | `/design-principles`, `/project-goals`, `/static-checks`, `/empirical-research`, `/send-to`, `/eli`, `/hotfix`, `/masterplan`, `/execute-masterplan` |
| Antigravity | `~/.gemini/config/skills/` | `.agents/skills/` | `/design-principles`, `/project-goals`, `/static-checks`, `/empirical-research`, `/send-to`, `/eli`, `/hotfix`, `/masterplan`, `/execute-masterplan` |

These files are portable instructions; each agent uses its own tools to carry them out. For isolated independent reviews and decision evals, use a fresh non-fork subagent with no inherited conversation (Claude Code: non-fork `Agent`; Codex: `spawn_agent` with no inherited history; Antigravity: `invoke_subagent`). If isolated subagents are unavailable, report the missing check instead of claiming it happened.

## Project requirements

`design-principles`, `project-goals`, `static-checks`, and `empirical-research` need read access to the target repositories (and write access to `docs/`, `scripts/`, and linter configs when you approve updates). `send-to` works both inside T3 Code (using direct thread listing and messaging when available) and outside T3 Code (falling back to a self-contained copy-paste prompt). `eli` needs read-only access to any files it explains, uses `unslop` (when [pstack](https://github.com/backnotprop/pstack) is installed, or its built-in rules otherwise) for final prose, and uses `diagram-design` when installed (falling back to Mermaid or a table otherwise). When [pstack](https://github.com/backnotprop/pstack) is installed, `empirical-research` selectively prefers `how`, `why`, `benchmark-checklist`, the Prototype playbook, and `blast-radius` (for shared-boundary asks), and `masterplan` prefers `blast-radius`, the Prototype playbook, and `interrogate`/`collaborate` for hardening; both fall back to their own instructions when pstack is absent. `hotfix` needs git, `jq`, and access to `execute-masterplan`'s shared `review-rules.md` and `pre-merge-gate.sh` (plus a PR tool or authenticated `gh` to open/merge PRs when the repo has a remote). `masterplan` also needs a writable output directory. `execute-masterplan` needs an existing pack, an authenticated `gh`, `jq`, GitHub Issues in each task's repository, and whatever the pack's recorded workflow requires.

## Layout

```text
skills/
  design-principles/
    SKILL.md
    references/format.md
  project-goals/
    SKILL.md
    references/format.md
  static-checks/
    SKILL.md
    references/stack-defaults.md
    references/rule-format.md
  empirical-research/
    SKILL.md
  send-to/
    SKILL.md
    references/intake-template.md
  eli/
    SKILL.md
    references/levels.md
  hotfix/
    SKILL.md
  masterplan/
    SKILL.md
    references/pack-format.md
  execute-masterplan/
    SKILL.md
    references/task-brief.md
    references/review-rules.md
    scripts/pre-merge-gate.sh
```

The skills do not modify a project until invoked there.
