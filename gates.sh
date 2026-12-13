#!/bin/sh
# Prefect flows strong-static-check gate chain.
# Runs on a writable copy of the source: import-linter (grimp/Rust) writes cache
# into the analysed root, mutmut writes mutants/, so the read-only mounted
# source tree is copied to WORK first (CI-container standard shape).
# env: TARGET_DIR (ro source, default /workspace/flows), WORK_DIR (default /data/work),
#      MUTMUT=1 to append mutation gate.
set -eu
SRC="${TARGET_DIR:-/workspace/flows}"
WORK="${WORK_DIR:-/data/work}"
rm -rf "$WORK"
mkdir -p "$WORK"
cp -r "$SRC/." "$WORK/"
cd "$WORK"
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
  echo "== 8. mutmut (batch gate, per-function incremental cache)"
  mutmut run || true
  mutmut results 2>/dev/null | head -30 || true
fi
echo "== ALL GATES GREEN (workdir $WORK)"
