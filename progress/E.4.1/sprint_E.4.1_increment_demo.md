# E.4.1 simulated operator walkthrough

## Goal and starting state

The simulated operator will return after a crash, rehearse and stop an isolated drill,
and perform a planned round trip. [PLAN](../../PLAN.md) owns scope,
[design](sprint_E.4.1_design.md) owns acceptance and test mapping, and
[tests](sprint_E.4.1_tests.md) owns observed results. This sprint executes a fresh live OCI journey with a simulated independent
operator, explicitly authorized by the Product Owner. Independent human usability
remains outside the resulting claim. E.4 historical observations below are
reference context only; the E.4.1 test record owns the new observed outcome.
The [manual](user_manual.md) owns prerequisites and recovery. The
[SRS](../../docs/srs.md#e4-acceptance-evidence) owns requirements and
[architecture](../../docs/architecture.md#e4-transition-validation) owns native
service responsibilities. [Handover](sprint_E.4.1_handover.md) records P9 review.

The real starting state is an approved empty disposable child compartment,
covered by the retained inherited Security Zone, with access to two distinct
availability domains and an approved private fixture outside Git. Obtain its
scope, image, shape and network values from the administrator's reservation using
the [fixture preparation procedure](../E.1/user_manual.md#prepare-the-fixture).
Use that field schema with actual approved values; E.4.1 uses the runtime profile
below and preserves the existing zone. The E.1 probe/lifecycle commands are not
part of this journey. Add the E.4 estimate fields described below to a protected
copy of the approved fixture before stage 1.

## E.4.1 observed outcome

The fresh simulated-operator run completed all four cases, exact guest data,
restored protection and exact cleanup. The original stage 23 inventory failed
closed at 100 Search records plus continuation. The native limit was corrected
to 1,000 with the completeness guard retained, then the same lab resumed without
repeating a workload transition. All 115 inventory records and log objects
qualified. [BUG-1](sprint_E.4.1_bugs.md) and the
[test record](sprint_E.4.1_tests.md) retain the original failure, assistance,
actual timings and final A3 result. This is corrected reproduction under
simulation; independent human usability is untested.

## Configuration

Run dependent blocks in one Bash session at the Git-discovered checkout root.
Set OCI_CLI_PROFILE to the approved API-key profile and OCI_LAB_SERVICE_NAME
to the regional All Services service name when prompted. Supply the approved
protected fixture outside Git. It defines tenancy, approved parent/child,
region/reporting region, distinct ADs, private CIDRs, image, shape, resources,
guest timeout and protected evidence root. Confirm the four-hour E.4 estimate
in the fixture as e4_estimate_confirmed: true, with a positive
estimated_run_cost and cost_currency EUR or USD. The planning basis is in the
[manual](user_manual.md#prerequisites-and-runtime-configuration). Set guest_timeout to
the bounded native wait ceiling, at most 14,400 seconds; this run used 1,200.
The sprint invocation supplies authority. No identifier or personal profile is a committed executable default.
The code command must be available on PATH to inspect retained local files.

The variables primary_dr and standby_dr identify the original protection-group
pair throughout the exercise. Their names stay fixed when native roles exchange;
read each role from OCI rather than infer it from the variable name. The variable
primary is the initial source VM. Later recovered, returned, outward_vm and
final_vm identify the successive native moving guests. Original placement means
the original AD and protection-group roles, not reuse of the terminated VM ID.

The initial crash path reuses E.3's proven native sequence and marker filename.
It does not imply E.3 itself is rerun or its historical evidence changed.

## Stage 1. Configure one protected session

### Operation and inspection

This sets native connection/wait defaults, validates the protected fixture, acquires the exclusive child lock and isolates Terraform state. Keep this session open through final teardown.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-01/FR-01 setup prerequisite for PBI-032. Presentation slide 7.

E.4 historical qualification (not E.4.1 evidence): The approved fixture passed validation and the exclusive child lock was acquired; native state and evidence were isolated outside Git.

```bash
set -euo pipefail
umask 077
cd "$(git rev-parse --show-toplevel)"
read -r -p 'OCI API-key profile: ' OCI_CLI_PROFILE
read -r -p 'Regional All Services service name: ' OCI_LAB_SERVICE_NAME
export OCI_CLI_AUTH=api_key
export OCI_CLI_RC_FILE=/dev/null
OCI_LAB_CONNECTION_TIMEOUT=10
OCI_LAB_READ_TIMEOUT=60
guest_command_timeout=60
guest_poll_interval=10
resource_poll_interval=15
terraform_lock_timeout=30s
guest_marker_path=/var/tmp/oci-lab-e3-marker
guest_marker_target=$(jq -rn --arg path "$guest_marker_path" '$path | @sh')
oci() {
    command oci --connection-timeout "$OCI_LAB_CONNECTION_TIMEOUT" \
        --read-timeout "$OCI_LAB_READ_TIMEOUT" --no-retry "$@"
}
export OCI_CLI_PROFILE OCI_LAB_SERVICE_NAME
: "${OCI_CLI_PROFILE:?Enter an OCI API-key profile}"
: "${OCI_LAB_SERVICE_NAME:?Enter the regional All Services service name}"
read -r -p 'Absolute path to the approved E.4 fixture: ' fixture
jq -e '(.region | type == "string" and length > 0) and .primary_ad != .standby_ad
  and .e4_estimate_confirmed == true and (.estimated_run_cost | type == "number" and . > 0)
  and (.cost_currency | IN("EUR", "USD"))
  and (.guest_timeout | type == "number" and . == floor and . > 0 and . <= 14400)' "$fixture"
child=$(jq -er .compartment_id "$fixture")
parent=$(jq -er .parent_id "$fixture")
tenancy=$(jq -er .tenancy_id "$fixture")
region=$(jq -er .region "$fixture")
reporting=$(jq -er .reporting_region "$fixture")
primary_ad=$(jq -er .primary_ad "$fixture")
standby_ad=$(jq -er .standby_ad "$fixture")
timeout=$(jq -er .guest_timeout "$fixture")
evidence_root=$(jq -er .evidence_directory "$fixture")
python3 - "$fixture" "$evidence_root" <<'PY'
from pathlib import Path
from sys import argv

root = Path.cwd()
fixture, evidence = (Path(arg).resolve(strict=True) for arg in argv[1:])
if root in (fixture, *fixture.parents, evidence, *evidence.parents) or not evidence.is_dir():
    raise SystemExit("Use a protected fixture and evidence directory outside the checkout")
PY
evidence_root=$(cd "$evidence_root" && pwd -P)
lock="$evidence_root/.e1-$child"
mkdir "$lock"
demo=$(mktemp -d "$evidence_root/e4-demo.XXXXXXXX")
printf 'Protected demo evidence: %s\n' "$demo"
run_id=$(python3 -c 'from secrets import token_hex; print("e1-" + token_hex(12))')
terraform() {
    command env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$demo/tf-data" \
        TF_IN_AUTOMATION=1 TF_INPUT=0 terraform "$@"
}
```

## Stage 2. Validate approved scope and inherited policy

### Operation and inspection

OCI IAM checks the exact approved hierarchy and distinct ADs; Cloud Guard reads preserve the inherited zone without changing its policy.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-01/FR-01 setup prerequisite for PBI-032. Presentation slide 8.

E.4 historical qualification (not E.4.1 evidence): The approved parent/child, two ADs and covering inherited zone passed native inspection. No public workload or zone mutation was introduced.

```bash
oci --region "$region" iam compartment get --compartment-id "$parent" > "$demo/parent.json"
oci --region "$region" iam compartment get --compartment-id "$child" > "$demo/child.json"
jq -e --arg parent "$parent" --arg tenancy "$tenancy" '
  .data | .id == $parent and ."compartment-id" == $tenancy and ."lifecycle-state" == "ACTIVE"' "$demo/parent.json"
jq -e --arg parent "$parent" '.data | ."compartment-id" == $parent
  and ."lifecycle-state" == "ACTIVE"' "$demo/child.json"
oci --region "$region" iam compartment list --compartment-id "$child" --all > "$demo/children.json"
[[ -s "$demo/children.json" ]] || printf '{"data":[]}\n' > "$demo/children.json"
jq -e '[(.data // [])[] | select(."lifecycle-state" != "DELETED")] | length == 0' "$demo/children.json"
oci --region "$region" iam availability-domain list --compartment-id "$tenancy" > "$demo/ads.json"
jq -e --arg a "$primary_ad" --arg b "$standby_ad" '[.data[].name]
  | index($a) != null and index($b) != null' "$demo/ads.json"
oci --region "$reporting" cloud-guard configuration get --compartment-id "$tenancy" |
    jq -e --arg region "$reporting" '.data | .status == "ENABLED" and ."reporting-region" == $region'
zone=
for scope in "$child" "$parent" "$tenancy"; do
    oci --region "$reporting" cloud-guard security-zone-collection list-security-zones \
        --compartment-id "$scope" --is-required-security-zones-in-subtree false --all \
        > "$demo/zone-candidates.json"
    if [[ ! -s "$demo/zone-candidates.json" ]]; then
        printf '{"data":[]}' > "$demo/zone-candidates.json"
    fi
    jq -r --arg scope "$scope" '(.data | if type=="array" then . else .items end)[] |
      select(."compartment-id"==$scope and ."lifecycle-state"!="DELETED") | .id' \
        "$demo/zone-candidates.json" > "$demo/zone-candidates.ids"
    while IFS= read -r candidate; do
        oci --region "$reporting" cloud-guard security-zone get --security-zone-id "$candidate" \
            > "$demo/zone-candidate.json"
        if jq -e --arg child "$child" '.data | ."compartment-id"==$child or
          ((."inherited-by-compartments" // []) | index($child)!=null)' "$demo/zone-candidate.json"; then
            [[ -z "$zone" ]]
            jq -e '.data."lifecycle-state"=="ACTIVE"' "$demo/zone-candidate.json"
            zone=$candidate
        fi
    done < "$demo/zone-candidates.ids"
    [[ -z "$zone" ]] || break
done
[[ -n "$zone" ]]
oci --region "$reporting" cloud-guard security-zone get --security-zone-id "$zone" > "$demo/zone-before.json"
jq -e --arg child "$child" '.data | ."lifecycle-state" == "ACTIVE"
  and (."compartment-id" == $child or ((."inherited-by-compartments" // []) | index($child) != null))' \
  "$demo/zone-before.json"
```

## Stage 3. Record exact baseline inventory

### Operation and inspection

Native lists and resource search record every initial resource identity. The native Search limit is 1,000 records; the continuation-page assertion fails closed if that is insufficient. E.4.1 exposed more than 100 historical/current indexed records during archival, so the former 100-record limit was corrected without truncating inventory. The experiment starts only if the disposable child contains no unrelated resources.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-01/FR-01 setup prerequisite for PBI-032. Presentation slide 8.

E.4 historical qualification (not E.4.1 evidence): The full starting resource inventory contained 0 identities. Its original snapshot was retained through every resume.

```bash
namespace=$(oci --region "$region" os ns get --compartment-id "$child" --query data --raw-output)
inventory() {
    local phase=$1 ad index=0 search_region record
    local dir="$demo/inventory-$phase"
    mkdir "$dir"
    oci --region "$region" compute instance list --compartment-id "$child" --all > "$dir/instances.json"
    oci --region "$region" network vcn list --compartment-id "$child" --all > "$dir/vcns.json"
    oci --region "$region" network subnet list --compartment-id "$child" --all > "$dir/subnets.json"
    oci --region "$region" network service-gateway list --compartment-id "$child" --all > "$dir/gateways.json"
    oci --region "$region" iam policy list --compartment-id "$child" --all > "$dir/policies.json"
    oci --region "$region" \
        os bucket list --compartment-id "$child" --namespace-name "$namespace" --all > "$dir/buckets.json"
    oci --region "$region" \
        disaster-recovery dr-protection-group list --compartment-id "$child" --all > "$dir/dr-groups.json"
    for ad in "$primary_ad" "$standby_ad"; do
        index=$((index + 1))
        oci --region "$region" \
            bv boot-volume list --compartment-id "$child" --availability-domain "$ad" --all > "$dir/boot-$index.json"
        oci --region "$region" \
            bv volume list --compartment-id "$child" --availability-domain "$ad" --all > "$dir/block-$index.json"
        oci --region "$region" \
            bv volume-group list --compartment-id "$child" --availability-domain "$ad" --all > "$dir/groups-$index.json"
        oci --region "$region" \
            bv volume-group-replica list --compartment-id "$child" --availability-domain "$ad" --all > "$dir/replicas-$index.json"
    done
    for search_region in $(printf '%s\n' "$region" "$reporting" | sort -u); do
        oci --region "$search_region" search resource structured-search --limit 1000 \
            --query-text "query all resources where compartmentId = '$child'" > "$dir/search-$search_region.json"
        [[ -s "$dir/search-$search_region.json" ]] ||
            printf '{"data":[]}\n' > "$dir/search-$search_region.json"
        jq -e '."opc-next-page" == null' "$dir/search-$search_region.json" >/dev/null
    done
    for record in "$dir/"*.json; do
        [[ -s "$record" ]] || printf '{"data":[]}\n' > "$record"
    done
    jq -s 'map(.data | if type == "array" then .
        elif type == "object" and (.items | type) == "array" then .items
        else error("unknown native inventory list format") end) | add
      | map(select(((."lifecycle-state" // .status // "") | ascii_upcase)
        | IN("TERMINATED", "DELETED", "DETACHED") | not))
      | map(.id // .identifier // .name // error("missing inventory identity"))
      | unique' "$dir/"*.json > "$demo/$phase.json"
}
inventory before
jq . "$demo/before.json"
jq -e --slurpfile zone "$demo/zone-before.json" '
  (. - ($zone[0].data | [.id, ."security-zone-recipe-id", ."security-zone-target-id"])) | length == 0' \
    "$demo/before.json"
```

## Stage 4. Inspect the native Terraform create plan

### Operation and inspection

Terraform initializes the pinned provider and creates a saved plan with private networking, volume replication and FSDR membership. Review all creates and their compartment/ownership before the next stage. Save the approved runtime settings and native functions locally so a disconnected shell can resume the same state and baseline; the checkpoint contains no API-key material and performs no additional cloud operation.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-01/FR-01 setup prerequisite for PBI-032. Presentation slide 8.

E.4 historical qualification (not E.4.1 evidence): The saved native Terraform plan contained thirteen owned managed creates. The later local checkpoint addition generated and restored successfully without another deployment.

```bash
oci --region "$region" network service list --all > "$demo/services.json"
service=$(jq -ce --arg name "$OCI_LAB_SERVICE_NAME" '[.data[] | select(.name == $name)]
  | select(length == 1) | .[0] | {service_id:.id,service_cidr:."cidr-block"}' "$demo/services.json")
oci --region "$reporting" cloud-guard security-policy-collection list-security-policies \
    --compartment-id "$tenancy" --all > "$demo/policy-catalog.json"
policies=$(jq -ce '
  ["deny_db_instance_public_access","deny_public_exposure_of_security_zone_instances",
   "deny_public_load_balancer","deny_public_subnets"] as $names
  | [.data.items[] | select(.owner == "ORACLE" and ."lifecycle-state" == "ACTIVE")
    | {key:(."display-name"|ascii_downcase|gsub("[ _]+";"_")), value:.id}
    | select(.key as $name | $names | index($name))]
  | select(length == 4 and ([.[].key]|sort) == $names and ([.[].value]|unique|length) == 4)
  | from_entries' "$demo/policy-catalog.json")
jq --arg profile "$OCI_CLI_PROFILE" --arg run "$run_id" --arg ns "$namespace" --argjson service "$service" --argjson policies "$policies" '
  {oci_profile:$profile,
   lab: ({compartment_id,region,reporting_region,primary_ad,standby_ad,shape,ocpus,memory_in_gbs,
     image_id,vcn_cidr,primary_cidr,standby_cidr} + $service
     + {run_id:$run, namespace:$ns, security_policy_ids:$policies}),
   public_workload:false, create_security_zone:false,
   enable_recovery:true, enable_volume_replication:true}' "$fixture" > "$demo/lab.tfvars.json"
terraform -chdir=infra/lab init -lockfile=readonly -backend-config="path=$demo/terraform.tfstate"
terraform -chdir=infra/lab plan -var-file="$demo/lab.tfvars.json" -out="$demo/create.tfplan"
terraform -chdir=infra/lab show "$demo/create.tfplan"
# Preserve approved settings and native functions without credentials or new cloud actions.
{
    declare -p fixture demo run_id region reporting child parent tenancy primary_ad standby_ad timeout evidence_root lock zone namespace guest_marker_path guest_marker_target guest_command_timeout guest_poll_interval resource_poll_interval terraform_lock_timeout OCI_CLI_PROFILE OCI_CLI_AUTH OCI_CLI_RC_FILE OCI_LAB_SERVICE_NAME OCI_LAB_CONNECTION_TIMEOUT OCI_LAB_READ_TIMEOUT
    declare -f oci terraform inventory
} > "$demo/session-before-apply.sh"
chmod 600 "$demo/session-before-apply.sh"
```

## Stage 5. Apply reviewed private topology

### Operation and inspection

Apply only the reviewed saved plan. Inspect native private subnet and VNIC fields; no public IP or IPv6 is accepted.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-01/FR-01 setup prerequisite for PBI-032. Presentation slide 8.

E.4 historical qualification (not E.4.1 evidence): The original apply created eleven managed resources before EOF. Two native inventories and the reviewed two-create retry reconciled the missing primary group and Failover plan. The original exit 1 is retained.

```bash
terraform -chdir=infra/lab apply "$demo/create.tfplan"
terraform -chdir=infra/lab output -json lab > "$demo/lab.json"
primary=$(jq -er .primary_id "$demo/lab.json")
vcn=$(jq -er .vcn_id "$demo/lab.json")
primary_subnet=$(jq -er .primary_subnet_id "$demo/lab.json")
standby_subnet=$(jq -er .standby_subnet_id "$demo/lab.json")
source_group=$(jq -er .volume_group_id "$demo/lab.json")
replica=$(jq -er .replica_id "$demo/lab.json")
primary_dr=$(jq -er .primary_group_id "$demo/lab.json")
standby_dr=$(jq -er .standby_group_id "$demo/lab.json")
plan=$(jq -er .failover_plan_id "$demo/lab.json")
bucket=$(jq -er .bucket_name "$demo/lab.json")
for subnet in "$primary_subnet" "$standby_subnet"; do
    oci --region "$region" network subnet get --subnet-id "$subnet" |
        jq -e --arg child "$child" --arg vcn "$vcn" '.data
          | select(."compartment-id" == $child and ."vcn-id" == $vcn
                   and ."prohibit-public-ip-on-vnic" == true)
          | {name:."display-name", public_ip_prohibited:."prohibit-public-ip-on-vnic"}'
done
oci --region "$region" compute instance list-vnics --instance-id "$primary" --all |
    jq -e --arg subnet "$primary_subnet" '.data | select(length == 1) | .[0]
      | select(."is-primary" and ."subnet-id" == $subnet and ."public-ip" == null
               and ((."ipv6-addresses" // []) | length == 0)) | ."private-ip"'
```

### Recover a closed connection during initial apply

This branch records the observed initial EOF repair. The original apply returned
exit 1 after eleven resources existed. Two native inventories found no accepted
primary group; the reviewed retry created only the missing group and Failover
plan. The network cause remains unknown. Preserve the original result, state,
lock and native responses. Do not retry an ambiguous create until native
inspection has resolved whether the resource exists.

The local checkpoint added to stage 4 captures approved runtime settings and the
native OCI, Terraform and inventory functions. Sourcing it restores that session
without creating another run, acquiring another lock or replacing the baseline.
It contains the profile name, not API-key material. The checkpoint was added and
its generation/restoration verified locally after the historical E.4 run's initial failure;
it was not present before the original failed apply. The actual run resumed
from its retained equivalent protected configuration.

If the original shell exited, start Bash at the checkout root and select its
protected evidence directory. Confirm the old local session and native request
are no longer executing. Restore only that run's generated checkpoint:

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p 'Protected evidence directory for this interrupted run: ' resume_demo
source "$resume_demo/session-before-apply.sh"
[[ "$demo" == "$resume_demo" ]]
[[ -d "$lock" ]]
[[ "$run_id" == "$(jq -er .lab.run_id "$demo/lab.tfvars.json")" ]]
[[ "$child" == "$(jq -er .lab.compartment_id "$demo/lab.tfvars.json")" ]]
```

The following native read and fresh Terraform plan show the actual retry
boundary. Inspect the complete owned group list and native work-request state
before deciding that the missing create was not accepted. If the primary group
exists or its request remains ambiguous, retain it for reconciliation rather
than execute this absent-group branch. The saved plan must contain exactly the
two missing creates and no mutation of the eleven existing resources.

```bash
oci --region "$region" disaster-recovery dr-protection-group list \
    --compartment-id "$child" --all > "$demo/retry-owned-groups.json"
jq --arg run "$run_id" '(.data.items // .data) |
  map(select(."freeform-tags"."oci-lab-e1-run"==$run)) |
  map({role,state:."lifecycle-state",name:."display-name"})' "$demo/retry-owned-groups.json"
jq -e --arg run "$run_id" '[((.data.items // .data)[]) |
  select(."freeform-tags"."oci-lab-e1-run"==$run and
    ."display-name"==($run+"-primary"))] | length==0' "$demo/retry-owned-groups.json"
terraform -chdir=infra/lab plan -var-file="$demo/lab.tfvars.json" -out="$demo/retry-create.tfplan"
terraform -chdir=infra/lab show -json "$demo/retry-create.tfplan" > "$demo/retry-create-plan.json"
terraform -chdir=infra/lab show "$demo/retry-create.tfplan"
jq -e '[.resource_changes[] | select(.mode=="managed" and .change.actions!=["no-op"])] as $c |
  ($c|map(.address)|sort)==["oci_disaster_recovery_dr_plan.failover[0]",
    "oci_disaster_recovery_dr_protection_group.primary[0]"] and
  all($c[]; .change.actions==["create"])' "$demo/retry-create-plan.json"
```

After reviewing the exact scope, apply that saved retry plan. Continue stage 5
at its `terraform output` command, then perform its native private-network
checks and proceed to stage 6. Do not apply the original stale create plan again.

```bash
terraform -chdir=infra/lab apply "$demo/retry-create.tfplan"
```

## Stage 6. Write and flush the source marker

### Operation and inspection

Compute Run Command writes a unique marker and flushes it to storage. Native command execution is correlated with the intended source instance.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The source guest and subnet were private. The native marker payload targeted the initial primary VM with the run-specific 37-byte value.

```bash
marker="$run_id-e3-marker"
printf '%s' "$marker" > "$demo/marker-expected"
write_script="set -eu; umask 077; printf '%s' '$marker' > $guest_marker_target; "
write_script+="sync; cat $guest_marker_target"
target=$(jq -nc --arg vm "$primary" '{instanceId:$vm}')
content=$(jq -nc --arg script "$write_script" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" \
    --display-name "$run_id-marker-write" --timeout-in-seconds "$guest_command_timeout" \
    --target "$target" --content "$content" \
    > "$demo/marker-command.json"
write_id=$(jq -er --arg vm "$primary" '.data | select(.target."instance-id" == $vm) | .id' "$demo/marker-command.json")
```

## Stage 7. Read back the source marker

### Operation and inspection

Poll the exact native guest command, require success/zero exit and compare the expected bytes. This establishes the source value before the simulated crash.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The source guest returned the exact 37 bytes. Host-observed completion was 2026-12-06T09:57:38.095195+00:00.

```bash
wait_for_guest() {
    local id=$1 vm=$2 record=$3 state deadline=$((SECONDS + timeout))
    while (( SECONDS < deadline )); do
        oci --region "$region" instance-agent command-execution get --command-id "$id" --instance-id "$vm" > "$record"
        state=$(jq -er --arg vm "$vm" --arg id "$id" '.data
          | select(."instance-id" == $vm and ."instance-agent-command-id" == $id) | ."lifecycle-state"' "$record")
        printf 'Run Command: %s\n' "$state"
        case "$state" in
            SUCCEEDED) return 0 ;;
            FAILED|TIMED_OUT|CANCELED) return 1 ;;
        esac
        sleep "$guest_poll_interval"
    done
    printf 'Run Command deadline reached. Inspect %s\n' "$record" >&2
    return 1
}
wait_for_guest "$write_id" "$primary" "$demo/marker-execution.json"
jq -ej '.data.content | select(."exit-code" == 0 and ."output-type" == "TEXT")
  | .text | select(type == "string")' "$demo/marker-execution.json" > "$demo/marker-written"
cmp "$demo/marker-expected" "$demo/marker-written"
python3 -c 'from datetime import datetime, timezone; print(datetime.now(timezone.utc).isoformat())' > "$demo/marker-completed-at"
```

## Stage 8. Wait for a strictly newer replica

### Operation and inspection

Poll the identified Block Volume replica and compare native sync time against completed marker write. Older/equal timestamps do not establish freshness.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

A stale replica snapshot can print `AssertionError` inside this bounded polling
loop. It triggers another native read and does not advance the transition. The
loop advances only after the strictly newer timestamp check passes; a deadline
failure stops dependent work. The same wait behavior applies in stages 15 and 21.

E.4 historical qualification (not E.4.1 evidence): The native replica was AVAILABLE with sync 2026-12-06T10:02:32+00:00, strictly newer than the completed source write. The qualifying timestamp predates the optional diagnostic write.

```bash
replica_deadline=$((SECONDS + timeout))
while :; do
    oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$replica" > "$demo/replica.json"
    jq -e --arg id "$replica" --arg source "$source_group" --arg ad "$standby_ad" '.data
      | .id == $id and ."volume-group-id" == $source and ."availability-domain" == $ad' "$demo/replica.json"
    if jq -er '.data | select(."lifecycle-state" == "AVAILABLE")
      | ."time-last-synced" | select(type == "string")' "$demo/replica.json" > "$demo/last-sync" &&
      python3 -c 'from datetime import datetime; import sys
marker, replica = (datetime.fromisoformat(x.replace("Z", "+00:00")) for x in sys.argv[1:])
if replica <= marker:
    raise SystemExit(1)
print(replica.isoformat())' "$(cat "$demo/marker-completed-at")" "$(cat "$demo/last-sync")"; then
        break
    fi
    if (( SECONDS >= replica_deadline )); then
        printf 'No strictly newer replica sync within the fixture deadline.\n' >&2
        false
    fi
    sleep "$resource_poll_interval"
done
```

### Optional slow-sync diagnostic

If native metadata has not advanced, retain the original marker and its completion
time. A separate timestamp sidecar can check guest responsiveness and generate
another disk write without changing that marker. This does not relax the strict
freshness comparison or justify stopping the primary early. The historical E.4 experiment
submitted the following diagnostic while stage 8 was waiting. The qualifying
sync timestamp later observed predates the diagnostic, so no causal effect is
claimed. Run only while the owned source is still RUNNING; use the existing
session configuration and inspect the correlated native execution afterward.

```bash
oci --region "$region" compute instance get --instance-id "$primary" > "$demo/sync-probe-source.json"
jq -e --arg vm "$primary" --arg child "$child" --arg run "$run_id" '.data | .id==$vm and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="RUNNING"' "$demo/sync-probe-source.json"
probe_value=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
content=$(jq -nc --arg script "set -eu; printf '%s' '$probe_value' > /var/tmp/oci-lab-e4-sync-probe; sync; cat /var/tmp/oci-lab-e4-sync-probe" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-sync-probe" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$primary" '{instanceId:$vm}')" --content "$content" > "$demo/sync-probe-command.json"
probe_command=$(jq -er .data.id "$demo/sync-probe-command.json")
```

## Stage 9. Run the native Failover precheck

### Operation and inspection

Submit one native precheck and poll its exact ID. Inspect the correlated native execution groups and require SUCCEEDED.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The exact Failover precheck reached SUCCEEDED in 37 native seconds.

```bash
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/failover-plan.json"
jq -e --arg plan "$plan" --arg group "$standby_dr" '.data | .id == $plan
  and ."dr-protection-group-id" == $group and .type == "FAILOVER"
  and ."lifecycle-state" == "ACTIVE"' "$demo/failover-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-failover-precheck \
    --plan-id "$plan" --display-name "$run_id-precheck" > "$demo/precheck-submit.json"
precheck=$(jq -er .data.id "$demo/precheck-submit.json")
wait_for_fsdr() {
    local id=$1 record=$2 state deadline=$((SECONDS + timeout))
    while (( SECONDS < deadline )); do
        oci --region "$region" disaster-recovery dr-plan-execution get --dr-plan-execution-id "$id" > "$record"
        state=$(jq -er --arg id "$id" --arg plan "$plan" --arg group "$standby_dr" '.data
          | select(.id == $id and ."plan-id" == $plan and ."dr-protection-group-id" == $group)
          | ."lifecycle-state"' "$record")
        printf 'FSDR: %s\n' "$state"
        case "$state" in
            SUCCEEDED) return 0 ;;
            ACCEPTED|IN_PROGRESS|WAITING) sleep "$resource_poll_interval" ;;
            *) return 1 ;;
        esac
    done
    printf 'FSDR deadline reached. Inspect %s\n' "$record" >&2
    return 1
}
wait_for_fsdr "$precheck" "$demo/precheck.json"
```

## Stage 10. Stop the source and execute Failover

### Operation and inspection

Recheck the owned source, STOP it, verify STOPPED and submit one native Failover. Native polling retains the exact execution ID; an ambiguous submission is reconciled before another request.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The source was verified STOPPED and the exact Failover execution reached SUCCEEDED in 164 native seconds.

```bash
oci --region "$region" compute instance get --instance-id "$primary" > "$demo/source-before-stop.json"
jq -e --arg id "$primary" --arg child "$child" --arg ad "$primary_ad" --arg run "$run_id" '.data
  | .id == $id and ."compartment-id" == $child and ."availability-domain" == $ad
    and ."freeform-tags"."oci-lab-e1-run" == $run and ."lifecycle-state" == "RUNNING"' \
    "$demo/source-before-stop.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/stop-started-at"
oci --region "$region" compute instance action --instance-id "$primary" --action STOP \
    --wait-for-state STOPPED --max-wait-seconds "$timeout" > "$demo/source-stop.json"
oci --region "$region" compute instance get --instance-id "$primary" |
    jq -e --arg id "$primary" '.data | .id == $id and ."lifecycle-state" == "STOPPED"'
oci --region "$region" disaster-recovery dr-plan-execution create-failover \
    --plan-id "$plan" --display-name "$run_id-failover" > "$demo/failover-submit.json"
failover=$(jq -er .data.id "$demo/failover-submit.json")
wait_for_fsdr "$failover" "$demo/failover.json"
```

## Stage 11. Inspect native plan execution groups

### Operation and inspection

Read native built-in group and step results. These show which FSDR operations ran; they do not prove guest data recovery.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): A new current native member was RUNNING in the standby AD with one primary private VNIC in the expected standby subnet.

```bash
oci --region "$region" disaster-recovery dr-plan-execution get --dr-plan-execution-id "$failover" \
    > "$demo/failover-final.json"
jq '.data | {state:."lifecycle-state", groups:[."group-executions"[] |
  {name:."display-name", status, steps:[."step-executions"[] | {status}]}]}' "$demo/failover-final.json"
