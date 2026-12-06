#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e3.sh"
run_dir=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e3-restate.XXXXXXXX")
trap 'rm -rf -- "$run_dir"' EXIT
run_id=run child=child guest_timeout=2 mode=success
set_stage() { :; }
output_id() { case "$1" in standby_group_id) printf destination;; failover_plan_id) printf plan;; *) return 1;; esac; }
reset_fixture() {
    rm -f "$run_dir/reset" "$run_dir/trace"
    printf execution > "$run_dir/failover-execution.id"
    printf '{"data":{"id":"execution","plan-id":"plan","dr-protection-group-id":"destination","lifecycle-state":"SUCCEEDED"}}' > "$run_dir/failover-execution.json"
}
cloud() {
    case "$1 $2 $3" in
        'disaster-recovery dr-protection-group get')
            local state=NEEDS_ATTENTION owner=run peer=source reason='Failover DR Plan Execution [execution] requires manual restate for DR Protection Group [destination]'
            [[ ! -f "$run_dir/reset" && "$mode" != active ]] || state=ACTIVE
            [[ "$mode" != foreign ]] || owner=foreign
            [[ "$mode" != peer ]] || peer=foreign
            [[ "$mode" != unknown ]] || reason='unknown failure'
            [[ "$mode" != truncated ]] || reason='1. Failover DR Plan Execution [execution] requires manual restate for DR Protection Group [ocid1.drprotectiongroup.truncated'
            [[ "$mode" != wrong-execution-reason ]] || reason='Failover DR Plan Execution [foreign] requires manual restate'
            jq -nc --arg state "$state" --arg owner "$owner" --arg peer "$peer" --arg reason "$reason" '{etag:"fresh",data:{id:"destination","compartment-id":"child","peer-id":$peer,role:"PRIMARY","lifecycle-state":$state,"life-cycle-details":$reason,"freeform-tags":{"oci-lab-e1-run":$owner}}}' ;;
        'disaster-recovery dr-protection-group update-role')
            [[ "$*" == *'--role PRIMARY'* && "$*" == *'--if-match fresh'* && "$*" == *'--wait-for-state FAILED'* && "$*" == *'--wait-for-state CANCELED'* && "$*" == *'--wait-for-state NEEDS_ATTENTION'* ]] || return 1
            printf reset > "$run_dir/reset"
            local status=SUCCEEDED id=destination
            [[ "$mode" != reset-failed ]] || status=FAILED
            [[ "$mode" != wrong-resource ]] || id=foreign
            jq -nc --arg state "$status" --arg id "$id" '{data:{status:$state,"operation-type":"UPDATE_ROLE_DR_PROTECTION_GROUP",resources:[{identifier:$id}]}}' ;;
        *) return 1 ;;
    esac
}
reset_fixture
e3_prepare_group_for_disassociation destination source
[[ -f "$run_dir/reset" ]]
mode=truncated;reset_fixture
e3_prepare_group_for_disassociation destination source
[[ -f "$run_dir/reset" ]]
mode=active;reset_fixture
e3_prepare_group_for_disassociation destination source
[[ ! -f "$run_dir/reset" ]]
for mode in foreign peer unknown reset-failed wrong-resource failed-execution missing-execution wrong-execution-reason wrong-destination; do
    reset_fixture
    case "$mode" in
        failed-execution) jq '.data."lifecycle-state"="FAILED"' "$run_dir/failover-execution.json" > "$run_dir/tmp"; mv "$run_dir/tmp" "$run_dir/failover-execution.json" ;;
        missing-execution) rm "$run_dir/failover-execution.id" ;;
        wrong-destination) output_id() { printf foreign; } ;;
    esac
    if (e3_prepare_group_for_disassociation destination source) > "$run_dir/$mode.log" 2>&1; then
        printf 'FAIL: accepted %s\n' "$mode" >&2; exit 1
    fi
done
printf '{"data":{"status":"FAILED","operation-type":"DISASSOCIATE_DR_PROTECTION_GROUP","resources":[{"identifier":"destination"}]}}' > "$run_dir/request.json"
if (e3_require_work_request "$run_dir/request.json" destination DISASSOCIATE_DR_PROTECTION_GROUP) > "$run_dir/failed-disassociate.log" 2>&1; then
    printf '%s\n' 'FAIL: accepted failed disassociation'; exit 1
fi
printf '%s\n' 'PASS: guarded post-failover restate, active no-op and ownership/peer/execution/terminal-state rejection'
# Exercise the real two-group cleanup entry point: settle destination first.
(
    mode=success; reset_fixture
    output_id() { case "$1" in standby_group_id) printf destination;; failover_plan_id) printf plan;; *) return 1;; esac; }
    eval "$(declare -f cloud | sed '1s/cloud/cloud_fixture/')"
    state_ids() { printf '{"oci_disaster_recovery_dr_protection_group.primary[0]":"source","oci_disaster_recovery_dr_protection_group.standby[0]":"destination"}'; }
    cloud_list() { printf '{"data":{"items":[]}}'; }
    e3_archive_logs() { printf 'archive\n' >> "$run_dir/trace"; }
    cloud() {
        if [[ "$1 $2 $3" == 'disaster-recovery dr-protection-group get' ]]; then
            local id= peer
            while (( $# )); do if [[ "$1" == --dr-protection-group-id ]]; then shift; id=$1; fi; shift; done
            if [[ "$id" == source ]]; then
                peer=destination
                [[ ! -f "$run_dir/disassociated" ]] || peer=
                jq -nc --arg peer "$peer" '{etag:"fresh",data:{id:"source","compartment-id":"child","peer-id":(if $peer=="" then null else $peer end),role:"PRIMARY","lifecycle-state":"ACTIVE","freeform-tags":{"oci-lab-e1-run":"run"}}}'
            elif [[ -f "$run_dir/disassociated" ]]; then
                cloud_fixture disaster-recovery dr-protection-group get | jq '.data."peer-id"=null'
            else cloud_fixture disaster-recovery dr-protection-group get; fi
        elif [[ "$1 $2 $3" == 'disaster-recovery dr-protection-group disassociate' ]]; then
            [[ -f "$run_dir/reset" && $(head -1 "$run_dir/trace") == archive ]] || return 1
            touch "$run_dir/disassociated"
            printf 'disassociate\n' >> "$run_dir/trace"
            printf '{"data":{"status":"SUCCEEDED","operation-type":"DISASSOCIATE_DR_PROTECTION_GROUP","resources":[{"identifier":"source"}]}}'
        else cloud_fixture "$@"; fi
    }
    e3_archive_and_disassociate
    [[ $(cat "$run_dir/trace") == $'archive\ndisassociate' ]]
)
printf '%s\n' 'PASS: both peers settled after archiving and before first disassociation'
