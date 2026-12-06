# E.3 increment walkthrough

Direct walkthrough for the E.3 prototype. Terraform provisions
the disposable lab, Block Volume replicates its boot group, FSDR recovers the VM
in the standby AD and Compute Run Command verifies its exact marker through the
private service path. The recorded 21-block run completed with exact teardown.
The initial timestamp-copy error and its repair remain
visible in the [handover](sprint_E.3_handover.md). This manual journey is separate
from PBI-017's two passing unattended qualification attempts. The
[test record](sprint_E.3_tests.md) owns results and the
[assessment](sprint_E.3_validation_assessment.md) owns conclusions/limits.
The [matching 33-slide presentation](sprint_E.3_increment_demo.pptx) uses the slide
references below. Native final-opening limits and reused layout proof are explicit
in the handover and presentation receipt.

## 1. Prepare the approved sandbox

**Slide 7.**

This stage covers [UC-01](../../docs/srs.md#uc-01-prepare-the-lab) under [PBI-011](../../BACKLOG.md#pbi-011-build-an-executable-architectural-prototype) and [PBI-017](../../BACKLOG.md#pbi-017-rehearse-cross-ad-crash-failover-in-a-private-lab).

Use Bash, Terraform 1.16.1, the locked OCI provider 9.15.0, OCI CLI 3.63.0,
jq, Python 3 and an approved OCI API-key profile. Reuse the
[approved protected fixture](user_manual.md#prerequisites-and-protected-inputs)
and confirm the child, region, AD pair, image, shape, private CIDRs,
permissions and cost estimate. Start only after any previous execution and
cleanup have finished. The commands below share one Bash session named `E3-native`. Stop at
any failed command or unexpected result. Keep the fixture, state, plans,
native responses and logs in the protected evidence directory.

### Configuration

Set the OCI API-key profile and the full name of the regional **All Services**
service from your approved environment. The protected fixture supplies the
region, compartment IDs, and other lab settings. OCI CLI reads
`OCI_CLI_AUTH` and `OCI_CLI_PROFILE` for all commands in this Bash session.
This section sets shared OCI and Terraform defaults, polling intervals, and
the guest marker path. OCI uses 10-second connect and 60-second read timeouts
with automatic retries disabled. The session bypasses local OCI CLI defaults.
The fixture supplies the overall wait deadline. Commands show their target
regions and Terraform root.

These commands read fixture values, create a private evidence directory and
take the same child lock used by qualification. Keep the lock if the session
ends before cleanup. Reconcile the retained evidence and release it only after
confirming the original process has stopped and the child is back at baseline.
The inline Python check resolves the actual fixture and evidence paths,
including symlinks, before creating files. Native CLI calls use explicit API-key
authentication and bounded network waits. The Terraform function starts each
command with a clean environment and uses a data directory under the demo
evidence path. Each command selects the Terraform root explicitly.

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
read -r -p 'Absolute path to the approved E.3 fixture: ' fixture
jq -e '(.region | type == "string" and length > 0) and .primary_ad != .standby_ad
  and .e3_estimate_confirmed == true and (.estimated_run_cost | type == "number" and . > 0)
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
demo=$(mktemp -d "$evidence_root/e3-demo.XXXXXXXX")
printf 'Protected demo evidence: %s\n' "$demo"
run_id=$(python3 -c 'from secrets import token_hex; print("e1-" + token_hex(12))')
terraform() {
    command env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$demo/tf-data" \
        TF_IN_AUTOMATION=1 TF_INPUT=0 terraform "$@"
}
```

Read the compartment and ADs directly in OCI. Verify both are in the
approved region, the child belongs to the active approved parent, and the child
has no active subcompartments. Discover the active covering Security Zone through Cloud Guard at the child, parent and tenancy scopes, taking the nearest unambiguous active match. Record
its zone and recipe IDs as the inherited baseline.

E.3 preserves inherited policy and demonstrates private networking under
the [scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).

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

The inventory below calls OCI services directly and writes a sorted list of
live resource identities. It checks regional resources, both ADs, and OCI
Resource Search in the workload and reporting regions. Inspect the starting
list and proceed only when it contains no resources beyond the known inherited
baseline. Some native list commands return empty stdout with success for an empty list;
the explicit size checks normalize only that successful empty result to data [].
An API error still stops the shell. A paginated search requires reconciliation first.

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
        oci --region "$search_region" search resource structured-search --limit 100 \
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

## 2. Provision with Terraform and inspect private placement

**Slides 8–9.**

This stage covers private provisioning in [UC-01](../../docs/srs.md#uc-01-prepare-the-lab), with the [PBI-011.1/.3 design](sprint_E.3_design.md#pbi-011-1) and PBI-017.

The Terraform root owns the private VCN, source VM, boot group replica,
log bucket, DR protection groups and standby Failover plan. Read the
configured regional service endpoint and the provider input IDs. The policy IDs
satisfy the existing Terraform input schema. `create_security_zone: false`
preserves the inherited zone and recipe.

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
```

Expect 13 creates and zero changes or destroys. Read the saved plan and verify
that the resource addresses are the declared private topology, scoped agent
IAM policy, replicated boot group, private log bucket, two DR groups and one
Failover plan in the standby group. Check the target compartment, ADs, subnet
CIDRs, private VNIC, service-gateway route, standby mapping and run tag.
Stop if the plan includes a Security Zone or any out-of-scope change.
Applying this saved plan creates billable resources in the approved child.
Use the outputs to inspect what was actually created. This demonstrates
PBI-011 and private placement under UC-01.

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

## 3. Write the marker and wait for Block Volume replication

**Slides 10–11.**

This stage prepares recoverable data for [UC-02](../../docs/srs.md#uc-02-recover-from-a-primary-vm-crash) and the [PBI-011.2 acceptance](sprint_E.3_design.md#pbi-011-2).

Use Compute Run Command to write and flush a unique marker on the source
Linux boot volume. The guest command writes one file and echoes its exact
contents. Inspect command completion before using its host-side timestamp
as the replica freshness boundary.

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

Poll the Compute Run Command execution until it succeeds or reaches a
failure or the fixture deadline. The query checks both the command and VM
identity. The text extraction preserves the marker bytes without adding a
newline.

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

Read the original group replica directly until it is `AVAILABLE` in the standby AD, belongs to the
source group and reports a strictly later sync. The comparison preserves
subsecond precision and time zones. Stop at the fixture deadline if a
newer sync has not appeared.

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
        exit 1
    fi
    sleep "$resource_poll_interval"
done
```

### Observed Block Volume sync intervals

The three original qualification and handover runs measured **16.9–82.8 s**
from host-observed marker write completion to OCI Block Volume's reported
`time-last-synced`. The [manual walkthrough](tests/native_handover_20261206.json)
measured **16.9 s**, [unattended run 1](tests/unattended_attempt_1_20261205.json)
measured **36.0 s**, and [unattended run 2](tests/unattended_attempt_2_20261206.json)
measured **82.8 s**. An [earlier run](tests/private_scope_live_receipt_20261205.json)
measured **109.3 s**, recovered the exact marker, and left cleanup unverified.

The interval uses the host's observation of marker completion and the
replica's reported sync timestamp. The experiment did not measure the exact
instant the marker became recoverable. The exact byte comparison after
Failover verifies that the marker survived.

## 4. Run FSDR prechecks, stop the source and execute Failover

**Slides 13–14.**

This stage exercises [UC-02](../../docs/srs.md#uc-02-recover-from-a-primary-vm-crash), PBI-011.2 and PBI-017 with native precheck and verified primary loss.

FSDR owns the recovery plan and its native steps. Read the plan, verify
its active standby identity and submit the precheck. Record the execution
ID for inspection. The same bounded polling reads both FSDR executions by ID, checks
the plan and protection group, and prints each observed state. A failed, ambiguous or timed-out
execution requires inspection and reconciliation before another submission.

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

After successful prechecks, verify the primary VM ID, compartment, AD and
run tag immediately before issuing Compute `STOP`. The stop interrupts only
the confirmed disposable source VM. Wait for `STOPPED` and independently read
that state before requesting recovery on the standby protection group.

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

Inspect the actual built-in group and step results through the native CLI.
The following projection shows each native group and its step status without
printing internal resource identities. The underlying full execution remains
in the protected JSON. Optionally inspect the same execution under the standby
group's **Plan executions** in OCI Console. A failed step requires retaining its
native evidence and reconciling its resources before another submission.

```bash
oci --region "$region" disaster-recovery dr-plan-execution get --dr-plan-execution-id "$failover" \
    > "$demo/failover-final.json"
jq '.data | {state:."lifecycle-state", groups:[."group-executions"[] |
  {name:."display-name", status, steps:[."step-executions"[] | {status}]}]}' "$demo/failover-final.json"
```

The [retained native projection](tests/native_execution_projection_20261205.json)
observed the following qualification result. It demonstrates FSDR's built-in
steps; the guest marker and final cleanup still have separate checks.

```json
{
  "state": "SUCCEEDED",
  "groups": [
    {
      "name": "Volume Groups - Failover",
      "status": "SUCCEEDED",
      "steps": [
        {
          "status": "SUCCEEDED"
        }
      ]
    },
    {
      "name": "Compute Instances - Launch",
      "status": "SUCCEEDED",
      "steps": [
        {
          "status": "SUCCEEDED"
        }
      ]
    }
  ]
}
```

[Oracle FSDR plan executions](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/create-dr-plan-executions.html)

## 5. Verify the recovered private guest

**Slide 15.**

This stage verifies the guest/data result for [UC-02](../../docs/srs.md#uc-02-recover-from-a-primary-vm-crash), PBI-011.2 and PBI-017 independently of plan success.

Read the recovered VM identity from the standby protection group's native
membership. Confirm it is a single new VM, distinct from the source and
absent from baseline. Inspect its actual compartment, AD, running state and
VNIC. Then use Compute Run Command to read the Linux marker from that VM.
This demonstrates UC-02 and UC-05 under PBI-017.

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

The polling function from [step 3](#3-write-the-marker-and-wait-for-block-volume-replication)
reads the command execution on the recovered VM. After it succeeds, compare
the exact bytes and record the time. A match proves
the recovery of this marker through the private standby guest.

```bash
wait_for_guest "$read_id" "$recovered" "$demo/read-execution.json"
jq -ej '.data.content | select(."exit-code" == 0 and ."output-type" == "TEXT")
  | .text | select(type == "string")' "$demo/read-execution.json" > "$demo/marker-recovered"
cmp "$demo/marker-expected" "$demo/marker-recovered"
cat "$demo/marker-recovered"
printf '\n'
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/recovery-verified-at"
```

[Oracle Compute Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm)

## 6. Archive the native logs and return to baseline

**Slides 17–22.**

This stage covers resource accountability in [UC-05](../../docs/srs.md#uc-05-tear-down-and-repeat), PBI-011.2 and PBI-017.

Keep both DR groups' membership and execution results before disassociation.
Read both groups by Terraform output, confirm their compartment and run tag
and require no active executions. From the retained standby membership and
Block Volume response, identify the single recovered group and boot volume.
Verify standby AD, child, absence from baseline, and lineage to this run's
replica. Stop before cleanup if ownership, membership or lineage is ambiguous.

```bash
for id in "$primary_dr" "$standby_dr"; do
    oci --region "$region" \
        disaster-recovery dr-protection-group get --dr-protection-group-id "$id" > "$demo/group-$id.json"
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" '.data | .id == $id
      and ."compartment-id" == $child and ."freeform-tags"."oci-lab-e1-run" == $run' "$demo/group-$id.json"
    oci --region "$region" disaster-recovery dr-plan-execution list --dr-protection-group-id "$id" --all \
        > "$demo/executions-$id.json"
    [[ -s "$demo/executions-$id.json" ]] || printf '{"data":[]}\n' > "$demo/executions-$id.json"
    jq -e '.data | if type == "array" then . else .items end
      | all(.[]; ."lifecycle-state" | IN("ACCEPTED","IN_PROGRESS","WAITING","CANCELING") | not)' \
        "$demo/executions-$id.json"
done
jq -e --arg peer "$primary_dr" '.data."peer-id" == $peer' "$demo/group-$standby_dr.json"
jq -e --arg peer "$standby_dr" '.data."peer-id" == $peer' "$demo/group-$primary_dr.json"
recovered_group=$(jq -er --arg source "$source_group" '[.data.members[]
  | select(."member-type" == "VOLUME_GROUP") | ."member-id"]
  | select(length == 1 and .[0] != $source) | .[0]' "$demo/group-$standby_dr.json")
oci --region "$region" bv volume-group get --volume-group-id "$recovered_group" > "$demo/recovered-volume-group.json"
recovered_boot=$(jq -er --arg child "$child" --arg ad "$standby_ad" --arg replica "$replica" '.data
  | select(."compartment-id" == $child and ."availability-domain" == $ad
           and ."lifecycle-state" == "AVAILABLE" and ."source-details".type == "volumeGroupReplicaId"
           and ."source-details"."volume-group-replica-id" == $replica)
  | ."volume-ids" | select(length == 1) | .[0]' "$demo/recovered-volume-group.json")
oci --region "$region" bv boot-volume get --boot-volume-id "$recovered_boot" |
    jq -e --arg group "$recovered_group" --arg child "$child" --arg ad "$standby_ad" '.data
      | ."volume-group-id" == $group and ."compartment-id" == $child
        and ."availability-domain" == $ad and ."lifecycle-state" == "AVAILABLE"'
jq -e --arg group "$recovered_group" --arg boot "$recovered_boot" \
    'index($group) == null and index($boot) == null' "$demo/before.json"
```

The OCI Object Storage commands below download every log from the approved run
bucket and compare file sizes against the native listing. The JSON manifest
maps the retained local files to their object names. Disassociation can remove
native execution logs, so finish the archive first.

```bash
[[ "$bucket" == "$run_id-logs" ]]
mkdir "$demo/fsdr-archive"
list_objects() {
    oci --region "$region" \
        os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all |
        jq -e 'if (.data|type) == "array" then .data
          elif (.data.objects?|type) == "array" then .data.objects
          elif (.objects|type) == "array" then .objects
          elif . == {prefixes:[]} then [] else error("unknown object list format") end
          | select(all(.[]; (.name|type) == "string" and (.size|type) == "number"))'
}
list_objects > "$demo/fsdr-archive/objects.json"
for ((i=0; i<$(jq length "$demo/fsdr-archive/objects.json"); i++)); do
    object=$(jq -er --argjson i "$i" '.[$i].name' "$demo/fsdr-archive/objects.json")
    size=$(jq -er --argjson i "$i" '.[$i].size' "$demo/fsdr-archive/objects.json")
    oci --region "$region" os object get --bucket-name "$bucket" --namespace-name "$namespace" \
        --name "$object" --file "$demo/fsdr-archive/object-$i" > "$demo/fsdr-archive/receipt-$i.json"
    [[ $(wc -c < "$demo/fsdr-archive/object-$i") -eq "$size" ]]
done
```

A successful Failover can leave the recovered protection group PRIMARY with
NEEDS_ATTENTION and an explicit manual-restate reference to that execution.
After the archive is complete, read both owned peers and settle that exact
condition through native role update with the existing PRIMARY role and fresh
ETag. This resets lifecycle readiness for deletion; it does not configure
failback or reverse replication. Unknown attention conditions require investigation.
The [Oracle post-failover procedure](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html)
explains the state reset. Native work-request waiters return on failures as well
as success; inspect the returned status and owned resource independently of the
CLI exit. Settle both peers before submitting the first disassociation.

```bash
for id in "$primary_dr" "$standby_dr"; do
    oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$id" \
        > "$demo/current-$id.json"
    jq -e --arg id "$id" --arg child "$child" --arg run "$run_id" '.data | .id==$id
      and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' "$demo/current-$id.json"
    state=$(jq -er '.data."lifecycle-state"' "$demo/current-$id.json")
    if [[ "$state" == NEEDS_ATTENTION ]]; then
        [[ "$id" == "$standby_dr" ]]
        jq -e --arg id "$failover" --arg plan "$plan" --arg group "$standby_dr" '.data |
          .id==$id and ."plan-id"==$plan and ."dr-protection-group-id"==$group
          and ."lifecycle-state"=="SUCCEEDED"' "$demo/failover.json"
        jq -e --arg execution "$failover" --arg id "$id" '.data | .role=="PRIMARY"
          and (."life-cycle-details" | type=="string"
            and contains("Failover DR Plan Execution ["+$execution+"] requires manual restate"))' "$demo/current-$id.json"
        etag=$(jq -er .etag "$demo/current-$id.json")
        oci --region "$region" disaster-recovery dr-protection-group update-role \
            --dr-protection-group-id "$id" --role PRIMARY --if-match "$etag" \
            --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED \
            --wait-for-state NEEDS_ATTENTION --max-wait-seconds "$timeout" > "$demo/restate.json"
        jq -e --arg id "$id" '.data | .status=="SUCCEEDED"
          and ."operation-type"=="UPDATE_ROLE_DR_PROTECTION_GROUP"
          and any(.resources[]; .identifier==$id)' "$demo/restate.json"
    else
        [[ "$state" == ACTIVE ]]
    fi
done
for id in "$primary_dr" "$standby_dr"; do
    oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$id" \
        > "$demo/active-$id.json"
    peer=$primary_dr
    [[ "$id" == "$standby_dr" ]] || peer=$standby_dr
    jq -e --arg id "$id" --arg peer "$peer" --arg child "$child" --arg run "$run_id" '.data |
      .id==$id and ."peer-id"==$peer and ."compartment-id"==$child
      and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="ACTIVE"' "$demo/active-$id.json"
done
```

Disassociate the verified DR pair, then terminate only the recovered VM while
preserving its boot volume. Remove the recovered group and boot volume that
were verified above. Terraform owns the source-side objects and will remove
them separately. Inspect each native terminal state before proceeding.

```bash
oci --region "$region" disaster-recovery dr-protection-group disassociate --type DEFAULT \
    --dr-protection-group-id "$standby_dr" --wait-for-state SUCCEEDED --wait-for-state FAILED \
    --wait-for-state CANCELED --wait-for-state NEEDS_ATTENTION \
    --max-wait-seconds "$timeout" > "$demo/disassociate.json"
jq -e --arg id "$standby_dr" '.data | .status=="SUCCEEDED"
  and ."operation-type"=="DISASSOCIATE_DR_PROTECTION_GROUP"
  and any(.resources[]; .identifier==$id)' "$demo/disassociate.json"
oci --region "$region" compute instance terminate --instance-id "$recovered" --preserve-boot-volume true \
    --force --wait-for-state TERMINATED --max-wait-seconds "$timeout"
oci --region "$region" bv volume-group delete --volume-group-id "$recovered_group" --force \
    --wait-for-state TERMINATED --max-wait-seconds "$timeout"
oci --region "$region" bv boot-volume delete --boot-volume-id "$recovered_boot" --force \
    --wait-for-state TERMINATED --max-wait-seconds "$timeout"
```

Delete only log objects whose names and sizes are in the verified archive.
If a new or changed object appears, preserve it and verify its local copy
before removing it. Avoid bulk deletion of the bucket's contents.

```bash
list_objects > "$demo/remaining-objects.json"
jq -e --slurpfile archived "$demo/fsdr-archive/objects.json" \
    'all(.[]; . as $obj | any($archived[0][]; .name == $obj.name and .size == $obj.size))' \
    "$demo/remaining-objects.json"
jq -er '.[].name' "$demo/remaining-objects.json" > "$demo/remaining-object-names" ||
    jq -e 'length == 0' "$demo/remaining-objects.json"
while IFS= read -r object; do
    oci --region "$region" \
        os object delete --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --force
done < "$demo/remaining-object-names"
list_objects | jq -e 'length == 0'
```

Disable original replication with a targeted Terraform plan. Inspect it
before applying. It must update only this run's original boot volume group
and remove replication without recreating anything. Then inspect a saved
destroy plan. Apply it only when every delete corresponds to a run-owned
resource in local state and no create or update is pending. Native FSDR may
have already removed the plan during disassociation.

```bash
jq '.disable_volume_group_replication = true' "$demo/lab.tfvars.json" > "$demo/cleanup.tfvars.json"
terraform -chdir=infra/lab plan -lock-timeout="$terraform_lock_timeout" '-target=oci_core_volume_group.boot[0]' \
    -var-file="$demo/cleanup.tfvars.json" -out="$demo/disable-replication.tfplan"
terraform -chdir=infra/lab show "$demo/disable-replication.tfplan"
```

```bash
terraform -chdir=infra/lab apply "$demo/disable-replication.tfplan"
terraform -chdir=infra/lab state list
terraform -chdir=infra/lab plan -destroy -lock-timeout="$terraform_lock_timeout" -var-file="$demo/cleanup.tfvars.json" \
    -out="$demo/destroy.tfplan"
terraform -chdir=infra/lab show "$demo/destroy.tfplan"
```

```bash
terraform -chdir=infra/lab apply "$demo/destroy.tfplan"
remaining_state=$(terraform -chdir=infra/lab state list)
[[ -z "$remaining_state" ]]
inventory_deadline=$((SECONDS + timeout))
attempt=0
while :; do
    after="after-$attempt"
    inventory "$after"
    if diff -u "$demo/before.json" "$demo/$after.json"; then
        break
    fi
    if (( SECONDS >= inventory_deadline )); then
        printf 'Inventory still differs. Retain the lock and reconcile.\n' >&2
        exit 1
    fi
    attempt=$((attempt + 1))
    sleep "$resource_poll_interval"
done
oci --region "$reporting" cloud-guard security-zone get --security-zone-id "$zone" > "$demo/zone-after.json"
for phase in before after; do
    jq -S '.data | {id, state:."lifecycle-state", recipe:."security-zone-recipe-id",
       target:."security-zone-target-id", scope:."compartment-id"}' "$demo/zone-$phase.json" > "$demo/zone-$phase-summary.json"
done
diff -u "$demo/zone-before-summary.json" "$demo/zone-after-summary.json"
rmdir "$lock"
```

An empty state and matching inventories complete the teardown demonstration.
The repeated inventories allow time for replica removal and search indexing.
If a genuine residual remains, keep the lock and
reconcile the retained native execution, resource identities and state before
trying again. Any second manual exercise starts at step 1 with fresh state
and a fresh marker, after the first has returned to baseline.

## 7. Review the observed outcome and limits

**Slides 24–33.**

This review covers [PBI-012](../../BACKLOG.md#pbi-012-validate-critical-technical-assumptions-and-use-cases), [PBI-013](../../BACKLOG.md#pbi-013-refine-use-cases-and-supplementary-requirements) and [PBI-014](../../BACKLOG.md#pbi-014-stabilize-the-architecture-baseline), alongside PBI-011/017 outcomes.

Show the [Block Volume sync intervals](#observed-block-volume-sync-intervals),
stop-to-marker timing, the accepted placement, private addressing and
the exact marker comparison. Inspect one native failure or material limitation
with retained evidence. Explain that a successfully recovered marker measures
this one-VM exercise. Use the assessment for cost assumptions and the scope
of the recovery findings. Show the two unattended results and final inventory
comparisons separately when they are available.

The [two-run receipt](tests/unattended_qualification_20261206.json) records original
exits 0/0, exact 37-byte markers, empty state/baselines and recovery intervals of
487 and 433 seconds. The [direct native receipt](tests/native_handover_20261206.json)
records the corrected 21-block manual journey, its 436-second recovery and exact
teardown. Six manual-run logs totaled 50,720 bytes; the pair archived twelve logs
of 101,958 bytes. Review those results separately from earlier failed recoveries
and the corrected local timestamp-copy error. No runtime difference is attributed
to an isolated performance improvement. The handover records what was presented,
actual feedback and verification limits.

### Assigned outcomes and exact execution statuses

This is the recorded closure state; the [progress board](../../PROGRESS_BOARD.md)
owns execution status. [PBI-011](../../BACKLOG.md#pbi-011-build-an-executable-architectural-prototype) is Done: its executable
prototype completed both repaired-source qualification attempts.
[PBI-012](../../BACKLOG.md#pbi-012-validate-critical-technical-assumptions-and-use-cases) is Done by the final assumption/use-case review.
[PBI-013](../../BACKLOG.md#pbi-013-refine-use-cases-and-supplementary-requirements) is Done for the accepted requirements refinement.
[PBI-014](../../BACKLOG.md#pbi-014-stabilize-the-architecture-baseline) is Done by the evidence-linked baseline review.
[PBI-017](../../BACKLOG.md#pbi-017-rehearse-cross-ad-crash-failover-in-a-private-lab) is Done by its two complete unattended recoveries.

The sprint-scoped children are defined in the accepted design:
[PBI-011.1](sprint_E.3_design.md#pbi-011-1), explicit native topology, Done;
[PBI-011.2](sprint_E.3_design.md#pbi-011-2), crash/marker/cleanup, Done;
[PBI-011.3](sprint_E.3_design.md#pbi-011-3), saved-plan guards, Done;
[PBI-011.4](sprint_E.3_design.md#pbi-011-4), native submission/poll guards, Done;
[PBI-011.5](sprint_E.3_design.md#pbi-011-5), effective-policy guard, Done for its historical bounded outcome, with its E.3 blocking hook subsequently superseded by explicit PO scope.

### Registered work after E.3

E.4 is Planned: [PBI-018](../../BACKLOG.md#pbi-018-fail-back-after-crash-failover), [PBI-019](../../BACKLOG.md#pbi-019-run-and-stop-a-recovery-drill), [PBI-020](../../BACKLOG.md#pbi-020-perform-a-planned-switchover-between-availability-domains), [PBI-021](../../BACKLOG.md#pbi-021-return-after-planned-switchover) cover failback, drills and planned transitions.

E.5/E.6 are Planned: [PBI-022](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover), [PBI-024](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together) cover storage and database protection.

E.7/E.8 are Planned: [PBI-026](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer), [PBI-028](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions) cover endpoints and cross-region recovery.

[PBI-015](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone) and [PBI-016](../../BACKLOG.md#pbi-016-create-the-construction-plan) remain assigned to Planned E.8 for
Lifecycle Architecture and the Construction plan. [PBI-029](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) is the
previously registered Proposed independent-engineer walkthrough; it is unscheduled.
No new root backlog item was created by this walkthrough or repair, and no later
sprint is activated here. See [PLAN](../../PLAN.md) for scheduling and the
[assessment](sprint_E.3_validation_assessment.md) for remaining product risks.
