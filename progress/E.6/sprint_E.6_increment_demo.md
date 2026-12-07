# E.6 walkthrough — Planned switchover and return

## Goal and qualification status

Move the running private workload to the standby availability domain with native Switchover, verify its exact data and private placement, write a distinct newer marker there, return it to the original AD and verify original roles and protection.
Both scenarios finish with native log archival, scoped deletion and exact restoration of the original empty lab baseline.

**Fresh E.6 qualification passed.** The original main worker completed all 17
native stages with exit 0. Both planned moves returned exact guest bytes,
normal protection passed and exact teardown restored the empty baseline.
[Tests](sprint_E.6_tests.md) owns results and
[assessment](sprint_E.6_validation_assessment.md) owns conclusions and limits.
Initial source-agent recovery and a read-only timeout remain recorded in
[bugs](sprint_E.6_bugs.md); independent human followability is untested.

Use these actual Bash commands for the normal walkthrough and Product Owner demo.
No E.x.1 runbook, control-token prompt or operator runner is required. All native
command bodies, prerequisite variables and read/poll functions appear below.
[PLAN](../../PLAN.md) owns sprint scope/status; [BACKLOG](../../BACKLOG.md) owns
PBI-035; [operating reference](user_manual.md) describes use and limits.
The [matching twenty-slide presentation](sprint_E.6_increment_demo.pptx) and
[handover](sprint_E.6_handover.md) support this same native journey. Slides 1–4
set scope and architecture, 5–15 show the native journey, 16–19 explain evidence
and conclusions, and 20 closes the discussion.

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
The qualified native journey took 1 h 15 min 37 s, including source-agent
recovery, freshness waits and cleanup. This is one observation, not a future
duration guarantee. Reserve time for all native waits and complete teardown.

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

## Optional unattended execution

### What the sequencer executes

The thin Bash sequencer reads the 17 native Bash blocks below, verifies their
order and syntax, checks the owner-only fixture/evidence permissions and runs
the blocks in one shell without prompts. Terraform and OCI still own every
material operation shown below. It writes private stage logs and scalar/function
checkpoints outside Git, stops at the original failure and never retries a
mutating stage automatically. Reconcile accepted request IDs and current native
state in the same lab before resuming missing work. This is the unattended
qualification path; manual reproduction uses the stages below.

With the approved exported runtime inputs already set, check syntax first:

```bash
bash infra/lab/unattended-planned.sh --check
```

Expected result: all 17 native stages pass Bash syntax validation; no cloud
operation occurs. To execute the same sequence in a fresh approved lab:

```bash
bash infra/lab/unattended-planned.sh --execute
```

Expected result: each stage passes, both exact data comparisons succeed and
the final message confirms native journey and exact teardown. A failed stage
is retained as a failure and requires the reconciliation described below.
Read the native stage bodies before invoking the sequencer; successful exit
does not establish independent human followability.

## Follow the 17 stages in this session

Run stages 1–17 in order. Paste each entire Bash block once, then wait for the
shell prompt and inspect its stated result before advancing. Keep the same Bash
session: its variables hold this run’s IDs and protected evidence path. A quiet
poll, native request ID or successful service execution alone is not data or
protection verification. Successful `cmp` prints nothing; `jq -e` assertions
normally print `true`. Stop on any failure and use the guidance at the end.

Review the saved create plan at stage 4, the native deletion ledger at stage
14 and saved destroy plan at stage 16. This is a fresh standalone
scenario: no crash Failover or earlier E.4/E.5 lab needs to be run first.
The retained `oci-lab-e1-run` tag key is the common lab ownership schema, not a
reference to another run. A new random run_id identifies this attempt.

## Stage 1. Configure the protected session

Validate the approved fixture, take the exclusive child lock and create isolated evidence/state. This creates local files and a lock, not cloud resources.

Expected result: A new protected evidence path is printed and the exclusive child lock exists. Keep this Bash session open.

Presentation: slide 6. Trace: PBI-035, UC-01, FR-01/02 and NFR-01.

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
demo=$(mktemp -d "$evidence_root/e6-demo.XXXXXXXX")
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

Presentation: slide 6. Trace: PBI-035, UC-01, FR-01/02 and NFR-01.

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

Presentation: slide 6. Trace: PBI-035, UC-01, FR-01/02 and NFR-01.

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

Presentation: slide 7. Trace: PBI-035, UC-01, FR-01/02 and NFR-01.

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

Presentation: slide 7. Trace: PBI-035, UC-01, FR-01/02 and NFR-01.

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

