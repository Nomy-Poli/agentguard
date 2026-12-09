#!/usr/bin/env bash
# Verification gate. Used by the Stop hook (--quick) and by the gatekeeper (full).
# Exit code 2 = block Claude from finishing and show it the errors.
set -u
QUICK="${1:-}"
FAILED=0

run() {
  echo "▶ $*"
  if ! "$@"; then FAILED=1; return 1; fi
}

# Python checks (only if a Python project exists)
if ls apps/*/pyproject.toml >/dev/null 2>&1; then
  for dir in apps/*/; do
    if [ -f "$dir/pyproject.toml" ]; then
      (cd "$dir" && run uv run ruff check .) || FAILED=1
      if [ "$QUICK" != "--quick" ]; then
        (cd "$dir" && run uv run pytest -q) || FAILED=1
      fi
    fi
  done
fi

# TypeScript checks (only if the workspace exists)
if [ -f pnpm-workspace.yaml ]; then
  run pnpm -r typecheck
  if [ "$QUICK" != "--quick" ]; then
    run pnpm -r test
  fi
fi

if [ "$FAILED" -ne 0 ]; then
  echo "Verification failed – fix the errors above before finishing." >&2
  exit 2
fi
echo "✔ Verification passed"
exit 0
