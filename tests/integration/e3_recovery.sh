# E.3 hooks use only native FSDR recovery and native recovery-resource cleanup.
e2_verify() {
    local replica group marker_time end recovered
    group=$(output_id volume_group_id)
    replica=$(output_id replica_id)
    printf '%s' "$run_id-e3-marker" > "$run_dir/marker-expected"
    set_stage e3-marker-write
    run_guest_command "$primary_id" marker-write \
        "set -eu; umask 077; printf '%s' '$run_id-e3-marker' > /var/tmp/oci-lab-e3-marker; sync"
    marker_time=$(python3 -c 'from datetime import datetime,timezone; print(datetime.now(timezone.utc).isoformat())')
    printf '%s\n' "$marker_time" > "$run_dir/marker-completed-at"
    end=$((SECONDS+guest_timeout))
    while :; do
        cloud bv volume-group-replica get --volume-group-replica-id "$replica" > "$run_dir/replica.json"
        if guard replica "$run_dir/replica.json" "$replica" "$group" "$standby_ad" "$marker_time"; then break; fi
        (( SECONDS < end )) || die 'no correctly identified replica synced after marker completion'
        sleep 15
    done
    e3_execute_plan create-failover-precheck precheck
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" before-crash >/dev/null
    set_stage e3-primary-stop
    date -u '+%Y-%m-%dT%H:%M:%SZ' > "$run_dir/crash-started-at"
    cloud compute instance action --instance-id "$primary_id" --action STOP \
        --wait-for-state STOPPED --max-wait-seconds "$guest_timeout" > "$run_dir/primary-stop.json"
    cloud compute instance get --instance-id "$primary_id" > "$run_dir/stopped-primary.json"
    jq -e --arg id "$primary_id" --arg child "$child" --arg ad "$primary_ad" --arg run "$run_id" '.data |
        .id==$id and ."compartment-id"==$child and ."availability-domain"==$ad
        and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="STOPPED"' \
        "$run_dir/stopped-primary.json" >/dev/null || die 'primary STOPPED identity was not verified'
    e3_execute_plan create-failover failover
    cloud disaster-recovery dr-protection-group get --dr-protection-group-id "$(output_id standby_group_id)" > "$run_dir/recovered-group.json"
    cloud_list compute instance list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/recovered-instances.json"
    recovered=$(guard recovered "$run_dir/recovered-instances.json" "$run_dir/recovered-group.json" "$run_dir/initial.json" "$child" "$standby_ad")
    check_vnic "$recovered" "$standby_subnet" "$standby_ad" recovered >/dev/null
    printf '%s\n' "$recovered" > "$run_dir/recovered-instance.id"
    run_guest_command "$recovered" recovered-marker 'cat /var/tmp/oci-lab-e3-marker'
    cmp "$run_dir/marker-expected" "$run_dir/recovered-marker-output" || die 'recovered E.3 marker differs'
    date -u '+%Y-%m-%dT%H:%M:%SZ' > "$run_dir/recovery-verified-at"
    set_stage e3-marker-verified
}

# CLI waiters return zero for any requested state; validate the native result.
e3_require_work_request() {
    local file=$1 id=$2 operation=$3
    jq -e --arg id "$id" --arg operation "$operation" '.data |
        .status=="SUCCEEDED" and ."operation-type"==$operation
        and any(.resources[]?; .identifier==$id)' "$file" >/dev/null ||
        die 'native cleanup work request did not succeed for the owned resource'
}

