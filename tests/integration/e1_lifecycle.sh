# Sourced by run-e1.sh. The runner owns these functions and their run context.

state_ids() {
    terraform_at show -json "$run_dir/terraform.tfstate" > "$run_dir/state.json"
    jq -ce '[.values.root_module.resources[]? | select(.mode == "managed")
        | {key:.address,value:.values.id}] | from_entries' "$run_dir/state.json"
}

output_id() {
    jq -er --arg key "$1" '.lab.value[$key] | select(type == "string" and length > 0)' "$run_dir/outputs.json"
}

verify_landing_zone() {
    local expected="$run_id-smoke"
    primary_id=$(output_id primary_id)
    vcn=$(output_id vcn_id)
    primary_subnet=$(output_id primary_subnet_id)
    standby_subnet=$(output_id standby_subnet_id)

    set_stage security-zone
    local zone_id recipe_id deny_subnet
    if [[ "$create_security_zone" == true ]]; then
        zone_id=$(output_id zone_id)
        recipe_id=$(output_id recipe_id)
    else
        zone_id=$existing_zone_id
        recipe_id=$existing_recipe_id
    fi
    guard_region cloud-guard security-zone get --security-zone-id "$zone_id" > "$run_dir/zone.json"
    jq -e --arg child "$child" --arg recipe "$recipe_id" --arg id "$zone_id" '
        .data | .id == $id and ."security-zone-recipe-id" == $recipe and ."lifecycle-state" == "ACTIVE"
        and (."compartment-id" == $child or ((."inherited-by-compartments" // []) | index($child) != null))' \
        "$run_dir/zone.json" >/dev/null || die "Security Zone does not match the approved child and recipe"
    guard_region cloud-guard security-recipe get --security-recipe-id "$recipe_id" > "$run_dir/recipe.json"
    if [[ "$create_security_zone" == true ]]; then
        jq -e --argjson policies "$policy_ids" '.data."security-policies" | sort == ($policies|[.[]]|sort)' \
            "$run_dir/recipe.json" >/dev/null || die "live recipe differs from the verified policies"
    fi
    require_private_network primary "$primary_subnet"
    require_private_network standby "$standby_subnet"
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" primary >/dev/null
    deny_subnet=$(jq -er '.deny_public_subnets' <<< "$policy_ids")
    if jq -e --arg policy "$deny_subnet" '.data."security-policies" | index($policy) != null' \
        "$run_dir/recipe.json" >/dev/null; then
        policy_probe
        set_stage subnet-denial-verified
    else
        set_stage subnet-denial-policy-absent
    fi

    set_stage smoke-vm
    jq -e --arg run "$run_id" '.data."freeform-tags"."oci-lab-e1-run" == $run' \
        "$run_dir/primary-instance.json" >/dev/null || die "unexpected smoke VM ownership"
    run_guest_command "$primary_id" smoke "printf '%s' '$expected'"
    printf '%s' "$expected" > "$run_dir/smoke-expected"
    cmp "$run_dir/smoke-expected" "$run_dir/smoke-output" || die "unexpected guest smoke result"
    set_stage smoke-verified
}

cleanup() {
    local state_path="$run_dir/terraform.tfstate" id index expiry
    set_stage cleanup
    if declare -F e2_cleanup >/dev/null; then e2_cleanup; fi
    if [[ -s "$state_path" ]]; then
        state_ids > "$run_dir/state-ids.json"
        if [[ -s "$run_dir/probe.id" ]]; then
            id=$(cat "$run_dir/probe.id")
            cloud network subnet delete --subnet-id "$id" --force --wait-for-state TERMINATED \
                --max-wait-seconds "$guest_timeout"
        fi
        terraform_at plan -destroy -no-color -lock-timeout=30s -var-file="$run_dir/terraform.tfvars.json" \
            -out="$run_dir/teardown.tfplan" > "$run_dir/teardown-plan.log"
        terraform_at show -json "$run_dir/teardown.tfplan" > "$run_dir/teardown-plan.json"
        guard plan destroy "$run_dir/teardown-plan.json" "$run_dir/terraform.tfvars.json" "$run_dir/state-ids.json"
        terraform_at apply -no-color -lock-timeout=30s "$run_dir/teardown.tfplan" > "$run_dir/teardown.log"
        [[ -z "$(terraform_at state list)" ]] || die "Terraform state still contains resources"
    fi
    expiry=$((SECONDS + guest_timeout))
    index=0
    while :; do
        index=$((index + 1))
        inventory "final-$index"
        cp "$run_dir/final-$index.json" "$run_dir/final.json"
        if cmp -s "$run_dir/initial.json" "$run_dir/final.json"; then
            break
        fi
        (( SECONDS < expiry )) || die "residual OCI resource identities are in final.json"
        sleep 15
    done
    cleanup_complete=true
    set_stage cleanup-verified
}

on_exit() {
    local status=$? cleanup_status=0
    trap - EXIT INT TERM
    if (( status != 0 )) && [[ "$may_have_mutated" == true && "$cleanup_started" == false ]]; then
        set +e
        (set -e; cleanup) > "$run_dir/failure-cleanup.log" 2>&1
        cleanup_status=$?
        set -e
    fi
    if (( status != 0 )); then
        printf 'E.1 stopped at %s. Inspect protected evidence in %s.\n' "$stage" "$run_dir" >&2
        if (( cleanup_status != 0 )) || [[ "$cleanup_started" == true && "$cleanup_complete" == false ]]; then
            printf '%s\n' 'Cleanup requires reconciliation before another run.' >&2
        fi
    fi
    exit "$status"
}

run_once() (
    requested_preflight=$1
    stage=startup may_have_mutated=false
    cleanup_started=false cleanup_complete=false
    run_id=$(python3 -c 'from secrets import token_hex; print("e1-" + token_hex(12))')
    run_dir="$evidence_root/$run_id"
    mkdir "$run_dir"
    trap on_exit EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    printf 'E.1 evidence: %s\n' "$run_dir"
    cp "$settings_file" "$run_dir/settings.json"
    preflight
    if declare -F e2_prepare >/dev/null; then e2_prepare; fi
    if [[ "$requested_preflight" == true ]]; then
        set_stage preflight-verified
        exit 0
    fi
    set_stage terraform-setup
    terraform_at init -no-color -input=false -lockfile=readonly \
        -backend-config="path=$run_dir/terraform.tfstate" > "$run_dir/init.log"
    terraform_at plan -no-color -lock-timeout=30s -var-file="$run_dir/terraform.tfvars.json" \
        -out="$run_dir/setup.tfplan" > "$run_dir/setup-plan.log"
    terraform_at show -json "$run_dir/setup.tfplan" > "$run_dir/setup-plan.json"
    guard plan create "$run_dir/setup-plan.json" "$run_dir/terraform.tfvars.json" /dev/null
    may_have_mutated=true
    terraform_at apply -no-color -lock-timeout=30s "$run_dir/setup.tfplan" > "$run_dir/setup.log"
    terraform_at output -json > "$run_dir/outputs.json"
    verify_landing_zone
    if declare -F e2_verify >/dev/null; then e2_verify; fi
    cleanup_started=true
    cleanup
)

main() {
    local fixture_path= run_count=1 requested_preflight=false command_name i
    while (( $# )); do
        case "$1" in
            --fixture) (( $# > 1 )) || die "missing fixture path"; fixture_path=$2; shift ;;
            --runs) (( $# > 1 )) || die "missing run count"; run_count=$2; shift ;;
            --preflight) requested_preflight=true ;;
            -h|--help) usage; return ;;
            *) usage >&2; die "unexpected argument $1" ;;
        esac
        shift
    done
    [[ "$fixture_path" == /* && -f "$fixture_path" ]] || die "provide an approved absolute fixture path"
    [[ "$run_count" == 1 || "$run_count" == 2 ]] || die "expected --runs 1 or 2"
    for command_name in oci terraform jq python3 git; do
        command -v "$command_name" >/dev/null || die "missing $command_name"
    done
    repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
    # Environment configuration. Use the approved API-key profile and regional All Services name.
    : "${OCI_CLI_PROFILE:?Set OCI_CLI_PROFILE to the approved OCI API-key profile}"
    : "${OCI_LAB_SERVICE_NAME:?Set OCI_LAB_SERVICE_NAME to the regional All Services service name}"
    profile_file="$HOME/.oci/config"
    settings_file=$(mktemp "${TMPDIR:-/tmp}/oci-lab-e1-settings.XXXXXXXX")
    trap 'rm -f -- "$settings_file"' EXIT
    guard fixture "$fixture_path" "$profile_file" "$repo" "$OCI_CLI_PROFILE" > "$settings_file"
    region=$(jq -r .region "$settings_file")
    reporting_region=$(jq -r .reporting_region "$settings_file")
    tenancy=$(jq -r .tenancy_id "$settings_file")
    parent=$(jq -r .parent_id "$settings_file")
    child=$(jq -r .compartment_id "$settings_file")
    primary_ad=$(jq -r .primary_ad "$settings_file")
    standby_ad=$(jq -r .standby_ad "$settings_file")
    probe_cidr=$(jq -r .probe_cidr "$settings_file")
    evidence_root=$(jq -r .evidence_directory "$settings_file")
    guest_timeout=$(jq -r .guest_timeout "$settings_file")
    e1_lock="$evidence_root/.e1-$child"
    mkdir "$e1_lock" || die "another run holds this child lock in the evidence directory"
    trap 'rmdir -- "$e1_lock"; rm -f -- "$settings_file"' EXIT
    if [[ "$requested_preflight" == true ]]; then
        run_count=1
    fi
    for ((i=1; i<=run_count; i++)); do
        run_once "$requested_preflight"
    done
}
