#!/usr/bin/env bash
set -euo pipefail

# Deterministic pre-merge gate for execute-masterplan.
# Verifies mechanical facts (exact commit match, passing review receipt,
# round cap, no guardrail tampering, zero-quota local UI proof, CI, and
# repo check command) with zero LLM discretion.

REPO=""
REVIEW_JSON=""
PR_NUMBER=""
HEAD_SHA=""
BASE_REF=""
CHECK_CMD=""
UI_PATHS_REGEX='(^|/)(Views|ViewModels|Components|Screens|UI|Pages|Layouts|Styles|Design|web/src|frontend/src)/|\.(tsx|jsx|vue|svelte|css|scss|storyboard|xib)$'
MAX_ROUNDS=3
ALLOW_GUARDRAIL_EDIT=0
ALLOW_GAPS=0
SKIP_CI=0
SKIP_CHECK_CMD=0

usage() {
  cat <<'EOF'
Usage: pre-merge-gate.sh --repo <path> --review-json <path> [options]

Required:
  --repo <path>              Path to the target git repository or worktree
  --review-json <path>       Path to the reviewer's structured JSON verdict receipt

Options:
  --pr <number>              GitHub PR number (uses gh to read live headRefOid, files, diff, and CI)
  --head-sha <sha>           Expected commit SHA when not querying a GitHub PR (defaults to HEAD)
  --base-ref <ref>           Base git ref for diff inspection when --pr is omitted
  --check-cmd <cmd>          Command to run in --repo (defaults to ./scripts/check.sh if present)
  --ui-paths <ere>           Extended regex matching UI file paths that require local visual proof
  --max-rounds <n>           Maximum allowed review rounds (default: 3)
  --allow-guardrail-edit     Permit PR edits to linter configs, check scripts, or lint suppressions
  --allow-gaps               Permit non-empty gaps[] in the review JSON (requires explicit user waiver)
  --skip-ci                  Skip GitHub statusCheckRollup check
  --skip-check-cmd           Skip running the local repo check command
  -h, --help                 Show this help text
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --repo) REPO="${2:-}"; shift 2 ;;
    --review-json) REVIEW_JSON="${2:-}"; shift 2 ;;
    --pr) PR_NUMBER="${2:-}"; shift 2 ;;
    --head-sha) HEAD_SHA="${2:-}"; shift 2 ;;
    --base-ref) BASE_REF="${2:-}"; shift 2 ;;
    --check-cmd) CHECK_CMD="${2:-}"; shift 2 ;;
    --ui-paths) UI_PATHS_REGEX="${2:-}"; shift 2 ;;
    --max-rounds) MAX_ROUNDS="${2:-}"; shift 2 ;;
    --allow-guardrail-edit) ALLOW_GUARDRAIL_EDIT=1; shift ;;
    --allow-gaps) ALLOW_GAPS=1; shift ;;
    --skip-ci) SKIP_CI=1; shift ;;
    --skip-check-cmd) SKIP_CHECK_CMD=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$REPO" ] || [ -z "$REVIEW_JSON" ]; then
  echo "ERROR: --repo and --review-json are required." >&2
  usage >&2
  exit 2
fi

for bin in git jq; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "ERROR: required tool '$bin' is not installed." >&2
    exit 2
  fi
done

if [ -n "$PR_NUMBER" ] && ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: --pr requires the GitHub CLI ('gh') to be installed." >&2
  exit 2
fi

if [ ! -d "$REPO" ] || ! git -C "$REPO" rev-parse --git-dir >/dev/null 2>&1; then
  echo "ERROR: --repo '$REPO' is not a valid git repository." >&2
  exit 2
fi

REPO_ABS="$(cd "$REPO" && pwd -P)"
FAILURES=0

pass() {
  echo "[PASS] $*"
}

info() {
  echo "[INFO] $*"
}

block() {
  echo "[BLOCKED] $*" >&2
  FAILURES=$((FAILURES + 1))
}

# 1. Validate review JSON receipt
if [ ! -f "$REVIEW_JSON" ]; then
  block "Review receipt file not found: $REVIEW_JSON"
  echo "GATE BLOCKED ($FAILURES failure(s))." >&2
  exit 1
