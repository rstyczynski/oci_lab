#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

usage() {
    printf '%s\n' 'Usage: bash tests/integration/run-e1.sh --fixture /absolute/settings.json [--runs 1|2] [--preflight]'
}

die() {
    printf 'E.1 %s: %s\n' "${stage:-startup}" "$*" >&2
    exit 1
}

set_stage() {
    stage=$1
    printf '%s %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$stage" | tee -a "$run_dir/stages.log"
}

oci_at() {
    local target_region=$1
    shift
    env -i HOME="$HOME" PATH="$PATH" OCI_CLI_AUTH=api_key OCI_CLI_PROFILE="$OCI_CLI_PROFILE" \
        OCI_CLI_RC_FILE=/dev/null oci --config-file "$profile_file" --region "$target_region" \
        --connection-timeout 10 --read-timeout 60 --no-retry "$@"
}

cloud() { oci_at "$region" "$@"; }
guard_region() { oci_at "$reporting_region" "$@"; }

oci_list() {
    local response
    response=$(oci_at "$@") || return
    if [[ -z "$response" ]]; then
        response='{"data":[]}'
    fi
    printf '%s\n' "$response"
}

cloud_list() { oci_list "$region" "$@"; }
guard_list() { oci_list "$reporting_region" "$@"; }
terraform_at() {
    env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$run_dir/tf-data" \
        TF_IN_AUTOMATION=1 TF_INPUT=0 terraform -chdir="$repo/infra/lab" "$@"
}
guard() { python3 -B "$repo/tests/integration/e1_guard.py" "$@"; }