Presentation: slide 8. Trace: PBI-035, UC-04, FR-02/05/06.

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

Presentation: slide 8. Trace: PBI-035, UC-04, FR-02/05/06.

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

### Recovery branch for an INVALID source Run Command plugin

If the original source request remains ACCEPTED, query its native plugin status.
The observed E.6 fault reports INVALID with a refused local Oracle Cloud Agent
plugin socket. Before any transition, the coordinator may use one native
SOFTRESET of the same owned source after verifying this exact fault, current
ownership/AD/RUNNING state, the original ACCEPTED command and absence of the
outward submission. Preserve the command, state, baseline, lock and original
failure evidence. This branch is conditional and is not an extra unattended
main stage. The sequencer keeps polling the original command during recovery.
After reboot, successful guest bytes and newer replication remain mandatory.
No unknown plugin failure is automatically repaired by these instructions.
[Oracle agent troubleshooting](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins-troubleshooting.htm)
explains the agent diagnostic context; this run’s observed outcome belongs to
[bugs](sprint_E.6_bugs.md).

```bash
oci --region "$region" instance-agent plugin get --compartment-id "$child" \
  --instanceagent-id "$primary" --plugin-name 'Compute Instance Run Command' \
  > "$demo/source-agent-plugin.json"
jq -e '.data.status=="INVALID"' "$demo/source-agent-plugin.json"
oci --region "$region" compute instance get --instance-id "$primary" \
  > "$demo/source-before-agent-reboot.json"
jq -e --arg id "$primary" --arg child "$child" --arg run "$run_id" --arg ad "$primary_ad" \
  '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run
    and ."availability-domain"==$ad and ."lifecycle-state"=="RUNNING"' \
  "$demo/source-before-agent-reboot.json"
oci --region "$region" instance-agent command-execution get --command-id "$write_id" \
  --instance-id "$primary" > "$demo/source-command-before-agent-reboot.json"
jq -e --arg id "$write_id" --arg vm "$primary" '.data | ."instance-agent-command-id"==$id
  and ."instance-id"==$vm and ."lifecycle-state"=="ACCEPTED"' \
  "$demo/source-command-before-agent-reboot.json"
[[ ! -e "$demo/marker-completed-at" && ! -e "$demo/outward-submit.json" ]]
date -u +%FT%TZ > "$demo/source-agent-reboot-started-at"
oci --region "$region" compute instance action --instance-id "$primary" --action SOFTRESET \
  --wait-for-state RUNNING --max-wait-seconds "$timeout" > "$demo/source-agent-reboot.json"
date -u +%FT%TZ > "$demo/source-agent-reboot-completed-at"
```

### If the same plugin fault persists after the reboot

Oracle’s [native plugin management](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/manage-plugins.htm)
supports changing one plugin’s desired state through UpdateInstance. Changes can
take up to ten minutes. The E.6 coordinator’s conditional recovery below uses
the same source and original accepted command after the post-reboot INVALID
connection-refused observation. It preserves all original agent settings,
disables only Run Command, waits for native STOPPED or exact success of the original
command, then restores the entire
original agent configuration with ETag concurrency checks. Keep the protected
responses and compare restored configuration exactly. Do not retry an ambiguous
update; reconcile it first. Exact guest bytes, replica freshness and both moves
remain required. This is native plugin recovery, with no new guest-access path.