fi

if ! jq empty "$REVIEW_JSON" >/dev/null 2>&1; then
  block "Review receipt is not valid JSON: $REVIEW_JSON"
  echo "GATE BLOCKED ($FAILURES failure(s))." >&2
  exit 1
fi

TASK_ID="$(jq -r '.task // empty' "$REVIEW_JSON")"
ROUND="$(jq -r '.round // empty' "$REVIEW_JSON")"
VERDICT="$(jq -r '.verdict // empty' "$REVIEW_JSON")"
REVIEW_SHA="$(jq -r '.headSha // empty' "$REVIEW_JSON")"
GAPS_COUNT="$(jq -r 'if (.gaps | type) == "array" then (.gaps | length) else 0 end' "$REVIEW_JSON")"

if [ -z "$TASK_ID" ]; then
  block "Review receipt missing non-empty 'task' field."
fi

if ! printf '%s' "$ROUND" | grep -Eq '^[0-9]+$' || [ "$ROUND" -lt 1 ]; then
  block "Review receipt 'round' must be a positive integer (got: '${ROUND:-empty}')."
elif [ "$ROUND" -gt "$MAX_ROUNDS" ]; then
  block "Review round $ROUND exceeds maximum allowed rounds ($MAX_ROUNDS)."
else
  pass "Review round $ROUND/$MAX_ROUNDS"
fi

if [ "$VERDICT" = "PASS" ] || [ "$VERDICT" = "PASS with notes" ]; then
  pass "Review verdict: $VERDICT"
else
  block "Review verdict is not passing (got: '${VERDICT:-empty}')."
fi

if [ "$GAPS_COUNT" -gt 0 ] && [ "$ALLOW_GAPS" -eq 0 ]; then
  GAPS_LIST="$(jq -r '.gaps | join("; ")' "$REVIEW_JSON")"
  block "Review receipt records $GAPS_COUNT gap(s) (a gap is never a pass without explicit waiver): $GAPS_LIST"
elif [ "$GAPS_COUNT" -gt 0 ]; then
  info "Review receipt has $GAPS_COUNT gap(s), explicitly waived via --allow-gaps."
else
  pass "No unwaived gaps in review receipt"
fi

if [ -z "$REVIEW_SHA" ] || [ "${#REVIEW_SHA}" -lt 7 ]; then
  block "Review receipt missing valid 'headSha' (got: '${REVIEW_SHA:-empty}')."
fi

# 2. Resolve authoritative head SHA and worktree cleanliness
ACTUAL_HEAD=""
PR_BASE_REF=""
if [ -n "$PR_NUMBER" ]; then
  PR_META="$(cd "$REPO_ABS" && gh pr view "$PR_NUMBER" --json headRefOid,baseRefName,state)"
  ACTUAL_HEAD="$(printf '%s' "$PR_META" | jq -r '.headRefOid // empty')"
  PR_BASE_REF="$(printf '%s' "$PR_META" | jq -r '.baseRefName // empty')"
  PR_STATE="$(printf '%s' "$PR_META" | jq -r '.state // empty')"
  if [ -z "$ACTUAL_HEAD" ]; then
    block "Could not read headRefOid for PR #$PR_NUMBER via gh."
  else
    info "Live PR #$PR_NUMBER state=$PR_STATE head=$ACTUAL_HEAD base=$PR_BASE_REF"
  fi
else
  if [ -n "$HEAD_SHA" ]; then
    ACTUAL_HEAD="$(git -C "$REPO_ABS" rev-parse --verify "${HEAD_SHA}^{commit}" 2>/dev/null || true)"
    if [ -z "$ACTUAL_HEAD" ]; then
      block "Could not resolve --head-sha '$HEAD_SHA' in $REPO_ABS."
    fi
  else
    ACTUAL_HEAD="$(git -C "$REPO_ABS" rev-parse HEAD)"
  fi
fi

