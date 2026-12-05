# E.3 test record

## Current outcome

Current scope was revised by the [Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05):
Security Zone enforcement is excluded and no administrator policy change is
required. The first attempt and policy-rejection results below are historical.
Fresh ordered A1 smoke and A2 unit gates passed. A3 native qualification is
running; both complete crash-recovery outcomes remain unverified.

### Historical checkpoint before the scope revision

Sprint qualification is incomplete. The integrated runner passed local A1/A2.
The first native attempt provisioned the guarded topology, then was stopped before
crash because its inherited Security Zone cannot enforce required public-network
rejection. Cleanup verified exact initial/final OCI inventory equality at
21:12:31 UTC; the cleanup lock is released. No second attempt or recovery passed.
The new pre-apply guard rejects this recipe without provisioning. See the
[policy decision](sprint_E.3_openquestions.md). Regression remains none.

## Artifacts

[Initial plan-only test](tests/red_topology.log) records unresolved computed
conditions. [Mock apply red test](tests/red_topology_apply.log) isolates the
missing explicit destination AD; default-off passed. Final smoke and unit gate
logs and exit receipts are added below after observed completion.

## Remaining criteria

PBI-011 remains under construction until the native execution path is runnable.
PBI-012 needs the significant-assumption assessment; PBI-013 needs evidence-linked
requirements review; PBI-014 needs a baseline review against initial-release risks.
PBI-017 still requires Security Zone enforcement, plan readiness, forced primary
loss, native plan execution, private guest and exact marker in two clean rebuilds
with verified teardown. These are all unverified for E.3.

## Observed qualification

A1: `bash tests/smoke/test_e1.sh` exited 0; pinned provider init,
recursive formatting, configuration validation and existing CLI syntax/help passed.
[A1 log](test_run_A1_smoke_20261205_204730.log).
A2: `bash tests/unit/test_recovery.sh` exited 0 after A1 completion;
two native Terraform mock cases passed, zero failed.
[A2 log](test_run_A2_unit_20261205_204812.log).
An earlier concurrent [development check](tests/green_topology_development.log)
also passed; it is not the ordered gate receipt. No live service was called.
[Exit receipt](tests/qualification_receipt_20261205.json).

A3 is pending, not passed or exempt. Phase 5, live demonstration and closure
have not run. The manager's ten-minute YOLO invocation limit bounds this run;
retain the verified child and resume construction of PBI-011.2. No external
access failure or additional Product Owner permission has been established.

## Saved-plan qualification — 2026-12-05

PBI-011.3 passed. [A1](test_run_A1_smoke_20261205_205102.log) exited 0.
Ordered [A2](test_run_A2_unit_20261205_205150.log) exited 0: four Python plan-boundary
cases (including individual mutation subcases) and two native Terraform mock cases
passed. The [red test](tests/red_saved_plan_20261205.log) failed on the missing
E.3 guard before implementation; [development green](tests/green_saved_plan_development_20261205.log)
then passed. The [native plan receipt](tests/plan_readiness_receipt_20261205.json)
records original exit 0 at 20:53:18 UTC, complete saved resource actions, plan hash,
empty/inherited-zone baseline and exact success stages. Raw inputs, plan, API
responses and private directory locator remain outside Git. No OCI mutation ran.
Readiness proves operator read access and configuration planning, not FSDR create
or service-principal permissions. The pagination warning came from the bounded
Run Command API-access probe; resource inventory uses --all and checked search
pagination. A3 still has zero attempts and cannot be qualified by this readiness
result. --execute rejection is intentional and tested.

## Submission-helper qualification — 2026-12-05

