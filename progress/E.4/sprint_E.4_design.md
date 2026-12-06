# E.4 design and test specification

Status: Accepted — self-approved under recorded YOLO authority, 2026-12-06.

## Design

This is an Elaboration experiment extending the [E.3 native baseline](../E.3/sprint_E.3_documentation.md).
The [setup](sprint_E.4_setup.md) establishes scope and the
[SRS](../../docs/srs.md#uc-06-fail-back-after-crash-failover) owns acceptance.
Reuse the unchanged Terraform resources for provisioning. Native OCI FSDR plans
own every crash recovery, drill and planned transition. Native Block Volume and
Compute APIs perform Oracle's documented post-failover preparation. Do not apply
a normal Terraform convergence plan after FSDR has moved members: it could restore
obsolete placement. Refresh/read state and review scoped cleanup plans instead.

### PBI-018 — crash return

Provision privately, write and flush a marker, wait for a newer native replica,
precheck and STOP the source, then execute native Failover. Verify the recovered
guest using Run Command. Reset the recovered PRIMARY's attention state only for
the exact successful Failover. Reconcile the original standby: disable old group
replication, remove its original members, delete the original group/guest/boot.
Configure reverse replication on the recovered group toward the original AD and
verify the reverse replica AD and current movable member's reverse subnet mapping.
Refresh/verify affected plans or create a fresh return Switchover on the original
group. Require native precheck success before execution. Verify original group
PRIMARY, opposite STANDBY, returned private guest/marker and a newly successful
protection precheck. Evidence is not complete until all these checks pass.

### PBI-019 — drill and stop

Use native START_DRILL and STOP_DRILL plans on the standby. Verify unchanged
roles, expected drill substate, a private temporary guest in the standby AD,
exact marker, and current primary guest response during the drill. Stop through
native FSDR, verify temporary instance/group/boot removal from the exact baseline
and successful normal protection precheck. Keep the standby subnet distinct;
no public addresses, DNS change or shared application endpoint is configured.

### PBI-020 and PBI-021 — planned round trip

Create/refresh native SWITCHOVER plans on the current standby. Inspect generated
groups, execute precheck, then planned transition. Verify exchanged roles and
private destination guest/marker for PBI-020. Check reverse replica freshness and
precheck before the second planned move; verify original placement/roles, guest
and protection precheck afterward for PBI-021. Preserve each execution ID and
terminal result rather than infer success from CLI waiter exit.

## Feasibility and interfaces

[Oracle reset guidance](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/resetting-dr-configuration.html)
defines manual post-failover preparation. Native plan types include SWITCHOVER,
START_DRILL and STOP_DRILL in the installed OCI CLI 3.63.0. The installed member
update schema must be compared with the service's actual current member fields;
use native OCI raw-request if an SDK model omits a required API field, without
changing the selected technology. [Oracle plan types](https://docs.oracle.com/en-us/iaas/disaster-recovery/doc/dr-plans-type.html)
state that roles remain unchanged during drill and Stop Drill restores Active.
Current online documentation may describe a newer CLI than the installed one.
Actual service acceptance remains an experiment, not a design promise.

The small `tests/integration/transition_evidence.py` checker consumes saved native
responses and explicit expected scope. It validates mutual peers, distinct group
identity, ownership, roles, lifecycle readiness and execution correlation. It
never creates plans or substitutes for FSDR. Direct commands and native outputs
in the walkthrough remain independently inspectable under P1.4/P9.

### Testing Strategy

Test smoke/unit/integration is unchanged; Regression none skips every B gate.
A1 checks existing pinned Terraform validation plus checker syntax and installed
native transition commands. A2 exercises the new evidence trust boundaries with
synthetic native JSON. A3 is the complete actual native journey with separate
outcomes for all four PBIs and exact final teardown. It may reuse that journey
for the developer-led P9 demonstration when the direct native operations and
outputs are shown; a synthetic unit run is never a live outcome.

All affected new checks are in Phase A. No regression partition is needed.
Existing provisioning checks are selected because the experiment depends on them;
E.1/E.2/E.3 live regressions are excluded as recorded. Change to commands, checker,
fixture, ownership or topology requires fresh affected checks. Unchanged E.3
qualification is historical prerequisite evidence, not fresh E.4 integration.

## Test Specification

### SM-1 — native prerequisites

`bash tests/smoke/test_transitions.sh` runs E.3's existing pinned Terraform smoke,
compiles the new checker without writing bytecode, and verifies native CLI help
for all six drill/switchover execution/precheck actions and native plan Verify. Missing dependencies or
syntax fail the gate. Expected runtime under two minutes.

### UT-1 — peer readiness and scope

`python3 -B tests/unit/test_transition_evidence.py` accepts a mutually associated
owned PRIMARY/STANDBY pair in ACTIVE state. Reject wrong identity/compartment,
foreign owner, reversed expected role, missing/foreign peer and inactive state.
Drill explicitly requires INACTIVE/DR_DRILL_IN_PROGRESS with roles unchanged; reject
ordinary ACTIVE state as proof that a drill started.

### UT-2 — execution correlation

The same selector accepts only the exact owned plan/group/execution and expected
execution type in SUCCEEDED state; reject mismatches, FAILED, WAITING and missing
fields. This checks saved evidence, not cloud execution.

### IT-1 — crash return

Follow the direct native walkthrough. Require successful Failover, reconciled
old primary, actual reverse replica, successful return precheck/Switchover,
original AD private guest/marker, original roles and final protection precheck.

### IT-2 — isolated drill

Require primary and drill guest responses during native drill, unchanged roles,
Stop Drill success, exact temporary-resource removal and readiness.

### IT-3 and IT-4 — planned outward and return

Require two successful native Switchover executions with correlated prechecks,
private guest/marker in each destination, expected roles and reverse readiness.
All integration cases share a new disposable lab and exact final cleanup. Allow
up to four hours including setup, replica settling and teardown; no time limit
or production recovery objective is inferred. Cost planning uses E.3's conservative
hourly basis, four one-hour slots rounded to USD 2 including FSDR/log contingency;
actual billing remains unmeasured. The current invocation authorizes these
in-scope tests; a fixture flag alone does not grant authorization.

### Traceability

PBI-018 maps SM-1, UT-1/2, IT-1 and UC-06/FR-08. PBI-019 maps the same local
checks and IT-2, UC-03/FR-04/FR-06. PBI-020 maps IT-3 and UC-04/FR-05/FR-06.
PBI-021 maps IT-4 and UC-07/FR-09. Every item additionally requires native guest
response and retained material limitations. P9 requires the direct walkthrough,
manual, matching rendered/inspected PPTX and handover record before closure.

## YOLO Mode Decisions

Use direct native operations rather than add another lifecycle orchestrator.
Reuse the current private fixture's approved compartment/ADs and API profile;
keep new environment values outside committed executable defaults. The initial
read-only preflight returned original exit zero with no cloud mutation. Resolve
ordinary readiness waits and recoverable failures autonomously, retaining
original results. A technology mismatch invokes local P1.4 before replacement.

## Native member field clarification

Installed CLI and Oracle API schemas expose destinationCompartmentId and
vnicMappings for movable Compute. destinationAvailabilityDomain belongs to
File Storage members; the generic Terraform schema includes it for that type.
The volume group's replica destination provides the boot placement for this
experiment. Configure and inspect reverse replication AD plus the movable
member's return subnet; no unrecognized Compute field or raw-request is needed.
This corrects a design assumption before native member updates, preserving
the same technology and acceptance criterion.

## Exact integration selector

A3 selects `bash tests/integration/check-transitions.sh` with
E4_NATIVE_EVIDENCE set to the protected directory produced by the direct native
walkthrough. It verifies the native journey's actual saved responses, exact
execution/guest correlations, replica freshness, drill resource-baseline
restoration and final baseline/empty state. The selector performs no cloud
mutation. Its missing-evidence skeleton must fail; the native journey must
actually execute before A3 can pass. This adds an executable selector for the
already specified IT-1–4, not new acceptance criteria or a lifecycle controller.

## Protection-readiness clarification

Under the existing YOLO acceptance authority, verify that the normal native
Failover plan is usable after each return as well as the Switchover plan and
replica. Stages 17 and 22 refresh the original Failover plan on the restored
standby and require its correlated native precheck to succeed. A stale historical
Failover plan must not be hidden by a passing Switchover precheck. This makes the
existing protection-readiness criterion explicit; it changes no PBI, technology,
sprint assignment or recorded coverage. IT-1 and IT-4 include these responses.
The already required initial Failover precheck is also explicitly correlated by
the final journey checker. The clarification precedes these native operations.

## Native planned-transition retention

Inspection of the generated return execution shows the built-in Compute and
Volume Group termination groups disabled by default. Keep that native default
for this experiment. A planned move may retain its stopped source VM and volume
group after removing their DR membership. The final cleanup ledger therefore
uses every verified historical membership snapshot, not only the final pair's
members. It includes these stopped source copies and their boot volumes.
Do not confuse their intentional retention with a failed Stop Drill; the drill
must restore its own exact pre-drill resource baseline.

The unchanged rounded USD 2 planning estimate includes two small active VMs for
four hours and now explicitly allows up to five 100-GB storage copies/replicas,
plus protected OCPUs and logs. Actual allocation/runtime and retained sources
will be recorded; this is neither an invoice nor a spending cap. No extra
resource family, altered native plan group or later-sprint scope is introduced.

## Refreshed-plan verification clarification

The observed native API rejects a precheck on a refreshed plan awaiting
verification. Review each refreshed plan's built-in groups against current
member topology, run native Verify with the current ETag, then read the exact
owned plan ACTIVE before executing its precheck. This implements the existing
refresh/verify design boundary; it changes no criterion or technology.
[BUG-3](sprint_E.4_bugs.md#bug-3--refreshed-plan-requires-native-verify) retains the
first omitted-step failure and subsequent native repair.

## Drill ordering and inventory clarification

The native service permits Stop Drill plan creation only after successful Start
Drill. Create the start plan, retain the full pre-drill inventory, execute/start
and check both guests, then create and execute the Stop Drill plan. Native DR
plan and execution history is persistent metadata. Drill cleanup compares every
non-history identity exactly and retains the full inventories; the checker
verifies the projection excludes only those two resource types. Final teardown
still compares full scope, including history.
[BUG-4](sprint_E.4_bugs.md#bug-4--stop-drill-plan-creation-precedes-its-native-precondition)
preserves the rejected early plan creation and repair.

## Existing ACTIVE plans after a planned move

Native planned transitions can leave the opposite plan already ACTIVE. Inspect
its current native state before preparation. Refresh only
NEEDS_ATTENTION/NEEDS_REFRESH; review and Verify NEEDS_VERIFICATION; use an
already ACTIVE plan after reviewing its current groups and passing precheck.
Every actual refresh still requires Verify. This avoids the observed rejected
unconditional refresh without changing protection acceptance.
[BUG-5](sprint_E.4_bugs.md#bug-5--an-already-active-plan-rejects-refresh) retains
the original failed call and native-state repair.

## Reverse replica before protection prechecks

After a planned return, native reverse replication may still be PROVISIONING
while the guest and groups already pass. Wait for the exact current replica
AVAILABLE with a sync newer than the completed final write before normal-plan
prechecks. For a failed precheck, preserve its execution/logs and submit a new
precheck after correcting readiness: native Retry is not supported for precheck
executions. [BUG-6](sprint_E.4_bugs.md#bug-6--readiness-precheck-precedes-reverse-replica-availability)
retains both observed native failures and the repair.
