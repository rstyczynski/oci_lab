# Project test profile

Status: Updated profile approved by the Product Owner on 2026-12-04

This profile specifies the commands for the [E.1 candidate architecture](architecture.md)
and the acceptance checks for the [first release](srs.md#release-scope-and-acceptance).
The E.1 prototype files, Terraform dependency lock file, and OCI fixture
will be created during E.1. The commands below are the planned interface.
The Terraform and OCI workflows have yet to run against that prototype.

## Toolchain and prerequisites

Use Terraform 1.16.1, the Oracle OCI provider 9.15.0, OCI CLI 3.63.0,
Bash, OpenSSH and standard shell utilities. E.1 will pin the provider in
`infra/lab/.terraform.lock.hcl`, create one root at `infra/lab`, and
implement the mock tests at `infra/lab/tests/unit.tftest.hcl`. The basic
build and smoke checks, and mock unit tests, require provider packages
and no OCI credentials.
[Oracle OCI provider release](https://github.com/oracle/terraform-provider-oci/releases/tag/v9.15.0) ·
[Terraform provider lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock) ·
[Terraform mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking).

For the live run, use an approved, disposable sandbox compartment in a
multi-AD commercial region. Supply the approved OCI CLI profile, lab and
Cloud Guard reporting regions, distinct primary and standby ADs, shape,
image, network ranges, and SSH public key through the E.1 fixture. Use
an operator host with an approved private route to both subnets. Keep
the fixture, state, credentials, saved plans and raw logs outside Git.
Use synthetic markers and retain only approved, sanitized evidence.

## Build, smoke and unit

Run these blocks in one Bash session from an OCI lab checkout. Initialize
with the backend disabled and the provider lock file read-only. Build
passes when the pinned provider initializes. Smoke passes when formatting
and validation pass. Unit uses `mock_provider "oci"` and plan-only runs
to verify distinct ADs, private subnet and VNIC settings, and replica
and standby mapping outputs. Cover a rejected same-AD input and a
rejected public workload setting in the unit fixture.
[Terraform init](https://developer.hashicorp.com/terraform/cli/commands/init) ·
[Terraform test filters](https://developer.hashicorp.com/terraform/cli/commands/test).

### Build

```bash
cd "$(git rev-parse --show-toplevel)"
TF_DATA_DIR="$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-tf.XXXXXX")"
export TF_DATA_DIR
terraform -chdir=infra/lab init -backend=false -input=false -lockfile=readonly
```

### Smoke

```bash
terraform -chdir=infra/lab fmt -check -recursive
terraform -chdir=infra/lab validate -no-color
```

### Unit

```bash
terraform -chdir=infra/lab test -filter=tests/unit.tftest.hcl -no-color
```

## Integration

E.1 runs the live cross-AD crash scenario unattended after the operator
authorizes the disposable sandbox and supplies its fixture. Automate
provisioning, isolation checks, replica readiness, prechecks, forced power-off,
failover, recovery verification, evidence collection, teardown and repeat.
Use bounded waits and return a nonzero result for failed checks, timeouts,
ambiguous resource identities or incomplete cleanup. If a capability cannot
be automated, record the observed OCI limitation, its effect on acceptance
and the smallest manual action required. Resolve the exception with the
Product Owner before accepting an attended run as a substitute.

### Runner and release acceptance

The planned E.1 runner uses Terraform saved plans for declared resources
and OCI CLI for live operations and inventory. It validates the saved
plans against the approved run scope before applying them. The fixture
supplies the inputs and verified SSH host trust without interactive prompts.
The runner creates isolated state, evidence and resource identities for
each attempt and verifies teardown before the next attempt starts. The
release gate requires two successful unattended attempts with verified
cleanup after each.
[Terraform saved plans](https://developer.hashicorp.com/terraform/cli/commands/plan) ·
[OCI CLI environment variables](https://docs.oracle.com/en-us/iaas/Content/API/SDKDocs/clienvironmentvariables.htm).

```bash
cd "$(git rev-parse --show-toplevel)"
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE" --runs 2
```

`E1_FIXTURE` is the absolute path to the approved fixture outside Git.
The runner and fixture are planned E.1 deliverables. The commands below
show the native operations the runner will invoke.

### Provision and verify the Security Zone

Snapshot the disposable compartment inventory before provisioning.
Initialize a fresh local backend and apply only after checking the plan's
scope and private endpoint settings. Obtain resource IDs from Terraform
outputs and verify them against OCI inventory. Attempt to create an
otherwise valid public subnet in the lab VCN and require the specific
Security Zone policy denial. If OCI creates the probe, remove that exact
run-owned subnet and fail the test.
[OCI Security Zone enforcement](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm#deny-public-access).

```bash
terraform -chdir=infra/lab init -reconfigure -input=false -lockfile=readonly \
  -backend-config="path=$RUN_DIR/terraform.tfstate"
terraform -chdir=infra/lab plan -input=false -var-file="$TFVARS" -out="$RUN_DIR/setup.tfplan"
terraform -chdir=infra/lab show -json "$RUN_DIR/setup.tfplan" > "$RUN_DIR/setup-plan.json"
# Apply after the runner has validated the saved plan.
terraform -chdir=infra/lab apply -input=false "$RUN_DIR/setup.tfplan"
terraform -chdir=infra/lab output -json > "$RUN_DIR/outputs.json"
oci network subnet create --region "$REGION" --compartment-id "$COMPARTMENT" \
  --vcn-id "$VCN_ID" --cidr-block "$PROBE_CIDR" --display-name "public-probe-$RUN_ID" \
  --prohibit-public-ip-on-vnic false
```

### Prepare the recovery point and run failover

Write a unique guest marker over verified private SSH and flush it.
Poll for the matching volume-group replica in the standby AD. Require
`AVAILABLE` and a successful sync after the marker write. Start the
native FSDR precheck, capture its execution OCID immediately, and poll
that execution to `SUCCEEDED` before stopping the primary.
[OCI replica listing](https://docs.oracle.com/en-us/iaas/Content/Block/Tasks/list-bv-volume-group-replica.htm) ·
[FSDR precheck CLI](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution/create-failover-precheck.html).

```bash
printf '%s\n' "$RUN_ID" > "$RUN_DIR/expected-marker"
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=10 \
  -o UserKnownHostsFile="$KNOWN_HOSTS" -i "$SSH_KEY" "$SSH_USER@$PRIMARY_IP" \
  'umask 077; cat > "$HOME/.oci-lab-marker" && sync' < "$RUN_DIR/expected-marker"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$RUN_DIR/marker-written.utc"
oci bv volume-group-replica list --region "$REGION" --compartment-id "$COMPARTMENT" \
  --availability-domain "$STANDBY_AD" --all > "$RUN_DIR/replicas.json"
PRECHECK_ID="$(oci disaster-recovery dr-plan-execution create-failover-precheck \
  --region "$REGION" --plan-id "$FAILOVER_PLAN_ID" \
  --display-name "precheck-$RUN_ID" --warnings-ignored false --query data.id --raw-output)"
oci disaster-recovery dr-plan-execution get --region "$REGION" \
  --dr-plan-execution-id "$PRECHECK_ID" > "$RUN_DIR/precheck.json"
```

Verify the primary OCID belongs to this run and that its private SSH
check works immediately before the forced stop. Require OCI `STOPPED`
and a failed SSH reachability check. Record the observed outage start,
start the native Failover plan and poll the returned execution OCID.
Require `SUCCEEDED` and capture the plan and step results. Stop on
warnings, failed steps or timeout and preserve evidence.
[OCI forced stop](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/restartinginstance-stop-instance.htm) ·
[FSDR failover CLI](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution/create-failover.html) ·
[FSDR execution states](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/lifecylce-states-fsdr.html).

```bash
oci compute instance get --region "$REGION" --instance-id "$PRIMARY_ID"
oci compute instance action --region "$REGION" --instance-id "$PRIMARY_ID" \
  --action STOP --wait-for-state STOPPED --max-wait-seconds 600
# Continue after the runner confirms SSH unreachability.
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$RUN_DIR/unavailable.utc"
EXECUTION_ID="$(oci disaster-recovery dr-plan-execution create-failover \
  --region "$REGION" --plan-id "$FAILOVER_PLAN_ID" \
  --display-name "failover-$RUN_ID" --warnings-ignored false --query data.id --raw-output)"
oci disaster-recovery dr-plan-execution get --region "$REGION" \
  --dr-plan-execution-id "$EXECUTION_ID" > "$RUN_DIR/failover.json"
```

### Verify recovery, tear down and repeat

Correlate the run-owned recovered VM with the standby protection-group
membership and new instance inventory. Require exactly one match. Verify
it is running in the standby AD with a private VNIC in the expected
subnet and no public IP. Check its marker over verified private SSH and
record elapsed recovery time and observed data age where evidence
supports it. Save execution details and logs before changing the groups.
[Oracle recovery resource changes](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html) ·
[FSDR execution monitoring](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/monitor-progress-dr-plan-executions.html).

```bash
oci disaster-recovery dr-protection-group get --region "$REGION" \
  --dr-protection-group-id "$STANDBY_GROUP_ID" > "$RUN_DIR/target-group.json"
oci compute instance get --region "$REGION" --instance-id "$RECOVERED_ID" > "$RUN_DIR/guest.json"
oci compute instance list-vnics --region "$REGION" --instance-id "$RECOVERED_ID" > "$RUN_DIR/vnics.json"
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=10 \
  -o UserKnownHostsFile="$KNOWN_HOSTS" -i "$SSH_KEY" "$SSH_USER@$RECOVERED_IP" \
  'cat "$HOME/.oci-lab-marker"' > "$RUN_DIR/recovered-marker"
cmp "$RUN_DIR/expected-marker" "$RUN_DIR/recovered-marker"
date -u '+%Y-%m-%dT%H:%M:%SZ' > "$RUN_DIR/verified.utc"
```

Use native OCI operations to reconcile FSDR-created resources outside
Terraform state, in dependency order, using only verified run-owned
resource IDs. Inspect run inventory across both ADs and regional
services. Check the destroy plan against the run inventory, then apply
it and compare final inventory and Terraform state with the starting
baseline. On a failed run, preserve evidence and attempt safe scoped
cleanup. Report residual resource IDs if safe cleanup is blocked and
prevent the next attempt from starting.
[FSDR disassociation and log removal](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/disassociate-disaster-protection-groups.html) ·
[OCI FSDR CLI](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery.html) ·
[Terraform destroy planning](https://developer.hashicorp.com/terraform/cli/commands/plan#planning-modes).

```bash
terraform -chdir=infra/lab state list
terraform -chdir=infra/lab plan -destroy -input=false -var-file="$TFVARS" -out="$RUN_DIR/teardown.tfplan"
terraform -chdir=infra/lab show -json "$RUN_DIR/teardown.tfplan" > "$RUN_DIR/teardown-plan.json"
# Apply after the runner has validated the saved destroy plan.
terraform -chdir=infra/lab apply -input=false "$RUN_DIR/teardown.tfplan"
terraform -chdir=infra/lab state list
```

### Optional final exercise with a human failover trigger

After the unattended acceptance runs, the same runner can pause at the
failover trigger. It presents the standby group, plan and unique execution
name. The engineer starts the Failover plan in the OCI Console and can
observe its progress. The runner waits for the named execution, verifies
its plan, type and start time, and resumes evidence capture, recovery
checks and teardown automatically. An ambiguous execution or timeout fails
the exercise. Timings for this exercise distinguish the wait for the
human trigger from the service execution.
[OCI Console execution procedure](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/create-dr-plan-executions.html) ·
[OCI CLI execution lookup](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/disaster-recovery/dr-plan-execution/list.html).

```bash
cd "$(git rev-parse --show-toplevel)"
bash tests/integration/run-e1.sh --fixture "$E1_FIXTURE" --runs 1 --manual-failover-trigger
```

A fuller guided lab is a later backlog outcome.
[PBI-029](../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab).

## Regression and review

Use the build, smoke and unit commands above for affected changes.
Run the live path when changes can affect placement, access, replication,
plan execution or cleanup. E.1 setup and design refines fixtures,
timeouts, automatic SSH host verification and cleanup commands from
the candidate architecture. Treat actual command results as evidence
only after execution.
