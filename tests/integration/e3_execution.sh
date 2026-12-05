# Native execution submission/polling helper. Not connected to --execute yet.
# The caller owns protected run_dir, verified outputs and scoped cloud().
e3_execute_plan() {
    local action=$1 label=$2 plan group execution end state
    case "$action" in
        create-failover|create-failover-precheck) ;;
        *) die 'unreviewed FSDR execution action' ;;
    esac
    [[ "$label" =~ ^[a-zA-Z0-9_-]+$ ]] || die 'invalid execution evidence label'
    plan=$(output_id failover_plan_id) || die "missing verified plan ID"
    group=$(output_id standby_group_id) || die "missing verified standby group ID"
    cloud disaster-recovery dr-plan get --dr-plan-id "$plan" > "$run_dir/$label-plan.json" || die "native plan read failed"
    jq -e --arg plan "$plan" --arg group "$group" '.data | .id == $plan
        and ."dr-protection-group-id" == $group and .type == "FAILOVER"
        and ."lifecycle-state" == "ACTIVE"' "$run_dir/$label-plan.json" >/dev/null ||
        die 'native plan identity, destination, type or readiness differs'
    set_stage "e3-$label-submit"
    cloud disaster-recovery dr-plan-execution "$action" --plan-id "$plan" \
        --display-name "$run_id-$label" \
        --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" \
        > "$run_dir/$label-submit.json" || die "native submission failed; reconcile any ambiguous service outcome"
    execution=$(jq -er '.data.id | select(type=="string" and length>0)' "$run_dir/$label-submit.json") || die "native submission omitted its execution ID"
    printf '%s\n' "$execution" > "$run_dir/$label-execution.id"
    end=$((SECONDS+guest_timeout))
    while :; do
        cloud disaster-recovery dr-plan-execution get --dr-plan-execution-id "$execution" \
            > "$run_dir/$label-execution.json" || die "native execution read failed"
        jq -e --arg id "$execution" --arg plan "$plan" --arg group "$group" '.data |
            .id == $id and ."plan-id" == $plan and ."dr-protection-group-id" == $group' \
            "$run_dir/$label-execution.json" >/dev/null || die 'native execution identity differs'
        state=$(jq -er '.data."lifecycle-state"' "$run_dir/$label-execution.json") || die "native execution omitted its lifecycle state"
        case "$state" in
            SUCCEEDED) set_stage "e3-$label-succeeded"; return ;;
            ACCEPTED|IN_PROGRESS|WAITING) ;;
            *) die "native execution did not succeed: $state" ;;
        esac
        (( SECONDS < end )) || die 'native execution timed out; inspect retained execution ID'
        sleep "${plan_poll_seconds:-15}"
    done
}