```bash
oci --region "$region" instance-agent plugin get --compartment-id "$child" --instanceagent-id "$primary" --plugin-name 'Compute Instance Run Command' > "$demo/plugin-before-cycle.json"
jq -e '.data.status=="INVALID" and (.data.message | contains("connect: connection refused"))' "$demo/plugin-before-cycle.json"
oci --region "$region" compute instance get --instance-id "$primary" > "$demo/instance-before-plugin-cycle.json"
jq -e --arg id "$primary" --arg child "$child" --arg run "$run_id" --arg ad "$primary_ad" '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run and ."availability-domain"==$ad and ."lifecycle-state"=="RUNNING"' "$demo/instance-before-plugin-cycle.json"
oci --region "$region" instance-agent command-execution get --command-id "$write_id" --instance-id "$primary" > "$demo/command-before-plugin-cycle.json"
jq -e --arg id "$write_id" --arg vm "$primary" '.data | ."instance-agent-command-id"==$id and ."instance-id"==$vm and ."lifecycle-state"=="ACCEPTED"' "$demo/command-before-plugin-cycle.json"
[[ ! -e "$demo/marker-completed-at" && ! -e "$demo/outward-submit.json" ]]
jq '.data."agent-config" | {areAllPluginsDisabled:."are-all-plugins-disabled", isManagementDisabled:."is-management-disabled", isMonitoringDisabled:."is-monitoring-disabled", pluginsConfig:[."plugins-config"[] | {name,desiredState:."desired-state"}]}' "$demo/instance-before-plugin-cycle.json" > "$demo/agent-config-original.json"
jq -e '.areAllPluginsDisabled==false and ([.pluginsConfig[] | select(.name=="Compute Instance Run Command" and .desiredState=="ENABLED")]|length==1)' "$demo/agent-config-original.json"
jq '.pluginsConfig |= map(if .name=="Compute Instance Run Command" then .desiredState="DISABLED" else . end)' "$demo/agent-config-original.json" > "$demo/agent-config-disabled.json"
date -u +%FT%TZ > "$demo/plugin-disable-started-at"
oci --region "$region" compute instance update --instance-id "$primary" --if-match "$(jq -er .etag "$demo/instance-before-plugin-cycle.json")" --agent-config "file://$demo/agent-config-disabled.json" --force > "$demo/plugin-disable-response.json"
jq -e '.data."agent-config"."plugins-config" | any(.[]; .name=="Compute Instance Run Command" and ."desired-state"=="DISABLED")' "$demo/plugin-disable-response.json"
deadline=$((SECONDS+timeout))
while :; do
    oci --region "$region" instance-agent plugin get --compartment-id "$child" --instanceagent-id "$primary" --plugin-name 'Compute Instance Run Command' > "$demo/plugin-disabled-observation.json"
    if jq -e '.data.status=="STOPPED"' "$demo/plugin-disabled-observation.json" >/dev/null; then break; fi
    # The original command may finish while native desired state is propagating.
    oci --region "$region" instance-agent command-execution get --command-id "$write_id" --instance-id "$primary" > "$demo/command-during-plugin-cycle.json"
    if jq -e --arg id "$write_id" --arg vm "$primary" --rawfile marker "$demo/marker-expected" '.data | ."instance-agent-command-id"==$id and ."instance-id"==$vm and ."lifecycle-state"=="SUCCEEDED" and .content."exit-code"==0 and .content.text==$marker' "$demo/command-during-plugin-cycle.json" >/dev/null; then
        date -u +%FT%TZ > "$demo/plugin-cycle-command-succeeded-at"
        break
    fi
    [[ $SECONDS -lt $deadline ]]
    sleep "$resource_poll_interval"
done
date -u +%FT%TZ > "$demo/plugin-cycle-wait-ended-at"
oci --region "$region" compute instance get --instance-id "$primary" > "$demo/instance-before-plugin-enable.json"
jq -e --arg id "$primary" --arg child "$child" --arg run "$run_id" '.data | .id==$id and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run and ."lifecycle-state"=="RUNNING"' "$demo/instance-before-plugin-enable.json"
oci --region "$region" compute instance update --instance-id "$primary" --if-match "$(jq -er .etag "$demo/instance-before-plugin-enable.json")" --agent-config "file://$demo/agent-config-original.json" --force > "$demo/plugin-enable-response.json"
jq -S '.data."agent-config"' "$demo/instance-before-plugin-cycle.json" > "$demo/agent-config-before-summary.json"
jq -S '.data."agent-config"' "$demo/plugin-enable-response.json" > "$demo/agent-config-restored-summary.json"
cmp "$demo/agent-config-before-summary.json" "$demo/agent-config-restored-summary.json"
date -u +%FT%TZ > "$demo/plugin-enabled-config-restored-at"
```

## Stage 8. Require a newer standby replica

Keep the source running while polling the exact standby replica identity and native sync time.

Expected result: The expected replica is AVAILABLE and time-last-synced is strictly newer than marker-completed-at.

Presentation: slide 8. Trace: PBI-035, UC-04, FR-02/05/06.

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

Presentation: slide 9. Trace: PBI-035, UC-04, FR-02/05/06.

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
# If plugin recovery changed desired state, require its exact restoration first.
if [[ -e "$demo/plugin-disable-started-at" ]]; then
    [[ -e "$demo/plugin-enabled-config-restored-at" ]]
    oci --region "$region" compute instance get --instance-id "$primary" > "$demo/source-agent-config-before-transition.json"
    jq -S '.data."agent-config"' "$demo/source-agent-config-before-transition.json" > "$demo/source-agent-config-before-transition-summary.json"
    cmp "$demo/agent-config-before-summary.json" "$demo/source-agent-config-before-transition-summary.json"
    agent_deadline=$((SECONDS+timeout))
    while :; do
        oci --region "$region" instance-agent plugin get --compartment-id "$child" --instanceagent-id "$primary" --plugin-name 'Compute Instance Run Command' > "$demo/source-agent-before-transition.json"
        if jq -e '.data.status=="RUNNING"' "$demo/source-agent-before-transition.json" >/dev/null; then break; fi
        [[ $SECONDS -lt $agent_deadline ]]
        sleep "$resource_poll_interval"
    done
