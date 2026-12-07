# E.7.2 walkthrough — Retain the original marker proof

Start one isolated guest while the primary remains running, read exact local marker data from both through private Object Storage, then Stop Drill and return to the original empty baseline. This is one Elaboration experiment; it does not establish continuous availability or independent human usability.

[Scope and status](../../PLAN.md) · [PBI-037](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill) · [Design](sprint_E.7.2_design.md) · [Results](sprint_E.7.2_tests.md) · [Handover](sprint_E.7.2_handover.md) · [Operating reference](user_manual.md) · [Slides](sprint_E.7.2_increment_demo.pptx).

## Correction and evidence scope

This is the current successor to the historical E.7/E.7.1 drill instructions. E.7.2 changes only source-checkpoint retention and the recorder boundary; it uses focused offline unit evidence. The six native stages below are available for the next authorized cloud exercise, but were not rerun in E.7.2. Historical native results remain in [E.7.1 results](../E.7.1/sprint_E.7.1_tests.md). No measured cloud time saving is claimed. [Design](sprint_E.7.2_design.md) owns the correction.

## Local correction demonstration

Slides 5–6. This is the actual observer adapter with synthetic service reports; it does not provision OCI or establish recovered cloud data. Use one Bash session at the Git-discovered checkout root, with Python 3.10+ and Git on PATH. The temporary directory is the only input setting: checkpoint_demo supplies the local evidence directory and is exported for the inline Python setup. No OCI credentials or fixture are needed. Approximate duration: one second.

### Stage the one-write example

The inline Python creates an actual local fsynced marker through the existing publisher function, then stages synthetic run/source configuration and one post-write proof. The timestamps illustrate service order only. It writes no cloud objects. The marker is written once; later steps change report files only.

```bash
cd "$(git rev-parse --show-toplevel)"
checkpoint_demo=$(mktemp -d "${TMPDIR:-/tmp}/oci-marker-demo.XXXXXXXX")
export checkpoint_demo
PYTHONPATH=infra/lab python3 -B - <<'PY_DEMO'
import base64, json, os
from pathlib import Path
from marker_publisher import local_marker
p=Path(os.environ['checkpoint_demo'])
(p/'source-proof').mkdir()
(p/'live-started-at').write_text('2026-12-07T07:19:00Z\n')
(p/'lab.json').write_text(json.dumps({'primary_id':'vm'}))
(p/'lab.tfvars.json').write_text(json.dumps({'lab':{'run_id':'run','primary_ad':'primary'}}))
expected=local_marker(p/'local-marker','primary','primary',b'run-e7-marker')
(p/'marker-expected').write_bytes(expected)
body={'run_id':'run','instance_id':'vm','availability_domain':'primary','observed_at':'2026-12-07T07:20:00Z','marker_base64':base64.b64encode(expected).decode()}
meta={'name':'proofs/run/vm/first.json','time-created':'2026-12-07T07:20:00Z','size':300}
(p/'source-proof/accepted-body.json').write_text(json.dumps(body))
(p/'source-proof/accepted-object.json').write_text(json.dumps(meta))
print('Staged one durable local marker and synthetic first proof at 07:20 UTC')
PY_DEMO
```

### Retain and inspect the first proof

The adapter validates the source report through the unchanged publisher validator, retains the complete first proof plus original context and fsyncs it, then derives the two compatibility files. Inspect its actual JSON and checkpoint; expected: 07:20 and exact run-e7-marker bytes.

```bash
python3 -B infra/lab/marker_checkpoint.py "$checkpoint_demo"
cat "$checkpoint_demo/marker-completed-at"
cat "$checkpoint_demo/marker-written"
printf '\n'
python3 -m json.tool "$checkpoint_demo/first-source-proof.json"
```

### Publish a later observation and resume

The inline Python changes only the synthetic report to 07:22. Running the adapter again starts a separate Python process, which must retain 07:20. The final comparison displays why a 07:21 sync meets the retained threshold. This compares timestamps only; it is not evidence that a replica contains data.

