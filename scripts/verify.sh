#!/usr/bin/env bash
# Verification gate. Used by the Stop hook (--quick), the gatekeeper and CI (full).
# Exit code 2 = block Claude from finishing and show it the errors.
# It only checks. It never changes source files or lockfiles.
set -u
cd "$(dirname "$0")/.." || exit 2
QUICK="${1:-}"
FAILED=0

run() {
  echo "▶ $*"
  "$@"
}

# Secrets: no .env file may be tracked by git (.env.example is fine)
echo "▶ check that no .env file is tracked"
if ! TRACKED_FILES=$(git ls-files); then
  echo "git ls-files failed, cannot check for tracked .env files." >&2
  FAILED=1
fi
ENV_FILES=$(echo "$TRACKED_FILES" | grep -E '(^|/)\.env(\..+)?$' | grep -v '\.env\.example$')
if [ -n "$ENV_FILES" ]; then
  echo "These .env files are tracked by git. Remove them from the index: $ENV_FILES" >&2
  FAILED=1
fi

# Python checks (one uv project per app). --locked fails if uv.lock is out of date.
for dir in apps/mcp-erp apps/agent-api; do
  echo "── $dir"
  if [ ! -f "$dir/pyproject.toml" ]; then
    echo "$dir/pyproject.toml is missing." >&2
    FAILED=1
    continue
  fi
  (cd "$dir" && run uv run --locked ruff check .) || FAILED=1
  (cd "$dir" && run uv run --locked ruff format --check .) || FAILED=1
  if [ "$QUICK" != "--quick" ]; then
    (cd "$dir" && run uv run --locked mypy .) || FAILED=1
    (cd "$dir" && run uv run --locked pytest) || FAILED=1
  fi
done

# TypeScript checks. "pnpm -r" skips a package without the script, so check that first.
echo "── packages"
echo "▶ check that every package defines the required scripts"
for manifest in packages/*/package.json; do
  for script in build test lint typecheck format:check; do
    if ! grep -q "\"$script\":" "$manifest"; then
      echo "$manifest has no \"$script\" script." >&2
      FAILED=1
    fi
  done
done

# --frozen-lockfile fails if pnpm-lock.yaml is out of date.
if run pnpm install --frozen-lockfile; then
  run pnpm -r typecheck || FAILED=1
  if [ "$QUICK" != "--quick" ]; then
    run pnpm -r lint || FAILED=1
    run pnpm format:check || FAILED=1
    run pnpm -r test || FAILED=1
    run pnpm -r build || FAILED=1
  fi
else
  FAILED=1
fi

if [ "$FAILED" -ne 0 ]; then
  echo "Verification failed – fix the errors above before finishing." >&2
  exit 2
fi
echo "✔ Verification passed"
exit 0
