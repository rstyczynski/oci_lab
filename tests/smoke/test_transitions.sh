#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
bash "$repo/tests/smoke/test_e3.sh"
bash -n "$repo/tests/integration/check-transitions.sh"
python3 - "$repo/tests/integration/transition_evidence.py" <<'PY'
import ast, pathlib, sys
ast.parse(pathlib.Path(sys.argv[1]).read_text())
PY
for action in create-switchover create-start-drill create-stop-drill; do
    oci disaster-recovery dr-plan-execution "$action" --help >/dev/null
    oci disaster-recovery dr-plan-execution "$action-precheck" --help >/dev/null
done
oci disaster-recovery dr-plan verify --help >/dev/null
printf '%s\n' 'PASS: native transition prerequisites and checker syntax'