```bash
python3 -B - <<'PY_LATER'
import json,os
from pathlib import Path
p=Path(os.environ['checkpoint_demo'])/'source-proof'
body=json.loads((p/'accepted-body.json').read_text());body['observed_at']='2026-12-07T07:22:00Z'
meta=json.loads((p/'accepted-object.json').read_text());meta.update({'name':'proofs/run/vm/later.json','time-created':'2026-12-07T07:22:00Z'})
(p/'accepted-body.json').write_text(json.dumps(body));(p/'accepted-object.json').write_text(json.dumps(meta))
PY_LATER
python3 -B infra/lab/marker_checkpoint.py "$checkpoint_demo"
PYTHONPATH=infra/lab python3 -B - <<'PY_SYNC'
import os
from pathlib import Path
from marker_publisher import instant
checkpoint=(Path(os.environ['checkpoint_demo'])/'marker-completed-at').read_text().strip()
print('Intermediate 07:21 sync is newer than retained proof:',instant('2026-12-07T07:21:00Z')>instant(checkpoint))
PY_SYNC
```

### Show a rejected reset

Change the local run boundary to illustrate the recorder defect. The same adapter must return nonzero with Original run/write boundary or source identity changed. The shell catches this expected rejection, then restores the original boundary. Inspect the unchanged 07:20 checkpoint. Missing original proof with an existing derived checkpoint similarly fails closed; restore original protected evidence or begin a genuinely new authorized run rather than selecting a later substitute.

```bash
printf '%s\n' '2026-12-07T07:21:30Z' > "$checkpoint_demo/live-started-at"
if python3 -B infra/lab/marker_checkpoint.py "$checkpoint_demo"; then
    printf '%s\n' 'Unexpected acceptance: investigate before use'
else
    printf '%s\n' 'Rejected changed original run boundary as expected'
fi
printf '%s\n' '2026-12-07T07:19:00Z' > "$checkpoint_demo/live-started-at"
cat "$checkpoint_demo/marker-completed-at"
```

## Native sequence preview

Slide 7. The following six stages are the corrected full operating sequence. They are not part of this sprint's local demonstration and were not freshly executed in E.7.2. The original service commands/checks were qualified in E.7.1 at method pin 34bcb07491218282e8c10ea0037832a0d086743d on 7 December 2026; its retained receipts own that scope. Only source retention, run-boundary protection and recorder extraction changed here. A fresh authorized cloud run is required before claiming a new native outcome or measured speed improvement. For a future unattended run, the optional runner extracts these same six blocks, checks Bash syntax, then sources them sequentially and checkpoints protected shell context. It never resets live-started-at; it remains a private execution aid for the native commands below.

## Configure once

