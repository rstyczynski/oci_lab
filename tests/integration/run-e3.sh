#!/usr/bin/env bash
# Reuse isolated E.1 scope discovery, locking and declared-resource lifecycle.
source "$(dirname "${BASH_SOURCE[0]}")/run-e1.sh"
usage() {
    printf '%s\n' 'Usage: bash tests/integration/run-e3.sh --fixture /absolute/settings.json --preflight|--plan-only|--execute'
}
guard() { python3 -B "$repo/tests/integration/e3_guard.py" "$@"; }
# Optional native plugin cache avoids redownloading the same locked provider.
terraform_at() {
    local cache_env=()
    if [[ -n "${TF_PLUGIN_CACHE_DIR:-}" ]]; then cache_env+=("TF_PLUGIN_CACHE_DIR=$TF_PLUGIN_CACHE_DIR"); fi
    env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$run_dir/tf-data" \
        "${cache_env[@]}" TF_IN_AUTOMATION=1 TF_INPUT=0 terraform -chdir="$repo/infra/lab" "$@"
}
e2_inventory() {
    local directory=$1 ad index=0
    for ad in "$primary_ad" "$standby_ad"; do
        index=$((index+1))
        cloud_list bv volume-group list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/groups-$index.json"
        cloud_list bv volume-group-replica list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/replicas-$index.json"
    done
    cloud_list disaster-recovery dr-protection-group list --compartment-id "$child" --all > "$directory/dr-groups.json"
}
# E.3 acceptance excludes Security Zone enforcement by PO decision 2026-12-05.
# Retain private placement, owned guest identity and exact smoke verification.
verify_landing_zone() {
    local expected="$run_id-smoke"
    primary_id=$(output_id primary_id)
    vcn=$(output_id vcn_id)
    primary_subnet=$(output_id primary_subnet_id)
    standby_subnet=$(output_id standby_subnet_id)
    set_stage e3-private-network
    require_private_network primary "$primary_subnet"
    require_private_network standby "$standby_subnet"
    check_vnic "$primary_id" "$primary_subnet" "$primary_ad" primary >/dev/null
    jq -e --arg run "$run_id" '.data."freeform-tags"."oci-lab-e1-run" == $run' \
        "$run_dir/primary-instance.json" >/dev/null || die 'unexpected primary VM ownership'
    set_stage smoke-vm
    run_guest_command "$primary_id" smoke "printf '%s' '$expected'"
    printf '%s' "$expected" > "$run_dir/smoke-expected"
    cmp "$run_dir/smoke-expected" "$run_dir/smoke-output" || die 'unexpected guest smoke result'
    set_stage smoke-verified
}
e2_prepare() {
    jq '.enable_recovery = true | .enable_volume_replication = true' "$run_dir/terraform.tfvars.json" > "$run_dir/e3.tfvars.json"
    mv "$run_dir/e3.tfvars.json" "$run_dir/terraform.tfvars.json"
    if [[ "$e3_action" == execute ]]; then
        jq -e '.e3_estimate_confirmed == true' "$run_dir/settings.json" >/dev/null ||
            die 'fixture must confirm the E.3 compute/storage/FSDR/log estimate'
    fi
    if [[ "$e3_action" == plan-only ]]; then
        set_stage e3-plan-only
        terraform_at init -no-color -input=false -lockfile=readonly \
            -backend-config="path=$run_dir/terraform.tfstate" > "$run_dir/init.log"
        terraform_at plan -no-color -lock-timeout=30s -var-file="$run_dir/terraform.tfvars.json" \
            -out="$run_dir/setup.tfplan" > "$run_dir/setup-plan.log"
        terraform_at show -json "$run_dir/setup.tfplan" > "$run_dir/setup-plan.json"
        guard plan create "$run_dir/setup-plan.json" "$run_dir/terraform.tfvars.json" /dev/null
        set_stage e3-plan-verified
    fi
}
e3_main() {
    local args=() item
    e3_action=
    for item in "$@"; do
        case "$item" in
            --plan-only|--preflight|--execute)
                [[ -z "$e3_action" ]] || die 'choose exactly one E.3 readiness action'
                e3_action=${item#--} ;;
            --runs) die 'E.3 performs one attempt per explicit invocation' ;;
            -h|--help) usage; return ;;
            *) args+=("$item") ;;
        esac
    done
    [[ -n "$e3_action" ]] || die 'choose --preflight, --plan-only or an authorized --execute'
    if [[ "$e3_action" != execute ]]; then args+=(--preflight); fi
    main "${args[@]}"
}
source "$(dirname "${BASH_SOURCE[0]}")/e3_execution.sh"
source "$(dirname "${BASH_SOURCE[0]}")/e3_recovery.sh"
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then e3_main "$@"; fi