list_ids() {
    jq -ce --arg source "${1##*/}" --arg child "$child" '
      (.data | if type == "array" then . else .items end)
      | if $source == "recipes.json" then
          map(select(.owner != "ORACLE" or ."compartment-id" == $child))
        else . end
      | map(select(((."lifecycle-state" // .status // "") | ascii_upcase)
                    | IN("TERMINATED", "DELETED", "DETACHED") | not))
      | map(.id // .identifier // .name // error("missing inventory identity"))
    ' "$1"
}

inventory() {
    local output=$1 directory="$run_dir/inventory-$1" ad index=0 region_to_search file
    mkdir "$directory"
    cloud_list compute instance list --compartment-id "$child" --all > "$directory/instances.json"
    cloud_list network vcn list --compartment-id "$child" --all > "$directory/vcns.json"
    cloud_list network subnet list --compartment-id "$child" --all > "$directory/subnets.json"
    cloud_list network service-gateway list --compartment-id "$child" --all > "$directory/gateways.json"
    cloud_list iam policy list --compartment-id "$child" --all > "$directory/iam-policies.json"
    cloud_list os bucket list --compartment-id "$child" --namespace-name "$namespace" --all > "$directory/buckets.json"
    guard_list cloud-guard target list --compartment-id "$child" --all > "$directory/targets.json"
    guard_list cloud-guard security-zone-collection list-security-zones --compartment-id "$child" \
        --is-required-security-zones-in-subtree true --all > "$directory/zones.json"
    guard_list cloud-guard security-recipe-collection list-security-recipes --compartment-id "$child" \
        --all > "$directory/recipes.json"
    for ad in "$primary_ad" "$standby_ad"; do
        index=$((index + 1))
        cloud_list bv boot-volume list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/boot-$index.json"
        cloud_list bv volume list --compartment-id "$child" --availability-domain "$ad" --all > "$directory/volumes-$index.json"
    done
    for region_to_search in $(printf '%s\n' "$region" "$reporting_region" | sort -u); do
        oci_list "$region_to_search" search resource structured-search --limit 100 \
            --query-text "query all resources where compartmentId = '$child'" > "$directory/search-$region_to_search.json"
        jq -e '."opc-next-page" == null' "$directory/search-$region_to_search.json" >/dev/null ||
            die "resource search inventory requires another page"
    done
    if declare -F e2_inventory >/dev/null; then e2_inventory "$directory"; fi
    for file in "$directory/"*.json; do list_ids "$file"; done |
        jq -s 'add | unique' > "$run_dir/$output.json"
}

discover_existing_zone() {
    local scope zone_id match
    create_security_zone=true
    existing_zone_resources='[]'
    for scope in "$child" "$parent" "$tenancy"; do
        guard_list cloud-guard security-zone-collection list-security-zones --compartment-id "$scope" \
            --is-required-security-zones-in-subtree false --all > "$run_dir/zone-candidates.json"
        jq -r --arg scope "$scope" '(.data | if type == "array" then . else .items end)[] |
            select(."compartment-id" == $scope and ."lifecycle-state" != "DELETED") | .id' \
            "$run_dir/zone-candidates.json" > "$run_dir/zone-candidates.ids"
        match=
        while IFS= read -r zone_id; do
            guard_region cloud-guard security-zone get --security-zone-id "$zone_id" > "$run_dir/zone-candidate.json"
            if jq -e --arg child "$child" ' .data | ."compartment-id" == $child or
                ((."inherited-by-compartments" // []) | index($child) != null)' "$run_dir/zone-candidate.json" >/dev/null; then
                [[ -z "$match" ]] || die "more than one Security Zone applies at the same scope"
                jq -e '.data."lifecycle-state" == "ACTIVE"' "$run_dir/zone-candidate.json" >/dev/null ||
                    die "the existing Security Zone is not active"
                match=$zone_id
                cp "$run_dir/zone-candidate.json" "$run_dir/existing-zone.json"
            fi
        done < "$run_dir/zone-candidates.ids"
        if [[ -n "$match" ]]; then
            existing_zone_id=$match
            existing_recipe_id=$(jq -er '.data."security-zone-recipe-id"' "$run_dir/existing-zone.json")
            existing_zone_resources=$(jq -ce '.data | [.id, ."security-zone-recipe-id", ."security-zone-target-id"] |
                map(select(type == "string" and length > 0))' "$run_dir/existing-zone.json")
            create_security_zone=false
            return
        fi
    done
}

preflight() {
    set_stage preflight
    cloud iam compartment get --compartment-id "$parent" > "$run_dir/parent.json"
    jq -e --arg parent "$parent" --arg tenancy "$tenancy" '
        .data | .id == $parent and ."compartment-id" == $tenancy and ."lifecycle-state" == "ACTIVE"' \
        "$run_dir/parent.json" >/dev/null || die "the approved parent is not an active tenancy-level compartment"
    cloud iam compartment get --compartment-id "$child" > "$run_dir/child.json"
    jq -e --arg parent "$parent" '.data | ."compartment-id" == $parent and ."lifecycle-state" == "ACTIVE"' \
        "$run_dir/child.json" >/dev/null || die "target is not an active direct child of the approved parent"
    cloud_list iam compartment list --compartment-id "$child" --all > "$run_dir/children.json"
    jq -e '[.data[] | select(."lifecycle-state" != "DELETED")] | length == 0' "$run_dir/children.json" >/dev/null ||
        die "the lab child contains subcompartments"
    cloud iam availability-domain list --compartment-id "$tenancy" > "$run_dir/ads.json"
    jq -e --arg primary "$primary_ad" --arg standby "$standby_ad" '[.data[].name]
        | index($primary) != null and index($standby) != null' "$run_dir/ads.json" >/dev/null ||
        die "fixture availability domains are absent from this region"
    guard_region cloud-guard configuration get --compartment-id "$tenancy" > "$run_dir/cloud-guard.json"
    jq -e --arg region "$reporting_region" '.data | .status == "ENABLED" and ."reporting-region" == $region' \
        "$run_dir/cloud-guard.json" >/dev/null || die "verify Cloud Guard status and reporting region"
    discover_existing_zone
    local ad shape image
    shape=$(jq -er .shape "$run_dir/settings.json")
    image=$(jq -er .image_id "$run_dir/settings.json")
    for ad in "$primary_ad" "$standby_ad"; do
        cloud compute shape list --compartment-id "$child" --availability-domain "$ad" \
            --image-id "$image" --all > "$run_dir/shapes-${ad##*-}.json"
        jq -e --arg shape "$shape" '.data | any(.shape == $shape)' \
           "$run_dir/shapes-${ad##*-}.json" >/dev/null || die "approved image and shape are not listed in $ad"
    done
    cloud os ns get --compartment-id "$child" --query data --raw-output > "$run_dir/namespace"
    namespace=$(cat "$run_dir/namespace")
    [[ "$namespace" =~ ^[a-zA-Z0-9_-]+$ ]] || die "could not resolve Object Storage namespace"
    guard_region cloud-guard security-policy-collection list-security-policies \
        --compartment-id "$tenancy" --all > "$run_dir/policies.json"
    policy_ids=$(jq -ce '
        ["deny_db_instance_public_access", "deny_public_exposure_of_security_zone_instances",
         "deny_public_load_balancer", "deny_public_subnets"] as $required
        | [.data.items[] | select(.owner == "ORACLE" and ."lifecycle-state" == "ACTIVE")
           | {key:(."display-name"|ascii_downcase|gsub("[ _]+";"_")), value:.id}
           | select(.key as $name | $required | index($name))]
        | select(length == ($required|length)
                 and ([.[].key]|sort) == $required and ([.[].value]|unique|length) == ($required|length))
        | from_entries' "$run_dir/policies.json") ||
        die "could not uniquely resolve all required active Oracle Security Zone policies"
    inventory initial
    jq -e --argjson existing "$existing_zone_resources" '(. - $existing) | length == 0' "$run_dir/initial.json" >/dev/null ||
        die "the dedicated child must be empty before a run; inspect its baseline inventory"
    jq '{estimated_run_cost,cost_currency}' "$run_dir/settings.json" > "$run_dir/cost-estimate.json"
    cloud network service list --all > "$run_dir/services.json"
    local service
    service=$(jq -ce --arg name "$OCI_LAB_SERVICE_NAME" '[.data[] | select(.name == $name)]
        | select(length == 1) | .[0] | {service_id:.id,service_cidr:."cidr-block"}' "$run_dir/services.json") ||
        die "could not uniquely identify the configured regional Oracle services destination"
    cloud_list instance-agent command list --compartment-id "$child" --limit 1 > "$run_dir/command-api.json"
    jq --arg profile "$OCI_CLI_PROFILE" --arg run "$run_id" --arg namespace "$namespace" --argjson policies "$policy_ids" --argjson service "$service" --argjson create_zone "$create_security_zone" '
        {oci_profile:$profile,
         lab: ({compartment_id,region,reporting_region,primary_ad,standby_ad,shape,ocpus,memory_in_gbs,
            image_id,vcn_cidr,primary_cidr,standby_cidr}
          + $service + {run_id:$run,namespace:$namespace,security_policy_ids:$policies}),
         public_workload:false,enable_recovery:false,create_security_zone:$create_zone}' "$run_dir/settings.json" > "$run_dir/terraform.tfvars.json"
}

check_vnic() {
    local vm=$1 subnet=$2 ad=$3 label=$4
    cloud compute instance get --instance-id "$vm" > "$run_dir/$label-instance.json"
    jq -e --arg id "$vm" --arg child "$child" --arg ad "$ad" '.data | .id == $id
        and ."compartment-id" == $child and ."availability-domain" == $ad and ."lifecycle-state" == "RUNNING"' \
        "$run_dir/$label-instance.json" >/dev/null || die "unexpected $label VM placement or state"
    cloud compute instance list-vnics --instance-id "$vm" --all > "$run_dir/$label-vnics.json"
    jq -er --arg subnet "$subnet" '.data | select(length == 1) | .[0] |
        select(."subnet-id" == $subnet and ."public-ip" == null
            and ((."ipv6-addresses" // []) | length == 0) and ."is-primary" == true)
        | ."private-ip" | select(type == "string" and test("^[0-9.]+$"))' "$run_dir/$label-vnics.json"
}

run_guest_command() {
    local vm=$1 label=$2 script=$3 id state
    local end=$((SECONDS + guest_timeout))
    cloud instance-agent command create --compartment-id "$child" --display-name "$run_id-$label" \
        --timeout-in-seconds 60 --target "$(jq -nc --arg vm "$vm" '{instanceId:$vm}')" \
        --content "$(jq -nc --arg script "$script" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')" \
        > "$run_dir/$label-command.json"
    id=$(jq -er --arg vm "$vm" '.data | select(.target."instance-id" == $vm) | .id' "$run_dir/$label-command.json") ||
        die "$label Run Command returned an unexpected target"
    while (( SECONDS < end )); do
        cloud instance-agent command-execution get --command-id "$id" --instance-id "$vm" \
            > "$run_dir/$label-execution.json"
        state=$(jq -er --arg vm "$vm" --arg id "$id" '.data |
            select(."instance-id" == $vm and ."instance-agent-command-id" == $id) |
            ."lifecycle-state"' "$run_dir/$label-execution.json") ||
            die "$label Run Command returned an unexpected execution identity"
        case "$state" in
            SUCCEEDED)
                jq -ej '.data.content | select(."exit-code" == 0 and ."output-type" == "TEXT") |
                    .text | select(type == "string")' "$run_dir/$label-execution.json" > "$run_dir/$label-output" ||
                    die "$label Run Command did not return successful text output"
                return ;;
            FAILED|TIMED_OUT|CANCELED)
                die "$label Run Command ended in $state" ;;
        esac
        sleep 10
    done
    die "$label Run Command timed out; inspect the retained execution record"
}

require_private_network() {
    local label=$1 subnet=$2
    cloud network subnet get --subnet-id "$subnet" > "$run_dir/$label-subnet.json"
    jq -e --arg child "$child" --arg vcn "$vcn" '.data |
        ."compartment-id" == $child and ."vcn-id" == $vcn and ."prohibit-public-ip-on-vnic" == true' \
        "$run_dir/$label-subnet.json" >/dev/null || die "unexpected $label subnet scope or privacy"
}

policy_probe() {
    local probe_name="$run_id-public-probe" probe_file="$run_dir/probe.json"
    # The request uses a dedicated CIDR with no internet gateway or public routes.
    if cloud network subnet create --compartment-id "$child" --vcn-id "$vcn" \
        --cidr-block "$probe_cidr" --display-name "$probe_name" --prohibit-public-ip-on-vnic false \
        --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" \
        > "$probe_file" 2> "$run_dir/probe-error.log"; then
        jq -er --arg child "$child" --arg vcn "$vcn" --arg name "$probe_name" --arg run "$run_id" '
            .data | select(."compartment-id" == $child and ."vcn-id" == $vcn and ."display-name" == $name
                and ."freeform-tags"."oci-lab-e1-run" == $run) | .id' "$probe_file" > "$run_dir/probe.id"
        die "the Security Zone accepted the public subnet probe"
    fi
    grep -Eiq 'security[ _-]*zone|securityzone' "$run_dir/probe-error.log" &&
        grep -Eiq 'deny[ _-]+public[ _-]+subnets|subnets?[^[:cntrl:]]*(must be private|cannot be public|can.t be public)' \
            "$run_dir/probe-error.log" || die "public probe did not return a policy-specific denial"
}

source "$(dirname "${BASH_SOURCE[0]}")/e1_lifecycle.sh"

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
