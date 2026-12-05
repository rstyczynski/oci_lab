#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e3.sh"
source "$repo/tests/integration/e3_execution.sh"
run_dir=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e3-execution.XXXXXXXX")
trap 'rm -rf -- "$run_dir"' EXIT
run_id=e1-synthetic
mode=success
plan_poll_seconds=0
guest_timeout=2
output_id() {
    case "$1" in failover_plan_id) printf plan ;; standby_group_id) printf standby ;; *) return 1 ;; esac
}
set_stage() { printf '%s\n' "$1" >> "$run_dir/test-stages"; }
cloud() {
    if [[ "$1 $2 $3" == 'disaster-recovery dr-plan get' ]]; then
        local id=plan
        [[ "$mode" != bad-plan ]] || id=foreign
        printf '{"data":{"id":"%s","dr-protection-group-id":"standby","type":"FAILOVER","lifecycle-state":"ACTIVE"}}\n' "$id"
        [[ "$mode" != plan-api-failed ]] || return 1
    elif [[ "$1 $2 $3" == 'disaster-recovery dr-plan-execution get' ]]; then
        local state=SUCCEEDED plan_id=plan group_id=standby
        case "$mode" in failed) state=FAILED ;; bad-execution) plan_id=foreign ;; bad-group) group_id=foreign ;; timeout) state=IN_PROGRESS ;; esac
        printf '{"data":{"id":"execution","plan-id":"%s","dr-protection-group-id":"%s","lifecycle-state":"%s"}}\n' "$plan_id" "$group_id" "$state"
        [[ "$mode" != poll-api-failed ]] || return 1
    elif [[ "$1 $2 $3" == 'disaster-recovery dr-plan-execution create-failover' || "$1 $2 $3" == 'disaster-recovery dr-plan-execution create-failover-precheck' ]]; then
        printf '%s\n' "$*" >> "$run_dir/submitted"
        printf '%s\n'  '{"data":{"id":"execution"}}'
        [[ "$mode" != submit-api-failed ]] || return 1
    else
        printf 'unexpected synthetic call: %s\n' "$*" >&2
        return 1
    fi
}
e3_execute_plan create-failover-precheck precheck
e3_execute_plan create-failover failover
for mode in failed bad-execution bad-group bad-plan timeout plan-api-failed poll-api-failed submit-api-failed; do
    if (e3_execute_plan create-failover "$mode") > "$run_dir/$mode-test.log" 2>&1; then
        printf 'FAIL: accepted %s\n' "$mode" >&2
        exit 1
    fi
done
mode=success
if (e3_execute_plan create-switchover unexpected) > "$run_dir/unexpected.log" 2>&1; then
    printf '%s\n' 'FAIL: unreviewed execution action accepted' >&2
    exit 1
fi
[[ $(wc -l < "$run_dir/submitted" | tr -d ' ') == 8 ]]
[[ $(grep -c -- '--plan-id plan' "$run_dir/submitted") == 8 ]]
printf '%s\n' 'PASS: native precheck/failover submission, identity, terminal-state and timeout checks'
