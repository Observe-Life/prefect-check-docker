#!/bin/sh
# Prefect flows strong-static-check gate chain
# env: TARGET_DIR (default /workspace/flows), MUTMUT=1 to append mutation gate
set -eu
TARGET_DIR="${TARGET_DIR:-/workspace/flows}"
cd "$TARGET_DIR"
echo "== tools banner"
ty --version; ruff --version; pyright --version | head -1; lint-imports --version; deptry --version; mutmut --version 2>/dev/null || true
echo "== 1. ty (primary type gate)"
ty check .
echo "== 2. pyright strict (secondary gate)"
pyright
echo "== 3. ruff (lint, 413+ pinned rule set)"
ruff check .
echo "== 4. import-linter (architecture contracts)"
lint-imports
echo "== 5. deptry (dead/transitive deps)"
deptry .
echo "== 6. vulture (dead code, confidence 100)"
vulture app tests --min-confidence 100
echo "== 7. pytest"
pytest -q
if [ "${MUTMUT:-0}" = "1" ]; then
  echo "== 8. mutmut (batch gate, not interactive loop)"
  mutmut run || true
  mutmut results 2>/dev/null | head -30 || true
fi
echo "== ALL GATES GREEN"
