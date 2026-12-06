#!/usr/bin/env bash
set -euo pipefail
cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
for script in infra/lab/marker-start.sh tests/integration/check-drill.sh; do bash -n "$script"; done
bash infra/lab/unattended-drill.sh --check
python3 - <<'PY'
import ast
from pathlib import Path
for p in ['infra/lab/marker_publisher.py','tests/integration/drill_evidence.py','tests/integration/drill_timing.py','tests/integration/drill_negative_evidence.py']:
    ast.parse(Path(p).read_text())
PY
