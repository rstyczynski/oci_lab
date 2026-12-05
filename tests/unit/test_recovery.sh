#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
tf_data=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-recovery-unit.XXXXXXXX")
trap 'rm -rf -- "$tf_data"' EXIT
export TF_DATA_DIR="$tf_data"
terraform -chdir="$repo/infra/lab" init -backend=false -input=false -lockfile=readonly -no-color
terraform -chdir="$repo/infra/lab" test -filter=tests/recovery.tftest.hcl -no-color