fi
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

## Stage 10. Execute and verify the outward move

Submit native Switchover once, poll its exact ID, require exchanged settled roles and verify the new private standby-AD guest and marker.

Expected result: outward-execution.json succeeds; outward-marker equals the original marker; the destination VM is RUNNING on the private standby subnet.

Presentation: slide 10. Trace: PBI-035, UC-04, FR-02/05/06.

```bash
# Execute the exact outward move prechecked in stage 9.
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/planned-outward-started-at"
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
# Verify current boot lineage directly from native VM and owned group records.
outward_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/outward-primary.json")
oci --region "$region" bv volume-group get --volume-group-id "$outward_group" > "$demo/outward-boot-group.json"
jq -e --arg group "$outward_group" --arg child "$child" --slurpfile vm "$demo/outward-instance.json" '.data | .id==$group and ."compartment-id"==$child and $vm[0].data."source-details"."source-type"=="bootVolume" and (."volume-ids" | index($vm[0].data."source-details"."boot-volume-id")!=null)' "$demo/outward-boot-group.json"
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

## Stage 11. Write newer data and execute the planned return

Create the fresh return plan on the now-standby original group. Write a distinct marker on the outward guest, require reverse replica freshness, inspect/prepare the return plan and precheck before the second Switchover.

Expected result: The distinct write comparison passes, reverse replica is AVAILABLE with strictly newer sync, and final-return-precheck.json and final-return-execution.json are SUCCEEDED for their exact IDs.

Presentation: slide 11. Trace: PBI-035, UC-07, FR-02/06/09.

```bash
# The original protection group is the current standby: create its fresh return plan.
oci --region "$region" disaster-recovery dr-plan create --dr-protection-group-id "$primary_dr" --type SWITCHOVER --display-name "$run_id-planned-return" --freeform-tags "$(jq -nc --arg run "$run_id" '{"oci-lab-e1-run":$run}')" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/planned-return-plan-create-wr.json"
jq -e '.data.status=="SUCCEEDED"' "$demo/planned-return-plan-create-wr.json"
oci --region "$region" disaster-recovery dr-plan list --dr-protection-group-id "$primary_dr" --all > "$demo/planned-return-plans.json"
return_plan=$(jq -er --arg name "$run_id-planned-return" '[((.data.items // .data)[]) | select(."display-name"==$name and .type=="SWITCHOVER" and ."lifecycle-state"=="ACTIVE") | .id] | select(length==1) | .[0]' "$demo/planned-return-plans.json")
wait_for_active_plan "$return_plan" "$primary_dr" SWITCHOVER "$demo/final-return-plan.json"
# Prove reverse protection with a distinct write from the planned destination.
cp "$demo/marker-expected" "$demo/before-final-marker-expected"
printf '%s' "$run_id-e6-planned-return-marker" > "$demo/marker-expected"
content=$(jq -nc --arg script "set -eu; printf '%s' '$run_id-e6-planned-return-marker' > $guest_marker_target; sync; cat $guest_marker_target" '{source:{sourceType:"TEXT",text:$script},output:{outputType:"TEXT"}}')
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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/planned-return-started-at"
oci --region "$region" disaster-recovery dr-plan-execution create-switchover --plan-id "$return_plan" --display-name "$run_id-final-return" > "$demo/final-return-submit.json"
final_execution=$(jq -er .data.id "$demo/final-return-submit.json")
wait_for_transition "$final_execution" "$return_plan" "$primary_dr" "$demo/final-return-execution.json"
```

## Stage 12. Verify original placement, newest data and restored protection

Require original settled roles and private original-AD guest. Compare the newest bytes, verify current opposite-AD replication, then inspect/conditionally prepare normal plans and require both prechecks.

Expected result: The newest marker is exact, both groups have original ACTIVE roles, final-protection-replica.json is fresh and both normal protection prechecks succeed.

Presentation: slide 12. Trace: PBI-035, UC-07, FR-02/06/09.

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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/planned-return-guest-verified-at"
final_group=$(jq -er '[.data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | select(length==1) | .[0]' "$demo/final-primary.json")
deadline=$((SECONDS+timeout))
while :; do
oci --region "$region" bv volume-group get --volume-group-id "$final_group" > "$demo/final-protection-group.json"
jq -e --arg group "$final_group" --arg child "$child" --slurpfile vm "$demo/final-return-instance.json" '.data | .id==$group and ."compartment-id"==$child and $vm[0].data."source-details"."source-type"=="bootVolume" and (."volume-ids" | index($vm[0].data."source-details"."boot-volume-id")!=null)' "$demo/final-protection-group.json"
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

## Stage 13. Archive native records and byte-check all logs

Retain owned group and terminal execution snapshots, then download every native log object and compare its byte count before disassociation.

Expected result: fsdr-archive contains the native records and every listed log object with its verified size.

Presentation: slide 13. Trace: PBI-035, UC-05, FR-07 and NFR-04.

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

## Stage 14. Build and inspect the exact deletion ledger

Use only this scenario’s verified native memberships and boot-volume lineage. Reject any live guest/group/boot outside those known identities, child/AD scope or starting-baseline exclusion. Inspect the printed counts before deletion.

Expected result: Every live deletion candidate is admitted by the ledger; no unknown or baseline resource is included.

Presentation: slide 13. Trace: PBI-035, UC-05, FR-07 and NFR-04.

```bash
# Build the ledger from this scenario’s verified native membership only.
for record in "$demo/initial-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json"; do
    jq -e --arg a "$primary_dr" --arg b "$standby_dr" --arg child "$child" --arg run "$run_id" '
      .data | (.id==$a or .id==$b) and ."compartment-id"==$child
      and ."freeform-tags"."oci-lab-e1-run"==$run' "$record"
