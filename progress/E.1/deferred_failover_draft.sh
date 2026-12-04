# Preserved prototype functions for E.2 design. This draft has no entry point.

owned_group() {
    local group=$1
    cloud disaster-recovery dr-protection-group get --dr-protection-group-id "$group" |
        jq -ce --arg id "$group" --arg child "$child" --arg run "$run_id" '.data |
            select(.id == $id and ."compartment-id" == $child and ."freeform-tags"."oci-lab-e1-run" == $run)'
}

protect_and_recover() {
    local end execution failover_name verified_epoch marker_epoch namespace_from_state
    primary_id=$(output_id primary_id)
    vcn=$(output_id vcn_id)
    primary_subnet=$(output_id primary_subnet_id)
    standby_subnet=$(output_id standby_subnet_id)
    primary_group=$(output_id primary_group_id)
    standby_group=$(output_id standby_group_id)
    plan_id=$(output_id failover_plan_id)
    replica=$(output_id replica_id)
    volume_group=$(output_id volume_group_id)
    namespace_from_state=$(output_id namespace)
    [[ "$namespace_from_state" == "$namespace" ]] || die "unexpected Object Storage namespace"

    set_stage security-zone
    guard_region cloud-guard security-zone get --security-zone-id "$(output_id zone_id)" > "$run_dir/zone.json"
    jq -e --arg child "$child" --arg recipe "$(output_id recipe_id)" '
        .data | ."compartment-id" == $child and ."security-zone-recipe-id" == $recipe
        and ."lifecycle-state" == "ACTIVE"' "$run_dir/zone.json" >/dev/null ||
        die "Security Zone does not match the approved child and recipe"
    guard_region cloud-guard security-recipe get --security-recipe-id "$(output_id recipe_id)" > "$run_dir/recipe.json"
    jq -e --argjson policies "$policy_ids" '.data."security-policies" | sort == ($policies|[.[]]|sort)' \
        "$run_dir/recipe.json" >/dev/null || die "live recipe differs from the verified policies"
    require_private_network primary "$primary_subnet"
    require_private_network standby "$standby_subnet"
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" primary >/dev/null
    policy_probe

    set_stage recovery-readiness
    owned_group "$primary_group" > "$run_dir/primary-group.json"
    owned_group "$standby_group" > "$run_dir/standby-group.json"
    jq -e --arg group "$standby_group" --arg instance "$primary_id" --arg volume "$volume_group" '
        .role == "PRIMARY" and ."peer-id" == $group and
        ([.members[]."member-id"]|sort) == ([$instance,$volume]|sort)' "$run_dir/primary-group.json" >/dev/null ||
        die "primary protection group membership or peer differs from the run"
    jq -e --arg group "$primary_group" '.role == "STANDBY" and ."peer-id" == $group' \
        "$run_dir/standby-group.json" >/dev/null || die "standby protection group differs from the run"
    cloud disaster-recovery dr-plan get --dr-plan-id "$plan_id" > "$run_dir/plan.json"
    jq -e --arg group "$standby_group" '.data | .type == "FAILOVER"
        and ."lifecycle-state" == "ACTIVE" and ."dr-protection-group-id" == $group
        and (."plan-groups" | length > 0)' "$run_dir/plan.json" >/dev/null || die "failover plan is not active and populated"
    marker_epoch=$(date +%s)
    printf '%s %s' "$run_id" "$marker_epoch" > "$run_dir/expected-marker"
    run_guest_command "$primary_id" write-marker \
        "set -eu; umask 077; printf '%s' '$run_id $marker_epoch' > /var/tmp/.oci-lab-marker; sync; cat /var/tmp/.oci-lab-marker"
    cmp "$run_dir/expected-marker" "$run_dir/write-marker-output" || die "primary marker did not match"
    marker_synced_epoch=$(date +%s)
    end=$((SECONDS + replica_timeout))
    while :; do
        cloud bv volume-group-replica get --volume-group-replica-id "$replica" > "$run_dir/replica.json"
        if guard replica "$run_dir/replica.json" "$volume_group" "$standby_ad" "$marker_synced_epoch"; then
            break
        fi
        (( SECONDS < end )) || die "no standby replica sync after the marker was flushed"
        sleep 30
    done

    set_stage failover-precheck
    execution_may_be_active=true
    cloud disaster-recovery dr-plan-execution create-failover-precheck --plan-id "$plan_id" \
        --display-name "$run_id-precheck" --warnings-ignored false > "$run_dir/precheck-created.json"
    execution=$(jq -er '.data.id' "$run_dir/precheck-created.json")
    wait_execution "$execution" precheck

    set_stage primary-outage
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" before-stop >/dev/null
    jq -e --arg run "$run_id" '.data."freeform-tags"."oci-lab-e1-run" == $run' \
        "$run_dir/before-stop-instance.json" >/dev/null || die "primary run ownership changed"
    run_guest_command "$primary_id" before-stop 'cat /var/tmp/.oci-lab-marker'
    cmp "$run_dir/expected-marker" "$run_dir/before-stop-output" || die "primary marker changed before stop"
    cloud compute instance action --instance-id "$primary_id" --action STOP --wait-for-state STOPPED \
        --max-wait-seconds "$guest_timeout" > "$run_dir/stopped.json"
    jq -e --arg id "$primary_id" '.data | .id == $id and ."lifecycle-state" == "STOPPED"' \
        "$run_dir/stopped.json" >/dev/null || die "unverified primary STOPPED state"
    outage_epoch=$(date +%s)
    printf '%s\n' "$outage_epoch" > "$run_dir/outage.epoch"

    set_stage failover
    execution_may_be_active=true
    failover_name="$run_id-failover"
    if [[ "$manual" == true ]]; then
        manual_begin=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
        printf 'Start the standby Failover plan %s as %s in the OCI Console.\n' "$plan_id" "$failover_name"
        execution=$(wait_manual_execution "$failover_name")
        printf '%s\n' "$(( $(date +%s) - outage_epoch ))" > "$run_dir/manual-wait.seconds"
    else
        cloud disaster-recovery dr-plan-execution create-failover --plan-id "$plan_id" \
            --display-name "$failover_name" --warnings-ignored false --prechecks-enabled true > "$run_dir/failover-created.json"
        execution=$(jq -er '.data.id' "$run_dir/failover-created.json")
    fi
    printf '%s\n' "$execution" > "$run_dir/failover.id"
    wait_execution "$execution" failover

    set_stage recovered-guest
    identify_recovery
    check_vnic "$recovered_id" "$standby_subnet" "$standby_ad" recovered >/dev/null
    run_guest_command "$recovered_id" read-marker 'cat /var/tmp/.oci-lab-marker'
    cp "$run_dir/read-marker-output" "$run_dir/recovered-marker"
    cmp "$run_dir/expected-marker" "$run_dir/recovered-marker" || die "recovered marker does not match"
    verified_epoch=$(date +%s)
    jq -n --arg run "$run_id" --argjson outage "$outage_epoch" --argjson verified "$verified_epoch" \
        --argjson marker "$marker_epoch" --argjson marker_flushed "$marker_synced_epoch" '
        {run_id:$run,outage_observed_epoch:$outage,marker_written_and_flushed_epoch:$marker_flushed,
         guest_verified_epoch:$verified,observed_recovery_seconds:($verified-$outage),
         test_marker_age_at_outage_seconds:($outage-$marker)}' > "$run_dir/measurements.json"
}