if [ -n "$ACTUAL_HEAD" ] && [ -n "$REVIEW_SHA" ]; then
  RESOLVED_REVIEW_SHA="$(git -C "$REPO_ABS" rev-parse --verify "${REVIEW_SHA}^{commit}" 2>/dev/null || printf '%s' "$REVIEW_SHA")"
  if [ "$RESOLVED_REVIEW_SHA" = "$ACTUAL_HEAD" ]; then
    pass "Reviewed SHA matches target head ($ACTUAL_HEAD)"
  else
    block "Review covers $REVIEW_SHA ($RESOLVED_REVIEW_SHA), which does not match target head $ACTUAL_HEAD."
  fi
fi

LOCAL_HEAD="$(git -C "$REPO_ABS" rev-parse HEAD)"
if [ -n "$ACTUAL_HEAD" ] && [ "$LOCAL_HEAD" != "$ACTUAL_HEAD" ]; then
  block "Local checkout HEAD ($LOCAL_HEAD) does not match target head ($ACTUAL_HEAD)."
fi

DIRTY_TRACKED="$(git -C "$REPO_ABS" status --porcelain --untracked-files=no)"
if [ -n "$DIRTY_TRACKED" ]; then
  block "Working tree has uncommitted changes to tracked files in $REPO_ABS."
else
  pass "Working tree has no uncommitted tracked edits"
fi

# 3. Collect changed files and unified diff
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/pre-merge-gate.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

CHANGED_FILES_FILE="$TMP_DIR/changed_files.txt"
DIFF_FILE="$TMP_DIR/pr.diff"
: > "$CHANGED_FILES_FILE"
: > "$DIFF_FILE"

if [ -n "$PR_NUMBER" ]; then
  (cd "$REPO_ABS" && gh pr view "$PR_NUMBER" --json files -q '.files[].path') > "$CHANGED_FILES_FILE"
  if ! (cd "$REPO_ABS" && gh pr diff "$PR_NUMBER") > "$DIFF_FILE" 2>/dev/null; then
    info "gh pr diff unavailable; falling back to local git diff."
    if [ -n "$PR_BASE_REF" ] && git -C "$REPO_ABS" rev-parse --verify "origin/$PR_BASE_REF" >/dev/null 2>&1; then
      git -C "$REPO_ABS" diff --unified=0 "origin/$PR_BASE_REF...$ACTUAL_HEAD" > "$DIFF_FILE"
    elif [ -n "$PR_BASE_REF" ] && git -C "$REPO_ABS" rev-parse --verify "$PR_BASE_REF" >/dev/null 2>&1; then
      git -C "$REPO_ABS" diff --unified=0 "$PR_BASE_REF...$ACTUAL_HEAD" > "$DIFF_FILE"
    fi
  fi
else
  RESOLVED_BASE=""
  if [ -n "$BASE_REF" ]; then
    RESOLVED_BASE="$BASE_REF"
  elif git -C "$REPO_ABS" rev-parse --verify origin/main >/dev/null 2>&1; then
    RESOLVED_BASE="origin/main"
  elif git -C "$REPO_ABS" rev-parse --verify main >/dev/null 2>&1; then
    RESOLVED_BASE="main"
  elif git -C "$REPO_ABS" rev-parse --verify HEAD~1 >/dev/null 2>&1; then
    RESOLVED_BASE="HEAD~1"
  fi

  if [ -n "$RESOLVED_BASE" ] && [ -n "$ACTUAL_HEAD" ]; then
    git -C "$REPO_ABS" diff --name-only "$RESOLVED_BASE...$ACTUAL_HEAD" > "$CHANGED_FILES_FILE"
    git -C "$REPO_ABS" diff --unified=0 "$RESOLVED_BASE...$ACTUAL_HEAD" > "$DIFF_FILE"
  else
    block "Could not determine base ref for diff inspection (pass --base-ref or --pr)."
  fi
fi

# 4. Zero-GitHub-quota check: block committing evidence/audit artifacts to git
COMMITTED_EVIDENCE="$(grep -E '(^|/)(\.?evidence|\.audit)/' "$CHANGED_FILES_FILE" || true)"
if [ -n "$COMMITTED_EVIDENCE" ]; then
  block "Evidence/audit files must remain local and never be committed to git: $(printf '%s' "$COMMITTED_EVIDENCE" | tr '\n' ' ')"
else
  pass "No evidence/ or .audit/ files committed in PR diff"