PBI-011.4 passed its focused ordered [A1](test_run_A1_smoke_focused_20261205_205800.log)
and [A2](test_run_A2_unit_focused_20261205_205800.log), original exits 0. UT-3
exercised two native-response success paths and nine rejection paths, including
API errors; all cloud functions were synthetic overrides. The
[red skeleton run](tests/red_execution_20261205.log) failed before the helper
existed; the [development check](tests/green_execution_development_20261205.log)
then passed. Installed CLI help is retained for
[Failover](tests/cli_create_failover_help_20261205.txt) and
[precheck](tests/cli_precheck_help_20261205.txt).
The [redundant smoke rerun](test_run_A1_smoke_20261205_205620.log) was interrupted
during provider installation; do not count it as a pass. Graceful termination
did not complete; the owned download process was killed. No apply was attempted.
`git diff 02a2834 --exit-code -- infra/lab` passed: native configuration evidence
from that commit remains applicable to unchanged Terraform sources. The focused
checks qualify the new Bash helper only. Whole-sprint A3 is still unrun.

## Resume boundary

02a2834 durably completes PBI-011.3. PBI-011.2 is under construction; all root
assigned PBIs remain incomplete. The next useful work is native recovery-resource
cleanup plus integration of crash and guest verification, then two live runs and
P9 handover/closure. No operator permission or external access blocker has been
established. Current work is bounded by the pinned manager's YOLO invocation
limit; retain state and continue implementation on resume. No session archive
is required by the current project rules. No sprint closure is recorded.

## Integrated native qualification started — 2026-12-05

Fresh [A1](test_run_A1_smoke_20261205_210240.log) completed with original exit 0:
native pinned-provider initialization, formatting/validation and runner checks.
Fresh ordered [A2](test_run_A2_unit_20261205_210250.log) completed with original exit 0:
four plan Python tests, three cleanup Python tests, native execution/flow/archive
shell checks and two native Terraform mock cases. The new
[cleanup red run](tests/red_cleanup_20261205.log) failed before the cleanup guard
existed; the [flow development check](tests/green_flow_development_20261205.log)
passed after integration and is not represented as a failing red run.

The current invocation authorizes the same scoped live deployment/cleanup.
A new private fixture reuses the approved settings and confirms the E.3-inclusive
USD 1 estimate. A detached native sequence started at 21:03:29 UTC. It preserves
original per-attempt and whole-pipeline exit files and immutable source hashes;
attempt 2 starts only after original exit 0 from attempt 1. The native create
plan was freshly guarded at 13 creates. Source VM, private network, log bucket,
scoped agent policy and standby DR group provisioning were observed. Qualification
has no completed run yet. The [live receipt](tests/live_qualification_receipt_20261205.json)
identifies observed state and the protected resume locators without copying OCIDs,
credentials or native state into Git. Do not start a parallel test in that child.

The integrated implementation and [validation assessment](sprint_E.3_validation_assessment.md)
remain uncommitted pending PBI-011.2 completion and P8 audit. Its accepted criterion
still requires two complete attempts; do not mark it or any root PBI complete
from provisioning success or a launcher exit. Source files are frozen during the
native sequence; reconcile any failed/active run before editing the live source.

## Effective Security Zone blocker

Native inspection found that the inherited ACTIVE recipe contains only
`deny load_balancer_with_weak_SSL_communication`. Its absence of deny_public_subnets
is accepted in E.1's narrower scope, but does not satisfy E.3's UC-01/NFR-01/PBI-017.
The qualification process group received TERM at 21:07:24 UTC before native
precheck or primary STOP; its failure cleanup started immediately. Attempt 2 did
not start. Original normal-exit files are not synthesized for this externally
terminated sequence; the cancellation and actual cleanup evidence are retained.
Do not treat the launcher's exit or native provisioning as sprint acceptance.
Shared inherited-policy changes require the concrete decision in the linked record.

## Reconciled outcome and prerequisite fix

The [native receipt](tests/live_qualification_receipt_20261205.json) records the
observed cancellation, zero successful full attempts, no second attempt, no primary
STOP/Failover, exact final baseline equality and released lock. Terraform destroyed
12 declared resources after native disassociation removed the plan. The transient
replica residual cleared before cleanup-verified at 21:12:31 UTC. No normal original
exit-zero receipt is invented for the externally terminated process group.