identify_recovery() {
    owned_group "$standby_group" > "$run_dir/recovery-group.json"
    jq '{data:.}' "$run_dir/recovery-group.json" > "$run_dir/recovery-group-response.json"
    cloud compute instance list --compartment-id "$child" --availability-domain "$standby_ad" \
        --all > "$run_dir/recovery-inventory.json"
    recovered_id=$(guard recovered "$run_dir/recovery-inventory.json" "$run_dir/recovery-group-response.json" \
        "$run_dir/initial.json" "$child" "$standby_ad") || die "could not establish unique recovered VM ownership"
    printf '%s\n' "$recovered_id" > "$run_dir/recovered.id"
}

recoverable_assets() {
    local volume boot_group candidate
    cloud compute boot-volume-attachment list --compartment-id "$child" --availability-domain "$standby_ad" \
        --instance-id "$recovered_id" --all > "$run_dir/recovered-boot-attachments.json"
    volume=$(jq -er --arg instance "$recovered_id" '.data |
        map(select(."instance-id" == $instance and ."lifecycle-state" == "ATTACHED"))
        | select(length == 1) | .[0]."boot-volume-id"' "$run_dir/recovered-boot-attachments.json")
    [[ "$volume" != "$(output_id boot_volume_id)" ]] || die "recovered boot volume matches the source"
    cloud bv boot-volume get --boot-volume-id "$volume" > "$run_dir/recovered-boot.json"
    boot_group=$(jq -er --arg child "$child" --arg id "$volume" --arg ad "$standby_ad" '.data |
        select(.id == $id and ."compartment-id" == $child and ."availability-domain" == $ad)
        | (."volume-group-id" // "")' "$run_dir/recovered-boot.json")
    if [[ -n "$boot_group" ]]; then
        [[ "$boot_group" != "$(output_id volume_group_id)" ]] || die "recovered volume group matches the source"
        cloud bv volume-group get --volume-group-id "$boot_group" > "$run_dir/recovered-volume-group.json"
        jq -e --arg id "$boot_group" --arg child "$child" --arg ad "$standby_ad" --arg volume "$volume" '
            .data | .id == $id and ."compartment-id" == $child and ."availability-domain" == $ad
            and ."volume-ids" == [$volume]' "$run_dir/recovered-volume-group.json" >/dev/null ||
            die "unexpected members or scope in the recovered volume group"
    fi
    jq -n --arg instance "$recovered_id" --arg volume "$volume" --arg group "$boot_group" \
        '{instance:$instance,boot_volume:$volume,volume_group:$group}' > "$run_dir/recovered-assets.json"
}

preserve_logs() {
    local bucket=$1
    cloud os bucket get --namespace-name "$namespace" --bucket-name "$bucket" > "$run_dir/log-bucket.json"
    jq -e --arg run "$run_id" --arg child "$child" '.data | ."compartment-id" == $child
        and ."freeform-tags"."oci-lab-e1-run" == $run' "$run_dir/log-bucket.json" >/dev/null ||
        die "unexpected execution log bucket"
    cloud os object list --namespace-name "$namespace" --bucket-name "$bucket" --all > "$run_dir/log-list.json"
    mkdir -p "$run_dir/fsdr-logs"
    # Object names come from a service-written bucket. Prevent path traversal on download.
    jq -e '.data | all(.name; (startswith("/")|not) and (split("/")|all(. != "..")))' \
        "$run_dir/log-list.json" >/dev/null || die "unsafe execution log object path"
    cloud os object bulk-download --namespace-name "$namespace" --bucket-name "$bucket" \
        --download-dir "$run_dir/fsdr-logs" > "$run_dir/log-download.json"
}

wait_execution() {
    local execution=$1 label=$2 end=$((SECONDS + execution_timeout)) status
    while (( SECONDS < end )); do
        cloud disaster-recovery dr-plan-execution get --dr-plan-execution-id "$execution" \
            > "$run_dir/$label.json"
        status=$(jq -er --arg plan "$plan_id" --arg id "$execution" --arg child "$child" --arg group "$standby_group" '
            .data | select(.id == $id and ."plan-id" == $plan and ."compartment-id" == $child
                and ."dr-protection-group-id" == $group) | ."lifecycle-state"' "$run_dir/$label.json")
        case "$status" in
            SUCCEEDED)
                execution_may_be_active=false
                jq -e '.data."group-executions" | length > 0 and
                    all(.[]; (.status | IN("SUCCEEDED","DISABLED"))
                        and all(."step-executions"[]; (.status | IN("SUCCEEDED","DISABLED"))))' \
                    "$run_dir/$label.json" >/dev/null || die "$label contains a failed or warning step"
                return ;;
            FAILED|CANCELED|CANCELLED|SUCCEEDED_WITH_WARNINGS)
                execution_may_be_active=false
                die "$label ended in $status" ;;
        esac
        sleep 15
    done
    die "$label timed out; inspect the retained execution OCID"
}

wait_manual_execution() {
    local name=$1 end=$((SECONDS + execution_timeout)) count
    while (( SECONDS < end )); do
        cloud_list disaster-recovery dr-plan-execution list --dr-protection-group-id "$standby_group" \
            --display-name "$name" --all |
            jq -ce '.data | if type == "array" then . else .items end' > "$run_dir/manual-lookup.json"
        count=$(jq 'length' "$run_dir/manual-lookup.json")
        if (( count > 1 )); then die "ambiguous manual execution"; fi
        if (( count == 1 )); then
            jq -er --arg plan "$plan_id" --arg after "$manual_begin" '
                .[0] | select(."plan-id" == $plan and ."plan-execution-type" == "FAILOVER"
                    and ."time-created" >= $after) | .id' "$run_dir/manual-lookup.json"
            return
        fi
        sleep 15
    done
    die "no matching manual execution before timeout"
}
