#!/usr/bin/env bash
# Synthetic native responses qualify the glue only, not live OCI behavior.
set -Eeuo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e2.sh"
test_root=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e2-unit.XXXXXXXX")
trap 'rm -rf -- "$test_root"' EXIT
run_dir="$test_root/run"
mkdir "$run_dir"
run_id=e1-synthetic child=child primary_ad=AD-1 standby_ad=AD-2
primary_id=primary primary_subnet=private1 standby_subnet=private2 guest_timeout=1
printf '%s\n' '{"lab":{"value":{"volume_group_id":"source","replica_id":"replica"}}}' > "$run_dir/outputs.json"
printf '%s\n' '{"shape":"VM.Standard.E5.Flex","ocpus":1,"memory_in_gbs":8}' > "$run_dir/settings.json"
printf '[]\n' > "$run_dir/initial.json"
cloud() {
    printf '%s\n' "$*" >> "$test_root/calls"
    case "$*" in
        'bv volume-group-replica get'*)
            if [[ "${stale:-false}" == true ]]; then
                printf '%s\n' '{"data":{"id":"replica","volume-group-id":"source","availability-domain":"AD-2","lifecycle-state":"AVAILABLE","time-last-synced":"2000-01-01T00:00:00Z"}}'
            else
                printf '%s\n' '{"data":{"id":"replica","volume-group-id":"source","availability-domain":"AD-2","lifecycle-state":"AVAILABLE","time-last-synced":"2099-01-01T00:00:00Z"}}'
            fi ;;
        'bv volume-group create'*|'bv volume-group get'*)
            printf '%s\n' '{"data":{"id":"activated","compartment-id":"child","availability-domain":"AD-2","lifecycle-state":"AVAILABLE","freeform-tags":{"oci-lab-e1-run":"e1-synthetic"},"source-details":{"type":"volumeGroupReplicaId","volume-group-replica-id":"replica"},"volume-ids":["boot"]}}' ;;
        'bv boot-volume list'*)
            printf '%s\n' '{"data":[{"id":"boot","compartment-id":"child","availability-domain":"AD-2","lifecycle-state":"AVAILABLE","volume-group-id":"activated"}]}' ;;
        'compute instance launch'*)
            if ! oci "$@" --help > "$test_root/native-launch-help.txt" 2>&1; then
                cat "$test_root/native-launch-help.txt" >&2
                return 1
            fi
            # Validate the actual launch JSON sent by the glue.
            local args=("$@") index
            for (( index=0; index<${#args[@]}; index++ )); do
                case "${args[index]}" in
                    --agent-config|--source-details|--shape-config|--create-vnic-details|--freeform-tags)
                        jq -e . <<< "${args[index+1]}" >/dev/null ;;
                esac
            done
            printf '%s\n' '{"data":{"id":"standby"}}' ;;
        'compute boot-volume-attachment list'*)
            printf '%s\n' '{"data":[{"instance-id":"standby","boot-volume-id":"boot","lifecycle-state":"ATTACHED"}]}' ;;
        'bv volume-group list'*)
            printf '%s\n' '{"data":[{"id":"activated","display-name":"e1-synthetic-activated","compartment-id":"child","availability-domain":"AD-2","lifecycle-state":"AVAILABLE","freeform-tags":{"oci-lab-e1-run":"e1-synthetic"}}]}' ;;
        'compute instance list'*)
            printf '%s\n' '{"data":[{"id":"standby","display-name":"e1-synthetic-standby","compartment-id":"child","availability-domain":"AD-2","lifecycle-state":"RUNNING","freeform-tags":{"oci-lab-e1-run":"e1-synthetic"}}]}' ;;
        'compute instance terminate'*|'bv volume-group delete'*|'bv boot-volume delete'*) printf '{}\n' ;;
        *) printf 'Unexpected call %s\n' "$*" >&2; return 1 ;;
    esac
}
cloud_list() { cloud "$@"; }
check_vnic() { printf '%s\n' "$*" >> "$test_root/vnics"; }
run_guest_command() {
    [[ "$3" != *sudo* ]] || { printf 'Marker must not require sudo\n' >&2; return 1; }
    [[ "$3" == *'/var/tmp/oci-lab-e2-marker'* ]] || return 1
    if [[ "$2" == marker-write ]]; then
        [[ "$3" == *'umask 077'* && "$3" == *sync* ]] || return 1
    fi
    if [[ "$2" == recovered-marker ]]; then
        if [[ "${mismatch:-false}" == true ]]; then
            printf 'wrong' > "$run_dir/recovered-marker-output"
        else
            cp "$run_dir/marker-expected" "$run_dir/recovered-marker-output"
        fi
    fi
}
sleep() { :; }
e2_verify
e2_cleanup
rg -q '^compute instance terminate --instance-id standby' "$test_root/calls"
rg -q '^bv volume-group delete --volume-group-id activated' "$test_root/calls"
rg -q '^bv boot-volume delete --boot-volume-id boot' "$test_root/calls"
[[ $(rg -c '^primary private1 AD-1 source-' "$test_root/vnics") == 3 ]]
if rg -q 'instance action|instance terminate --instance-id primary' "$test_root/calls"; then
    printf 'Source VM was changed\n' >&2; exit 1
fi
printf 'PASS synthetic activation, source observations, marker and explicit cleanup\n'

# Bash functions called inside `if` suppress errexit, so negative runs use a
# separate strict shell process to exercise the real failure path.
export repo test_root
for scenario in mismatch stale; do
    export scenario
    declare -f cloud cloud_list check_vnic run_guest_command sleep > "$test_root/mocks.sh"
    if bash -Eeuo pipefail -c '
        source "$repo/tests/integration/run-e2.sh"
        source "$test_root/mocks.sh"
        repo=$repo run_dir="$test_root/run" run_id=e1-synthetic child=child primary_ad=AD-1 standby_ad=AD-2
        primary_id=primary primary_subnet=private1 standby_subnet=private2 guest_timeout=1
        mismatch=false stale=false
        if [[ "$scenario" == mismatch ]]; then mismatch=true; else stale=true; fi
        e2_verify
    ' > "$test_root/$scenario.log" 2>&1; then
        printf 'Incorrectly accepted %s\n' "$scenario" >&2; exit 1
    fi
    if [[ "$scenario" == mismatch ]]; then
        rg -q 'recovered marker does not exactly match' "$test_root/$scenario.log"
    else
        rg -q 'no correctly identified replica synced' "$test_root/$scenario.log"
    fi
done
if bash "$repo/tests/integration/run-e2.sh" --fixture /missing > "$test_root/refusal.log" 2>&1; then
    printf 'Accepted implicit execution\n' >&2; exit 1
fi
rg -q 'choose --preflight, --plan-only or an authorized --execute' "$test_root/refusal.log"
printf 'PASS exact-marker mismatch, stale replica and implicit-execution refusal\n'
