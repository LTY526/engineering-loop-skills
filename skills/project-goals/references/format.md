# Project goals format

Keep `docs/project-goals.md` concise and concrete so discussions, empirical research, and reviewers can map requirements directly to goal IDs.

```markdown
# Project goals

Parent: <optional path or repo ref to shared product goals; omit if standalone>
Last reviewed: <YYYY-MM-DD>

## Project goals

### PG-01. <Short outcome title>
- **Outcome:** <What success looks like for the user or system.>
- **Measured by:** <Metric, telemetry, test suite, or named human/device check.>
- **Current baseline:** <Observed value with YYYY-MM-DD and source, or `unmeasured`.>
- **Target:** <What counts as meaningful improvement.>
- **Status:** active

## Subsystem goals

### Subsystem: <subsystem-name>

#### SG-<subsystem>-01. <Short outcome or invariant title>
- **Outcome:** <What this subsystem must deliver.>
- **Measured by:** <Exact command, benchmark, query, invariant test, or named human check.>
- **Current baseline:** <Observed value with YYYY-MM-DD and source, or `unmeasured`.>
- **Target:** <Desired state or improvement bar.>
- **Non-regression bar:** <Hard floor or invariant that changes must not violate.>
- **Status:** active

## Explicit non-goals

### NG-01. <What we deliberately do not optimize for right now>
- **Why not now:** <Short rationale.>
- **Revisit when:** <Concrete trigger that would reopen this.>
- **Status:** active
```

When retiring a goal or non-goal, keep its ID under a `## Retired` section (or mark `Status: retired (<YYYY-MM-DD>, <reason>)`) so links in historical masterplans and research briefs remain valid.
