#!/usr/bin/env bash
# Read-only A3 evidence qualification after the documented native E.4 journey.
set -euo pipefail
: "${E4_NATIVE_EVIDENCE:?Set E4_NATIVE_EVIDENCE to the protected completed native evidence directory}"
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
python3 -B "$repo/tests/integration/transition_evidence.py" journey "$E4_NATIVE_EVIDENCE"