```

## Stage 12. Inspect the private recovered guest

### Operation and inspection

Find the movable member in the recovered DR group, verify its new identity, destination AD and private VNIC, then submit a direct marker read.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The read request targeted that recovered member. Its exact command and instance identities were retained for the next check.

```bash
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" \
    > "$demo/recovered-group.json"
recovered=$(jq -er --arg group "$standby_dr" --arg primary "$primary" '.data
  | select(.id == $group)
  | [.members[] | select(."member-type" == "COMPUTE_INSTANCE_MOVABLE") | ."member-id"]
  | select(length == 1 and .[0] != $primary) | .[0]' "$demo/recovered-group.json")
jq -e --arg id "$recovered" 'index($id) == null' "$demo/before.json"
oci --region "$region" compute instance get --instance-id "$recovered" |
    jq -e --arg id "$recovered" --arg child "$child" --arg ad "$standby_ad" '.data
      | select(.id == $id and ."compartment-id" == $child and ."availability-domain" == $ad
               and ."lifecycle-state" == "RUNNING") | ."availability-domain"'
oci --region "$region" compute instance list-vnics --instance-id "$recovered" --all |
    jq -e --arg subnet "$standby_subnet" '.data | select(length == 1) | .[0]
      | select(."is-primary" and ."subnet-id" == $subnet and ."public-ip" == null
               and ((."ipv6-addresses" // []) | length == 0)) | ."private-ip"'
target=$(jq -nc --arg vm "$recovered" '{instanceId:$vm}')
content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" \
    --display-name "$run_id-marker-read" --timeout-in-seconds "$guest_command_timeout" \
    --target "$target" --content "$content" \
    > "$demo/read-command.json"
read_id=$(jq -er --arg vm "$recovered" '.data | select(.target."instance-id" == $vm) | .id' "$demo/read-command.json")
```

## Stage 13. Verify the recovered marker

### Operation and inspection

Wait for that exact guest execution and compare marker bytes. A successful FSDR plan alone is insufficient.

Expected result: the native assertions finish successfully. On failure retain the original response and stop dependent transitions; inspect protected evidence before repair.

Trace: UC-02/FR-02/FR-03 crash prerequisite for PBI-032. Presentation slide 9.

E.4 historical qualification (not E.4.1 evidence): The recovered guest returned all 37 expected bytes. The observed source-stop-to-marker interval was 466 seconds, including service and guest-agent waits.

```bash
wait_for_guest "$read_id" "$recovered" "$demo/read-execution.json"
jq -ej '.data.content | select(."exit-code" == 0 and ."output-type" == "TEXT")
  | .text | select(type == "string")' "$demo/read-execution.json" > "$demo/marker-recovered"
cmp "$demo/marker-expected" "$demo/marker-recovered"
cat "$demo/marker-recovered"
printf '\n'
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/recovery-verified-at"
```

## Stage 14. Reconcile the old primary and reverse protection

### Operation and inspection

FSDR Failover does not update the unreachable old primary. Read both owned groups, set the original group to STANDBY, reset only the exact successful recovered PRIMARY, and reconcile its old members using native APIs. Disable old volume replication before removing/deleting that group and stopped guest/boot. Configure the recovered group replica toward the original AD and map the movable VNIC to the original private subnet. The current primary keeps running throughout preparation.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-06/FR-02/FR-06/FR-08, PBI-032. Presentation slide 10.

E.4 historical qualification (not E.4.1 evidence): Native preparation restored one authoritative PRIMARY, removed the obsolete original members/guest/storage, enabled reverse replication and mapped the current movable VNIC to the original private destination subnet.

```bash
# Restore one authoritative primary and reconcile the stopped old source.
for id in "$primary_dr" "$standby_dr"; do
    oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$demo/failback-before-$id.json"
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' "$demo/failback-before-$id.json"
done
jq -e --arg id "$failover" --arg group "$standby_dr" '.data | .id==$id and ."dr-protection-group-id"==$group and ."lifecycle-state"=="SUCCEEDED"' "$demo/failover.json"
jq -e --arg vm "$primary" --arg vg "$source_group" '.data.members | length==2 and any(.[]; ."member-id"==$vm and ."member-type"=="COMPUTE_INSTANCE_MOVABLE") and any(.[]; ."member-id"==$vg and ."member-type"=="VOLUME_GROUP")' "$demo/failback-before-$primary_dr.json"
# Failover leaves the unreachable old group in PRIMARY role. Set its real role explicitly.
oci --region "$region" disaster-recovery dr-protection-group update-role \
    --dr-protection-group-id "$primary_dr" --role STANDBY \
    --if-match "$(jq -er .etag "$demo/failback-before-$primary_dr.json")" \
    --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
    --max-wait-seconds "$timeout" > "$demo/old-primary-standby-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/old-primary-standby-wr.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/recovered-before-restate.json"
jq -e --arg execution "$failover" '.data | .role=="PRIMARY" and ."lifecycle-state"=="NEEDS_ATTENTION" and (."life-cycle-details" | contains("Failover DR Plan Execution ["+$execution+"] requires manual restate"))' "$demo/recovered-before-restate.json"
oci --region "$region" disaster-recovery dr-protection-group update-role \
    --dr-protection-group-id "$standby_dr" --role PRIMARY \
    --if-match "$(jq -er .etag "$demo/recovered-before-restate.json")" \
    --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
    --max-wait-seconds "$timeout" > "$demo/recovered-primary-restate-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/recovered-primary-restate-wr.json"
# Disable only the original group's replication; remove only its verified old members.
oci --region "$region" bv volume-group get --volume-group-id "$source_group" > "$demo/old-volume-group.json"
jq -e --arg vg "$source_group" --arg child "$child" --arg ad "$primary_ad" --arg run "$run_id" '.data | .id==$vg and ."compartment-id"==$child and ."availability-domain"==$ad and ."freeform-tags"."oci-lab-e1-run"==$run' "$demo/old-volume-group.json"
oci --region "$region" bv volume-group update --volume-group-id "$source_group" \
    --volume-group-replicas '[]' --preserve-volume-replica false --force \
    --wait-for-state AVAILABLE --max-wait-seconds "$timeout" > "$demo/old-replication-disabled.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/old-group-before-remove.json"
oci --region "$region" disaster-recovery dr-protection-group update --dr-protection-group-id "$primary_dr" \
    --members '[]' --force --if-match "$(jq -er .etag "$demo/old-group-before-remove.json")" \
    --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
    --max-wait-seconds "$timeout" > "$demo/old-members-removed-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/old-members-removed-wr.json"
oci --region "$region" bv volume-group delete --volume-group-id "$source_group" --force \
    --wait-for-state TERMINATED --max-wait-seconds "$timeout" > "$demo/old-group-terminated.json"
oci --region "$region" compute instance get --instance-id "$primary" > "$demo/old-source-before-terminate.json"
jq -e --arg vm "$primary" --arg child "$child" --arg ad "$primary_ad" --arg run "$run_id" '.data | .id==$vm and ."compartment-id"==$child and ."availability-domain"==$ad and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="STOPPED"' "$demo/old-source-before-terminate.json"
oci --region "$region" compute instance terminate --instance-id "$primary" --preserve-boot-volume false --force \
    --wait-for-state TERMINATED --max-wait-seconds "$timeout" > "$demo/old-source-terminated.json"
# Reverse replication belongs to Block Volume; the current primary remains running.
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/reverse-source-group.json"
reverse_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/reverse-source-group.json")
[[ "$reverse_group" != "$source_group" ]]
jq -e --arg id "$reverse_group" 'index($id)==null' "$demo/before.json"
oci --region "$region" bv volume-group get --volume-group-id "$reverse_group" > "$demo/reverse-volume-before.json"
jq -e --arg child "$child" --arg ad "$standby_ad" '.data | ."compartment-id"==$child and ."availability-domain"==$ad and ."lifecycle-state"=="AVAILABLE"' "$demo/reverse-volume-before.json"
oci --region "$region" bv volume-group update --volume-group-id "$reverse_group" \
    --volume-group-replicas "$(jq -nc --arg ad "$primary_ad" --arg name "$run_id-return-replica" '[{availabilityDomain:$ad,displayName:$name}]')" \
    --force --wait-for-state AVAILABLE --max-wait-seconds "$timeout" > "$demo/reverse-replication-enabled.json"
# Map the recovered movable VNIC back to the original private subnet.
oci --region "$region" compute instance list-vnics --instance-id "$recovered" --all > "$demo/reverse-vnics.json"
reverse_vnic=$(jq -er --arg subnet "$standby_subnet" '.data | select(length==1) | .[0] | select(."is-primary" and ."subnet-id"==$subnet and ."public-ip"==null) | .id' "$demo/reverse-vnics.json")
jq -n --arg vm "$recovered" --arg vg "$reverse_group" --arg child "$child" --arg vnic "$reverse_vnic" --arg subnet "$primary_subnet" '[{memberType:"VOLUME_GROUP",memberId:$vg},{memberType:"COMPUTE_INSTANCE_MOVABLE",memberId:$vm,destinationCompartmentId:$child,vnicMappings:[{sourceVnicId:$vnic,destinationSubnetId:$subnet}]}]' > "$demo/reverse-members.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/reverse-before-update.json"
oci --region "$region" disaster-recovery dr-protection-group update --dr-protection-group-id "$standby_dr" \
    --members "file://$demo/reverse-members.json" --force --if-match "$(jq -er .etag "$demo/reverse-before-update.json")" \
    --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
    --max-wait-seconds "$timeout" > "$demo/reverse-members-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/reverse-members-wr.json"
printf '%s\n' 'Native post-failover preparation complete; reverse freshness and precheck still required.'
```

## Stage 15. Write new data and verify return readiness

### Operation and inspection

Write a distinct post-crash marker from the current primary. Verify native reverse replica identity and strictly newer sync before generating a fresh return Switchover plan. The small timestamp comparison only checks native metadata. Native polling correlates the exact submitted ID, plan and group and accepts only SUCCEEDED. Inspect the generated native groups before executing the return.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

The native group GET command has no waiter. The bounded `wait_for_pair` helper
below only observes the exact owned mutual group identities, roles and states.
Execution SUCCEEDED can precede settled group reads; wait for settlement without
resubmitting the transition. A deadline or unexpected identity/state preserves
the response and fails the dependent check.

Trace: UC-06/FR-02/FR-06/FR-08, PBI-032. Presentation slide 10.

E.4 historical qualification (not E.4.1 evidence): The recovered-site guest returned the distinct 44-byte marker. Reverse sync 2026-12-06T10:25:21+00:00 was strictly newer than its confirmed write. The fresh return precheck succeeded in 51 native seconds.

```bash
# Native plan refresh requires review and Verify before execution.
wait_for_active_plan() {
    local id=$1 group=$2 kind=$3 output=$4 deadline=$((SECONDS+timeout))
    while :; do
        oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$id" > "$output"
        jq -e --arg id "$id" --arg group "$group" --arg kind "$kind" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."dr-protection-group-id"==$group and .type==$kind and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' "$output" >/dev/null || return 1
        if jq -e '.data | ."lifecycle-state"=="ACTIVE" and ((."lifecycle-sub-state" // "NONE")=="NONE")' "$output" >/dev/null; then return 0; fi
        jq -e '.data."lifecycle-state" | IN("UPDATING","NEEDS_ATTENTION")' "$output" >/dev/null || return 1
        [[ $SECONDS -lt $deadline ]] || return 1
        sleep "$resource_poll_interval"
    done
}
# Native group reads can settle after their plan execution reports SUCCEEDED.
wait_for_pair() {
    local expected_primary=$1 expected_standby=$2 mode=$3 first=$4 second=$5
    local deadline=$((SECONDS+timeout))
    [[ "$mode" == active || "$mode" == drill ]] || return 1
    while :; do
        oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$expected_primary" > "$first"
        oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$expected_standby" > "$second"
        jq -e --arg aid "$expected_primary" --arg bid "$expected_standby" --arg child "$child" --arg run "$run_id" --slurpfile other "$second" '.data as $a | $other[0].data as $b | $a.id==$aid and $b.id==$bid and $a."peer-id"==$bid and $b."peer-id"==$aid and $a."compartment-id"==$child and $b."compartment-id"==$child and $a."freeform-tags"."oci-lab-e1-run"==$run and $b."freeform-tags"."oci-lab-e1-run"==$run' "$first" >/dev/null || return 1
        if jq -e --arg mode "$mode" --slurpfile other "$second" '.data as $a | $other[0].data as $b | $a.role=="PRIMARY" and $b.role=="STANDBY" and (if $mode=="drill" then $a."lifecycle-state"=="INACTIVE" and $b."lifecycle-state"=="INACTIVE" and $a."lifecycle-sub-state"=="DR_DRILL_IN_PROGRESS" and $b."lifecycle-sub-state"=="DR_DRILL_IN_PROGRESS" else $a."lifecycle-state"=="ACTIVE" and $b."lifecycle-state"=="ACTIVE" and (($a."lifecycle-sub-state" // "NONE")=="NONE") and (($b."lifecycle-sub-state" // "NONE")=="NONE") end)' "$first" >/dev/null; then
            return 0
        fi
        jq -e --slurpfile other "$second" '[.data."lifecycle-state",$other[0].data."lifecycle-state"] | all(.[]; IN("ACTIVE","INACTIVE","UPDATING"))' "$first" >/dev/null || return 1
        printf 'Waiting for the owned native group pair to settle: '
        jq -r --slurpfile other "$second" '[.data."lifecycle-state",$other[0].data."lifecycle-state"] | join(" / ")' "$first"
        [[ $SECONDS -lt $deadline ]] || return 1
        sleep "$resource_poll_interval"
    done
}

# Save correlated native peers for reverse-readiness inspection.
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/reverse-standby.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/reverse-primary.json"
jq -n --arg a "$standby_dr" --arg b "$primary_dr" --arg c "$child" --arg r "$run_id" '{primary:$a,standby:$b,compartment:$c,run:$r}' > "$demo/reverse-scope.json"
wait_for_pair "$standby_dr" "$primary_dr" active "$demo/reverse-primary.json" "$demo/reverse-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/reverse-primary.json" "$demo/reverse-standby.json"
# A distinct post-crash write must cross the reverse protection path.
cp "$demo/marker-expected" "$demo/crash-marker-expected"
printf '%s' "$run_id-e4-return-marker" > "$demo/marker-expected"
content=$(jq -nc --arg script "set -eu; printf '%s' '$run_id-e4-return-marker' > $guest_marker_target; sync; cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-return-marker-write" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$recovered" '{instanceId:$vm}')" --content "$content" > "$demo/return-write-command.json"
return_write=$(jq -er .data.id "$demo/return-write-command.json")
wait_for_guest "$return_write" "$recovered" "$demo/return-write-execution.json"
jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/return-write-execution.json" > "$demo/return-written"
cmp "$demo/marker-expected" "$demo/return-written"
python3 -c 'from datetime import datetime,timezone; print(datetime.now(timezone.utc).isoformat())' > "$demo/return-write-completed-at"
deadline=$((SECONDS+timeout))
while :; do
    oci --region "$region" bv volume-group get --volume-group-id "$reverse_group" > "$demo/reverse-volume.json"
    reverse_replica=$(jq -er --arg ad "$primary_ad" '[.data."volume-group-replicas"[] | select(."availability-domain"==$ad) | ."volume-group-replica-id"] | select(length==1) | .[0]' "$demo/reverse-volume.json")
    oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$reverse_replica" > "$demo/reverse-replica.json"
    jq -e --arg id "$reverse_replica" --arg group "$reverse_group" --arg ad "$primary_ad" '.data | .id==$id and ."volume-group-id"==$group and ."availability-domain"==$ad' "$demo/reverse-replica.json" >/dev/null
    if python3 -c 'from datetime import datetime; import json,sys
r=json.load(open(sys.argv[1]))["data"]
parse=lambda x:datetime.fromisoformat(x.replace("Z","+00:00"))
assert r["lifecycle-state"]=="AVAILABLE" and parse(r["time-last-synced"])>parse(sys.argv[2])' "$demo/reverse-replica.json" "$(cat "$demo/return-write-completed-at")"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
# Create a fresh native return plan after reconciliation; do not reuse stale plans.
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$primary_dr" --type SWITCHOVER --display-name "$run_id-crash-return" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/return-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/return-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$primary_dr" --all > "$demo/return-plans.json"
return_plan=$(jq -er --arg name "$run_id-crash-return" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="SWITCHOVER" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/return-plans.json")
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$return_plan" > "$demo/return-plan.json"
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",type:.type}]}' "$demo/return-plan.json"
# The service performs transitions; this helper polls only exact submitted IDs.
wait_for_transition() {
    local id=$1 expected_plan=$2 expected_group=$3 record=$4 state deadline=$((SECONDS+timeout))
    while :; do
        oci --region "$region" disaster-recovery dr-plan-execution get --dr-plan-execution-id "$id" > "$record"
        state=$(jq -er --arg id "$id" --arg plan "$expected_plan" --arg group "$expected_group" '.data | select(.id==$id and ."plan-id"==$plan and ."dr-protection-group-id"==$group) | ."lifecycle-state"' "$record")
        printf 'Native FSDR: %s\n' "$state"
        case "$state" in SUCCEEDED) return ;; ACCEPTED|IN_PROGRESS|WAITING) ;; *) return 1 ;; esac
        [[ $SECONDS -lt $deadline ]]
        sleep "$resource_poll_interval"
    done
}
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$return_plan" --display-name "$run_id-return-precheck" > "$demo/return-precheck-submit.json"
return_precheck=$(jq -er .data.id "$demo/return-precheck-submit.json")
wait_for_transition "$return_precheck" "$return_plan" "$primary_dr" "$demo/return-precheck.json"
```

## Stage 16. Execute native crash return and inspect the guest

### Operation and inspection

Native FSDR executes the return. Read both groups and the returned member from OCI, verify original roles and private placement, then read the post-crash marker through the actual guest agent. This establishes the return; the next stage checks protection.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-06/FR-02/FR-06/FR-08, PBI-032. Presentation slide 10.

E.4 historical qualification (not E.4.1 evidence): Return Switchover succeeded in 465 native seconds. After bounded group settlement, original roles were ACTIVE and the new original-AD private guest returned the exact 44-byte value.

```bash
# Execute the actual crash return after the successful native precheck.
oci --region "$region" disaster-recovery dr-plan-execution create-switchover --plan-id "$return_plan" --display-name "$run_id-crash-return-execute" > "$demo/return-submit.json"
return_execution=$(jq -er .data.id "$demo/return-submit.json")
wait_for_transition "$return_execution" "$return_plan" "$primary_dr" "$demo/return-execution.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/returned-primary.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/returned-standby.json"
jq -n --arg a "$primary_dr" --arg b "$standby_dr" --arg c "$child" --arg r "$run_id" '{primary:$a,standby:$b,compartment:$c,run:$r}' > "$demo/original-scope.json"
wait_for_pair "$primary_dr" "$standby_dr" active "$demo/returned-primary.json" "$demo/returned-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/returned-primary.json" "$demo/returned-standby.json"
returned=$(jq -er '[.data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | select(length==1) | .[0]' "$demo/returned-primary.json")
oci --region "$region" compute instance get --instance-id "$returned" > "$demo/returned-instance.json"
jq -e --arg vm "$returned" --arg child "$child" --arg ad "$primary_ad" '.data | .id==$vm and ."compartment-id"==$child and ."availability-domain"==$ad and ."lifecycle-state"=="RUNNING"' "$demo/returned-instance.json"
oci --region "$region" compute instance list-vnics --instance-id "$returned" --all > "$demo/returned-vnics.json"
jq -e --arg subnet "$primary_subnet" '.data | length==1 and all(.[]; ."is-primary" and ."subnet-id"==$subnet and ."public-ip"==null and ((."ipv6-addresses" // [])|length==0))' "$demo/returned-vnics.json"
content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-return-marker-read" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$returned" '{instanceId:$vm}')" --content "$content" > "$demo/returned-read-command.json"
returned_read=$(jq -er .data.id "$demo/returned-read-command.json")
wait_for_guest "$returned_read" "$returned" "$demo/returned-read-execution.json"
jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/returned-read-execution.json" > "$demo/returned-marker"
cmp "$demo/marker-expected" "$demo/returned-marker"
printf '%s\n' 'Guest returned to the original AD with original roles; verify protection next.'
```

## Stage 17. Verify protection after the crash return

### Operation and inspection

Generate and precheck a fresh normal Switchover plan on the current standby. Read the actual current volume group and destination replica, requiring a sync after the completed marker write. Record the verified return time and resource baseline.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Every native refresh requires reviewing the returned plan and then native Verify
with its fresh ETag before precheck. Inspect the printed built-in group order
and current member actions. The native `wait_for_active_plan` helper defined in
stage 15 observes identity, ownership, type and ACTIVE state only; it performs
no plan mutation. The first omitted Verify was rejected without execution
([E.4 BUG-3](../E.4/sprint_E.4_bugs.md#bug-3--refreshed-plan-requires-native-verify)).

Trace: UC-06/FR-02/FR-06/FR-08, PBI-032. Presentation slide 10.

E.4 historical qualification (not E.4.1 evidence): The outward Switchover precheck passed in 50 seconds. After native refresh/review/Verify, the normal Failover precheck passed in 38 seconds. The actual current boot belonged to the protected volume group and its opposite-AD replica was fresh.

```bash
# A fresh normal protection plan on the current standby proves return readiness.
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$standby_dr" --type SWITCHOVER --display-name "$run_id-planned-outward" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/outward-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/outward-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$standby_dr" --all > "$demo/outward-plans.json"
outward_plan=$(jq -er --arg name "$run_id-planned-outward" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="SWITCHOVER" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/outward-plans.json")
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$outward_plan" > "$demo/outward-plan.json"
# Record the active protection replica toward the opposite AD, not merely plan presence.
returned_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/returned-primary.json")
deadline=$((SECONDS+timeout))
while :; do
oci --region "$region" bv volume-group get --volume-group-id "$returned_group" > "$demo/postreturn-volume-group.json"
postreturn_replica=$(jq -er --arg ad "$standby_ad" '[.data."volume-group-replicas"[] | select(."availability-domain"==$ad) | ."volume-group-replica-id"] | select(length==1) | .[0]' "$demo/postreturn-volume-group.json")
oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$postreturn_replica" > "$demo/postreturn-replica.json"
jq -e --arg id "$postreturn_replica" --arg group "$returned_group" --arg ad "$standby_ad" '.data | .id==$id and ."volume-group-id"==$group and ."availability-domain"==$ad' "$demo/postreturn-replica.json" >/dev/null
    if python3 -c 'from datetime import datetime; import json,sys
r=json.load(open(sys.argv[1]))["data"]
parse=lambda x:datetime.fromisoformat(x.replace("Z","+00:00"))
assert r["lifecycle-state"]=="AVAILABLE" and parse(r["time-last-synced"])>parse(sys.argv[2])' "$demo/postreturn-replica.json" "$(cat "$demo/return-write-completed-at")"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-postreturn-protection-precheck" > "$demo/postreturn-precheck-submit.json"
postreturn_precheck=$(jq -er .data.id "$demo/postreturn-precheck-submit.json")
wait_for_transition "$postreturn_precheck" "$outward_plan" "$standby_dr" "$demo/postreturn-precheck.json"
# Restore the normal crash plan too; Switchover readiness alone is insufficient.
oci --region "$region" disaster-recovery dr-plan refresh --dr-plan-id "$plan" --type DEFAULT --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/postreturn-failover-refresh-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/postreturn-failover-refresh-wr.json"
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/postreturn-failover-plan.json"
# Review the refreshed built-in groups against current topology before native verification.
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",steps:[.steps[].type]}]}' "$demo/postreturn-failover-plan.json"
oci --region "$region" disaster-recovery dr-plan verify --dr-plan-id "$plan" --type DEFAULT --if-match "$(jq -er .etag "$demo/postreturn-failover-plan.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/postreturn-failover-verify-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/postreturn-failover-verify-wr.json"
wait_for_active_plan "$plan" "$standby_dr" FAILOVER "$demo/postreturn-failover-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-failover-precheck --plan-id "$plan" --display-name "$run_id-postreturn-failover-precheck" > "$demo/postreturn-failover-precheck-submit.json"
postreturn_failover_precheck=$(jq -er .data.id "$demo/postreturn-failover-precheck-submit.json")
wait_for_transition "$postreturn_failover_precheck" "$plan" "$standby_dr" "$demo/postreturn-failover-precheck.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/crash-return-verified-at"
# Capture a resource baseline immediately before the drill.
inventory pre-drill
```

## Stage 18. Start the isolated native drill

### Operation and inspection

Create Start Drill and capture baseline identities before starting. Create Stop Drill in stage 19, after the drill is running. Native Start Drill must preserve roles and enter the documented drill state. Discover the sole new running standby guest from native inventory and check its private VNIC. Read the marker independently from both current primary and drill guest while the drill is active.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Create only Start Drill now: OCI requires a running drill before Stop Drill
plan creation. Preserve the full native inventory and compare every identity
except persistent DR plan/execution history. Stage 19 retains both its full
post-stop inventory and the same exact projection; final teardown uses full
inventory equality.

Trace: UC-03/FR-02/FR-04/FR-06, PBI-032. Presentation slide 11.

E.4 historical qualification (not E.4.1 evidence): Start Drill succeeded in 247 native seconds. Roles remained PRIMARY/STANDBY with INACTIVE/DR_DRILL_IN_PROGRESS. Independent primary and isolated standby guest commands each returned the exact 44-byte value.

```bash
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$standby_dr" --type START_DRILL --display-name "$run_id-START_DRILL" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/START_DRILL-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/START_DRILL-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$standby_dr" --all > "$demo/drill-plans.json"
start_plan=$(jq -er --arg name "$run_id-START_DRILL" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="START_DRILL" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/drill-plans.json")
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$start_plan" > "$demo/start-drill-plan.json"
inventory drill-baseline-full
# Plan and execution history persists; compare every non-history resource identity.
jq 'map(select((startswith("ocid1.drplan.") or startswith("ocid1.drplanexecution.")) | not))' "$demo/drill-baseline-full.json" > "$demo/drill-baseline.json"
oci --region "$region" disaster-recovery dr-plan-execution create-start-drill-precheck --plan-id "$start_plan" --display-name "$run_id-start-drill-precheck" > "$demo/start-drill-precheck-submit.json"
start_precheck=$(jq -er .data.id "$demo/start-drill-precheck-submit.json")
wait_for_transition "$start_precheck" "$start_plan" "$standby_dr" "$demo/start-drill-precheck.json"
oci --region "$region" disaster-recovery dr-plan-execution create-start-drill --plan-id "$start_plan" --display-name "$run_id-start-drill" > "$demo/start-drill-submit.json"
start_execution=$(jq -er .data.id "$demo/start-drill-submit.json")
wait_for_transition "$start_execution" "$start_plan" "$standby_dr" "$demo/start-drill-execution.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/drill-primary.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/drill-standby.json"
wait_for_pair "$primary_dr" "$standby_dr" drill "$demo/drill-primary.json" "$demo/drill-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/drill-primary.json" "$demo/drill-standby.json"
oci --region "$region" compute instance list --compartment-id "$child" --availability-domain "$standby_ad" --all > "$demo/drill-instances.json"
drill_vm=$(jq -er --slurpfile baseline "$demo/drill-baseline.json" --arg child "$child" --arg ad "$standby_ad" '[.data[] | select(."lifecycle-state"=="RUNNING" and ."compartment-id"==$child and ."availability-domain"==$ad) | select(.id as $id | $baseline[0] | index($id)==null) | .id] | select(length==1) | .[0]' "$demo/drill-instances.json")
oci --region "$region" compute instance list-vnics --instance-id "$drill_vm" --all > "$demo/drill-vnics.json"
jq -e --arg subnet "$standby_subnet" '.data | length==1 and all(.[]; ."is-primary" and ."subnet-id"==$subnet and ."public-ip"==null and ((."ipv6-addresses" // [])|length==0))' "$demo/drill-vnics.json"
# Independent responses during the drill establish that the real primary still serves.
for drill_target in "$returned" "$drill_vm"; do
    content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
    oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-during-drill" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$drill_target" '{instanceId:$vm}')" --content "$content" > "$demo/during-drill-$drill_target-command.json"
    drill_read=$(jq -er .data.id "$demo/during-drill-$drill_target-command.json")
    wait_for_guest "$drill_read" "$drill_target" "$demo/during-drill-$drill_target-execution.json"
    jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/during-drill-$drill_target-execution.json" > "$demo/during-drill-$drill_target-marker"
    cmp "$demo/marker-expected" "$demo/during-drill-$drill_target-marker"
done
inventory drill-running
```

## Stage 19. Stop Drill and verify resource removal

### Operation and inspection

Native Stop Drill removes the temporary stack. Require terminal success, original roles/Active states and a terminated temporary guest. Repeat native inventories until every non-history resource identity exactly equals the pre-drill baseline, then require a normal protection precheck. Retain the full inventories, including persistent plan and execution history. No manual deletion is accepted as proof that Stop Drill cleaned up.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-03/FR-02/FR-04/FR-06, PBI-032. Presentation slide 11.

E.4 historical qualification (not E.4.1 evidence): Stop Drill succeeded in 331 native seconds and the temporary guest was TERMINATED. All 30 non-history identities matched exactly. Full inventories retained persistent DR history, both original roles were ACTIVE and the normal protection precheck passed.

```bash
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$standby_dr" --type STOP_DRILL --display-name "$run_id-STOP_DRILL" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/STOP_DRILL-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/STOP_DRILL-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$standby_dr" --all > "$demo/stop-drill-plans.json"
stop_plan=$(jq -er --arg name "$run_id-STOP_DRILL" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="STOP_DRILL" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/stop-drill-plans.json")
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$stop_plan" > "$demo/stop-drill-plan.json"
# Stop Drill owns all temporary recovery-stack removal.
oci --region "$region" disaster-recovery dr-plan-execution create-stop-drill-precheck --plan-id "$stop_plan" --display-name "$run_id-stop-drill-precheck" > "$demo/stop-drill-precheck-submit.json"
stop_precheck=$(jq -er .data.id "$demo/stop-drill-precheck-submit.json")
wait_for_transition "$stop_precheck" "$stop_plan" "$standby_dr" "$demo/stop-drill-precheck.json"
oci --region "$region" disaster-recovery dr-plan-execution create-stop-drill --plan-id "$stop_plan" --display-name "$run_id-stop-drill" > "$demo/stop-drill-submit.json"
stop_execution=$(jq -er .data.id "$demo/stop-drill-submit.json")
wait_for_transition "$stop_execution" "$stop_plan" "$standby_dr" "$demo/stop-drill-execution.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/stopped-drill-primary.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/stopped-drill-standby.json"
wait_for_pair "$primary_dr" "$standby_dr" active "$demo/stopped-drill-primary.json" "$demo/stopped-drill-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/stopped-drill-primary.json" "$demo/stopped-drill-standby.json"
oci --region "$region" compute instance get --instance-id "$drill_vm" > "$demo/stopped-drill-instance.json"
jq -e --arg id "$drill_vm" '.data | .id==$id and ."lifecycle-state"=="TERMINATED"' "$demo/stopped-drill-instance.json"
deadline=$((SECONDS+timeout)); index=0
while :; do
    index=$((index+1)); inventory "post-drill-$index-full"
    jq 'map(select((startswith("ocid1.drplan.") or startswith("ocid1.drplanexecution.")) | not))' "$demo/post-drill-$index-full.json" > "$demo/post-drill-$index.json"
    if cmp "$demo/drill-baseline.json" "$demo/post-drill-$index.json"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
cp "$demo/post-drill-$index.json" "$demo/post-drill-final.json"
cp "$demo/post-drill-$index-full.json" "$demo/post-drill-final-full.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-postdrill-protection-precheck" > "$demo/postdrill-precheck-submit.json"
postdrill_precheck=$(jq -er .data.id "$demo/postdrill-precheck-submit.json")
wait_for_transition "$postdrill_precheck" "$outward_plan" "$standby_dr" "$demo/postdrill-precheck.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-verified-at"
```

## Stage 20. Perform the planned outward move

### Operation and inspection

Execute the already prechecked native outward Switchover. Inspect exchanged roles and the new private standby-AD guest, then require the exact marker through its guest agent.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-04/FR-02/FR-05/FR-06, PBI-032. Presentation slide 12.

E.4 historical qualification (not E.4.1 evidence): The planned outward Switchover succeeded in 427 native seconds. Roles exchanged, and the current private destination guest returned all 44 expected bytes.

```bash
# Perform the planned outward move after Stop Drill restores readiness.
oci --region "$region" disaster-recovery dr-plan-execution create-switchover --plan-id "$outward_plan" --display-name "$run_id-planned-outward-execute" > "$demo/outward-submit.json"
outward_execution=$(jq -er .data.id "$demo/outward-submit.json")
wait_for_transition "$outward_execution" "$outward_plan" "$standby_dr" "$demo/outward-execution.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/outward-primary.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/outward-standby.json"
wait_for_pair "$standby_dr" "$primary_dr" active "$demo/outward-primary.json" "$demo/outward-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/outward-primary.json" "$demo/outward-standby.json"
outward_vm=$(jq -er '[.data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | select(length==1) | .[0]' "$demo/outward-primary.json")
oci --region "$region" compute instance get --instance-id "$outward_vm" > "$demo/outward-instance.json"
jq -e --arg vm "$outward_vm" --arg child "$child" --arg ad "$standby_ad" '.data | .id==$vm and ."compartment-id"==$child and ."availability-domain"==$ad and ."lifecycle-state"=="RUNNING"' "$demo/outward-instance.json"
oci --region "$region" compute instance list-vnics --instance-id "$outward_vm" --all > "$demo/outward-vnics.json"
jq -e --arg subnet "$standby_subnet" '.data | length==1 and all(.[]; ."is-primary" and ."subnet-id"==$subnet and ."public-ip"==null and ((."ipv6-addresses" // [])|length==0))' "$demo/outward-vnics.json"
content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-outward-marker-read" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$outward_vm" '{instanceId:$vm}')" --content "$content" > "$demo/outward-read-command.json"
outward_read=$(jq -er .data.id "$demo/outward-read-command.json")
wait_for_guest "$outward_read" "$outward_vm" "$demo/outward-read-execution.json"
jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/outward-read-execution.json" > "$demo/outward-marker"
cmp "$demo/marker-expected" "$demo/outward-marker"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/planned-outward-verified-at"
```

## Stage 21. Verify reverse freshness and execute planned return

### Operation and inspection

Write a second distinct marker from the planned destination, wait for a strictly newer reverse replica and refresh the native return plan after member changes. Require native precheck success before the second planned Switchover.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-07/FR-02/FR-06/FR-09, PBI-032. Presentation slide 12.

E.4 historical qualification (not E.4.1 evidence): The destination guest returned the new 50-byte marker. Reverse sync 2026-12-06T11:27:57+00:00 was strictly newer than write completion. The inspected ACTIVE return plan passed its precheck and return Switchover; execution took 455 native seconds.

```bash
# Prove reverse protection with a distinct write from the planned destination.
cp "$demo/marker-expected" "$demo/before-final-marker-expected"
printf '%s' "$run_id-e4-final-return-marker" > "$demo/marker-expected"
content=$(jq -nc --arg script "set -eu; printf '%s' '$run_id-e4-final-return-marker' > $guest_marker_target; sync; cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-final-write" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$outward_vm" '{instanceId:$vm}')" --content "$content" > "$demo/final-write-command.json"
final_write=$(jq -er .data.id "$demo/final-write-command.json")
wait_for_guest "$final_write" "$outward_vm" "$demo/final-write-execution.json"
jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/final-write-execution.json" > "$demo/final-write-output"
cmp "$demo/marker-expected" "$demo/final-write-output"
python3 -c 'from datetime import datetime,timezone; print(datetime.now(timezone.utc).isoformat())' > "$demo/final-write-completed-at"
outward_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/outward-primary.json")
deadline=$((SECONDS+timeout))
while :; do
    oci --region "$region" bv volume-group get --volume-group-id "$outward_group" > "$demo/final-reverse-volume.json"
    final_reverse_replica=$(jq -er --arg ad "$primary_ad" '[.data."volume-group-replicas"[] | select(."availability-domain"==$ad) | ."volume-group-replica-id"] | select(length==1) | .[0]' "$demo/final-reverse-volume.json")
    oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$final_reverse_replica" > "$demo/final-reverse-replica.json"
    jq -e --arg id "$final_reverse_replica" --arg group "$outward_group" --arg ad "$primary_ad" '.data | .id==$id and ."volume-group-id"==$group and ."availability-domain"==$ad' "$demo/final-reverse-replica.json" >/dev/null
    if python3 -c 'from datetime import datetime; import json,sys
r=json.load(open(sys.argv[1]))["data"]
parse=lambda x:datetime.fromisoformat(x.replace("Z","+00:00"))
assert r["lifecycle-state"]=="AVAILABLE" and parse(r["time-last-synced"])>parse(sys.argv[2])' "$demo/final-reverse-replica.json" "$(cat "$demo/final-write-completed-at")"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
# Inspect the existing return plan after native member changes. Refresh only NEEDS_REFRESH and Verify only NEEDS_VERIFICATION; an already ACTIVE plan proceeds to review and precheck.
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$return_plan" > "$demo/final-return-plan.json"
jq -e '.data | ."lifecycle-state"=="ACTIVE" or (."lifecycle-state"=="NEEDS_ATTENTION" and (."lifecycle-sub-state" | IN("NEEDS_REFRESH","NEEDS_VERIFICATION")))' "$demo/final-return-plan.json"
jq '{state:.data."lifecycle-state",substate:.data."lifecycle-sub-state"}' "$demo/final-return-plan.json" > "$demo/final-return-refresh-decision.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_REFRESH"' "$demo/final-return-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan refresh --dr-plan-id "$return_plan" --type DEFAULT --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-return-refresh-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-return-refresh-wr.json"
    oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$return_plan" > "$demo/final-return-plan.json"
fi
# Review current built-in groups; Verify is required after an actual refresh.
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",steps:[.steps[].type]}]}' "$demo/final-return-plan.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_VERIFICATION"' "$demo/final-return-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan verify --dr-plan-id "$return_plan" --type DEFAULT --if-match "$(jq -er .etag "$demo/final-return-plan.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-return-verify-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-return-verify-wr.json"
fi
wait_for_active_plan "$return_plan" "$primary_dr" SWITCHOVER "$demo/final-return-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$return_plan" --display-name "$run_id-final-return-precheck" > "$demo/final-return-precheck-submit.json"
final_precheck=$(jq -er .data.id "$demo/final-return-precheck-submit.json")
wait_for_transition "$final_precheck" "$return_plan" "$primary_dr" "$demo/final-return-precheck.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover --plan-id "$return_plan" --display-name "$run_id-final-return" > "$demo/final-return-submit.json"
final_execution=$(jq -er .data.id "$demo/final-return-submit.json")
wait_for_transition "$final_execution" "$return_plan" "$primary_dr" "$demo/final-return-execution.json"
```

## Stage 22. Verify the final guest, roles and protection

### Operation and inspection

Inspect original group roles and original-AD private guest after the second planned move. Read the newest marker and require a refreshed normal protection precheck and newer native replica to the opposite AD.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-07/FR-02/FR-06/FR-09, PBI-032. Presentation slide 12.

Wait for the actual current reverse replica AVAILABLE and newer than the final
write before submitting either protection precheck. Native group/guest readiness
can precede that replica. An already ACTIVE plan needs no forced refresh.

E.4 historical qualification (not E.4.1 evidence): Original ACTIVE roles and original-AD private placement were restored. The current guest returned the newest 50-byte value. Both normal protection plans were inspected and prepared as their native states required, then passed prechecks, with a fresh actual opposite-AD replica.

```bash
# Verify original placement/roles and restore a checked normal protection plan.
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$primary_dr" > "$demo/final-primary.json"
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/final-standby.json"
wait_for_pair "$primary_dr" "$standby_dr" active "$demo/final-primary.json" "$demo/final-standby.json"
jq -s 'map(.data | {role,state:."lifecycle-state",substate:."lifecycle-sub-state",members:[.members[]?."member-type"]})' "$demo/final-primary.json" "$demo/final-standby.json"
final_vm=$(jq -er '[.data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | select(length==1) | .[0]' "$demo/final-primary.json")
oci --region "$region" compute instance get --instance-id "$final_vm" > "$demo/final-return-instance.json"
jq -e --arg vm "$final_vm" --arg child "$child" --arg ad "$primary_ad" '.data | .id==$vm and ."compartment-id"==$child and ."availability-domain"==$ad and ."lifecycle-state"=="RUNNING"' "$demo/final-return-instance.json"
oci --region "$region" compute instance list-vnics --instance-id "$final_vm" --all > "$demo/final-return-vnics.json"
jq -e --arg subnet "$primary_subnet" '.data | length==1 and all(.[]; ."is-primary" and ."subnet-id"==$subnet and ."public-ip"==null and ((."ipv6-addresses" // [])|length==0))' "$demo/final-return-vnics.json"
content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-final-return-read" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$final_vm" '{instanceId:$vm}')" --content "$content" > "$demo/final-return-read-command.json"
final_read=$(jq -er .data.id "$demo/final-return-read-command.json")
wait_for_guest "$final_read" "$final_vm" "$demo/final-return-read-execution.json"
jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/final-return-read-execution.json" > "$demo/final-return-marker"
cmp "$demo/marker-expected" "$demo/final-return-marker"
final_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/final-primary.json")
deadline=$((SECONDS+timeout))
while :; do
oci --region "$region" bv volume-group get --volume-group-id "$final_group" > "$demo/final-protection-group.json"
final_protection_replica=$(jq -er --arg ad "$standby_ad" '[.data."volume-group-replicas"[] | select(."availability-domain"==$ad) | ."volume-group-replica-id"] | select(length==1) | .[0]' "$demo/final-protection-group.json")
oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$final_protection_replica" > "$demo/final-protection-replica.json"
jq -e --arg id "$final_protection_replica" --arg group "$final_group" --arg ad "$standby_ad" '.data | .id==$id and ."volume-group-id"==$group and ."availability-domain"==$ad' "$demo/final-protection-replica.json" >/dev/null
    if python3 -c 'from datetime import datetime; import json,sys
r=json.load(open(sys.argv[1]))["data"]
parse=lambda x:datetime.fromisoformat(x.replace("Z","+00:00"))
assert r["lifecycle-state"]=="AVAILABLE" and parse(r["time-last-synced"])>parse(sys.argv[2])' "$demo/final-protection-replica.json" "$(cat "$demo/final-write-completed-at")"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$outward_plan" > "$demo/final-protection-plan.json"
jq -e '.data | ."lifecycle-state"=="ACTIVE" or (."lifecycle-state"=="NEEDS_ATTENTION" and (."lifecycle-sub-state" | IN("NEEDS_REFRESH","NEEDS_VERIFICATION")))' "$demo/final-protection-plan.json"
jq '{state:.data."lifecycle-state",substate:.data."lifecycle-sub-state"}' "$demo/final-protection-plan.json" > "$demo/final-protection-refresh-decision.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_REFRESH"' "$demo/final-protection-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan refresh --dr-plan-id "$outward_plan" --type DEFAULT --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-protection-refresh-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-protection-refresh-wr.json"
    oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$outward_plan" > "$demo/final-protection-plan.json"
fi
# Review current built-in groups; Verify is required after an actual refresh.
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",steps:[.steps[].type]}]}' "$demo/final-protection-plan.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_VERIFICATION"' "$demo/final-protection-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan verify --dr-plan-id "$outward_plan" --type DEFAULT --if-match "$(jq -er .etag "$demo/final-protection-plan.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-protection-verify-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-protection-verify-wr.json"
fi
wait_for_active_plan "$outward_plan" "$standby_dr" SWITCHOVER "$demo/final-protection-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-final-protection-precheck" > "$demo/final-protection-precheck-submit.json"
final_protection_precheck=$(jq -er .data.id "$demo/final-protection-precheck-submit.json")
wait_for_transition "$final_protection_precheck" "$outward_plan" "$standby_dr" "$demo/final-protection-precheck.json"
# Restore the normal crash plan too; Switchover readiness alone is insufficient.
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/final-failover-plan.json"
jq -e '.data | ."lifecycle-state"=="ACTIVE" or (."lifecycle-state"=="NEEDS_ATTENTION" and (."lifecycle-sub-state" | IN("NEEDS_REFRESH","NEEDS_VERIFICATION")))' "$demo/final-failover-plan.json"
jq '{state:.data."lifecycle-state",substate:.data."lifecycle-sub-state"}' "$demo/final-failover-plan.json" > "$demo/final-failover-refresh-decision.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_REFRESH"' "$demo/final-failover-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan refresh --dr-plan-id "$plan" --type DEFAULT --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-failover-refresh-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-failover-refresh-wr.json"
    oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/final-failover-plan.json"
fi
# Review current built-in groups; Verify is required after an actual refresh.
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",steps:[.steps[].type]}]}' "$demo/final-failover-plan.json"
if jq -e '.data | ."lifecycle-state"=="NEEDS_ATTENTION" and ."lifecycle-sub-state"=="NEEDS_VERIFICATION"' "$demo/final-failover-plan.json" >/dev/null; then
    oci --region "$region" disaster-recovery dr-plan verify --dr-plan-id "$plan" --type DEFAULT --if-match "$(jq -er .etag "$demo/final-failover-plan.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/final-failover-verify-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/final-failover-verify-wr.json"
fi
wait_for_active_plan "$plan" "$standby_dr" FAILOVER "$demo/final-failover-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-failover-precheck --plan-id "$plan" --display-name "$run_id-final-failover-precheck" > "$demo/final-failover-precheck-submit.json"
final_failover_precheck=$(jq -er .data.id "$demo/final-failover-precheck-submit.json")
wait_for_transition "$final_failover_precheck" "$plan" "$standby_dr" "$demo/final-failover-precheck.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/planned-return-verified-at"
```

### Failed final protection-precheck recovery

Use this branch only when the stage 22 Switchover precheck failed before cleanup.
Keep its native submit/result and inspect the failed step's Object Storage log.
In the historical E.4 case the current reverse replica was PROVISIONING. Complete the
read-only current-replica wait in stage 22 before the new submission below. OCI
rejects Retry for failed prechecks with HTTP 405; submit a new precheck and retain
the failed history. This does not repeat Switchover or write guest data.

```bash
cp -n "$demo/final-protection-precheck-submit.json" "$demo/failed-final-protection-precheck-submit.json"
cp -n "$demo/final-protection-precheck.json" "$demo/failed-final-protection-precheck.json"
object=$(jq -er '[.data."group-executions"[]."step-executions"[] | select(.status=="FAILED") | ."log-location".object] | select(length==1) | .[0]' "$demo/failed-final-protection-precheck.json")
oci --region "$region" os object get --namespace-name "$namespace" --bucket-name "$bucket" --name "$object" --file "$demo/final-protection-failed-step.log"
# After the native current-replica wait passes:
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-final-protection-precheck-ready" > "$demo/final-protection-precheck-submit.json"
final_protection_precheck=$(jq -er .data.id "$demo/final-protection-precheck-submit.json")
wait_for_transition "$final_protection_precheck" "$outward_plan" "$standby_dr" "$demo/final-protection-precheck.json"
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$outward_plan" > "$demo/final-protection-plan.json"
```

Then continue stage 22 at its normal Failover-plan inspection. In the historical E.4 run the
new Switchover precheck and subsequent Failover precheck both succeeded. The
original failed precheck remained available for the stage 23 archive.

## Stage 23. Archive native transition evidence

### Operation and inspection

Keep both native group snapshots and terminal execution lists. List every native Object Storage log with its expected size, download it into protected evidence and compare byte counts before any disassociation can remove service records.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the existing configured Bash session. A failed assertion stops dependent work and preserves the current primary and evidence. These direct commands perform the operation without a test harness.

Trace: UC-05/FR-07 teardown, shared by PBI-032. Presentation slide 13.

E.4 historical qualification (not E.4.1 evidence): All executions were terminal. 122 native log objects (759002 bytes) were archived with exact size checks before disassociation; member snapshots and execution lists were retained privately.

```bash
# Archive native membership/execution metadata and all logs before disassociation.
inventory before-cleanup
mkdir "$demo/fsdr-archive"
for id in "$primary_dr" "$standby_dr"; do
    oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$demo/fsdr-archive/group-$id.json"
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="ACTIVE"' "$demo/fsdr-archive/group-$id.json"
    oci --region "$region" disaster-recovery dr-plan-execution list --dr-protection-group-id "$id" --all > "$demo/fsdr-archive/executions-$id.json"
    [[ -s "$demo/fsdr-archive/executions-$id.json" ]] || printf '{"data":[]}' > "$demo/fsdr-archive/executions-$id.json"
    jq -e '(.data.items // .data) | all(.[]; ."lifecycle-state" | IN("ACCEPTED","IN_PROGRESS","WAITING","CANCELING") | not)' "$demo/fsdr-archive/executions-$id.json"
done
oci --region "$region" os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all > "$demo/fsdr-archive/log-objects.json"
jq -e '.data | (if type=="array" then . else .objects end) | type=="array"' "$demo/fsdr-archive/log-objects.json"
object_count=$(jq '.data | (if type=="array" then . else .objects end) | length' "$demo/fsdr-archive/log-objects.json")
for ((i=0;i<object_count;i++)); do
    object=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].name' "$demo/fsdr-archive/log-objects.json")
    expected_size=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].size' "$demo/fsdr-archive/log-objects.json")
    oci --region "$region" os object get --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --file "$demo/fsdr-archive/log-$i" > "$demo/fsdr-archive/log-$i-receipt.json"
    [[ $(wc -c < "$demo/fsdr-archive/log-$i" | tr -d ' ') == "$expected_size" ]]
done
printf '%s\n' 'All native logs archived with verified byte counts; inspect current resources before cleanup.'
```

## Stage 24. Review exact cleanup identities

### Operation and inspection

Build the cleanup ledger from the previously verified owned FSDR membership snapshots and their boot-volume lineage. Compare every currently live guest, group and boot against that ledger, approved child/ADs and original baseline. Stop if any identity lacks that evidence. Inspect native lists and counts before deletion.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the same configured Bash session. Retain every original result and inspect protected responses before repair.

Trace: UC-05/FR-07 teardown, shared by PBI-032. Presentation slide 13.

E.4 historical qualification (not E.4.1 evidence): The exact ledger admitted 4 live guests, 4 volume groups and 4 boot volumes, including retained stopped sources. Every identity matched owned native history, approved scope and the initial baseline exclusion.

```bash
# Build a deletion ledger only from verified owned native protection-group snapshots.
for record in "$demo/reverse-primary.json" "$demo/returned-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json" "$demo/failback-before-$primary_dr.json"; do
    jq -e --arg child "$child" --arg run "$run_id" '.data | ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' "$record"
done
jq -s '[.[].data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | unique' "$demo/reverse-primary.json" "$demo/returned-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json" "$demo/failback-before-$primary_dr.json" > "$demo/known-guests.json"
jq -s '[.[].data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | unique' "$demo/reverse-primary.json" "$demo/returned-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json" "$demo/failback-before-$primary_dr.json" > "$demo/known-volume-groups.json"
jq -s '([.[0].boot_volume_id] + [.[1:][] | .data."volume-ids"[]]) | unique' "$demo/lab.json" "$demo/reverse-volume-before.json" "$demo/postreturn-volume-group.json" "$demo/final-reverse-volume.json" "$demo/final-protection-group.json" > "$demo/known-boots.json"
# Native lists identify what is still alive; reject any identity outside the ledger.
jq '[.data[] | select(."lifecycle-state"!="TERMINATED" and ."lifecycle-state"!="TERMINATING")]' "$demo/inventory-before-cleanup/instances.json" > "$demo/live-guests.json"
jq -s '[.[].data[] | select(."lifecycle-state"!="TERMINATED" and ."lifecycle-state"!="TERMINATING")]' "$demo/inventory-before-cleanup/groups-1.json" "$demo/inventory-before-cleanup/groups-2.json" > "$demo/live-volume-groups.json"
jq -s '[.[].data[] | select(."lifecycle-state"!="TERMINATED" and ."lifecycle-state"!="TERMINATING")]' "$demo/inventory-before-cleanup/boot-1.json" "$demo/inventory-before-cleanup/boot-2.json" > "$demo/live-boots.json"
for kind in guests volume-groups boots; do
    jq -e --slurpfile known "$demo/known-$kind.json" --slurpfile baseline "$demo/before.json" --arg child "$child" --arg a "$primary_ad" --arg b "$standby_ad" 'all(.[]; ."compartment-id"==$child and (."availability-domain"==$a or ."availability-domain"==$b) and (.id as $id | ($known[0] | index($id)!=null) and ($baseline[0] | index($id)==null)))' "$demo/live-$kind.json"
done
jq -s 'map(length)' "$demo/live-guests.json" "$demo/live-volume-groups.json" "$demo/live-boots.json"
printf '%s\n' 'Inspect these exact native identities before disassociation and deletion.'
```

## Stage 25. Disassociate and remove tracked native resources

### Operation and inspection

Disassociate the exact owned Active pair after archiving all service evidence. Terminate only the previously reviewed live guests, disable replication on tracked groups, delete groups and tracked boot volumes, then remove only archived log objects. Keep unrelated resources and the inherited policy intact.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the same configured Bash session. Retain every original result and inspect protected responses before repair.

Trace: UC-05/FR-07 teardown, shared by PBI-032. Presentation slide 13.

E.4 historical qualification (not E.4.1 evidence): Native disassociation and scoped compute/storage/log cleanup completed successfully. Only identities admitted by the reviewed ledger and archived log list were removed.

```bash
# Disassociate only the owned ACTIVE pair after all service evidence is archived.
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" > "$demo/before-disassociate.json"
jq -e --arg id "$standby_dr" --arg peer "$primary_dr" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."peer-id"==$peer and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="ACTIVE"' "$demo/before-disassociate.json"
oci --region "$region" disaster-recovery dr-protection-group disassociate --dr-protection-group-id "$standby_dr" --type DEFAULT --if-match "$(jq -er .etag "$demo/before-disassociate.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/disassociate-wr.json"
jq -e --arg id "$standby_dr" '.data | .status=="SUCCEEDED" and ."operation-type"=="DISASSOCIATE_DR_PROTECTION_GROUP" and any(.resources[]; .identifier==$id)' "$demo/disassociate-wr.json"
# All deletion targets were checked against native membership, approved scope and baseline.
while IFS= read -r id; do
    oci --region "$region" compute instance terminate --instance-id "$id" --preserve-boot-volume true --force --wait-for-state TERMINATED --max-wait-seconds "$timeout" > "$demo/terminate-$id.json"
done < <(jq -r '.[].id' "$demo/live-guests.json")
while IFS= read -r id; do
    oci --region "$region" bv volume-group update --volume-group-id "$id" --volume-group-replicas '[]' --preserve-volume-replica false --force --wait-for-state AVAILABLE --max-wait-seconds "$timeout" > "$demo/disable-$id.json"
    oci --region "$region" bv volume-group get --volume-group-id "$id" > "$demo/disabled-$id.json"
    jq -e '(.data."volume-group-replicas" // [])|length==0' "$demo/disabled-$id.json"
    oci --region "$region" bv volume-group delete --volume-group-id "$id" --force --wait-for-state TERMINATED --max-wait-seconds "$timeout" > "$demo/delete-$id.json"
done < <(jq -r '.[].id' "$demo/live-volume-groups.json")
while IFS= read -r id; do
    oci --region "$region" bv boot-volume get --boot-volume-id "$id" > "$demo/boot-before-delete-$id.json"
    jq -e --arg id "$id" --arg child "$child" '.data | .id==$id and ."compartment-id"==$child and ."lifecycle-state"=="AVAILABLE"' "$demo/boot-before-delete-$id.json"
    oci --region "$region" bv boot-volume delete --boot-volume-id "$id" --force --wait-for-state TERMINATED --max-wait-seconds "$timeout" > "$demo/delete-$id.json"
done < <(jq -r '.[].id' "$demo/live-boots.json")
# Delete only log objects whose original bytes were archived and size checked.
oci --region "$region" os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all > "$demo/remaining-log-objects.json"
remaining_count=$(jq '.data | (if type=="array" then . else .objects end) | length' "$demo/remaining-log-objects.json")
for ((i=0;i<remaining_count;i++)); do
    object=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].name' "$demo/remaining-log-objects.json")
    jq -e --arg name "$object" '.data | (if type=="array" then . else .objects end) | any(.[]; .name==$name)' "$demo/fsdr-archive/log-objects.json"
    oci --region "$region" os object delete --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --force > "$demo/log-delete-$i.json"
