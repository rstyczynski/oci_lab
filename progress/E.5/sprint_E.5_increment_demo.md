# E.5 crash failover and failback walkthrough

## Goal and starting point

Follow this document to build a disposable private Linux VM, write test data,
simulate its crash, recover the data in another availability domain, write newer
data, return the workload to its original location, restore protection and remove
all lab resources. Oracle Cloud Infrastructure (OCI) hosts the lab. Full Stack
Disaster Recovery (FSDR) orchestrates recovery; Block Volume replicates storage;
Compute Run Command checks guest data without SSH. An availability domain is a
separate location within the approved OCI region.

This is the complete manual journey for the Product Owner demo and for an
engineer following the instructions independently. Use the actual Bash commands
below. No operator wrapper, numbered control tokens or additional sprint runbook
is required. The same 22 native stages also support optional unattended rehearsal;
[the operating reference](user_manual.md) explains that separate entry point.

[Design](sprint_E.5_design.md) owns E.5 scope and acceptance for
[PBI-034](../../BACKLOG.md#pbi-034-validate-unattended-crash-failover-and-failback).
[Tests](sprint_E.5_tests.md) owns observed evidence and
[handover](sprint_E.5_handover.md) owns the demonstration/review record.
The [twenty-slide presentation](sprint_E.5_increment_demo.pptx) is the companion
for explaining the journey; this document supplies the complete commands.
Stages 1–5 map to slide 7, 6–9 to slide 8, 10–13 to slide 9, 14–16 to slide 10,
17 to slide 11 and 18–22 to slide 12. Slides 13–19 describe the earlier E.5
run and its roadmap snapshot; their results are not predictions for your run.
[PLAN](../../PLAN.md) owns current sprint statuses.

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
Allow about 90 minutes through cleanup, with more time for OCI settlement or
repairs. The earlier completed run took 1 h 7 min 35 s; that historical duration
is not a deadline or a result for your run.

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

## Run and inspect the native stages

Keep this same Bash session through stage 22. Read each stage’s operation and
expected result, paste its whole main Bash block once, then wait for completion
before the next stage. Variables such as `$demo`, `$primary` and `$plan` are set
by earlier commands; do not replace them with IDs from earlier runs. Stage 1
prints this run’s protected evidence path: keep it locally for any recovery.

`jq -e`, shell assertions and `cmp` validate retained native responses. `true`
and JSON output are normal; a successful `cmp` prints nothing. Quiet polling can
last several minutes. Any error/nonzero result means stop before the next stage
and use the failure guidance below. A request ID, a RUNNING guest or empty
Terraform state alone does not establish a successful journey.

Review the saved thirteen-create plan at stage 4, exact cleanup identities at
stage 19 and saved destroy plan at stage 21. Stages 5, 10, 14, 16, 20 and 22 make
material cloud changes. The extra source-agent repair inside stage 7 is
conditional; skip it when the source marker succeeds normally. The small `oci`
and `terraform` functions apply shared timeout and environment settings while
leaving every native operation visible.

## Stage 1. Configure one protected session

### Operation and inspection

This sets native connection/wait defaults, validates the protected fixture, acquires the exclusive child lock and isolates Terraform state. Keep this session open through final teardown.

Expected native result: A protected per-run directory, isolated Terraform state and exclusive child lock exist. The printed evidence path identifies this new run.

Trace: PBI-034; UC-01 / FR-01. Presentation slide 7. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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
demo=$(mktemp -d "$evidence_root/e5-demo.XXXXXXXX")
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

Expected native result: The native hierarchy and AD assertions return true, and the covering inherited zone is ACTIVE. Retain the saved zone-before response.

Trace: PBI-034; UC-01 / FR-01. Presentation slide 7. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Native lists and resource search record every initial resource identity. The native Search limit is 1,000 records; the continuation-page assertion fails closed if that is insufficient.  The experiment starts only if the disposable child contains no unrelated resources.

Expected native result: The initial inventory is empty. The native Search continuation assertion passes at its 1,000-record limit.

Trace: PBI-034; UC-01 / FR-01. Presentation slide 7. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: Terraform reports thirteen creates, zero changes and zero deletes. The saved-plan guard returns true for exact addresses, child/run ownership and private endpoints.

Trace: PBI-034; UC-01 / FR-01. Presentation slide 7. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

## Stage 5. Apply reviewed private topology

### Operation and inspection

Apply only the reviewed saved plan. Inspect native private subnet and VNIC fields; no public IP or IPv6 is accepted.

Expected native result: Apply completes. Both subnet reports show public_ip_prohibited true, the source has one private VNIC, and the saved initial membership passes its native ownership checks.

Trace: PBI-034; UC-01 / FR-01. Presentation slide 7. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

### Operation and inspection

Compute Run Command writes a unique marker and flushes it to storage. Native command execution is correlated with the intended source instance.

Expected native result: marker-command.json contains one accepted native command targeting the source VM. write_id comes from that exact response; stage 7 inspects its execution.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 8. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: The exact command reaches SUCCEEDED with exit code zero. marker-written matches all source bytes in marker-expected, and marker-completed-at records the completed write.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 8. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

### Recover an invalid source agent before the crash experiment

If the source command remains ACCEPTED, query its native plugin status before
changing anything. This observed E.5 branch uses a native reboot of the same
owned source when its Run Command plugin reports a local socket connection
failure after the initial enablement window. Keep the exact accepted request.
The source stop and timed recovery have not begun. Do not run this branch after
source marker verification or after a recovery transition. Retain the original
command, plugin response and timestamps, then continue polling the same request.
The agent fault and outcome belong to [BUG-4](sprint_E.5_bugs.md#bug-4-source-run-command-plugin-socket-refused-connection).

The native commands below inspect the plugin and require the exact owned source,
ACCEPTED request and absence of the crash boundary before SOFTRESET. This changes
only the existing VM's boot state. It preserves membership, private configuration,
state and lock. Native RUNNING plus successful marker bytes must still be checked.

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
[[ ! -e "$demo/marker-completed-at" && ! -e "$demo/stop-started-at" ]]
date -u +%FT%TZ > "$demo/source-agent-reboot-started-at"
oci --region "$region" compute instance action --instance-id "$primary" --action SOFTRESET \
  --wait-for-state RUNNING --max-wait-seconds "$timeout" > "$demo/source-agent-reboot.json"
date -u +%FT%TZ > "$demo/source-agent-reboot-completed-at"
```

## Stage 8. Wait for a strictly newer replica

### Operation and inspection

Poll the identified Block Volume replica and compare native sync time against completed marker write. Older/equal timestamps do not establish freshness.

Expected native result: replica.json identifies the exact owned source-group replica in the standby AD. It is AVAILABLE and its native sync time is strictly later than marker-completed-at.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 8. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

## Stage 9. Run the native Failover precheck

### Operation and inspection

Submit one native precheck and poll its exact ID. Inspect the correlated native execution groups and require SUCCEEDED.

Expected native result: precheck.json identifies the submitted Failover precheck, the expected plan and standby protection group, with state SUCCEEDED.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 8. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: source-stop.json confirms STOPPED. failover.json identifies the one submitted native Failover and reaches SUCCEEDED. stop-started-at starts the recovery interval.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 9. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: The native execution report shows successful completion and the built-in group/step statuses. Guest data remains subject to stages 12–13.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 9. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
oci --region "$region" disaster-recovery dr-plan-execution get --dr-plan-execution-id "$failover" \
    > "$demo/failover-final.json"
jq '.data | {state:."lifecycle-state", groups:[."group-executions"[] |
  {name:."display-name", status, steps:[."step-executions"[] | {status}]}]}' "$demo/failover-final.json"
```

## Stage 12. Inspect the private recovered guest

### Operation and inspection

Find the movable member in the recovered DR group, verify its new identity, destination AD and private VNIC, then submit a direct marker read.

Expected native result: The current movable member differs from the original source, is RUNNING in the standby AD, and has exactly one private VNIC in the standby subnet. The read request targets that member.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 9. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
oci --region "$region" disaster-recovery dr-protection-group get --dr-protection-group-id "$standby_dr" \
    > "$demo/recovered-group.json"
recovered=$(jq -er --arg group "$standby_dr" --arg primary "$primary" '.data
  | select(.id == $group)
  | [.members[] | select(."member-type" == "COMPUTE_INSTANCE_MOVABLE") | ."member-id"]
  | select(length == 1 and .[0] != $primary) | .[0]' "$demo/recovered-group.json")
jq -e --arg id "$recovered" 'index($id) == null' "$demo/before.json"
oci --region "$region" compute instance get --instance-id "$recovered" | tee "$demo/recovered-instance.json" |
    jq -e --arg id "$recovered" --arg child "$child" --arg ad "$standby_ad" '.data
      | select(.id == $id and ."compartment-id" == $child and ."availability-domain" == $ad
               and ."lifecycle-state" == "RUNNING") | ."availability-domain"'
oci --region "$region" compute instance list-vnics --instance-id "$recovered" --all | tee "$demo/recovered-vnics.json" |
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

Expected native result: read-execution.json reaches SUCCEEDED with exit zero. marker-recovered exactly matches marker-expected. recovery-verified-at ends the source-stop-to-guest interval.

Trace: PBI-034; UC-02 / FR-02, FR-03. Presentation slide 9. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: Native role, restate and membership work requests succeed. Obsolete original members are removed, reverse replication is configured toward the original AD and the recovered VNIC maps to the original private subnet.

Trace: PBI-034; UC-06 / FR-02, FR-06, FR-08. Presentation slide 10. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/return-preparation-started-at"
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

Expected native result: Both reverse peers are ACTIVE in their expected roles. return-written matches a distinct post-crash value. The exact reverse replica becomes AVAILABLE with sync newer than the completed write, and the fresh return plan precheck succeeds.

Trace: PBI-034; UC-06 / FR-02, FR-06, FR-08. Presentation slide 10. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

Expected native result: The exact native return execution succeeds. The current movable guest is RUNNING in the original AD/private subnet and returned-marker matches the distinct post-crash bytes; the guest verification timestamp is retained.

Trace: PBI-034; UC-06 / FR-02, FR-06, FR-08. Presentation slide 10. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/return-started-at"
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
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/crash-return-guest-verified-at"
printf '%s\n' 'Guest returned to the original AD with original roles; verify protection next.'
```

## Stage 17. Verify protection after the crash return

### Operation and inspection

Generate and precheck a fresh normal Switchover plan on the current standby. Read the actual current volume group and destination replica, requiring a sync after the completed marker write. Record the verified return time and resource baseline.

Expected native result: Original peer roles settle ACTIVE. The current protection-group replica toward the opposite AD is AVAILABLE and newer than the completed write. Both normal Switchover and Failover prechecks succeed; crash-return-verified-at records restored protection.

Trace: PBI-034; UC-06 / FR-02, FR-08. Presentation slide 11. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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
# Inspect each native recovered boot against its owned protected volume group.
for checkpoint in recovered returned; do
    if [[ "$checkpoint" == recovered ]]; then
        lineage_instance="$demo/recovered-instance.json"
        lineage_group="$demo/reverse-volume-before.json"
        lineage_expected_group="$reverse_group"
    else
        lineage_instance="$demo/returned-instance.json"
        lineage_group="$demo/postreturn-volume-group.json"
        lineage_expected_group="$returned_group"
    fi
    jq -e --slurpfile group "$lineage_group" --arg child "$child" --arg expected "$lineage_expected_group" '
      .data as $vm | $group[0].data as $volume
      | select($vm."compartment-id"==$child and $volume."compartment-id"==$child
        and $volume.id==$expected and $vm."source-details"."source-type"=="bootVolume"
        and ($vm."source-details"."boot-volume-id" as $boot | $volume."volume-ids" | index($boot)!=null))
      | {guest_state:$vm."lifecycle-state",boot_source_type:$vm."source-details"."source-type",protected_boot_member:true}
    ' "$lineage_instance"
done
oci --region "$region" disaster-recovery dr-plan-execution create-switchover-precheck --plan-id "$outward_plan" --display-name "$run_id-postreturn-protection-precheck" > "$demo/postreturn-precheck-submit.json"
postreturn_precheck=$(jq -er .data.id "$demo/postreturn-precheck-submit.json")
wait_for_transition "$postreturn_precheck" "$outward_plan" "$standby_dr" "$demo/postreturn-precheck.json"
# Restore the normal crash plan too; Switchover readiness alone is insufficient.
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/postreturn-failover-initial.json"
plan_state=$(jq -er '.data | if ."lifecycle-state" == "ACTIVE" and ((."lifecycle-sub-state" // "NONE") == "NONE")
      then "ACTIVE" else (."lifecycle-sub-state" // ."lifecycle-state") end' "$demo/postreturn-failover-initial.json")
case "$plan_state" in
  NEEDS_REFRESH)
    oci --region "$region" disaster-recovery dr-plan refresh --dr-plan-id "$plan" --type DEFAULT --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/postreturn-failover-refresh-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/postreturn-failover-refresh-wr.json"
    ;;
  ACTIVE|NEEDS_VERIFICATION) ;;
  *) printf 'Unexpected normal plan state: %s\n' "$plan_state" >&2; return 1 ;;
esac
oci --region "$region" disaster-recovery dr-plan get --dr-plan-id "$plan" > "$demo/postreturn-failover-plan.json"
plan_state=$(jq -er '.data | if ."lifecycle-state" == "ACTIVE" and ((."lifecycle-sub-state" // "NONE") == "NONE")
      then "ACTIVE" else (."lifecycle-sub-state" // ."lifecycle-state") end' "$demo/postreturn-failover-plan.json")
jq '.data | {type,state:."lifecycle-state",groups:[."plan-groups"[] | {name:."display-name",steps:[.steps[].type]}]}' "$demo/postreturn-failover-plan.json"
if [[ "$plan_state" == NEEDS_VERIFICATION ]]; then
    oci --region "$region" disaster-recovery dr-plan verify --dr-plan-id "$plan" --type DEFAULT --if-match "$(jq -er .etag "$demo/postreturn-failover-plan.json")" --wait-for-state SUCCEEDED --wait-for-state FAILED --wait-for-state CANCELED --max-wait-seconds "$timeout" > "$demo/postreturn-failover-verify-wr.json"
    jq -e '.data.status=="SUCCEEDED"' "$demo/postreturn-failover-verify-wr.json"
else
    [[ "$plan_state" == ACTIVE ]]
fi
wait_for_active_plan "$plan" "$standby_dr" FAILOVER "$demo/postreturn-failover-plan.json"
oci --region "$region" disaster-recovery dr-plan-execution create-failover-precheck --plan-id "$plan" --display-name "$run_id-postreturn-failover-precheck" > "$demo/postreturn-failover-precheck-submit.json"
postreturn_failover_precheck=$(jq -er .data.id "$demo/postreturn-failover-precheck-submit.json")
wait_for_transition "$postreturn_failover_precheck" "$plan" "$standby_dr" "$demo/postreturn-failover-precheck.json"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/crash-return-verified-at"

```

## Stage 18. Archive native transition evidence

### Operation and inspection

Keep both native group snapshots and terminal execution lists. List every native Object Storage log with its expected size, download it into protected evidence and compare byte counts before any disassociation can remove service records.

Expected native result: All native executions are terminal. Every listed Object Storage log is downloaded to fsdr-archive and its byte count matches the native object size before disassociation.

Trace: PBI-034; UC-05 / FR-07. Presentation slide 12. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$demo/teardown-started-at"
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

## Stage 19. Review exact cleanup identities

### Operation and inspection

Build the cleanup ledger from the previously verified owned FSDR membership snapshots and their boot-volume lineage. Compare every currently live guest, group and boot against that ledger, approved child/ADs and original baseline. Stop if any identity lacks that evidence. Inspect native lists and counts before deletion.

Expected native result: Every live guest, group and boot identity belongs to this run’s admitted native history, approved child/ADs and baseline exclusion. The displayed counts describe only those verified identities.

Trace: PBI-034; UC-05 / FR-07. Presentation slide 12. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

```bash
# Admit only this run's initial, recovered and returned native membership.
for record in "$demo/initial-primary.json" "$demo/reverse-primary.json" "$demo/returned-primary.json"; do
    jq -e --arg a "$primary_dr" --arg b "$standby_dr" --arg child "$child" --arg run "$run_id" '.data | (.id==$a or .id==$b) and ."compartment-id"==$child and ."freeform-tags"."oci-lab-e1-run"==$run' "$record"
done
jq -s '[.[].data.members[] | select(."member-type"=="COMPUTE_INSTANCE_MOVABLE") | ."member-id"] | unique' "$demo/initial-primary.json" "$demo/reverse-primary.json" "$demo/returned-primary.json" > "$demo/known-guests.json"
jq -s '[.[].data.members[] | select(."member-type"=="VOLUME_GROUP") | ."member-id"] | unique' "$demo/initial-primary.json" "$demo/reverse-primary.json" "$demo/returned-primary.json" > "$demo/known-volume-groups.json"
for record in "$demo/reverse-volume-before.json" "$demo/postreturn-volume-group.json"; do
    jq -e --arg child "$child" --slurpfile known "$demo/known-volume-groups.json" '.data | ."compartment-id"==$child and (.id as $id | $known[0] | index($id)!=null)' "$record"
done
jq -s '([.[0].boot_volume_id] + [.[1:][] | .data."volume-ids"[]]) | unique' "$demo/lab.json" "$demo/reverse-volume-before.json" "$demo/postreturn-volume-group.json" > "$demo/known-boots.json"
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

## Stage 20. Disassociate and remove tracked native resources

### Operation and inspection

Disassociate the exact owned Active pair after archiving all service evidence. Terminate only the previously reviewed live guests, disable replication on tracked groups, delete groups and tracked boot volumes, then remove only archived log objects. Keep unrelated resources and the inherited policy intact.

Expected native result: The owned pair disassociates successfully. Only ledger-approved guests, groups, boots and previously archived log objects are removed. Retain each native deletion receipt, including successful no-body responses.

Trace: PBI-034; UC-05 / FR-07. Presentation slide 12. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

## Stage 21. Review the saved Terraform destroy plan

### Operation and inspection

Terraform refreshes state while creating a destroy plan. Review the saved plan and require only no-op or deletion of exact tracked resource identities with the expected run tag and compartment. This step does not apply the plan or converge obsolete source placement.

Expected native result: The saved destroy plan contains only exact tracked deletions or no-ops, with expected child and run tags. There are no managed creates, updates or replacements.

Trace: PBI-034; UC-05 / FR-07. Presentation slide 12. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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

## Stage 22. Apply teardown and verify the exact baseline

### Operation and inspection

Apply only the reviewed destroy plan. Require empty managed state and repeated native inventory equality with the initial baseline, compare inherited zone identity/state, then release the child lock. A nonzero result leaves cleanup unverified.

Expected native result: Managed Terraform state is empty, the complete final native inventory equals the initial baseline, inherited-zone identity/state is unchanged and the exclusive lock is released. cleanup-verified-at records completion.

Trace: PBI-034; UC-05 / FR-07. Presentation slide 12. Inspect the named native response and the visible assertions before advancing; retain the original result on failure.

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


## Completion and failure handling for the manual demo

After stage 22, require the printed message `Exact baseline restored, Terraform
state empty, inherited zone unchanged and lock released.`. The preceding
commands verify all four conditions. Preserve this run’s evidence and note any
unclear instruction, failed command, assistance or repair for the handover.
Do not treat the historical result sections below as your current result.

If a command fails or Terminal disconnects, stop advancing. Keep the fixture,
evidence directory, saved plans/state and lock. Record the stage, last command
and whether the original process is still running. A timeout does not establish
that OCI rejected a request. Have the coordinator/lab owner inspect the exact
native execution/work-request ID and current inventory before repeating a
mutation. Resume only missing work in the same attempt, never an entire stage
or a replacement lab to clear a wait.

The direct manual sequence does not generate an unattended runner directory or
its per-stage checkpoints. Stage 4 does save `$demo/session-before-apply.sh` for
the initial apply boundary. If the Bash session is lost, the coordinator must
restore verified retained context; do not assume later checkpoint files exist.
Do not remove the child lock until exact cleanup has been verified. Incomplete
cleanup needs reconciliation of the retained owned resources.

The checkpoint branch below is only for a run made by the optional unattended
driver, after its process has stopped. Skip it during a normal manual journey.

## Restore a verified checkpoint

Use this local branch only after the prior runner process has stopped. Inspect
its progress.log and original stage result first. Set E5_RUNNER to the protected
runner directory printed at launch and E5_STAGE to the last successfully completed
two-digit stage number. Sourcing a checkpoint restores native settings, variables
and functions in a new Bash session; it issues no cloud request. The fixture
environment export preserves the driver’s checkpoint input on resume.

```bash
cd "$(git rev-parse --show-toplevel)"
: "${E5_RUNNER:?Set the protected runner directory}"
: "${E5_STAGE:?Set the last completed two-digit stage}"
source "$E5_RUNNER/context-after-$E5_STAGE.sh"
export OCI_LAB_FIXTURE="$fixture"
[[ -d "$lock" && -f "$demo/lab.tfvars.json" ]]
```

For the initial pre-apply boundary, source the run’s session-before-apply.sh
instead, then export OCI_LAB_FIXTURE from fixture. For an interrupted submission,
inspect the exact accepted request and native inventory before resubmitting
anything. Resume the missing command, not the entire mutating stage. The
completed recovery above kept the same saved create plan and state. The
[manual](user_manual.md) and [defect record](sprint_E.5_bugs.md) explain the
observed coordinator and agent repairs.

## Historical E.5 outcome and presenter map

The fresh live run verified exact 37-byte crash recovery and distinct 44-byte return, original ACTIVE roles, both native boot lineages and fresh opposite-AD protection. Native Failover and return each ran once. After archiving 36 native log objects (239651 verified bytes), the exact final inventory matched the empty initial inventory, managed state was empty, the inherited zone was unchanged and the lock was released. [Tests](sprint_E.5_tests.md) owns receipts and [assessment](sprint_E.5_validation_assessment.md) owns conclusions.

**Live start to recovered guest:** 29 min 42 s.

**Source STOP to recovered guest:** 7 min 40 s.

Native Failover took **3 min 06 s**. OCI Run Command took **3 min 44 s** from standby marker-read creation to reported success on a VM already in RUNNING state. That wait accounted for about **49%** of the interval. [Timing breakdown](sprint_E.5_tests.md#crash-recovery-timing-breakdown)

**Return submission to verified original-AD guest:** 10 min 23 s.

**Return submission to restored protection:** 14 min 49 s.

**Return preparation to restored protection:** 27 min 34 s.

**Archive through exact teardown:** 10 min 15 s.

**Whole native journey including cleanup:** 1 h 7 min 35 s.

Slides 1–5 establish scope, agenda and native responsibilities. Slide 6 opens the journey. Slide 7 maps stages 1–5; slide 8 maps stages 6–9; slide 9 maps stages 10–13; slide 10 maps stages 14–16; slide 11 maps stage 17; slide 12 maps stages 18–22. Slide 13 opens results; slide 14 explains local guard/checkpoint repairs; slide 15 shows source-agent failure/recovery; slide 16 gives timing; slide 17 presents conclusions; slides 18–19 distinguish delivered and registered future work; slide 20 closes with Q&A. Native command excerpts assume the complete stage configuration here.

## Historical E.5 conclusions and registered work

The Run Command wait materially extended the time to verify guest data. Its cause remains undetermined. The later sprint plans carry forward separate measurements for native transition duration and workload verification, including any Run Command wait. [Validation assessment](sprint_E.5_validation_assessment.md#conclusions) · [Current sprint plan](../../PLAN.md#sprint-e6---validate-unattended-planned-switchover-and-return)

This is one fresh private boot-volume marker workload in one region and two ADs, using Compute STOP to simulate loss. It establishes point-in-time native recovery and return under an autonomous coordinator, with the recorded repairs. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone. The source plugin socket failure’s underlying cause remains unproven.

PBI-034 meets its criterion. The next already planned operator exercise remains subject to its own fresh lab and helper qualification; independent human usability was not tested here. This is the planning snapshot at the original E.5 handover; consult PLAN for current statuses:

Sprint E.6 remains Planned: [PBI-035: Validate unattended planned switchover and return](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return).

Sprint E.7 remains Planned: [PBI-037: Validate unattended recovery drill and Stop Drill](../../BACKLOG.md#pbi-037-validate-unattended-recovery-drill-and-stop-drill).

Sprint E.8 remains Planned: [PBI-022: Recover an attached data block volume during failover](../../BACKLOG.md#pbi-022-recover-an-attached-data-block-volume-during-failover), [PBI-023: Recover OCI File Storage during failover](../../BACKLOG.md#pbi-023-recover-oci-file-storage-during-failover).

Sprint E.9 remains Planned: [PBI-024: Recover Base Database Service during failover](../../BACKLOG.md#pbi-024-recover-base-database-service-during-failover), [PBI-025: Recover the block volume, File Storage, and database together](../../BACKLOG.md#pbi-025-recover-the-block-volume-file-storage-and-database-together).

Sprint E.10 remains Planned: [PBI-026: Preserve the private application name across recovery transitions](../../BACKLOG.md#pbi-026-preserve-the-private-application-name-across-recovery-transitions), [PBI-027: Reach the active workload through a private load balancer](../../BACKLOG.md#pbi-027-reach-the-active-workload-through-a-private-load-balancer).

Sprint E.11 remains Planned: [PBI-028: Rehearse crash failover across OCI regions](../../BACKLOG.md#pbi-028-rehearse-crash-failover-across-oci-regions), [PBI-015: Assess the Lifecycle Architecture milestone](../../BACKLOG.md#pbi-015-assess-the-lifecycle-architecture-milestone), [PBI-016: Create the Construction plan](../../BACKLOG.md#pbi-016-create-the-construction-plan).

[PBI-029: Guide an engineer through the private cross-AD failover lab](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab) remains an earlier Proposed, unassigned item. No later item is delivered or activated here.
