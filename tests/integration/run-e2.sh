#!/usr/bin/env bash
# E.1 supplies the shared isolated provisioning and guest-command lifecycle.
source "$(dirname "${BASH_SOURCE[0]}")/run-e1.sh"

usage() {
    printf '%s\n' 'Usage: bash tests/integration/run-e2.sh --fixture /absolute/settings.json --preflight|--plan-only|--execute'
}
guard() { python3 -B "$repo/tests/integration/e2_guard.py" "$@"; }

e2_inventory() {
    local directory=$1 ad index=0
    for ad in "$primary_ad" "$standby_ad"; do
        index=$((index + 1))
        cloud_list bv volume-group list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/groups-$index.json"
        cloud_list bv volume-group-replica list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/replicas-$index.json"
    done
}

e2_prepare() {
    jq '.enable_volume_replication = true' "$run_dir/terraform.tfvars.json" > "$run_dir/e2.tfvars.json"
    mv "$run_dir/e2.tfvars.json" "$run_dir/terraform.tfvars.json"
    if [[ "$e2_action" == execute ]]; then
        jq -e '.e2_estimate_confirmed == true' "$run_dir/settings.json" >/dev/null ||
            die 'fixture must confirm estimated_run_cost includes E.2 replica/clone storage and overlapping VMs'
    fi
    if [[ "$e2_action" == plan-only ]]; then
        set_stage e2-plan-only
        terraform_at init -no-color -input=false -lockfile=readonly \
            -backend-config="path=$run_dir/terraform.tfstate" > "$run_dir/init.log"
        terraform_at plan -no-color -lock-timeout=30s -var-file="$run_dir/terraform.tfvars.json" \
            -out="$run_dir/setup.tfplan" > "$run_dir/setup-plan.log"
        terraform_at show -json "$run_dir/setup.tfplan" > "$run_dir/setup-plan.json"
        guard plan create "$run_dir/setup-plan.json" "$run_dir/terraform.tfvars.json" /dev/null
        set_stage e2-plan-verified
    fi
}

e2_owned() {
    # Native list responses are scoped again before identities can reach delete.
    local path=$1 name=$2
    jq -ce --arg child "$child" --arg ad "$standby_ad" --arg run "$run_id" --arg name "$name" '
        [.data[] | select(."lifecycle-state" != "TERMINATED" and ."lifecycle-state" != "TERMINATING")
          | select(."display-name" == $name and ."compartment-id" == $child
            and ."availability-domain" == $ad and ."freeform-tags"."oci-lab-e1-run" == $run)]
        | if length <= 1 then . else error("ambiguous run ownership") end' "$path"
}

e2_verify() {
    local group replica marker marker_time end activated boot vm
    group=$(output_id volume_group_id)
    replica=$(output_id replica_id)
    marker="$run_id-e2-marker"
    printf '%s' "$marker" > "$run_dir/marker-expected"
    set_stage e2-marker-write
    run_guest_command "$primary_id" marker-write \
        "set -eu; umask 077; printf '%s' '$marker' > /var/tmp/oci-lab-e2-marker; sync"
    marker_time=$(python3 -c 'from datetime import datetime, timezone; print(datetime.now(timezone.utc).isoformat())')
    printf '%s\n' "$marker_time" > "$run_dir/marker-completed-at"
    end=$((SECONDS + guest_timeout))
    set_stage e2-replica-sync
    while :; do
        cloud bv volume-group-replica get --volume-group-replica-id "$replica" > "$run_dir/replica.json"
        if guard replica "$run_dir/replica.json" "$replica" "$group" "$standby_ad" "$marker_time"; then break; fi
        (( SECONDS < end )) || die 'no correctly identified replica synced after marker completion'
        sleep 15
    done
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" source-before-activation >/dev/null
    set_stage e2-activate
    cloud bv volume-group create --compartment-id "$child" --availability-domain "$standby_ad" \
        --display-name "$run_id-activated" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" \
        --source-details "$(jq -nc --arg replica "$replica" '{type:"volumeGroupReplicaId",volumeGroupReplicaId:$replica}')" \
        --wait-for-state AVAILABLE --max-wait-seconds "$guest_timeout" > "$run_dir/activated.json"
    activated=$(jq -er '.data.id' "$run_dir/activated.json")
    cloud_list bv boot-volume list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/activated-boots.json"
    boot=$(guard activation "$run_dir/activated.json" "$run_dir/activated-boots.json" "$replica" "$child" "$standby_ad")
    printf '%s\n' "$boot" > "$run_dir/activated-boot.id"
    jq -e --arg run "$run_id" '.data."freeform-tags"."oci-lab-e1-run" == $run' "$run_dir/activated.json" >/dev/null || die 'activation lost run ownership'
    set_stage e2-standby-boot
    cloud compute instance launch --compartment-id "$child" --availability-domain "$standby_ad" \
        --display-name "$run_id-standby" --shape "$(jq -er .shape "$run_dir/settings.json")" \
        --shape-config "$(jq -c '{ocpus,memoryInGBs:.memory_in_gbs}' "$run_dir/settings.json")" \
        --source-details "$(jq -nc --arg boot "$boot" '{sourceType:"bootVolume",bootVolumeId:$boot}')" \
        --subnet-id "$standby_subnet" --assign-public-ip false \
        --agent-config '{"areAllPluginsDisabled":false,"pluginsConfig":[{"name":"Compute Instance Run Command","desiredState":"ENABLED"}]}' \
        --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" \
        --wait-for-state RUNNING --max-wait-seconds "$guest_timeout" > "$run_dir/standby-launch.json"
    vm=$(jq -er '.data.id' "$run_dir/standby-launch.json")
    check_vnic "$vm" "$standby_subnet" "$standby_ad" standby >/dev/null
    cloud_list compute boot-volume-attachment list --compartment-id "$child" \
        --availability-domain "$standby_ad" --instance-id "$vm" --all > "$run_dir/standby-boot-attachments.json"
    jq -e --arg boot "$boot" --arg vm "$vm" '[.data[] | select(."lifecycle-state" == "ATTACHED")]
        | length == 1 and .[0]."boot-volume-id" == $boot and .[0]."instance-id" == $vm' \
        "$run_dir/standby-boot-attachments.json" >/dev/null || die 'standby did not attach the activated boot volume'
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" source-before-read >/dev/null
    run_guest_command "$vm" recovered-marker 'cat /var/tmp/oci-lab-e2-marker'
    cmp "$run_dir/marker-expected" "$run_dir/recovered-marker-output" || die 'recovered marker does not exactly match'
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" source-after-read >/dev/null
    set_stage e2-marker-verified
}