done
```

## Stage 26. Review the saved Terraform destroy plan

### Operation and inspection

Terraform refreshes state while creating a destroy plan. Review the saved plan and require only no-op or deletion of exact tracked resource identities with the expected run tag and compartment. This step does not apply the plan or converge obsolete source placement.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the same configured Bash session. Retain every original result and inspect protected responses before repair.

Trace: UC-05/FR-07 teardown, shared by PBI-032. Presentation slide 13.

E.4 historical qualification (not E.4.1 evidence): The saved destroy plan contained 10 managed deletions and no managed create, update or replacement. The exact plan was reviewed before application.

```bash
# Refresh only through the saved native destroy plan; never converge old placement.
terraform -chdir=infra/lab show -json "$demo/terraform.tfstate" > "$demo/pre-destroy-state.json"
jq '[.values.root_module.resources[]? | select(.mode=="managed") | {key:.address,value:.values.id}] | from_entries' "$demo/pre-destroy-state.json" > "$demo/pre-destroy-state-ids.json"
terraform -chdir=infra/lab plan -destroy -var-file="$demo/lab.tfvars.json" -out="$demo/destroy.tfplan"
terraform -chdir=infra/lab show -json "$demo/destroy.tfplan" > "$demo/destroy-plan.json"
terraform -chdir=infra/lab show "$demo/destroy.tfplan"
jq -e --arg child "$child" --arg run "$run_id" --slurpfile state "$demo/pre-destroy-state-ids.json" 'all(.resource_changes[] | select(.mode=="managed"); .address as $address | .change.actions==["no-op"] or (.change.actions==["delete"] and .change.before.id==$state[0][$address] and .change.before.freeform_tags."oci-lab-e1-run"==$run and (.change.before.compartment_id==$child or .type=="oci_disaster_recovery_dr_plan")))' "$demo/destroy-plan.json"
printf '%s\n' 'Inspect the exact destroy plan before application.'
```

## Stage 27. Apply teardown and verify the exact baseline

### Operation and inspection

Apply only the reviewed destroy plan. Require empty managed state and repeated native inventory equality with the initial baseline, compare inherited zone identity/state, then release the child lock. A nonzero result leaves cleanup unverified.

Reference qualification: E.4 native case verified on 2026-12-06 with recorded repairs. E.4.1 outcomes are recorded separately. Use the same configured Bash session. Retain every original result and inspect protected responses before repair.

Trace: UC-05/FR-07 teardown, shared by PBI-032. Presentation slide 13.

E.4 historical qualification (not E.4.1 evidence): The final full inventory matched the original 0-identity baseline, managed state was empty, inherited-zone identity/state was unchanged and the child lock was released at 2026-12-06T12:20:53Z.

```bash
terraform -chdir=infra/lab apply "$demo/destroy.tfplan"
[[ -z $(terraform -chdir=infra/lab state list) ]]
terraform -chdir=infra/lab show -json "$demo/terraform.tfstate" > "$demo/final-state.json"
deadline=$((SECONDS+timeout)); index=0
while :; do
    index=$((index+1)); inventory "final-$index"
    if cmp "$demo/before.json" "$demo/final-$index.json"; then break; fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
