# Deferred cross-AD failover prototype design

Status: Historical E.1 design carried forward for E.2 storage and E.3 FSDR review. See the [current E.1 landing-zone design](sprint_E.1_design.md).

The Product Owner subsequently directed that all E.1 lab infrastructure
be disposable and guest checks use OCI Compute Run Command. This
supersedes the original access decision. The lab
uses a disposable service gateway, zero guest ingress, and a scoped agent
policy. Live validation will verify that the agent can execute on both
guests through the regional Oracle Services Network. The outage timing
starts when OCI reports the primary `STOPPED`.

The [E.1 setup](sprint_E.1_setup.md) records the sprint scope and read-only OCI discovery. The [SRS](../../docs/srs.md#release-scope-and-acceptance) owns acceptance, the [candidate architecture](../../docs/architecture.md) owns the starting topology, and the [test profile](../../docs/test-profile.md) owns the planned command interface.

## Sandbox and feasibility

Use the `ocs1` CLI and Terraform authentication profile. The confirmed tenancy-level compartment `rstyczynski` is the experiment parent. Proposed deployment scope is one dedicated disposable child under that parent, provisioned or designated by the administrator. Two acceptance runs rebuild their workload in the same child using different run IDs and independent Terraform state. Apply the Security Zone to the child only. OCI can replace existing Cloud Guard targets when a zone is created, so check the child for existing resources, subcompartments and targets before any change. Treat the parent and its other resources as outside the fixture's mutation scope. [Oracle Security Zone creation and Cloud Guard behavior](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/create-security-zone.htm).

Use Frankfurt (`eu-frankfurt-1`), AD-1 as primary and AD-2 as standby,
subject to capacity and supported image. Keep the Cloud Guard reporting
region independently verified. The fixture supplies tenancy and child
scope, regions, ADs, shape, image, isolated CIDRs and a cost estimate.
Terraform creates the VCN, private subnets, Security Zone and policy,
service gateway and workload under the child. Preflight resolves the
regional OCI services destination and checks Run Command API visibility.
The existing tenancy-level access for `ocs1` and Cloud Guard are control
plane prerequisites. [Cloud Guard reporting region](https://docs.oracle.com/en-us/iaas/Content/cloud-guard/using/settings-view-report-region.htm).

## PBI-011 — Executable prototype

### PBI-011.1 — Provision and prove the private sandbox

Parent PBI-011. Build the `infra/lab` Terraform root with the approved toolchain and provider lock. Terraform owns the recipe, zone, VCN, two private subnets, zero-ingress security rules, service gateway, disposable agent policy and the primary VM. Use the reporting-region provider for the recipe and zone and the workload-region provider for the VCN and VM. Make workload creation depend on activation of the zone. Preserve scoped state and saved plans outside Git. The runner must fail before applying if the resolved child, region or planned resource scope differs from the approved fixture or if a planned resource's safety-critical attributes cannot be established.

The custom recipe requires Oracle's compute public-exposure policy, which denies public IP assignment, public subnet placement and public VNIC attachment for zoned instances. It also requires the public-subnet, public-load-balancer and public-database controls. The VCN uses IPv4 only. Terraform creates the Security Zone before the VCN. Check the recipe and zone, then submit an otherwise valid public-subnet probe with a dedicated nonoverlapping CIDR. Require a denial attributable to the Security Zone policy. If OCI creates the probe, remove that exact run-owned resource and fail the run. Acceptance evidence includes the validated plan, deployed recipe, policy-specific denial and private VNIC inspection. This child has no prototype dependency. [Oracle Security Zone policy catalog](https://docs.oracle.com/en-us/iaas/Content/security-zone/using/security-zone-policies.htm#deny-public-access) · [Terraform OCI security recipe](https://docs.oracle.com/en-us/iaas/tools/terraform-provider-oci/latest/docs/r/cloud_guard_security_recipe.html).

### PBI-011.2 — Prepare cross-AD protection

Parent PBI-011. Depends on PBI-011.1. In the same Terraform root, give the source boot volume group a same-region replica in the standby AD. Configure the paired protection groups, add the source VM as a moving instance, map its VNIC to the standby private subnet and put the native Failover plan on the standby group. Use direct provider resources and verify pairing, member placement and generated plan steps before enabling failover.

Enable the Compute Instance Run Command plugin on the supported image.
The disposable policy allows each instance principal in the child to
receive and report only its own commands. The agent uses outbound HTTPS
to OCI services through the disposable service gateway. Run Command
writes and reads a synthetic marker as `ocarun` and records command ID,
target instance ID, lifecycle state, exit code and exact text. Oracle
retains inline script text and command response for seven days. The
runner uses synthetic content. [OCI Run Command](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm) · [OCI Run Command IAM](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/instances.htm#instances__run_command).

### PBI-011.3 — Execute crash failover and verify recovery

Parent PBI-011. Depends on PBI-011.2. The Bash integration runner at `tests/integration/run-e1.sh` uses OCI CLI for native actions and retains the returned resource and execution IDs in a run ledger. Write and flush the unique synthetic marker with Run Command. Poll the matching standby replica for `AVAILABLE` and a successful sync after the marker write. Run and poll the native failover precheck by its returned execution OCID. Require a successful precheck and a reachable, run-owned primary immediately before the forced stop.

Use OCI Compute to stop that primary, verify `STOPPED` and record when this state is observed. Start the native standby Failover plan, track its returned execution ID and record its steps and outcomes. FSDR owns volume activation and VM recreation. Identify a single recovered VM from protection-group membership and new OCI inventory. Verify its AD, running state, expected private subnet, absence of a public IP, successful Run Command on the recovered instance OCID and exact marker content. Record the time at verified recovery and the recovered marker timestamp as an observation of test-data age. State clock, polling and sample limitations. Acceptance evidence is the sequence of native execution outcomes, guest and marker checks and timing observations. A failed operation or ambiguous identity stops the sequence. [Oracle FSDR prechecks](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/prechecks-disaster-recovery.html) · [OCI replica sync field](https://docs.oracle.com/en-us/iaas/tools/python/latest/api/core/models/oci.core.models.VolumeGroupReplica.html) · [Oracle FSDR execution monitoring](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/monitor-progress-dr-plan-executions.html).

### PBI-011.4 — Reconcile, tear down and rebuild

Parent PBI-011. Depends on PBI-011.1 for ownership and PBI-011.3 for recovery-created resources. Snapshot the initial child inventory across both ADs and applicable regional services. Save native execution results and relevant logs before disassociation. Reconcile recovered instances, volumes, attachments, group memberships, plan artifacts and console captures using resource relationships and exact verified OCI IDs. Terraform owns declared resources. Use native OCI actions for run-owned resources created by FSDR or by the acceptance probes and omitted from Terraform state.

Verify the saved destroy plan against the run's approved scope and state provenance. After teardown, verify that inventory matches the initial baseline and Terraform has no remaining run resources. Failed and interrupted executions retain the ledger and evidence. Cleanup uses the same ownership checks, reports residual resource IDs and blocks the next run when scope or cleanup is unresolved. Acceptance evidence is the paired inventory, state verification and second run started only after clean teardown. [Oracle post-failover resource changes](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html) · [Oracle protection-group disassociation](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/disassociate-disaster-protection-groups.html) · [Terraform saved plans](https://developer.hashicorp.com/terraform/cli/commands/plan).

## PBI-012 — Validate architectural assumptions

Separate the results for scoped setup and enforcement, cross-AD replication, plan readiness and execution, target placement, guest command success, marker verification and cleanup. Retain sanitized OCI results, the relevant service or test stage, timing basis, intervention, and observed resource use for each attempt. A failed validation records the observed limit, its effect on acceptance, and the smallest next investigation. Evidence depends on the PBI-011 prototype and IT-1.

## PBI-013 — Refine use cases and requirements

Compare IT-1 evidence with UC-01, UC-02, UC-05 and their linked requirements. Review any interruption, recovery or cleanup gaps exposed by the run, including engineer intervention. Change the SRS where the evidence supports a change and record the affected requirement, case, observation and decision. Retain remaining work when the evidence is inconclusive. This review depends on PBI-012.

## PBI-014 — Stabilize the architecture baseline

Use PBI-012 evidence to review the sandbox boundary, Terraform and FSDR ownership, Run Command behavior, replica timing, supported cleanup and observed cost footprint. Update the candidate architecture with confirmed findings and record unresolved assumptions with their next validation step. The Elaboration-wide Lifecycle Architecture assessment remains assigned to E.7.

## PBI-017 — Rehearse the private cross-AD crash

Use PBI-011 to execute the two unattended trials under identical approved conditions, with distinct identities and verified cleanup after both. Capture each release check separately for each run. After acceptance runs, the optional mode pauses at the failover trigger, lets the engineer start the native plan in the OCI Console, discovers the uniquely named execution in the standby group, and resumes verification. The optional mode records operator wait time separately. Any required manual substitute for unattended acceptance needs a Product Owner decision. [PBI-017 criterion](../../BACKLOG.md#pbi-017-rehearse-cross-ad-crash-failover-in-a-private-lab).

### Testing Strategy

#### Recommended Sprint Parameters

Keep smoke, unit and integration for new work and regression. Smoke catches build and syntax errors before behavioral tests. Unit checks Terraform placement and local runner safety decisions without OCI. Integration verifies the OCI behavior that mocks cannot establish. Run the full applicable suite after changes to the prototype. Rerun the affected live journey when placement, access, replication, plan execution or cleanup changes. E.1 establishes the first executable regression baseline.

#### Unit Test Targets

Use Terraform's OCI mock provider for distinct ADs, private subnet and VNIC settings, boot volume replica placement and standby mapping. Test the runner against synthetic saved plans and OCI responses for mismatched scope, stale replicas, ambiguous instances, timeouts and residual resources.

#### Integration Test Scenarios

The main scenario needs the approved child, Cloud Guard, two ADs with capacity, scoped OCI access and verified private routing. Run two complete attempts with cleanup gates. The optional operator-trigger exercise uses the same setup. Measure elapsed time and replica wait during the first rehearsal before publishing a runtime estimate.

#### Smoke Test Candidates

Initialize the pinned provider without an OCI backend, verify Terraform formatting and configuration, and check shell syntax. These checks are local and should take seconds after provider installation. They catch failures that would prevent reliable plan testing.

## Test Specification

Test and regression levels are smoke, unit and integration. Mode is managed. Cases below are specifications pending approval and execution.

### SM-1 — Local build and syntax

Target the `infra/lab` root and `tests/integration/run-e1.sh`. With the pinned provider installed from the checked-in lock, run the profile's backend-disabled initialization, formatting and validation checks, plus `bash -n` on the runner. Require successful exit from all commands. See the [build and smoke commands](../../docs/test-profile.md#build-smoke-and-unit).

### UT-1 — Terraform topology and rejection tests

Target `infra/lab/tests/unit.tftest.hcl`. Mock the OCI provider. A valid two-AD plan must show private subnet and VNIC settings, the standby replica placement and moving VNIC mapping. Same-AD inputs or a public workload setting must fail validation before apply.

### UT-2 — Runner scope, progress and ownership checks

Target the E.1 runner's local tests with synthetic OCI CLI responses and saved-plan JSON. A valid scoped plan and unique action target advance. Unknown critical attributes, an unexpected region or compartment, an unrelated OCID, a stale replica sync, a mismatched host key, a timed-out execution, ambiguous recovery or leftover resources must return nonzero at the responsible stage and preserve the evidence already collected. Assert that an unsafe case never triggers its blocked action or starts a second run.

### IT-1 — Two unattended crash-failover attempts with teardown

Target `tests/integration/run-e1.sh` with the approved fixture and `--runs 2`. Capture the starting inventory and cost estimate, provision the zone and private primary, and verify a policy-specific probe denial. Check primary host identity, write and flush a marker, wait for a fresh standby replica and pass prechecks. Force the verified primary to stop. Require native plan success, a uniquely identified private standby VM in the intended AD and subnet, verified Run Command execution, and matching marker bytes. Collect evidence before disassociation and require baseline inventory and empty run state after each attempt. Keep stage outcomes and time measurements for both attempts.

### IT-2 — Optional human trigger

Run the same journey with `--runs 1 --manual-failover-trigger` after IT-1. Confirm the runner pauses with the expected plan and execution name, correlates exactly one operator-triggered native execution and finishes verification and teardown. An ambiguous execution or timeout fails the exercise.

### Traceability

**PBI-011** and its children use SM-1, UT-1 for provisioning and protection, UT-2 for runner decisions, and the matching IT-1 stages for live evidence. **PBI-012** uses IT-1 results and UT-1/UT-2 to distinguish configuration and logic assertions from service behavior. **PBI-013** and **PBI-014** require linked review decisions from IT-1 observations. **PBI-017** requires both IT-1 attempts, with IT-2 covering the optional operator exercise.

## Product Owner decision

The Product Owner approved the design and authorized implementation using `ocs1` and a dedicated disposable child under `rstyczynski`. The Frankfurt AD pair and Run Command delivery and guest execution remain subject to live verification.