e2_disable_replication() {
    [[ -s "$run_dir/terraform.tfstate" ]] || return 0
    state_ids > "$run_dir/replication-state-ids.json"
    if ! jq -e '.values.root_module.resources[]? | select(.address == "oci_core_volume_group.boot[0]")
        | .values.volume_group_replicas | length > 0' "$run_dir/state.json" >/dev/null; then
        return 0
    fi
    set_stage e2-disable-replication
    jq '.disable_volume_group_replication = true' "$run_dir/terraform.tfvars.json" > "$run_dir/cleanup.tfvars.json"
    mv "$run_dir/cleanup.tfvars.json" "$run_dir/terraform.tfvars.json"
    terraform_at plan -no-color -lock-timeout=30s -var-file="$run_dir/terraform.tfvars.json" \
        -out="$run_dir/disable-replication.tfplan" > "$run_dir/disable-replication-plan.log"
    terraform_at show -json "$run_dir/disable-replication.tfplan" > "$run_dir/disable-replication-plan.json"
    guard plan disable-replication "$run_dir/disable-replication-plan.json" \
        "$run_dir/terraform.tfvars.json" "$run_dir/replication-state-ids.json"
    terraform_at apply -no-color -lock-timeout=30s "$run_dir/disable-replication.tfplan" \
        > "$run_dir/disable-replication.log"
}

e2_cleanup() {
    local candidates group boot vm replica
    set_stage e2-native-cleanup
    cloud_list bv volume-group list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/cleanup-groups.json"
    candidates=$(e2_owned "$run_dir/cleanup-groups.json" "$run_id-activated")
    group=$(jq -r '.[0].id // empty' <<< "$candidates")
    # Reconcile a lost create response from the native service before deleting.
    if [[ -n "$group" ]]; then
        jq -e --arg id "$group" 'index($id) == null' "$run_dir/initial.json" >/dev/null || die 'refusing to delete a baseline group'
        cloud bv volume-group get --volume-group-id "$group" > "$run_dir/cleanup-activated.json"
        replica=$(output_id replica_id)
        cloud_list bv boot-volume list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/cleanup-boots.json"
        boot=$(guard activation "$run_dir/cleanup-activated.json" "$run_dir/cleanup-boots.json" "$replica" "$child" "$standby_ad")
        printf '%s\n' "$boot" > "$run_dir/activated-boot.id"
    fi
    cloud_list compute instance list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/cleanup-instances.json"
    candidates=$(e2_owned "$run_dir/cleanup-instances.json" "$run_id-standby")
    vm=$(jq -r '.[0].id // empty' <<< "$candidates")
    if [[ -n "$vm" ]]; then
        jq -e --arg id "$vm" 'index($id) == null' "$run_dir/initial.json" >/dev/null || die 'refusing to delete a baseline VM'
        cloud compute instance terminate --instance-id "$vm" --preserve-boot-volume true --force \
            --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/standby-terminate.log"
    fi
    if [[ -n "$group" ]]; then
        cloud bv volume-group delete --volume-group-id "$group" --force \
            --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/activated-delete.log"
    fi
    if [[ -s "$run_dir/activated-boot.id" ]]; then
        boot=$(cat "$run_dir/activated-boot.id")
        cloud_list bv boot-volume list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/remaining-boots.json"
        if jq -e --arg boot "$boot" '[.data[] | select(.id == $boot and ."lifecycle-state" != "TERMINATED")] | length == 1' "$run_dir/remaining-boots.json" >/dev/null; then
            jq -e --arg boot "$boot" 'index($boot) == null' "$run_dir/initial.json" >/dev/null || die 'refusing to delete a baseline boot volume'
            cloud bv boot-volume delete --boot-volume-id "$boot" --force \
                --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/activated-boot-delete.log"
        fi
    fi
    e2_disable_replication
}

e2_main() {
    local args=() item
    e2_action=
    for item in "$@"; do
        case "$item" in
            --execute|--plan-only|--preflight)
                [[ -z "$e2_action" ]] || die 'choose exactly one E.2 action'
                e2_action=${item#--} ;;
            --runs) die 'E.2 performs one attempt per explicit invocation' ;;
            -h|--help) usage; return ;;
            *) args+=("$item") ;;
        esac
    done
    [[ -n "$e2_action" ]] || die 'choose --preflight, --plan-only or an authorized --execute'
    if [[ "$e2_action" != execute ]]; then args+=(--preflight); fi
    main "${args[@]}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then e2_main "$@"; fi
