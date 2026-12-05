#!/usr/bin/env bash
# Reuse read-only scope discovery and locking; never enter a mutation path.
source "$(dirname "${BASH_SOURCE[0]}")/run-e1.sh"
usage() {
    printf '%s\n' 'Usage: bash tests/integration/run-e3.sh --fixture /absolute/settings.json --preflight|--plan-only'
}
guard() { python3 -B "$repo/tests/integration/e3_guard.py" "$@"; }
e2_inventory() {
    local directory=$1 ad index=0
    for ad in "$primary_ad" "$standby_ad"; do
        index=$((index+1))
        cloud_list bv volume-group list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/groups-$index.json"
        cloud_list bv volume-group-replica list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/replicas-$index.json"
    done
    cloud_list disaster-recovery dr-protection-group list --compartment-id "$child" --all > "$directory/dr-groups.json"
}
e2_prepare() {
    jq '.enable_recovery = true | .enable_volume_replication = true' "$run_dir/terraform.tfvars.json" > "$run_dir/e3.tfvars.json"
    mv "$run_dir/e3.tfvars.json" "$run_dir/terraform.tfvars.json"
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
            --plan-only|--preflight)
                [[ -z "$e3_action" ]] || die 'choose exactly one E.3 readiness action'
                e3_action=${item#--} ;;
            --execute|--runs) die 'native FSDR execution and teardown are not yet implemented' ;;
            -h|--help) usage; return ;;
            *) args+=("$item") ;;
        esac
    done
    [[ -n "$e3_action" ]] || die 'choose --preflight or --plan-only'
    # Always force shared run_once onto its read-only branch.
    main "${args[@]}" --preflight
}
source "$(dirname "${BASH_SOURCE[0]}")/e3_execution.sh"
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then e3_main "$@"; fi
