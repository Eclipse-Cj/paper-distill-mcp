#!/usr/bin/env bash
# scripts/check.sh: the same checks CI runs, from a fresh clone, offline.
# Uses a throwaway data dir, never the real PAPER_DISTILL_DATA_DIR.
set -euo pipefail
cd "$(dirname "$0")/.."

PY="${PYTHON:-python3}"
VENV="${CHECK_VENV:-.venv}"

if [ ! -x "$VENV/bin/python" ]; then
  "$PY" -m venv "$VENV"
  "$VENV/bin/pip" install -q --upgrade pip
fi
"$VENV/bin/pip" install -q -e .

DATA_DIR="$(mktemp -d)"
trap 'rm -rf "$DATA_DIR"' EXIT
export PAPER_DISTILL_DATA_DIR="$DATA_DIR"

"$VENV/bin/python" tests/test_mcp_smoke.py
"$VENV/bin/python" tests/test_security.py
echo "check.sh: all checks passed"
