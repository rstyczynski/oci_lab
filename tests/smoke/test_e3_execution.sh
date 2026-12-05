#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
for file in tests/integration/run-e3.sh tests/integration/e3_execution.sh tests/integration/e3_recovery.sh tests/unit/test_e3_execution.sh; do
    bash -n "$repo/$file"
done
bash "$repo/tests/integration/run-e3.sh" --help
if bash "$repo/tests/integration/run-e3.sh" --execute; then
    printf '%s\n' 'FAIL: mutation without a protected fixture was enabled' >&2
    exit 1
fi
printf '%s\n' 'PASS: new execution helper syntax and read-only entry point'