e3_prepare_group_for_disassociation() {
    local id=$1 peer=$2 execution etag
    cloud disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$run_dir/current-peer.json" ||
        die 'native group read failed before disassociation'
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" --arg peer "$peer" '.data |
        .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run
        and (."peer-id"==$peer or ."peer-id"==null)' "$run_dir/current-peer.json" >/dev/null ||
        die 'native cleanup group ownership or peer differs'
    case "$(jq -er '.data."lifecycle-state"' "$run_dir/current-peer.json")" in
        ACTIVE) return ;;
        NEEDS_ATTENTION) ;;
        *) die 'native cleanup group is not ready for disassociation' ;;
    esac
    [[ "$id" == "$(output_id standby_group_id)" && -s "$run_dir/failover-execution.id" ]] ||
        die 'attention state is not the verified recovered destination'
    execution=$(cat "$run_dir/failover-execution.id")
    jq -e --arg id "$execution" --arg group "$id" --arg plan "$(output_id failover_plan_id)" '.data |
        .id==$id and ."dr-protection-group-id"==$group and ."plan-id"==$plan
        and ."lifecycle-state"=="SUCCEEDED"' "$run_dir/failover-execution.json" >/dev/null ||
        die 'cannot restate without the exact successful native Failover'
    jq -e --arg execution "$execution" --arg id "$id" '.data |
        .role=="PRIMARY" and (."life-cycle-details" | type=="string"
        and contains("Failover DR Plan Execution ["+$execution+"] requires manual restate"))'         "$run_dir/current-peer.json" >/dev/null || die 'unrecognized post-failover attention condition'
    etag=$(jq -er '.etag | select(type=="string" and length>0)' "$run_dir/current-peer.json") || die 'missing fresh group ETag'
    set_stage e3-restate-recovered-group
    cloud disaster-recovery dr-protection-group update-role --dr-protection-group-id "$id" --role PRIMARY         --if-match "$etag" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED         --wait-for-state NEEDS_ATTENTION --max-wait-seconds "$guest_timeout" > "$run_dir/restate-work-request.json" ||
        die 'native post-failover restate failed'
    e3_require_work_request "$run_dir/restate-work-request.json" "$id" UPDATE_ROLE_DR_PROTECTION_GROUP
    cloud disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$run_dir/current-peer.json" ||
        die 'native group reread failed after restate'
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" --arg peer "$peer" '.data |
        .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run
        and ."lifecycle-state"=="ACTIVE" and (."peer-id"==$peer or ."peer-id"==null)'         "$run_dir/current-peer.json" >/dev/null || die 'native restate did not establish the owned ACTIVE group'
}

e3_archive_and_disassociate() {
    local address id index=0 count name expected_size
    mkdir -p "$run_dir/fsdr-archive"
    state_ids > "$run_dir/pre-cleanup-state-ids.json"
    for address in 'oci_disaster_recovery_dr_protection_group.primary[0]' 'oci_disaster_recovery_dr_protection_group.standby[0]'; do
        id=$(jq -r --arg a "$address" '.[$a] // empty' "$run_dir/pre-cleanup-state-ids.json")
        [[ -n "$id" ]] || continue
        index=$((index+1))
        cloud disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$run_dir/fsdr-archive/group-$index.json"
        jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' \
            "$run_dir/fsdr-archive/group-$index.json" >/dev/null || die 'unverified DR group during cleanup'
        cloud_list disaster-recovery dr-plan-execution list --dr-protection-group-id "$id" --all > "$run_dir/fsdr-archive/executions-$index.json"
        jq -e '.data | (if type=="array" then . else .items end) | [ .[] | select(."lifecycle-state" | IN("ACCEPTED","IN_PROGRESS","WAITING","CANCELING"))] | length==0' \
            "$run_dir/fsdr-archive/executions-$index.json" >/dev/null || die 'FSDR execution still active; retain and reconcile before cleanup'
    done
    e3_archive_logs
    # Settle both peers before submitting the first disassociation.
    for name in "$run_dir/fsdr-archive/"group-*.json; do
        [[ -f "$name" ]] || continue
        if jq -e '.data."peer-id" != null' "$name" >/dev/null; then
            e3_prepare_group_for_disassociation "$(jq -er '.data.id' "$name")" "$(jq -er '.data."peer-id"' "$name")"
        fi
    done
    for name in "$run_dir/fsdr-archive/"group-*.json; do
        [[ -f "$name" ]] || continue
        if jq -e '.data."peer-id" != null' "$name" >/dev/null; then
            id=$(jq -er '.data.id' "$name")
            e3_prepare_group_for_disassociation "$id" "$(jq -er '.data."peer-id"' "$name")"
            if jq -e '.data."peer-id" != null' "$run_dir/current-peer.json" >/dev/null; then
                set_stage e3-disassociate
                cloud disaster-recovery dr-protection-group disassociate --type DEFAULT --dr-protection-group-id "$id" \
                    --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
                    --wait-for-state NEEDS_ATTENTION --max-wait-seconds "$guest_timeout" > "$run_dir/disassociate-$id.log" ||
                    die 'native disassociation submission or wait failed'
                e3_require_work_request "$run_dir/disassociate-$id.log" "$id" DISASSOCIATE_DR_PROTECTION_GROUP
            fi
        fi
    done
}

