#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e1.sh"

scratch=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e1-unit.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
run_dir=$scratch
plan_id=plan child=child standby_group=standby
execution_timeout=1 guest_timeout=0 execution_may_be_active=false

oci_at() { return 0; }
oci_list unused | jq -e '.data == []' >/dev/null
oci_at() { return 7; }
if oci_list unused > "$scratch/failed-list.json"; then
    printf '%s\n' 'Expected OCI list failure to propagate.' >&2
    exit 1
fi
[[ ! -s "$scratch/failed-list.json" ]]

printf '%s\n' '{"data":{"items":[{"owner":"ORACLE","compartment-id":"outside","id":"system"},{"owner":"CUSTOMER","compartment-id":"child","id":"lab"}]}}' > "$scratch/recipes.json"
list_ids "$scratch/recipes.json" | jq -e '. == ["lab"]' >/dev/null

printf '[]\n' > "$scratch/initial.json"
inventory() {
    printf '["residual-resource"]\n' > "$run_dir/$1.json"
}

if (cleanup) > "$scratch/cleanup.log" 2>&1; then
    printf '%s\n' 'Expected cleanup to reject residual inventory.' >&2
    exit 1
fi
grep -q 'residual OCI resource identities' "$scratch/cleanup.log"
jq -e '. == ["residual-resource"]' "$scratch/final.json" >/dev/null
printf '%s\n' 'E.1 residual inventory and catalog checks passed.'

guest_timeout=5
run_id=e1-unit
cloud() {
    case "$2" in
        command)
            printf '%s\n' '{"data":{"id":"guest-command","target":{"instance-id":"guest"}}}' ;;
        command-execution)
            printf '%s\n' '{"data":{"instance-id":"guest","instance-agent-command-id":"guest-command","lifecycle-state":"SUCCEEDED","content":{"output-type":"TEXT","exit-code":0,"text":"exact-marker"}}}' ;;
        *) return 1 ;;
    esac
}
run_guest_command guest read-marker 'cat /var/tmp/.oci-lab-marker'
printf '%s' exact-marker > "$scratch/expected"
cmp "$scratch/expected" "$scratch/read-marker-output"
if (run_guest_command different-guest wrong-target true) > "$scratch/agent.log" 2>&1; then
    printf '%s\n' 'Expected Run Command to reject a mismatched target.' >&2
    exit 1
fi
grep -q 'unexpected target' "$scratch/agent.log"
printf '%s\n' 'E.1 Run Command target and exact output checks passed.'

tenancy=fixture-tenancy
parent=fixture-parent
guard_list() {
    jq -nc --arg tenancy "$tenancy" '{"data":{"items":[{"compartment-id":$tenancy,"lifecycle-state":"ACTIVE","id":"zone"}]}}'
}
guard_region() {
    jq -nc --arg inherited "$assurance_child" --arg tenancy "$tenancy" '
        {"data":{"id":"zone","compartment-id":$tenancy,"security-zone-recipe-id":"recipe",
            "security-zone-target-id":"target","lifecycle-state":"ACTIVE","inherited-by-compartments":[$inherited]}}'
}
assurance_child=another-child
discover_existing_zone
[[ "$create_security_zone" == true ]]
assurance_child=$child
discover_existing_zone
[[ "$create_security_zone" == false && "$existing_zone_id" == zone && "$existing_recipe_id" == recipe ]]
printf '%s
' 'E.1 existing Security Zone discovery checks passed.'