Use Bash, Git, Python 3.10+, jq, OCI CLI 3.63.0, Terraform 1.16.1 and locked OCI provider 9.15.0. The `code` command must be on PATH to view files. Start in this checkout; Git discovers its root. Set these environment variables before any operation, using approved local values:

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p 'Approved API-key profile: ' OCI_CLI_PROFILE
read -r -p 'Regional All Services service name: ' OCI_LAB_SERVICE_NAME
read -r -p 'Absolute approved fixture JSON path: ' OCI_LAB_FIXTURE
export OCI_CLI_PROFILE OCI_LAB_SERVICE_NAME OCI_LAB_FIXTURE
```

The fixture supplies tenancy, parent and disposable child, region/reporting region, two distinct ADs, image/shape, private CIDRs, an existing owner-only evidence directory outside Git, positive approved cost/currency, `e4_estimate_confirmed: true` and `guest_timeout` (1–14400 seconds). Reuse the approved fixture; do not invent approval fields. Credentials remain in the native OCI configuration. The fixture and evidence directory must be owned by this account and inaccessible to other users. No prior worker or child lock may remain. The child must be empty of lab resources. Inspect/preserve its inherited Security Zone.

Run the six stages in one Bash session. Each contains the native setup, inspection or operation it describes; no test harness performs recovery. Stop on failure, preserve `$demo`, state and lock, and inspect the submitted execution before resuming. Never repeat an ambiguous Start/Stop request. Polls use the fixture timeout, 10-second proof intervals and 15-second resource intervals. Expected successful assertions print true or remain silent. Native operations and inventory checks can take minutes.

## Architecture

Terraform creates the private network, service gateway, source VM/replicated boot volume, FSDR groups and private bucket. The source startup service writes/fsyncs a unique marker only in the configured primary AD. Its OCI SDK instance-principal publisher reads the local file afresh and creates reports under the run prefix. The drill guest inherits the service and marker on the replicated boot volume; absent local data fails closed. Guest permissions allow proof creation, not bucket reads. The observer uses native CLI list/get and compares bytes, run, independently discovered VM/AD and freshness. These are trusted guest reports, not cryptographic guest attestation. FSDR owns Start/Stop Drill and temporary-resource cleanup. Terraform owns final teardown.

## Stage 1. Prepare the private lab

Slide 7, native preview. Validate fixture/scope and inherited policy, lock the child, save the original inventory, inspect exactly thirteen private managed creates and apply that saved plan. This reuses the qualified Terraform setup and scoped deletion boundaries. The code defines native CLI timeouts, an isolated Terraform backend and a native inventory reader; none replace FSDR. Expected: source RUNNING, private VNIC/bucket, paired groups and isolated state.

```bash
set -euo pipefail
umask 077
cd "$(git rev-parse --show-toplevel)"
: "${OCI_CLI_PROFILE:?Set approved API-key profile}"
: "${OCI_LAB_SERVICE_NAME:?Set regional All Services service name}"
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
fixture=${OCI_LAB_FIXTURE:?Set approved protected fixture}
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
demo=$(mktemp -d "$evidence_root/e72-demo.XXXXXXXX")
printf 'Protected demo evidence: %s\n' "$demo"
run_id=$(python3 -c 'from secrets import token_hex; print("e1-" + token_hex(12))')
(set -o noclobber; date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/live-started-at")
terraform() {
    command env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$demo/tf-data" \
        TF_IN_AUTOMATION=1 TF_INPUT=0 terraform "$@"
}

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
   enable_recovery:true, enable_volume_replication:true, enable_marker_publisher:true}' "$fixture" > "$demo/lab.tfvars.json"
terraform -chdir=infra/lab init -lockfile=readonly -backend-config="path=$demo/terraform.tfstate"
terraform -chdir=infra/lab plan -var-file="$demo/lab.tfvars.json" -out="$demo/create.tfplan"
terraform -chdir=infra/lab show "$demo/create.tfplan"
# Preserve approved settings and native functions without credentials or new cloud actions.
{
    declare -p fixture demo run_id region reporting child parent tenancy primary_ad standby_ad timeout evidence_root lock zone namespace guest_marker_path guest_marker_target guest_command_timeout guest_poll_interval resource_poll_interval terraform_lock_timeout OCI_CLI_PROFILE OCI_CLI_AUTH OCI_CLI_RC_FILE OCI_LAB_SERVICE_NAME OCI_LAB_CONNECTION_TIMEOUT OCI_LAB_READ_TIMEOUT
    declare -f oci terraform inventory
} > "$demo/session-before-apply.sh"
chmod 600 "$demo/session-before-apply.sh"

    terraform -chdir=infra/lab show -json "$demo/create.tfplan" > "$demo/create-plan.json"
    jq -e --arg child "$child" --arg run "$run_id" '
      [.resource_changes[] | select(.mode == "managed")] as $changes
      | ($changes | map(.address) | sort) == ([
          "oci_core_instance.primary", "oci_core_route_table.private",
          "oci_core_security_list.agent", "oci_core_service_gateway.lab",
          "oci_core_subnet.primary", "oci_core_subnet.standby", "oci_core_vcn.lab",
          "oci_core_volume_group.boot[0]", "oci_disaster_recovery_dr_plan.failover[0]",
          "oci_disaster_recovery_dr_protection_group.primary[0]",
          "oci_disaster_recovery_dr_protection_group.standby[0]", "oci_identity_policy.agent",
          "oci_objectstorage_bucket.logs[0]"
        ] | sort)
      and all($changes[]; .change.actions == ["create"]
        and .change.after.freeform_tags."oci-lab-e1-run" == $run
        and (.type == "oci_disaster_recovery_dr_plan" or .change.after.compartment_id == $child))
      and all($changes[] | select(.type == "oci_core_subnet"); .change.after.prohibit_public_ip_on_vnic == true)
      and all($changes[] | select(.type == "oci_core_instance"); (.change.after.create_vnic_details[0].assign_public_ip | tostring) == "false")
      and all($changes[] | select(.type == "oci_objectstorage_bucket"); .change.after.access_type == "NoPublicAccess")
    ' "$demo/create-plan.json"