The [read-only preflight receipt](tests/effective_policy_preflight_receipt_20261205.json)
records original exit 1 at the new effective-recipe stage, as expected: missing
deny_public_subnets, no Terraform init/apply/state, and no policy mutation. The
[observed recipe rejection](tests/observed_policy_rejection_20261205.log),
[policy red skeleton](tests/red_effective_policy_20261205.log) and
[development positive/negative check](tests/green_effective_policy_20261205.log)
retain the guard evidence. Fresh [preliminary A1](test_run_A1_smoke_20261205_211310.log)
and [A2](test_run_A2_unit_20261205_211310.log) passed. Final post-normalization
[A1](test_run_A1_smoke_20261205_211430.log) and
[A2](test_run_A2_unit_20261205_211430.log) both completed with original exit 0. Nine Python tests, two native Terraform
mock cases and all three synthetic shell suites passed. A3 remains blocked by actual effective policy, not waived or passed.

PBI-011.5 delivers the pre-apply prerequisite check. Shared integrated code is
included with that first dependent increment under P8; PBI-011.2 and all root PBIs
remain incomplete. Full FSDR precheck/crash/recovery/guest/marker evidence, two clean
attempts, final requirements/architecture review and P9 handover/closure remain due.

## Current method context

Execution started at method 2.6.1, 54556d07243e0d6a71c5bd598e47136d7b8e14a0.
A concurrent external update made method 2.7.0 visible at
34bcb07491218282e8c10ea0037832a0d086743d near this audit. Reviewed its changed
manager/sprint rules; absent Speed/Time limit now resolve to NORMAL/none, retaining
this existing sprint's explicit smoke/unit/integration tests and Regression: none.
No mode, scope, coverage, method source, adapters or method adoption files were
changed by this E.3 work. Method adoption changes are excluded from its commit.
The external policy blocker and verified outcomes are independent of that update.

## Scope-revised qualification — 2026-12-05

The Product Owner removed Security Zone enforcement from acceptance. UT-5's
[red hook check](tests/red_private_scope_20261205.log) failed in the old inherited
Security Zone landing hook; the new E.3-specific hook passed the current flow
suite, including wrong-smoke and public-subnet rejection. This supersedes UT-7
as an E.3 acceptance selector; its earlier results remain historical.

Fresh ordered [A1 smoke](test_run_A1_smoke_20261205_212148.log) and
[A2 unit](test_run_A2_unit_20261205_212148.log) both returned original exit 0.
The [local receipt](tests/private_scope_local_receipt_20261205.json) lists every
selected command. A2 includes native topology mocks, saved-plan and cleanup
Python suites, execution, private-smoke/crash-flow and log archive shell suites.
Regression remains none. The approved protected fixture and USD 1 planning
estimate are reused for two fresh sequential native attempts; raw logs and state
remain outside Git at the locator `/private/tmp/oci-lab-e3-resume.path`.
The second attempt starts only after the first runner returns original exit 0,
including exact baseline-equivalent teardown. Current native outcome is pending;
no crash/recovery or completed sprint is inferred from launch.

## Current resume — scope review and active native attempt

The recorded Product Owner scope decision resolves the historical Security Zone
blocker. Rechecked the current plan/backlog/SRS, installed adapters and visible
2.7.0 method. Effective settings remain YOLO NORMAL, no time limit, Test smoke/
unit/integration and Regression none. No extra activation/deployment confirmation
is needed. No session-history archive is required by current policy.

The retained scope-revised A1/A2 logs at 21:21:48 UTC both have original exit 0;
the [receipt](tests/private_scope_local_receipt_20261205.json) names exact selectors.
The detached sequence at `/private/tmp/oci-lab-e3-resume.path` is already active;
this invocation resumed observation rather than starting a duplicate. Its source
hashes match the current code. First-attempt private source smoke passed at
21:29:05 UTC after the API initially reported ACCEPTED and the plugin reported
RUNNING. The source returned exact expected bytes without reset. Marker write
is in progress. This is diagnostic timing, not an isolated cause or recovery pass.

PBI-013's [requirements review](sprint_E.3_validation_assessment.md#pbi-013-review--scope-refinement-accepted)
passed against the explicit decision and accepted private-lab vision. Its applicable
checks are consistency, link/anchor validation and the retained local source tests;
A3 qualifies the separate recovery outcomes and remains pending. No root-PBI or
sprint completion beyond this requirements refinement is inferred.