e3_list_log_objects() {
    local bucket=$1 output=$2
    cloud_list os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all > "$output.raw"
    jq -e '
      if (.data|type)=="array" then {objects:.data}
      elif (.data.objects?|type)=="array" then {objects:.data.objects}
      elif (.objects|type)=="array" then {objects:.objects}
      elif .=={prefixes:[]} then {objects:[]}
      else error("unexpected native Object Storage list envelope") end
      | if (.objects | all(type=="object" and (.name|type)=="string" and (.size|type)=="number"))
        then . else error("incomplete object metadata") end' "$output.raw" > "$output"
}

e3_archive_logs() {
    local bucket index count name expected_size
    bucket=$(jq -r '.values.root_module.resources[]? | select(.address=="oci_objectstorage_bucket.logs[0]") | .values.name' "$run_dir/state.json")
    [[ -n "$bucket" ]] || return 0
    [[ "$bucket" == "$run_id-logs" ]] || die 'unverified log bucket name'
    e3_list_log_objects "$bucket" "$run_dir/fsdr-archive/objects.json"
    count=$(jq '.objects|length' "$run_dir/fsdr-archive/objects.json")
    for ((index=0; index<count; index++)); do
        name=$(jq -r --argjson i "$index" '.objects[$i].name' "$run_dir/fsdr-archive/objects.json")
        expected_size=$(jq -r --argjson i "$index" '.objects[$i].size' "$run_dir/fsdr-archive/objects.json")
        cloud os object get --bucket-name "$bucket" --namespace-name "$namespace" --name "$name" \
            --file "$run_dir/fsdr-archive/object-$index" > "$run_dir/fsdr-archive/object-$index-receipt.json"
        python3 -c 'from pathlib import Path; import sys; assert Path(sys.argv[1]).stat().st_size==int(sys.argv[2])' \
            "$run_dir/fsdr-archive/object-$index" "$expected_size" || die 'archived object size differs'
    done
    # Receipt precedes disassociation, which can delete native execution logs.
    printf '%s\n' "$bucket" > "$run_dir/fsdr-archive/archived-bucket"
}

e3_delete_archived_logs() {
    local bucket index count name
    [[ -s "$run_dir/fsdr-archive/archived-bucket" ]] || return 0
    bucket=$(cat "$run_dir/fsdr-archive/archived-bucket")
    e3_list_log_objects "$bucket" "$run_dir/remaining-log-objects.json"
    count=$(jq '.objects|length' "$run_dir/remaining-log-objects.json")
    for ((index=0; index<count; index++)); do
        name=$(jq -r --argjson i "$index" '.objects[$i].name' "$run_dir/remaining-log-objects.json")
        jq -e --arg name "$name" 'any(.objects[]; .name==$name)' "$run_dir/fsdr-archive/objects.json" >/dev/null ||
            die 'new unarchived log object appeared; preserve before retry'
        cloud os object delete --bucket-name "$bucket" --namespace-name "$namespace" --name "$name" --force > "$run_dir/delete-log-$index.json"
    done
}

