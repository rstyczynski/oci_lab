#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e3.sh"
run_dir=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e3-archive.XXXXXXXX")
trap 'rm -rf -- "$run_dir"' EXIT
run_id=run child=child namespace=namespace guest_timeout=2 mode=success
set_stage() { :; }
state_ids() {
    printf '{"values":{"root_module":{"resources":[{"address":"oci_objectstorage_bucket.logs[0]","values":{"name":"run-logs"}}]}}}' > "$run_dir/state.json"
    printf '{"oci_disaster_recovery_dr_protection_group.primary[0]":"primary"}'
}
cloud_list() {
    if [[ "$1 $2 $3" == 'disaster-recovery dr-plan-execution list' ]]; then
        if [[ "$mode" == active ]]; then printf '{"data":{"items":[{"lifecycle-state":"IN_PROGRESS"}]}}'
        else printf '{"data":{"items":[]}}'; fi
    elif [[ "$1 $2 $3" == 'os object list' ]]; then
        if [[ "$mode" == native-empty ]]; then printf '{"prefixes":[]}'
        elif [[ "$mode" == native-array ]]; then printf '{"data":[{"name":"log","size":3}],"prefixes":[]}'
        elif [[ "$mode" == new-object ]]; then printf '{"data":{"objects":[{"name":"new","size":3}]}}'
        else printf '{"data":{"objects":[{"name":"log","size":3}]}}'; fi
    else return 1; fi
}
cloud() {
    case "$1 $2 $3" in
        'disaster-recovery dr-protection-group get')
            local tag=run
            [[ "$mode" != foreign ]] || tag=foreign
            printf '{"data":{"id":"primary","compartment-id":"child","peer-id":"peer","lifecycle-state":"ACTIVE","freeform-tags":{"oci-lab-e1-run":"%s"}}}' "$tag" ;;
        'os object get')
            [[ "$*" == *'--name log'* ]] || return 1
            while (( $# )); do if [[ "$1" == --file ]]; then shift; printf abc > "$1"; fi; shift; done
            [[ "$mode" != bad-size ]] || printf ab > "$run_dir/fsdr-archive/object-0"
            printf 'download\n' >> "$run_dir/trace" ;;
        'disaster-recovery dr-protection-group disassociate')
            [[ $(cat "$run_dir/fsdr-archive/object-0") == abc ]] || return 1
            printf 'disassociate\n' >> "$run_dir/trace"
            printf '{"data":{"status":"SUCCEEDED","operation-type":"DISASSOCIATE_DR_PROTECTION_GROUP","resources":[{"identifier":"primary"}]}}' ;;
        'os object delete') printf 'delete\n' >> "$run_dir/trace" ;;
        *) return 1 ;;
    esac
}
e3_archive_and_disassociate
[[ $(cat "$run_dir/trace") == $'download\ndisassociate' ]]
e3_delete_archived_logs
[[ $(tail -1 "$run_dir/trace") == delete ]]
for mode in active foreign bad-size; do
    : > "$run_dir/trace"
    if (e3_archive_and_disassociate) > "$run_dir/$mode.log" 2>&1; then
        printf 'FAIL: accepted %s\n' "$mode" >&2; exit 1
    fi
    ! grep -q '^disassociate$' "$run_dir/trace"
done
mode=native-array
e3_list_log_objects run-logs "$run_dir/native-array.json"
[[ $(jq '.objects|length' "$run_dir/native-array.json") == 1 ]]
mode=native-empty
e3_list_log_objects run-logs "$run_dir/native-empty.json"
[[ $(jq '.objects|length' "$run_dir/native-empty.json") == 0 ]]
mode=new-object
if (e3_delete_archived_logs) > "$run_dir/new-object.log" 2>&1; then
    printf '%s\n' 'FAIL: deleted unarchived object' >&2; exit 1
fi
printf '%s\n' 'PASS: native archive-before-disassociation, active/foreign/size and unarchived-object checks'