cp "$demo/final-$index.json" "$demo/final.json"
oci --region "$reporting" cloud-guard security-zone get --security-zone-id "$zone" > "$demo/zone-after.json"
jq -S '.data | {id,compartment:."compartment-id",recipe:."security-zone-recipe-id",target:."security-zone-target-id",state:."lifecycle-state"}' "$demo/zone-before.json" > "$demo/zone-before-summary.json"
jq -S '.data | {id,compartment:."compartment-id",recipe:."security-zone-recipe-id",target:."security-zone-target-id",state:."lifecycle-state"}' "$demo/zone-after.json" > "$demo/zone-after-summary.json"
cmp "$demo/zone-before-summary.json" "$demo/zone-after-summary.json"
rmdir "$lock"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/cleanup-verified-at"
printf '%s\n' 'Exact baseline restored, Terraform state empty, inherited zone unchanged and lock released.'
```

## Inspect the retained result

The protected evidence directory contains native plan/execution responses,
private guest results and exact inventories. Its raw values stay outside Git.
Use the configured code command to inspect it after cleanup:

```bash
code "$demo"
```

The [test record](sprint_E.4.1_tests.md) owns the sanitized observations and hashes.
The [handover record](sprint_E.4.1_handover.md) records the actual steps, quality
review and verification limits. Open the matching
[handover presentation](sprint_E.4.1_increment_demo.pptx) alongside this guide.

## Presenter map

Slides 1–5 establish the goal, agenda and native responsibilities. Slide 6 opens
the live journey. Slide 7 configures the session; slide 8 covers stages 2–5;
slide 9 covers crash prerequisites/recovery in stages 6–13. Slide 10 covers
crash return and renewed protection in stages 14–17. Slide 11 covers Start/Stop
Drill in stages 18–19. Slide 12 covers the planned round trip in stages 20–22.
Slide 13 covers archival and exact teardown in stages 23–27. Slide 14 opens the
findings; slides 15–17 cover measurements, assistance and conclusions. Slide 18
closes with Q&A. Native command excerpts on slides assume their stage's complete
configuration and preconditions; the ordered blocks here own execution.

The supported variations are the four assigned boot-workload paths in one
approved OCI region and two ADs. The distinct post-crash and planned-destination
writes verify fresh data in each return. This experiment does not establish an
application-wide recovery point, production recovery target, live DNS/load
balancer continuity, or an invoice. Those limits and the recorded later scope
remain in the [assessment](sprint_E.4.1_validation_assessment.md).
