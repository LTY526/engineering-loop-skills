# Stack defaults for `static-checks`

Use this reference when bootstrapping a repository. Adapt to the repo's actual toolchain (for example, `bunx` vs. `npx`, `uv` vs. `pip`, XcodeGen vs. SwiftPM). Always configure active lint rules as **errors only—never warnings**.

## Recommended strict presets by stack

| Stack | Strict compiler / typecheck | Recommended error-only linter | Common suppressions to audit |
| --- | --- | --- | --- |
| **TypeScript / JavaScript** | `tsc --noEmit` with `"strict": true`, `"noUncheckedIndexedAccess": true` (when practical) | **Biome** (`biome.json`, preferred for speed & zero-config TS) or **ESLint** (`--max-warnings=0`) with correctness + suspicious rules (`noExplicitAny`, `noFloatingPromises`, `noUnusedVariables`) set to `error` | `eslint-disable`, `biome-ignore`, `@ts-ignore`, `@ts-nocheck`, `@ts-expect-error` without reason |
| **Swift / iOS / macOS** | Swift 6 strict concurrency; `OTHER_SWIFT_FLAGS="-warnings-as-errors"` (or `SWIFT_TREAT_WARNINGS_AS_ERRORS = YES`) | **SwiftLint** (`.swiftlint.yml` with `--strict` so all enabled rules fail as errors; enable safety/correctness opt-in rules like `force_unwrapping`, `force_cast`, `implicitly_unwrapped_optional`, `discarded_notification_center_observer`) + shared design-token drift checker if present | `swiftlint:disable`, `try!` / `as!` outside tests |
| **Python** | `pyright` or `mypy --strict` | **Ruff** (`ruff check`, all selected rule sets fail by default; select `E`, `F`, `B`, `UP`, `S` security basics as appropriate) | `# noqa`, `# type: ignore`, `# pyright: ignore` |
| **Go** | `go vet ./...` | **golangci-lint** (curated safety/error-handling linters: `errcheck`, `govet`, `staticcheck`, `ineffassign`, `unused`; fail on any issue) | `//nolint` |
| **Rust** | `cargo check --all-targets` with `-D warnings` | **Clippy** (`cargo clippy --all-targets -- -D warnings`) | `#[allow(` |
| **Shell / Docker / Config** | `sh -n` / `bash -n`, `xmllint --noout` (when XML exists) | **shellcheck** (`-S warning` fails non-zero), **hadolint** (if Dockerfiles exist) | `# shellcheck disable=` |

## Picking rules for Day 1

Start with **safety and correctness**, not formatting or stylistic preferences:

1. **Always include first:** unhandled errors/promises, unused variables/dead code, unsafe casts/`any`/force-unwraps in production paths, secret/token leaks, and boundary safety checks (path traversal, unvalidated file moves, missing auth).
2. **Defer or skip:** line-length limits, import-order nitpicks, and cosmetic naming rules unless the project already formats automatically on save/CI.
3. **Scope test files intentionally:** production-code bans (such as forbidding `force_unwrapping`, `any`, or `console.log`) often need narrower or separate rules for `tests/` so tests stay ergonomic without weakening production guarantees.

## Default test-hygiene rules (anti-test-bloat)

Include 1–3 mechanical test-hygiene rules in `scripts/check-invariants.*` during bootstrap so agents cannot pad PRs with fake or skipped tests:

- **Block skipped or focused tests:** fail on `.skip(`, `.only(`, `xit(`, `fit(`, `pytest.mark.skip`, or `XCTSkip` without an explicit tracked issue/reason.
- **Block heavy internal mocking outside a designated leaf-replay boundary:**
  - *TypeScript / JavaScript:* ban `mock.module`, `vi.mock`, `jest.mock`, and `spyOn` in integration/server test directories so tests run the real app + in-memory/temp DB + leaf adapter (`FetchLike` / `DownloaderAdapter`).
  - *Swift / iOS:* ban introducing new `Mock*`, `Stub*`, `Fake*`, or `URLProtocol` types outside one designated leaf-replay helper folder (e.g., `Tests/Helpers/` or `UITests/Fixtures/`).
  - *Python:* ban `unittest.mock.patch` on internal application modules outside external HTTP/IO boundaries.
- **Block assertion-less tests:** catch test blocks with zero assertions (`expect`, `XCTAssert`, `#expect`, `assert`) when the linter supports it (for example, Biome/ESLint `noEmpty` / test-assertion rules).

## CI and local execution guidance (quota-aware)

- **Always provide a single local entrypoint (`scripts/check.sh`)** that runs fast static checks first, then build/typecheck, then tests.
- **Respect runner multipliers on private repositories:**
  - Fast static checks (`biome`, `ruff`, `check-invariants`, `audit-drift`, `sh -n`, `tsc`) run in seconds on free Linux runners and are cheap in GitHub Actions.
  - Heavy native macOS/iOS Simulator builds cost 10× runner minutes on private GitHub repos. Unless the repository is public or the user asks for macOS CI, run `xcodebuild` and Simulator tests locally via `scripts/check.sh` and keep GitHub Actions on lightweight Linux checks (or local-only).
- **Serialize single-device resources cleanly with a lockfile:** if parallel worktrees share one local iOS Simulator or database port, wrap only the shared-device step inside `scripts/check.sh` with a portable lock directory (`mkdir "${TMPDIR:-/tmp}/<repo>-sim.lock"`) so static checks and compilation still run in parallel while simulator runs queue safely.
