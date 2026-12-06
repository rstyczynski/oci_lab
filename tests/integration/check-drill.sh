#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
: "${E7_NATIVE_EVIDENCE:?Set the completed run protected raw evidence directory}"
python3 -B "$repo/tests/integration/drill_evidence.py" "$E7_NATIVE_EVIDENCE"
