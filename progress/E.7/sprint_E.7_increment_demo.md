# E.7 walkthrough — Recovery drill and Stop Drill

## Goal and qualification status

Start an isolated native recovery drill while the original primary remains serving, independently verify exact marker bytes on both private guests, then Stop Drill and verify removal of temporary resources and restored normal readiness.
Both scenarios finish with native log archival, scoped deletion and exact restoration of the original empty lab baseline.

**Prepared instructions; isolated E.7 live qualification is pending.**
The native operations are adapted from the retained E.4 journey and common E.5 setup.
The subset, reordered dependencies and cleanup ledger here have only the local checks
recorded in [instruction review](tests/walkthrough_instruction_review.json).
No new cloud run, independent-human result or handover acceptance is claimed.
This explicitly requested pre-sprint document does not start the sprint.

Use these actual Bash commands for the normal walkthrough and Product Owner demo.
No E.x.1 runbook, control-token prompt or operator runner is required. All native
command bodies, prerequisite variables and read/poll functions appear below.
[PLAN](../../PLAN.md) owns sprint scope/status; [BACKLOG](../../BACKLOG.md) owns
PBI-037; [operating reference](user_manual.md) describes use and limits.
A matching demo deck and actual handover evidence must be prepared/checked when
E.7 is executed; none is claimed by this draft.

## Before you start

Use one reserved, approved disposable child compartment, one OCI region and two
distinct availability domains. The child must be empty of lab resources. The
current commands also require the covering inherited Security Zone to be ACTIVE;
they inspect and preserve it, and do not change its policy. Have the lab owner
confirm the approved cost estimate, permissions and original clean baseline.

Do not start if an earlier worker, lab or cleanup is still active. If you already
have a numbered operator worker in another Terminal, have its coordinator
reconcile its process, scope and state first. Do not start a parallel attempt or
paste these Bash commands into a worker prompt. An existing child lock is a reason
to reconcile the retained run, not to delete the lock and start over.

Have the lab owner supply these four values locally:

- The absolute path to the existing `oci_lab` checkout on this computer.
- The approved API-key profile name configured in this account’s
  `$HOME/.oci/config`, with a usable private key and the required OCI permissions.
- The exact regional **All Services** service name for the approved region.
- The absolute path to the approved fixture JSON outside the checkout. It
  supplies tenancy/parent/child IDs, region/reporting region, both AD names,
  image, shape/resources, private CIDRs and the private evidence directory.
  It also needs `e4_estimate_confirmed: true`, positive `estimated_run_cost`,
  `cost_currency` EUR or USD, and an integer `guest_timeout` of 1–14400 seconds.
  Those values record the owner’s approval; do not invent them to bypass a check.

