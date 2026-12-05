#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
bash "$repo/tests/smoke/test_e1.sh"
bash -n "$repo/tests/integration/run-e3.sh"
bash -n "$repo/tests/integration/e3_execution.sh"
bash -n "$repo/tests/unit/test_e3_execution.sh"
bash "$repo/tests/integration/run-e3.sh" --help
if bash "$repo/tests/integration/run-e3.sh" --execute; then
    printf '%s\n' 'FAIL: mutation without a protected fixture was enabled' >&2
    exit 1
fi
python3 -B - "$repo" <<'PY'
from pathlib import Path
import sys
for name in ('tests/integration/e3_guard.py','tests/unit/test_e3_plan.py'):
    compile((Path(sys.argv[1])/name).read_text(), name, 'exec')
print('E.3 Python syntax passed.')
PY