fi

# 5. Guardrail tampering & lint suppression check
if [ "$ALLOW_GUARDRAIL_EDIT" -eq 0 ]; then
  GUARDRAIL_REGEX='(^|/)scripts/check\.sh$|(^|/)scripts/check-invariants\.[^/]+$|(^|/)docs/static-checks\.md$|(^|/)biome\.jsonc?$|(^|/)\.eslintrc(\.[^/]+)?$|(^|/)eslint\.config\.[^/]+$|(^|/)\.swiftlint\.yml$|(^|/)ruff\.toml$|(^|/)\.golangci\.ya?ml$|(^|/)\.pre-commit-config\.ya?ml$'
  TAMPERED_FILES="$(grep -E "$GUARDRAIL_REGEX" "$CHANGED_FILES_FILE" || true)"
  if [ -n "$TAMPERED_FILES" ]; then
    block "PR modifies guardrail/linter file(s) without --allow-guardrail-edit: $(printf '%s' "$TAMPERED_FILES" | tr '\n' ' ')"
  else
    pass "No unauthorized edits to guardrail/linter config files"
  fi

  SUPPRESSION_HITS="$(awk '
    /^\+\+\+ b\// {
      file = substr($0, 7)
      skip = (file ~ /\.(md|txt)$/ || file ~ /^docs\//)
      next
    }
    /^\+[^+]/ && !skip {
      line = substr($0, 2)
      if (line ~ /(eslint-disable|biome-ignore|swiftlint:disable|@ts-ignore|@ts-nocheck|#[[:space:]]*noqa([^a-zA-Z0-9_]|$)|#[[:space:]]*type:[[:space:]]*ignore|#[[:space:]]*pyright:[[:space:]]*ignore|\/\/[[:space:]]*nolint|#\[allow\(|shellcheck[[:space:]]+disable=)/) {
        print file ": " line
      }
    }
  ' "$DIFF_FILE" || true)"

  if [ -n "$SUPPRESSION_HITS" ]; then
    block "PR adds lint/type suppression comment(s) without --allow-guardrail-edit:"
    printf '%s\n' "$SUPPRESSION_HITS" | head -n 10 >&2
  else
    pass "No new lint/type suppression comments added"
  fi
else
  info "Guardrail edit check waived via --allow-guardrail-edit."
fi

# 6. Local UI proof verification (strictly local, never tracked in git)
UI_CHANGED_FILES="$(grep -E "$UI_PATHS_REGEX" "$CHANGED_FILES_FILE" || true)"
EVIDENCE_LIST_FILE="$TMP_DIR/evidence_files.txt"
jq -r 'if (.evidenceFiles | type) == "array" then .evidenceFiles[] else empty end' "$REVIEW_JSON" > "$EVIDENCE_LIST_FILE"
EVIDENCE_COUNT="$(wc -l < "$EVIDENCE_LIST_FILE" | tr -d ' ')"

if [ -n "$UI_CHANGED_FILES" ]; then
  if [ "$EVIDENCE_COUNT" -eq 0 ]; then
    block "UI files changed ($(printf '%s' "$UI_CHANGED_FILES" | head -n 5 | tr '\n' ' ')) but review receipt lists no local evidenceFiles."
  fi
fi

VALID_MEDIA_REGEX='\.(png|jpe?g|webp|gif|mp4|mov|webm|html|svg)$'
MEDIA_EVIDENCE_COUNT=0
while IFS= read -r ev_path; do
  [ -z "$ev_path" ] && continue
  if [ ! -f "$ev_path" ]; then
    block "Listed evidence file does not exist: $ev_path"
    continue
  fi
  if [ ! -s "$ev_path" ]; then
    block "Listed evidence file is empty: $ev_path"
    continue
  fi

  # Ensure the evidence file is NOT tracked in the target git repository
  ev_dir="$(cd "$(dirname "$ev_path")" && pwd -P)"
  ev_abs="$ev_dir/$(basename "$ev_path")"
  case "$ev_abs" in
    "$REPO_ABS"/*)
      ev_rel="${ev_abs#"$REPO_ABS"/}"
      if git -C "$REPO_ABS" ls-files --error-unmatch "$ev_rel" >/dev/null 2>&1; then
        block "Evidence file is tracked in git (must stay local/untracked): $ev_rel"
      fi
      ;;
  esac

  ev_lower="$(printf '%s' "$ev_path" | tr '[:upper:]' '[:lower:]')"
  if printf '%s' "$ev_lower" | grep -Eq "$VALID_MEDIA_REGEX"; then
    MEDIA_EVIDENCE_COUNT=$((MEDIA_EVIDENCE_COUNT + 1))
  fi
done < "$EVIDENCE_LIST_FILE"

if [ -n "$UI_CHANGED_FILES" ]; then
  if [ "$MEDIA_EVIDENCE_COUNT" -eq 0 ] && [ "$EVIDENCE_COUNT" -gt 0 ]; then
    block "UI files changed, but none of the listed evidenceFiles are visual media (.png/.jpg/.webp/.mp4/.mov/.webm/.html/.svg)."
  elif [ "$MEDIA_EVIDENCE_COUNT" -gt 0 ]; then
    pass "Local UI visual proof verified ($MEDIA_EVIDENCE_COUNT untracked file(s))"
  fi
elif [ "$EVIDENCE_COUNT" -gt 0 ]; then
  pass "Listed local evidence files verified ($EVIDENCE_COUNT file(s))"
else
  pass "No UI files changed; visual proof not required"
fi

# 7. GitHub CI status checks (when --pr is provided)
if [ -n "$PR_NUMBER" ] && [ "$SKIP_CI" -eq 0 ]; then
  CI_JSON="$(cd "$REPO_ABS" && gh pr view "$PR_NUMBER" --json statusCheckRollup)"
  CI_COUNT="$(printf '%s' "$CI_JSON" | jq '.statusCheckRollup | length')"
  if [ "$CI_COUNT" -eq 0 ]; then
    info "GitHub CI: no status checks configured on PR #$PR_NUMBER."
  else
    BAD_CI="$(printf '%s' "$CI_JSON" | jq -r '
      .statusCheckRollup[] |
      if .__typename == "StatusContext" then
        select(.state != "SUCCESS") | "\(.context): \(.state)"
      else
        select(.status != "COMPLETED" or (.conclusion != "SUCCESS" and .conclusion != "NEUTRAL" and .conclusion != "SKIPPED")) |
        "\(.name): status=\(.status) conclusion=\(.conclusion // "none")"
      end
    ')"
    if [ -n "$BAD_CI" ]; then
      block "GitHub CI checks not passing on PR #$PR_NUMBER:"
      printf '%s\n' "$BAD_CI" >&2
    else
      pass "GitHub CI checks passing ($CI_COUNT check(s))"
    fi
  fi
elif [ "$SKIP_CI" -eq 1 ]; then
  info "GitHub CI check skipped via --skip-ci."
fi

# 8. Deterministic repository check command
if [ "$SKIP_CHECK_CMD" -eq 0 ]; then
  if [ -n "$CHECK_CMD" ]; then
    info "Running check command: $CHECK_CMD"
    if (cd "$REPO_ABS" && bash -lc "$CHECK_CMD"); then
      pass "Check command succeeded ($CHECK_CMD)"
    else
      block "Check command failed ($CHECK_CMD)"
    fi
  elif [ -f "$REPO_ABS/scripts/check.sh" ]; then
    info "Running ./scripts/check.sh"
    if (cd "$REPO_ABS" && bash "./scripts/check.sh"); then
      pass "./scripts/check.sh succeeded"
    else
      block "./scripts/check.sh failed"
    fi
  else
    info "No scripts/check.sh found in $REPO_ABS (bootstrap one with static-checks or pass --check-cmd)."
  fi
else
  info "Local check command skipped via --skip-check-cmd."
fi

if [ "$FAILURES" -gt 0 ]; then
  echo "GATE BLOCKED for task ${TASK_ID:-unknown} @ ${ACTUAL_HEAD:-unknown} ($FAILURES failure(s))." >&2
  exit 1
fi

echo "GATE PASSED for task ${TASK_ID:-unknown} @ ${ACTUAL_HEAD:-unknown}."
exit 0