jq -e --arg run "$run_id" '.planned_values.root_module.resources
  | any(.[]; .address=="oci_identity_policy.agent" and (.values.statements|length)==2
    and (.values.statements[1]|contains("{OBJECT_CREATE}") and contains("proofs/"+$run+"/*")))
' "$demo/create-plan.json"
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
oci --region "$region" os bucket get --name "$bucket" --namespace-name "$namespace" > "$demo/bucket-verification.json"
jq -e --arg child "$child" --arg bucket "$bucket" '.data | .name==$bucket and ."compartment-id"==$child and ."public-access-type"=="NoPublicAccess"' "$demo/bucket-verification.json"
for subnet in "$primary_subnet" "$standby_subnet"; do
    oci --region "$region" network subnet get --subnet-id "$subnet" |
        jq -e --arg child "$child" --arg vcn "$vcn" '.data
          | select(."compartment-id" == $child and ."vcn-id" == $vcn
                   and ."prohibit-public-ip-on-vnic" == true)
          | {name:."display-name", public_ip_prohibited:."prohibit-public-ip-on-vnic"}'
done
oci --region "$region" compute instance list-vnics --instance-id "$primary" --all > "$demo/source-vnics.json"
jq -e --arg subnet "$primary_subnet" '.data | select(length == 1) | .[0]
      | select(."is-primary" and ."subnet-id" == $subnet and ."public-ip" == null
               and ((."ipv6-addresses" // []) | length == 0)) | ."private-ip"' "$demo/source-vnics.json"

    oci --region "$region" disaster-recovery dr-protection-group get \
        --dr-protection-group-id "$primary_dr" > "$demo/initial-primary.json"
    jq -e --arg id "$primary_dr" --arg peer "$standby_dr" --arg child "$child" --arg run "$run_id" \
        --arg guest "$primary" --arg group "$source_group" '
      .data | .id == $id and ."peer-id" == $peer and ."compartment-id" == $child
      and .role == "PRIMARY" and ."freeform-tags"."oci-lab-e1-run" == $run
      and any(.members[]; ."member-type" == "COMPUTE_INSTANCE_MOVABLE" and ."member-id" == $guest)
      and any(.members[]; ."member-type" == "VOLUME_GROUP" and ."member-id" == $group)
    ' "$demo/initial-primary.json"

```

## Stage 2. Verify the source and wait for replication

Slide 7, native preview. The read-only observer below lists run-prefixed objects, downloads candidates and compares decoded bytes, identity and timestamps. It never writes a marker or performs a transition. The source search starts at the original pre-provisioning boundary and selects the earliest valid report. The observer retention adapter validates bytes, run/guest/AD, prefix and timestamps, then exclusively creates first-source-proof.json with the complete original evidence and boundary. It fsyncs that record and derives marker-written/marker-completed-at without overwriting conflicting values. Later reports and resumes reuse the retained proof; missing original proof with derived files or a changed boundary fails closed. This helper only retains evidence and performs no OCI operation. Keep fresh drill reports separate. Preserve the first source object creation time as a conservative post-fsync checkpoint. Poll only the replica state and last-sync timestamp until strictly newer; retain each deciding observation and UTC boundary. Expected: exact source proof and newer AVAILABLE replica.

```bash
marker="$run_id-e7-marker"
printf '%s' "$marker" > "$demo/marker-expected"
wait_for_bucket_proof() {
    local proof_vm=$1 proof_ad=$2 proof_after=$3 proof_output=$4
    local deadline=$((SECONDS+timeout))
    mkdir -p "$proof_output"
    while ((SECONDS < deadline)); do
        oci --region "$region" os object list --namespace-name "$namespace" --bucket-name "$bucket" \
          --prefix "proofs/$run_id/$proof_vm/" --fields name,size,timeCreated --all > "$proof_output/listing.json"
        jq -c --arg after "$proof_after" '(.data | if type=="array" then . else .objects end) // [] | sort_by(."time-created")[] | select(."time-created">$after)' "$proof_output/listing.json" > "$proof_output/candidates.jsonl"
        while IFS= read -r candidate; do
            printf '%s\n' "$candidate" > "$proof_output/candidate-object.json"
            proof_name=$(jq -er .name "$proof_output/candidate-object.json")
            oci --region "$region" os object get --namespace-name "$namespace" --bucket-name "$bucket" \
              --name "$proof_name" --file - > "$proof_output/candidate-body.json"
            if python3 - "$proof_output" "$run_id" "$proof_vm" "$proof_ad" "$proof_after" "$demo/marker-expected" <<'PY_PROOF'
import base64,json,sys
from datetime import datetime,timezone
from pathlib import Path
p=Path(sys.argv[1]);body=json.loads((p/'candidate-body.json').read_text());meta=json.loads((p/'candidate-object.json').read_text())
def dt(x):return datetime.fromisoformat(x.replace('Z','+00:00'))
assert (body['run_id'],body['instance_id'],body['availability_domain'])==tuple(sys.argv[2:5])
assert base64.b64decode(body['marker_base64'],validate=True)==Path(sys.argv[6]).read_bytes()
assert dt(meta['time-created'])>dt(sys.argv[5])
assert dt(sys.argv[5])<dt(body['observed_at'])<=dt(meta['time-created'])
(p/'accepted-body.json').write_text(json.dumps(body,indent=2)+'\n')
(p/'accepted-object.json').write_text(json.dumps(meta,indent=2)+'\n')
(p/'verified-at').write_text(datetime.now(timezone.utc).isoformat()+'\n')
print('Accepted fresh exact local marker from expected guest')
PY_PROOF
            then return 0; fi
        done < "$proof_output/candidates.jsonl"
        sleep "$guest_poll_interval"
    done
    printf 'No fresh exact proof before deadline; inspect protected receipts.\n' >&2
    return 1
}
if [[ ! -e "$demo/first-source-proof.json" ]]; then
    [[ ! -e "$demo/marker-completed-at" && ! -e "$demo/marker-written" ]]
    wait_for_bucket_proof "$primary" "$primary_ad" "$(cat "$demo/live-started-at")" "$demo/source-proof"
fi
python3 -B infra/lab/marker_checkpoint.py "$demo"
jq '.body | {instance_id,availability_domain,observed_at,marker_base64}' "$demo/first-source-proof.json"
jq '.object | {name,created:."time-created",size}' "$demo/first-source-proof.json"
cmp "$demo/marker-expected" "$demo/marker-written"
cat "$demo/marker-completed-at"

date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/replica-wait-started-at"
replica_deadline=$((SECONDS + timeout))
oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$replica" > "$demo/replica.json"
jq -e --arg id "$replica" --arg source "$source_group" --arg ad "$standby_ad" '.data | .id==$id and ."volume-group-id"==$source and ."availability-domain"==$ad' "$demo/replica.json"
while :; do
    jq -c --arg at "$(date -u +%FT%TZ)" '{at:$at,state:.data."lifecycle-state",last_sync:.data."time-last-synced"}' "$demo/replica.json" | tee -a "$demo/replica-polls.jsonl"
    if jq -er '.data | select(."lifecycle-state" == "AVAILABLE") | ."time-last-synced" | select(type == "string")' "$demo/replica.json" > "$demo/last-sync" &&
      python3 -c 'from datetime import datetime; import sys
marker, replica = (datetime.fromisoformat(x.replace("Z", "+00:00")) for x in sys.argv[1:])
if replica <= marker:
    raise SystemExit(1)
print(replica.isoformat())' "$(cat "$demo/marker-completed-at")" "$(cat "$demo/last-sync")"; then
        break
    fi
    [[ $SECONDS -lt $replica_deadline ]]
    sleep "$resource_poll_interval"
    oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$replica" > "$demo/replica.json"
done
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/replica-ready-at"
```

## Stage 3. Start Drill once and verify both guests

Slide 7, native preview. The bounded functions inspect plan ownership, peer roles and execution state. Create/precheck a normal protection plan, then create/precheck Start Drill and submit it once. Discover the sole new standby VM against the baseline. Reuse the stage 2 observer to compare fresh local reports from both guests, then require another primary report after the drill comparison. Expected: isolated private drill guest, unchanged roles and exact reports during the drill.

```bash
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
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$standby_dr" --type SWITCHOVER --display-name "$run_id-planned-outward" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/outward-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/outward-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$standby_dr" --all > "$demo/outward-plans.json"
outward_plan=$(jq -er --arg name "$run_id-planned-outward" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="SWITCHOVER" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/outward-plans.json")
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$outward_plan" > "$demo/outward-plan.json"
wait_for_pair "$primary_dr" "$standby_dr" active "$demo/initial-primary.json" "$demo/initial-standby.json"
wait_for_active_plan "$outward_plan" "$standby_dr" SWITCHOVER "$demo/outward-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-initial-outward-precheck" > "$demo/initial-outward-precheck-submit.json"
initial_outward_precheck=$(jq -er .data.id "$demo/initial-outward-precheck-submit.json")
wait_for_transition "$initial_outward_precheck" "$outward_plan" "$standby_dr" "$demo/initial-outward-precheck.json"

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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-started-at"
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
# Fresh independent local reports establish availability at these checkpoints.
# This reuses the read-only polling function explained in stage 6, for each live guest.
native_start=$(jq -er '.data."time-started"' "$demo/start-drill-execution.json")
for drill_target in "$primary" "$drill_vm"; do
    target_ad=$primary_ad
    [[ "$drill_target" == "$primary" ]] || target_ad=$standby_ad
    wait_for_bucket_proof "$drill_target" "$target_ad" "$native_start" "$demo/during-drill-$drill_target-proof"
    jq '{instance_id,availability_domain,observed_at,marker_base64}' "$demo/during-drill-$drill_target-proof/accepted-body.json"
    jq '{name,created:."time-created",size}' "$demo/during-drill-$drill_target-proof/accepted-object.json"
done
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-guests-verified-at"
# Also prove the primary publishes after the drill guest's exact comparison.
wait_for_bucket_proof "$primary" "$primary_ad" "$(cat "$demo/during-drill-$drill_vm-proof/verified-at")" "$demo/primary-concurrent-proof"
inventory drill-running
```

## Stage 4. Stop Drill once and restore protection

Slide 7, native preview. Create/precheck Stop Drill after the drill is active and submit once. Let FSDR remove the temporary stack. Compare non-history native identities against the pre-drill baseline; require original ACTIVE roles, terminated drill guest, AVAILABLE replica and a successful normal protection precheck. Expected: exact temporary baseline and restored protection, with separate timestamps.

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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-stop-started-at"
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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-resources-removed-at"
cp "$demo/post-drill-$index.json" "$demo/post-drill-final.json"
cp "$demo/post-drill-$index-full.json" "$demo/post-drill-final-full.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-postdrill-protection-precheck" > "$demo/postdrill-precheck-submit.json"
postdrill_precheck=$(jq -er .data.id "$demo/postdrill-precheck-submit.json")
wait_for_transition "$postdrill_precheck" "$outward_plan" "$standby_dr" "$demo/postdrill-precheck.json"
oci --region "$region" bv volume-group-replica get --volume-group-replica-id "$replica" > "$demo/postdrill-replica.json"
jq -e '.data."lifecycle-state"=="AVAILABLE"' "$demo/postdrill-replica.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-verified-at"
```

## Stage 5. Archive and inspect exact deletion scope

Slide 7, native preview. Download native execution logs and proof objects to separate protected archives and byte-check them. Build a deletion ledger from this run only and inspect its identity/ownership assertions before deletion. Expected: complete archives and only admitted IDs; no credential/native response content goes into shared artifacts.

```bash
# Quiesce the remaining publisher before a stable final object inventory.
oci --region "$region" compute instance action --instance-id "$primary" --action STOP \
  --wait-for-state STOPPED --max-wait-seconds "$timeout" > "$demo/publisher-stopped.json"
jq -e '.data."lifecycle-state"=="STOPPED"' "$demo/publisher-stopped.json"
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
oci --region "$region" os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all > "$demo/fsdr-archive/all-objects.json"
jq '.data |= (if type=="array" then map(select(.name|startswith("proofs/")|not)) else .objects |= map(select(.name|startswith("proofs/")|not)) end)' "$demo/fsdr-archive/all-objects.json" > "$demo/fsdr-archive/log-objects.json"
jq -e '.data | (if type=="array" then . else .objects end) | type=="array"' "$demo/fsdr-archive/log-objects.json"
object_count=$(jq '.data | (if type=="array" then . else .objects end) | length' "$demo/fsdr-archive/log-objects.json")
for ((i=0;i<object_count;i++)); do
    object=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].name' "$demo/fsdr-archive/log-objects.json")
    expected_size=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].size' "$demo/fsdr-archive/log-objects.json")
    oci --region "$region" os object get --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --file "$demo/fsdr-archive/log-$i" > "$demo/fsdr-archive/log-$i-receipt.json"
    [[ $(wc -c < "$demo/fsdr-archive/log-$i" | tr -d ' ') == "$expected_size" ]]
done
mkdir "$demo/proof-archive"
jq '.data |= (if type=="array" then map(select(.name|startswith("proofs/"))) else .objects |= map(select(.name|startswith("proofs/"))) end)' "$demo/fsdr-archive/all-objects.json" > "$demo/proof-archive/objects.json"
proof_count=$(jq '.data | (if type=="array" then . else .objects end) | length' "$demo/proof-archive/objects.json")
for ((i=0;i<proof_count;i++)); do
    object=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].name' "$demo/proof-archive/objects.json")
    expected_size=$(jq -er --argjson i "$i" '.data | (if type=="array" then . else .objects end) | .[$i].size' "$demo/proof-archive/objects.json")
    oci --region "$region" os object get --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --file "$demo/proof-archive/proof-$i" > "$demo/proof-archive/proof-$i-receipt.json"
    [[ $(wc -c < "$demo/proof-archive/proof-$i" | tr -d ' ') == "$expected_size" ]]
done
printf '%s\n' 'Native logs and proof objects archived separately with verified byte counts.'


# Build the ledger from this scenario’s verified native membership only.
for record in "$demo/initial-primary.json"; do
    jq -e --arg a "$primary_dr" --arg b "$standby_dr" --arg child "$child" --arg run "$run_id" '
      .data | (.id==$a or .id==$b) and ."compartment-id"==$child
      and ."freeform-tags"."oci-lab-e1-run"==$run' "$record"
done
jq -s '[.[].data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | unique' "$demo/initial-primary.json" > "$demo/known-guests.json"
jq -s '[.[].data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | unique' "$demo/initial-primary.json" > "$demo/known-volume-groups.json"
jq -s '([.[0].boot_volume_id] + [.[1:][] | .data."volume-ids"[]]) | unique' "$demo/lab.json"  > "$demo/known-boots.json"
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

## Stage 6. Remove admitted resources and verify teardown

Slide 7, native preview. Disable only owned replication, reconcile native FSDR history/groups and delete only admitted resources, then inspect/apply the exact Terraform destroy plan. Quiesce the publisher before deleting bucket objects. Compare the final inventory to the original baseline and require empty Terraform state, unchanged inherited policy and released lock. Expected: cleanup-completed-at and exact equality, not merely a successful destroy command.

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
# Delete only remaining objects whose exact bytes were already archived.
# FSDR may have removed some archived logs during disassociation.
oci --region "$region" os object list --bucket-name "$bucket" --namespace-name "$namespace" --fields name,size --all > "$demo/remaining-all-objects.json"
[[ -s "$demo/remaining-all-objects.json" ]] || printf '{"data":[]}\n' > "$demo/remaining-all-objects.json"
jq -e --slurpfile archived "$demo/fsdr-archive/all-objects.json" '
  def objects: .data | if type=="array" then . else .objects end;
  ($archived[0] | objects) as $saved |
  all(objects[]; . as $current | any($saved[]; .name==$current.name and .size==$current.size))
' "$demo/remaining-all-objects.json"
while IFS= read -r object; do
    oci --region "$region" os object delete --bucket-name "$bucket" --namespace-name "$namespace" --name "$object" --force
done < <(jq -r '.data | (if type=="array" then . else .objects end) | .[].name' "$demo/remaining-all-objects.json")


# Refresh only through the saved native destroy plan; never converge old placement.
terraform -chdir=infra/lab show -json "$demo/terraform.tfstate" > "$demo/pre-destroy-state.json"
jq '[.values.root_module.resources[]? | select(.mode=="managed") | {key:.address,value:.values.id}] | from_entries' "$demo/pre-destroy-state.json" > "$demo/pre-destroy-state-ids.json"
terraform -chdir=infra/lab plan -destroy -var-file="$demo/lab.tfvars.json" -out="$demo/destroy.tfplan"
terraform -chdir=infra/lab show -json "$demo/destroy.tfplan" > "$demo/destroy-plan.json"
terraform -chdir=infra/lab show "$demo/destroy.tfplan"
jq -e --arg child "$child" --arg run "$run_id" --slurpfile state "$demo/pre-destroy-state-ids.json" 'all(.resource_changes[] | select(.mode=="managed"); .address as $address | .change.actions==["no-op"] or (.change.actions==["delete"] and .change.before.id==$state[0][$address] and .change.before.freeform_tags."oci-lab-e1-run"==$run and (.change.before.compartment_id==$child or .type=="oci_disaster_recovery_dr_plan")))' "$demo/destroy-plan.json"
printf '%s\n' 'Inspect the exact destroy plan before application.'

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

## Inspect results and recover

The protected `$demo` directory retains raw receipts, Terraform state/plans, exact marker proofs, native/proof archives and cleanup inventory. Open it with `code "$demo"`. Native start/end and duration fields own operation timings. `replica-wait-started-at`, `replica-polls.jsonl` and `replica-ready-at` own readiness wait. Report guest proof creation separately from local verification and report teardown separately. Never infer continuous uptime from checkpoints.

On an API timeout, read the saved native execution ID/state before deciding whether any submission is needed. If a local comparison fails, retain the original reports and inspect bytes/identity/freshness; do not relax it. If the session stops, keep the same scope, backend and lock and resume only the unfinished operations after read-only reconciliation. The protected rehearsal checkpoint records those settings. Do not remove the lock or create a fresh lab to bypass failed cleanup. Access failures require the lab owner to repair the exact denied permission. Missing fresh data remains an unfulfilled criterion.

## Conclusions and demonstration

The E.7.2 local correction demonstration retains the first 07:20 proof after a later 07:22 observation and a fresh-process resume. A replica sync at 07:21 is newer than the retained proof. A run-boundary reset is rejected. This settles the deterministic selection defect, with exact guest checks kept separate. It does not measure cloud time savings. The original E.7.1 native run remains historical; its accepted guest data, restored protection and teardown are not invalidated by this observer correction. [Results](sprint_E.7.2_tests.md) owns current verification and [handover](sprint_E.7.2_handover.md) owns what was shown. Deck slides 3–4 explain the correction, 5–7 present its direct demonstration and future native usage, and 8–10 cover evidence, conclusions and Q&A.