The fixture and existing evidence directory must be owned by this local account,
private to it and outside the checkout. The
[fixture preparation reference](../E.1/user_manual.md#prepare-the-fixture) is for
the lab owner. Keep credentials, raw OCI responses, plans, Terraform state and
logs private. Use the existing approved fixture instead of creating a new one.

Use Bash, Git, Python 3.10+, jq, OCI CLI 3.63.0, Terraform 1.16.1 and the locked
OCI provider 9.15.0. Have the owner resolve missing tools/access before starting.
No isolated-scenario duration has been qualified yet. Reserve time for native
replication/guest/service waits and complete cleanup; historical E.4/E.5 times
are not a prediction or acceptance result for this sequence.

## Prepare your Terminal and inputs

On macOS open Terminal (Command–Space, type `Terminal`, press Return) and create
a dedicated window. Enter `bash` at its shell prompt:

```bash
bash
```

Paste this block. At each prompt type the supplied value without surrounding
quote characters, then press Return. It changes directories and sets local
configuration; it sends no OCI request. If changing directory fails, stop and
correct the checkout path before continuing.

```bash
read -r -p 'Absolute path to the existing oci_lab checkout: ' checkout
cd "$checkout" && cd "$(git rev-parse --show-toplevel)"
read -r -p 'Approved OCI API-key profile name: ' OCI_CLI_PROFILE
read -r -p 'Exact regional All Services service name: ' OCI_LAB_SERVICE_NAME
read -r -p 'Absolute path to the approved fixture JSON: ' OCI_LAB_FIXTURE
export OCI_CLI_PROFILE OCI_LAB_SERVICE_NAME OCI_LAB_FIXTURE
```

Check the local tools and protected inputs next. This block only prints versions
and checks files/permissions. Expected result: the versions match the toolchain,
the files exist, and Python prints `Protected inputs passed local checks`.
Stop if any check fails; the lab owner must correct setup before stage 1.

```bash
pwd
git rev-parse --show-toplevel
bash --version
python3 --version
jq --version
oci --version
terraform version
test -r infra/lab/.terraform.lock.hcl
test -r "$OCI_LAB_FIXTURE"
python3 - "$OCI_LAB_FIXTURE" <<'PY_PRIVACY'
import json, os
from pathlib import Path
import sys
entered = Path(sys.argv[1])
if not entered.is_absolute():
    raise SystemExit("The approved fixture path must be absolute")
fixture = entered.resolve(strict=True)
evidence = Path(json.loads(fixture.read_text())["evidence_directory"]).resolve(strict=True)
root = Path.cwd()
if not evidence.is_dir():
    raise SystemExit("The approved evidence directory must already exist")
for path in (fixture, evidence):
    info = path.stat()
    if root in (path, *path.parents) or info.st_uid != os.getuid() or info.st_mode & 0o077:
        raise SystemExit("Use owner-only fixture/evidence paths outside the checkout")
print("Protected inputs passed local checks")
PY_PRIVACY
```

## Follow the 16 stages in this session

Run stages 1–16 in order. Paste each entire Bash block once, then wait for the
shell prompt and inspect its stated result before advancing. Keep the same Bash
session: its variables hold this run’s IDs and protected evidence path. A quiet
poll, native request ID or successful service execution alone is not data or
protection verification. Successful `cmp` prints nothing; `jq -e` assertions
normally print `true`. Stop on any failure and use the guidance at the end.

Review the saved create plan at stage 4, the native deletion ledger at stage
13 and saved destroy plan at stage 15. This is a fresh standalone
scenario: no crash Failover or earlier E.4/E.5 lab needs to be run first.
The retained `oci-lab-e1-run` tag key is the common lab ownership schema, not a
reference to another run. A new random run_id identifies this attempt.

## Stage 1. Configure the protected session

Validate the approved fixture, take the exclusive child lock and create isolated evidence/state. This creates local files and a lock, not cloud resources.

Expected result: A new protected evidence path is printed and the exclusive child lock exists. Keep this Bash session open.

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
demo=$(mktemp -d "$evidence_root/e7-demo.XXXXXXXX")
printf 'Protected demo evidence: %s\n' "$demo"
run_id=$(python3 -c 'from secrets import token_hex; print("e1-" + token_hex(12))')
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/live-started-at"
terraform() {
    command env -i HOME="$HOME" PATH="$PATH" TF_DATA_DIR="$demo/tf-data" \
        TF_IN_AUTOMATION=1 TF_INPUT=0 terraform "$@"
}
```

## Stage 2. Verify approved OCI scope and inherited policy

Read the exact approved hierarchy, two distinct ADs and covering inherited Security Zone. These calls inspect existing policy without changing it.

Expected result: Parent/child and AD assertions pass, no active subcompartments exist, and the covering zone is ACTIVE.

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

## Stage 3. Record the original inventory

Record all initial native identities and reject unrelated resources or truncated Search results. This baseline controls final cleanup.

Expected result: before.json is the original empty lab inventory; native pagination/scope checks pass.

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

## Stage 4. Save and inspect the private create plan

Discover the configured regional service, initialize the locked provider and save the exact Terraform plan. Inspect its printed scope before applying it.

Expected result: Exactly thirteen expected managed creates, no updates/deletes, approved ownership, private subnets/VNIC and private log bucket. The saved-plan guard returns true.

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
```

## Stage 5. Apply the reviewed private topology

Apply only the saved plan. Read the resulting source VM, private subnets, boot group and paired FSDR membership.

Expected result: Provisioning completes, private VNIC checks pass and initial-primary.json proves the owned original VM/group membership.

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

## Stage 6. Write and flush the source marker

Submit a unique test marker through Compute Run Command. The command targets this run’s source VM, flushes data and returns the bytes.

Expected result: marker-command.json identifies the exact submitted command. Submission is not yet a successful write.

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

## Stage 7. Verify the source marker

Poll the exact guest command, require success/zero exit and compare all expected bytes. Do not advance on mere ACCEPTED status.

Expected result: marker-written equals marker-expected and marker-completed-at records the successful comparison.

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

## Stage 8. Require a newer standby replica

Keep the source running while polling the exact standby replica identity and native sync time.

Expected result: The expected replica is AVAILABLE and time-last-synced is strictly newer than marker-completed-at.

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

## Stage 9. Prepare and precheck the outward Switchover plan

Define the bounded native read/poll functions below, create a fresh normal Switchover plan on the original standby and precheck its exact execution. These functions observe native identities/state; they are not an execution wrapper.

Expected result: The owned mutual pair is ACTIVE in original roles; outward-plan.json is the exact ACTIVE SWITCHOVER plan; initial-outward-precheck.json is SUCCEEDED.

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
```

## Stage 10. Start and verify the isolated drill

Create Start Drill, retain the pre-drill inventory, precheck and execute it. Discover the sole new private standby guest and independently read the exact marker from both it and the original primary.

Expected result: Roles remain PRIMARY/STANDBY with native drill state; both guest responses match marker-expected while the drill is running.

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
# Independent responses during the drill establish that the real primary still serves.
for drill_target in "$primary" "$drill_vm"; do
    content=$(jq -nc --arg script "cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
    oci --region "$region" instance-agent command create --compartment-id "$child" --display-name "$run_id-during-drill" --timeout-in-seconds "$guest_command_timeout" --target "$(jq -nc --arg vm "$drill_target" '{instanceId:$vm}')" --content "$content" > "$demo/during-drill-$drill_target-command.json"
    drill_read=$(jq -er .data.id "$demo/during-drill-$drill_target-command.json")
    wait_for_guest "$drill_read" "$drill_target" "$demo/during-drill-$drill_target-execution.json"
    jq -ej '.data.content | select(."exit-code"==0 and ."output-type"=="TEXT") | .text' "$demo/during-drill-$drill_target-execution.json" > "$demo/during-drill-$drill_target-marker"
    cmp "$demo/marker-expected" "$demo/during-drill-$drill_target-marker"
done
inventory drill-running
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-guests-verified-at"
```

## Stage 11. Stop Drill and verify temporary resource removal

Create Stop Drill only after Start Drill is running, precheck and execute it, require original ACTIVE roles and the drill guest TERMINATED. Compare all non-history identities with the pre-drill baseline and run the normal protection precheck.

Expected result: post-drill-final.json equals drill-baseline.json (only persistent DR plan/execution history excluded); normal Switchover precheck succeeds and drill-verified-at exists.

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
cp "$demo/post-drill-$index.json" "$demo/post-drill-final.json"
cp "$demo/post-drill-$index-full.json" "$demo/post-drill-final-full.json"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-postdrill-protection-precheck" > "$demo/postdrill-precheck-submit.json"
postdrill_precheck=$(jq -er .data.id "$demo/postdrill-precheck-submit.json")
wait_for_transition "$postdrill_precheck" "$outward_plan" "$standby_dr" "$demo/postdrill-precheck.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/drill-verified-at"
```

## Stage 12. Archive native records and byte-check all logs

Retain owned group and terminal execution snapshots, then download every native log object and compare its byte count before disassociation.

Expected result: fsdr-archive contains the native records and every listed log object with its verified size.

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

## Stage 13. Build and inspect the exact deletion ledger

Use only this scenario’s verified native memberships and boot-volume lineage. Reject any live guest/group/boot outside those known identities, child/AD scope or starting-baseline exclusion. Inspect the printed counts before deletion.

Expected result: Every live deletion candidate is admitted by the ledger; no unknown or baseline resource is included.

```bash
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

## Stage 14. Remove only admitted native resources

Disassociate the owned pair, require native work-request success, then terminate/delete only ledger identities and log objects already archived.

Expected result: disassociate-wr.json is SUCCEEDED; native deletions and archive-limited object removals finish without a failed assertion.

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

## Stage 15. Save and inspect the exact destroy plan

Create a saved Terraform destroy plan using the retained state. Inspect it and require only no-ops or exact tracked, owned deletions. Do not apply a fresh normal plan to obsolete VM placement.

Expected result: The saved destroy-plan.json has no creates, updates or replacements; ownership/state guard passes.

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

## Stage 16. Apply teardown and verify the original baseline

Apply the exact reviewed destroy plan. Poll full native inventory until it matches the original, require empty Terraform state, compare inherited-zone identity/state and release the child lock.

Expected result: Exact baseline restored, Terraform state empty, inherited zone unchanged and lock released.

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

## If anything fails or the Terminal disconnects

Stop before dependent work. Retain the same fixture, evidence path, baseline,
Terraform state, saved plans, run tag and lock. Note the stage, last command and
whether the original process is still active. The lab owner/coordinator must
inspect the exact native execution/work-request ID and current inventory before
repeating any mutation. A timeout does not prove the request was rejected.
Do not rerun an entire stage, submit a duplicate transition or start another lab
to clear an ordinary wait. Do not delete the lock while resources remain.

Stage 4 saves the initial settings/functions in session-before-apply.sh for an
ambiguous initial apply. Direct execution does not produce an operator worker’s
per-step checkpoints. If the Bash session is lost, restore only verified retained
context with the coordinator; do not guess IDs or assume later checkpoint files
exist. The source-agent fault seen in earlier work is not automatically repaired
here: keep the original guest command and have the coordinator reconcile it
before any reset. One service’s success does not waive failed data/protection checks.

## Record the demo result

After the final stage’s exact-baseline message, retain the private evidence and
record actual native outcomes, guest byte comparisons, roles/protection, timing,
operator questions, assistance and any repair. Record the full final inventory,
empty managed state, unchanged inherited zone and lock release as cleanup proof.
Keep earlier failures visible even if recovery later succeeds. The existing
read-only evidence checker may support a test record, but this walkthrough does
not require an integration harness to perform or inspect any material operation.
Local instruction checks do not qualify cloud behavior or human followability.

Timing checkpoints are UTC files in this run’s private evidence. Keep operator
reading/pause time distinct from service execution duration. Record the operation
submission-to-guest interval separately from submission-to-restored-protection;
the native execution responses also retain their service start/end timestamps.
Do not substitute a historical duration for a missing clock in this attempt.
