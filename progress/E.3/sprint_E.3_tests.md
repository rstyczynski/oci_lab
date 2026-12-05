# E.3 test record

## Current outcome

Sprint qualification is incomplete. Native topology mock checks and smoke
validation passed for PBI-011.1. A3 has not run: the guarded native
FSDR execution/cleanup runner is not implemented. Zero of the two required live
attempts have run. Regression gates are skipped as recorded (Regression: none).
Neither mock success nor the prior E.2 storage result establishes FSDR recovery.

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