done
jq -s '[.[].data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | unique' "$demo/initial-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json" > "$demo/known-guests.json"
jq -s '[.[].data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | unique' "$demo/initial-primary.json" "$demo/outward-primary.json" "$demo/final-primary.json" > "$demo/known-volume-groups.json"
for record in "$demo/final-reverse-volume.json" "$demo/final-protection-group.json"; do
    jq -e --arg child "$child" --slurpfile groups "$demo/known-volume-groups.json" '
      .data as $volume | $volume."compartment-id"==$child
      and ($groups[0] | index($volume.id)!=null)' "$record"
done
jq -s '([.[0].boot_volume_id] + [.[1:][] | .data."volume-ids"[]]) | unique' "$demo/lab.json" "$demo/final-reverse-volume.json" "$demo/final-protection-group.json" > "$demo/known-boots.json"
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

## Stage 15. Remove only admitted native resources

Disassociate the owned pair, require native work-request success, then terminate/delete only ledger identities and log objects already archived.

Expected result: disassociate-wr.json is SUCCEEDED; native deletions and archive-limited object removals finish without a failed assertion.

Presentation: slide 14. Trace: PBI-035, UC-05, FR-07 and NFR-04.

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

## Stage 16. Save and inspect the exact destroy plan

Create a saved Terraform destroy plan using the retained state. Inspect it and require only no-ops or exact tracked, owned deletions. Do not apply a fresh normal plan to obsolete VM placement.

Expected result: The saved destroy-plan.json has no creates, updates or replacements; ownership/state guard passes.

Presentation: slide 15. Trace: PBI-035, UC-05, FR-07 and NFR-04.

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

## Stage 17. Apply teardown and verify the original baseline

Apply the exact reviewed destroy plan. Poll full native inventory until it matches the original, require empty Terraform state, compare inherited-zone identity/state and release the child lock.

Expected result: Exact baseline restored, Terraform state empty, inherited zone unchanged and lock released.

Presentation: slide 15. Trace: PBI-035, UC-05, FR-07 and NFR-04.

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

Use the native Switchover response’s **Compute Instances - Stop** group end
as time zero for each move. Record elapsed time to the **Compute Instances -
Launch** group end and, separately, to the local UTC checkpoint after the
exact guest marker comparison. The guest checkpoint includes the verification
path and can occur after the guest is ready.

Use consecutive OCI group end and start timestamps to calculate gaps. Report
their sum from source stop completion through destination launch, and report
the full-plan sum separately, including the intervals before the first and
after the last timestamped group. Include these gaps in elapsed time and leave
their internal OCI causes unspecified.

Keep native plan start-to-end, command creation-to-success, and
submission-to-restored-protection as separate clocks. Leave any missing
milestone unmeasured. See the [recorded E.6 results](sprint_E.6_tests.md#observed-timing-and-limits)
and [timing evidence](tests/timing_breakdown.json).
