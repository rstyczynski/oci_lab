#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
bash "$repo/tests/smoke/test_e1.sh"
bash -n "$repo/tests/integration/run-e2.sh"
bash -n "$repo/tests/unit/test_e2_lifecycle.sh"
bash "$repo/tests/integration/run-e2.sh" --help
python3 -B - "$repo" <<'PY'
from pathlib import Path
import sys
for name in ('tests/integration/e2_guard.py', 'tests/unit/test_e2_guard.py', 'tests/unit/test_e2_plan.py'):
    compile((Path(sys.argv[1]) / name).read_text(), name, 'exec')
print('E.2 Python syntax passed.')
PY
