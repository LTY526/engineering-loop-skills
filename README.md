# Engineering Loop Skills

Four reusable skills for exploring, organizing, planning, and building features in a GitHub repository. The skill files use the shared `SKILL.md` format and can run in Codex or Claude Code.

- [`explore`](skills/explore/SKILL.md) builds a small prototype on an isolated branch, refines it through user feedback, and records a handoff.
- [`masterplan`](skills/masterplan/SKILL.md) turns a goal, prior conversation, or research into a local planning pack with task drafts, implementation guidance, execution order, and a maintained handover.
- [`planning`](skills/planning/SKILL.md) turns the agreed direction into a reviewed architecture decision, a testable spec, and a Ready issue.
- [`build`](skills/build/SKILL.md) checks a Ready issue, delegates implementation and independent QA, and prepares a PR with verification evidence.

Use `explore` when trying a feature will clarify its design. Otherwise start with `planning`. The usual path is **explore (optional) → planning → build**. Planning reads the exploration handoff; build can reuse prototype code when it fits the reviewed spec.

For work spanning several tasks or repositories, use **masterplan → planning for each task → build**, or the planning and build workflow you name for the pack. Masterplan creates local drafts and preserves research and decisions across conversations. Planning turns a selected draft into the reviewed ADR, spec, and Ready issue. Masterplan uses its own task format and has no dependency on MZM tooling or pstack. Before you review a draft, it hardens the pack with checks that use pstack skills when they are installed.

## Use masterplan after gathering context

Keep your usual discussion before generating files. Explain the problem, have the agent investigate the code, discuss its findings, and clarify the intended behavior. Then invoke `masterplan` in the same conversation. It uses the context already discussed, so you do not need to repeat it.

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

The agent investigates, answers questions, and identifies missing decisions. It stays in the discussion until you request the files:

```text
Generate the planning pack from what we have established.
```

In a new conversation, point it to the previous thread, research reports, or local documents. It reads the supplied sources and checks relevant claims against the current code. Reading another thread requires the host to expose a thread-reading tool. If the thread is unavailable, supply the relevant findings as text or local documents.

```text
$masterplan Use the findings in thread <thread-id> to create a planning pack
in C:/work/my-feature-plan. Ask about material gaps and record open decisions.
```

Resume an existing pack with:

```text
$masterplan resume C:/work/my-feature-plan
```

It reads the handover, checks the current state, and continues the next authorized step. The pack retains research, decisions, tasks, and verification evidence for later conversations. In Claude Code, use `/masterplan` with the same requests.

## Install

Copy the skill folders you want under `skills/` into the skills directory for your agent. Include their supporting files and directories:

| Agent | Personal skills | Project skills | Invoke |
| --- | --- | --- | --- |
| Codex | `$CODEX_HOME/skills/` (default `~/.codex/skills/`) | `.codex/skills/` | `$explore`, `$masterplan`, `$planning`, `$build` |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` | `/explore`, `/masterplan`, `/planning`, `/build` |

Claude Code's [skill documentation](https://code.claude.com/docs/en/skills) describes those locations and slash commands. These files are portable instructions; each agent uses its own tools to carry them out. For the independent reviews in planning and build, Claude Code uses a fresh, non-fork `Agent` subagent; Codex uses `spawn_agent` with no inherited conversation. If either tool is unavailable, report the missing review step instead of claiming it happened.

## Project requirements

`masterplan` needs access to the source repositories or supplied findings and a writable output directory. It creates local drafts without GitHub access or application changes. Its hardening checks prefer the skills from [pstack](https://github.com/backnotprop/pstack) (`blast-radius`, the Prototype playbook, `interrogate`, `unslop`, and `technical-writing`). Install pstack on a new machine to use them; without it, masterplan runs the checks from its own instructions and reports the missing tools. `explore` needs Git and a branch or worktree for the prototype. `planning` and `build` additionally need an authenticated GitHub CLI (`gh`), an `origin/main` branch, GitHub Issues, and `ready`, `in-progress`, and `blocked` labels. Planning writes decisions under `docs/decisions/` and specs under `docs/specs/`, publishes them to `origin/main`, and only then creates a Ready issue. Build branches from that ref.

## Developer context

Explore or planning can ask once about the developer's familiarity with the project's language and preferred framework analogies. If the developer wants this saved, use `$CODEX_HOME/developer-context.md` (default `~/.codex/developer-context.md`) in Codex or `~/.claude/developer-context.md` in Claude Code. Build reads the same file. It affects explanations, not acceptance criteria, and is not stored in this repository.

## Layout

```text
skills/
  explore/SKILL.md
  masterplan/SKILL.md
  masterplan/references/pack-format.md
  planning/SKILL.md
  build/SKILL.md
```

The skills do not modify a project until invoked there.