e3_recovered_cleanup() {
    local file member type id source vm group replica boot
    source=$(jq -r '.["oci_core_instance.primary"] // empty' "$run_dir/pre-cleanup-state-ids.json")
    group=$(jq -r '.["oci_core_volume_group.boot[0]"] // empty' "$run_dir/pre-cleanup-state-ids.json")
    # Membership is retained before disassociation; delete guests before volumes.
    for file in "$run_dir/fsdr-archive/"group-*.json; do
        [[ -f "$file" ]] || continue
        while IFS= read -r id; do
            [[ "$id" != "$source" ]] || continue
            jq -e --arg id "$id" 'index($id)==null' "$run_dir/initial.json" >/dev/null || die 'refusing baseline guest deletion'
            cloud compute instance get --instance-id "$id" > "$run_dir/cleanup-recovered-vm.json"
            jq -e --arg id "$id" --arg child "$child" --arg ad "$standby_ad" '.data | .id==$id and ."compartment-id"==$child and ."availability-domain"==$ad' \
                "$run_dir/cleanup-recovered-vm.json" >/dev/null || die 'unverified recovered VM placement'
            cloud compute instance terminate --instance-id "$id" --preserve-boot-volume true --force \
                --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/recovered-terminate.log"
        done < <(jq -r '.data.members[]? | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"' "$file")
    done
    for file in "$run_dir/fsdr-archive/"group-*.json; do
        [[ -f "$file" ]] || continue
        while IFS= read -r id; do
            [[ "$id" != "$group" ]] || continue
            jq -e --arg id "$id" 'index($id)==null' "$run_dir/initial.json" >/dev/null || die 'refusing baseline group deletion'
            cloud bv volume-group get --volume-group-id "$id" > "$run_dir/cleanup-recovered-group.json"
            replica=$(output_id replica_id)
            cloud_list bv boot-volume list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$run_dir/cleanup-recovered-boots.json"
            boot=$(guard activation "$run_dir/cleanup-recovered-group.json" "$run_dir/cleanup-recovered-boots.json" "$replica" "$child" "$standby_ad")
            jq -e --arg id "$boot" 'index($id)==null' "$run_dir/initial.json" >/dev/null || die 'refusing baseline boot deletion'
            cloud bv volume-group delete --volume-group-id "$id" --force --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/recovered-group-delete.log"
            cloud bv boot-volume delete --boot-volume-id "$boot" --force --wait-for-state TERMINATED --max-wait-seconds "$guest_timeout" > "$run_dir/recovered-boot-delete.log"
        done < <(jq -r '.data.members[]? | select(."member-type"=="VOLUME_GROUP") | ."member-id"' "$file")
    done
}

e2_cleanup() {
    [[ -s "$run_dir/terraform.tfstate" ]] || return 0
    set_stage e3-native-cleanup
    e3_archive_and_disassociate
    e3_recovered_cleanup
    e3_delete_archived_logs
    # A targeted native plan cannot restore protection-group members changed by FSDR.
    if jq -e '.values.root_module.resources[]? | select(.address=="oci_core_volume_group.boot[0]") | .values.volume_group_replicas | length>0' "$run_dir/state.json" >/dev/null; then
        state_ids > "$run_dir/replication-state-ids.json"
        jq '.disable_volume_group_replication=true' "$run_dir/terraform.tfvars.json" > "$run_dir/cleanup.tfvars.json"
        mv "$run_dir/cleanup.tfvars.json" "$run_dir/terraform.tfvars.json"
        terraform_at plan -no-color -lock-timeout=30s '-target=oci_core_volume_group.boot[0]' \
            -var-file="$run_dir/terraform.tfvars.json" -out="$run_dir/disable-replication.tfplan" > "$run_dir/disable-replication-plan.log"
        terraform_at show -json "$run_dir/disable-replication.tfplan" > "$run_dir/disable-replication-plan.json"
        guard plan disable-replication "$run_dir/disable-replication-plan.json" "$run_dir/terraform.tfvars.json" "$run_dir/replication-state-ids.json"
        terraform_at apply -no-color -lock-timeout=30s "$run_dir/disable-replication.tfplan" > "$run_dir/disable-replication.log"
    fi
}
