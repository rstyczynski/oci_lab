#!/usr/bin/env bash
set -euo pipefail

repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
tf_data=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e1-smoke.XXXXXXXX")
trap 'rm -rf -- "$tf_data"' EXIT
export TF_DATA_DIR="$tf_data"
terraform -chdir="$repo/infra/lab" init -backend=false -input=false -lockfile=readonly -no-color
terraform -chdir="$repo/infra/lab" fmt -check -recursive
terraform -chdir="$repo/infra/lab" validate -no-color
bash -n "$repo/tests/integration/run-e1.sh"
bash -n "$repo/tests/integration/e1_lifecycle.sh"
bash "$repo/tests/integration/run-e1.sh" --help
