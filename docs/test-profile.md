# Project test profile

Status: Accepted native build and qualification commands through E.7

This profile specifies the commands for the [E.1 candidate architecture](architecture.md)
and the acceptance checks for the [first release](srs.md#release-scope-and-acceptance).
The [accepted E.1 test specification](../progress/E.1/sprint_E.1_design.md#test-specification)
defines the cases, assertions and evidence for the sprint gates. The
[E.1 test record](../progress/E.1/sprint_E.1_tests.md) owns actual results.

E.2 extends local unit coverage with native Terraform filter
`tests/replication.tftest.hcl`. The [E.2 design](../progress/E.2/sprint_E.2_design.md)
owns its test specification and the [E.2 test record](../progress/E.2/sprint_E.2_tests.md)
owns observed qualification and regression results.
E.2 also specifies `python3 -B tests/unit/test_e2_guard.py` for offline
replica freshness and activation-lineage evidence validation. The helper is
connected to the E.2 runner; offline tests cannot qualify live integration.
Additional saved-plan and synthetic lifecycle checks select
`python3 -B tests/unit/test_e2_plan.py` and `bash tests/unit/test_e2_lifecycle.sh`.
E.2 smoke selects `bash tests/smoke/test_e2.sh`. The
[E.2 operating guide](../progress/E.2/user_manual.md) explains these commands.

## Toolchain and prerequisites

Use Terraform 1.16.1, the Oracle OCI provider 9.15.0, OCI CLI 3.63.0,
Bash, jq, Python 3.10 or later, and standard shell utilities.
`infra/lab/.terraform.lock.hcl` pins the provider and
`infra/lab/tests/unit.tftest.hcl` owns the provider-mock tests. The basic
build and smoke checks, and mock unit tests, require provider packages
and no OCI credentials.
[Oracle OCI provider release](https://github.com/oracle/terraform-provider-oci/releases/tag/v9.15.0) ·
[Terraform provider lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock) ·
[Terraform mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking).

The [E.1 operating guide](../progress/E.1/user_manual.md) defines the fixture,
approved disposable child, service access and evidence handling.

### Integration configuration

Before running an E.1, E.2, or E.3 integration command, set the API-key
profile name from your OCI configuration and the full name of the regional
**All Services** service in the approved environment. The runner passes the
same profile to OCI CLI and Terraform.

```bash
read -r -p 'OCI API-key profile: ' OCI_CLI_PROFILE
read -r -p 'Regional All Services service name: ' OCI_LAB_SERVICE_NAME
export OCI_CLI_PROFILE OCI_LAB_SERVICE_NAME
```

## Build, smoke and unit

Run these blocks in one Bash session from an OCI lab checkout. Initialize
with the backend disabled and the provider lock file read-only. Build
passes when the pinned provider initializes. Smoke passes when formatting
and validation pass. Unit uses `mock_provider "oci"` and plan-only runs
to verify distinct ADs, private subnet and VNIC settings, the required
Security Zone policy, and zero recovery resources in the E.1 plan. Cover a rejected same-AD input and a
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

Terraform evaluates the topology with a mocked OCI provider. The Python and
Bash tests exercise scope validation, instance identity, command output
and residual inventory with synthetic inputs.

```bash
terraform -chdir=infra/lab test -filter=tests/unit.tftest.hcl -no-color
python3 -B tests/unit/test_e1_guard.py
bash tests/unit/test_e1_lifecycle.sh
```

## Integration

The [E.1 operator guide](../progress/E.1/user_manual.md) supplies the fixture
and command for one unattended landing-zone smoke attempt. The runner
checks the active Security Zone, public-subnet denial when configured,
private VNIC settings and exact Run Command output from one Linux VM.
It verifies teardown against the starting inventory. The
[accepted E.1 test specification](../progress/E.1/sprint_E.1_design.md#test-specification)
owns the gate's acceptance evidence.

## Regression and review

Elaboration sprints skip Phase B regression by default. Run regression for an
Elaboration sprint when the Product Owner opts in and its entry in
[`PLAN.md`](../PLAN.md) specifies the levels. See
[P1 of the local RUP patch](../RUP_patch.md#p1-apply-the-rup-strikes-back-cycle-proportionately).

E.2 integration selects `bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --execute`
after explicit deployment authorization. The operating guide stages the protected
fixture; it must confirm an E.2-inclusive cost estimate. `--preflight` queries OCI;
`--plan-only` also validates a saved Terraform plan without applying it.
Full regression includes both Terraform test files, both Python guard suites,
the E.2 saved-plan suite, both Bash lifecycle suites, E.1 and E.2 smoke, and both
live runners. Synthetic lifecycle tests cannot qualify integration. The
[E.2 test record](../progress/E.2/sprint_E.2_tests.md) owns the exact selectors,
timestamped qualification logs, completed checks and verification limits.

Use the build, smoke and unit commands above for affected changes.
Run the live smoke path when changes can affect policy, placement, guest access or cleanup. The sprint test record distinguishes local
validation from live evidence and tracks integration and regression.

The current E.2 native test file also covers the cleanup-only Terraform
replication-disable flag. Its saved-plan tests reject any unrelated mutation
before that intermediate apply. The [current E.2 result](../progress/E.2/sprint_E.2_tests.md#current-gate-outcome)
distinguishes passing local qualification, verified automatic teardown and
the failed recovered-marker read on attempt 3. Attempt 4 returned the exact
marker, but launcher interruption required cleanup reconciliation. The detached
whole-command attempt 5 passed with original exit 0 and exact cleanup.
Full B1 smoke and B2 unit regression then passed. E.1 B3 passed with exact guest
smoke and final baseline equality after Terraform teardown;
E.2 B3 and the actual live steps passed, including original exit 0 and exact cleanup at 09:04:59 UTC. Final native export QA passed. Earlier plugin INVALID observations did not require a
reset: the original guest command subsequently succeeded.

## E.3 qualification

The [E.3 design](../progress/E.3/sprint_E.3_design.md#test-specification)
owns the scoped test specification. A1 reuses `bash tests/smoke/test_e1.sh`
for pinned-provider initialization, formatting and validation. A2 selects
`bash tests/unit/test_recovery.sh`, which initializes an isolated temporary
provider directory and runs native `tests/recovery.tftest.hcl` with mocked OCI.
Mock apply resolves computed resource references without creating cloud resources;
the default-off case uses plan. This checks topology, not service acceptance.
The native A3 runner completed two crash-recovery attempts with exact teardown
in the closed E.3 sprint; the linked results retain the original run evidence.
`Regression: none` skips all Phase B checks. The [E.3 results](../progress/E.3/sprint_E.3_tests.md)
record actual outcomes and limits. The partial manifest cannot qualify the sprint.

E.3 adds `bash tests/smoke/test_e3.sh` for native validation and read-only runner
syntax/action checks, plus `python3 -B tests/unit/test_e3_plan.py` for FSDR saved-plan
boundaries. The [E.3 guide](../progress/E.3/user_manual.md) explains the protected
read-only `run-e3.sh --plan-only` path. Its live scope/plan qualification does not
count as A3; --execute now requires the protected fixture and E.3-inclusive estimate; its
integration result is recorded in the closed E.3 test record.

E.3's `bash tests/unit/test_e3_execution.sh` selects synthetic native submission,
correlation, terminal-state, API-error and timeout checks for its native
execution helper. It does not submit an OCI request or qualify A3.

E.3 integrated qualification adds `python3 -B tests/unit/test_e3_cleanup.py`,
`bash tests/unit/test_e3_flow.sh` and `bash tests/unit/test_e3_archive.sh` for native
cleanup-plan identity, crash ordering and archive/disassociation boundaries.
A3 selects two sequential `bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --execute`
attempts with original exit 0 and verified teardown after each. The protected
fixture confirms the E.3-inclusive estimate; current sprint invocation authorizes
scoped tests. See the [current operating guide](../progress/E.3/user_manual.md#open-and-follow-the-direct-native-sequence).
The runner now supports execution; prior readiness-only descriptions identify the
previous revision. Actual integration status remains in the current test record.

E.3's [2026-12-05 scope decision](../progress/E.3/sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes Security Zone enforcement from its acceptance. The current E.3 manifest
omits the superseded effective-recipe unit selector, and the synthetic flow
suite checks the actual private landing-zone hook, wrong smoke output and failed
private-subnet checks. The native runner skips the denial probe while retaining
private guest and exact teardown criteria. This does not revise E.1/E.2 history.

E.3 also selects `bash tests/unit/test_e3_restate.sh` for guarded native
post-failover restate and terminal cleanup work requests. It exercises the real
two-peer archive/restate/disassociate order using synthetic APIs; the E.3 live
A3 record separately qualifies that path after reconciliation. See the
[accepted fold-in design](../progress/E.3/sprint_E.3_design.md#fold-in-bug-4--settle-post-failover-state-before-teardown).

## E.4 qualification

The [E.4 design](../progress/E.4/sprint_E.4_design.md#test-specification)
defines SM-1, UT-1/2 and IT-1–4. A1 selects
`bash tests/smoke/test_transitions.sh`; A2 selects
`python3 -B tests/unit/test_transition_evidence.py`. The checker reads saved
native evidence only. A3 first executes the
[direct native transition walkthrough](../progress/E.4/sprint_E.4_increment_demo.md)
on a fresh approved disposable lab, then selects
`E4_NATIVE_EVIDENCE="$E4_NATIVE_EVIDENCE" bash tests/integration/check-transitions.sh`
against its explicit protected evidence directory. The wrapper only qualifies
saved actual responses; it does not deploy or transition resources. Individual
crash-return, drill, planned-outward, planned-return and exact teardown outcomes
are required. Regression none skips all B gates. All three gates passed in E.4;
the [test record](../progress/E.4/sprint_E.4_tests.md) links original logs and
sanitized qualification receipts. Older sprint evidence remains historical.

## E.4.1 simulated operator qualification

The [E.4.1 design](../progress/E.4.1/sprint_E.4.1_design.md#test-specification)
reuses the exact E.4 native checks for a fresh Product Owner-authorized simulated
independent operator run. A1 selects `bash tests/smoke/test_transitions.sh` and A2
selects `python3 -B tests/unit/test_transition_evidence.py`. There is no project
`tests/run.sh`; the native commands above own actual execution.

A3 executes the [complete current walkthrough](../progress/E.4.1/sprint_E.4.1_increment_demo.md)
from an empty approved private child, then selects
`E4_NATIVE_EVIDENCE="$E4_NATIVE_EVIDENCE" bash tests/integration/check-transitions.sh`
against that run's protected evidence directory. The environment variable name
is the checker's existing interface; it does not select historical E.4 evidence.
All four outcomes and exact teardown are required. Regression none skips B gates.
The [E.4.1 test record](../progress/E.4.1/sprint_E.4.1_tests.md) owns results,
measurement definitions, assistance and verification limits. Simulation does not
establish independent human usability.

## E.5 unattended crash qualification

The [E.5 design](../progress/E.5/sprint_E.5_design.md#test-specification) owns
the focused crash-only experiment for PBI-034. A1 selects
`bash tests/smoke/test_transitions.sh` and
`bash infra/lab/unattended-crash.sh --check`. A2 selects
`python3 -B tests/unit/test_transition_evidence.py`, including the saved-plan
Boolean/string false and negative scope/private-endpoint checks.

A3 executes `bash infra/lab/unattended-crash.sh --execute` with the protected
runtime configuration described in the [manual](../progress/E.5/user_manual.md).
The [walkthrough](../progress/E.5/sprint_E.5_increment_demo.md) owns all 22
native stages and explains the driver before invocation. Qualify this run's
protected raw directory with
`python3 -B tests/integration/transition_evidence.py journey "$E5_NATIVE_EVIDENCE" --crash-only`
after setting E5_NATIVE_EVIDENCE to its actual completed native evidence path.
The checker is read-only and requires source/recovered/returned command bytes,
private placement, native ownership/roles/boot lineage, replica freshness,
normal protection readiness, native archive and exact teardown.
No drill or planned-round-trip evidence is required by this subset.

Regression remains none. [Tests](../progress/E.5/sprint_E.5_tests.md) owns fresh
results, retained logs and limits. E.5 A1/A2/A3 passed; its test record owns the fresh evidence and retained repairs.

## E.6 unattended planned qualification

The [E.6 accepted design](../progress/E.6/sprint_E.6_design.md#test-specification)
owns PBI-035’s focused planned-only coverage. A1 selects
`bash tests/smoke/test_transitions.sh` and
`bash infra/lab/unattended-planned.sh --check`. A2 selects
`python3 -B tests/unit/test_transition_evidence.py`, including mutually exclusive
planned/crash selector dispatch and existing native trust boundaries.

A3 executes `bash infra/lab/unattended-planned.sh --execute` with the approved
protected runtime configuration explained in the
[17-stage native walkthrough](../progress/E.6/sprint_E.6_increment_demo.md#optional-unattended-execution).
It uses the same direct native sequence, without operator interaction. Qualify
its actual completed evidence with
`python3 -B tests/integration/transition_evidence.py journey "$E6_NATIVE_EVIDENCE" --planned-only`.
The read-only checker requires both planned moves, distinct exact guest data,
private placement, current boot lineage, original ACTIVE roles, fresh replication,
normal protection prechecks, log archival and exact teardown. No crash/drill
records qualify or are required for this subset. Regression remains none.
The [E.6 test record](../progress/E.6/sprint_E.6_tests.md) owns actual outcomes
and timing; a passing local selector test cannot qualify cloud behavior.

E.6 A1/A2/A3 passed in the fresh qualified run. Eight unit tests include a complete
synthetic planned journey and eight corruption rejections. Ten additional corruptions
of private copies of actual E.6 evidence were rejected without changing the original
raw evidence or creating another cloud experiment. The linked test record retains
all timestamped gate logs, source-agent recovery and verification limits.

## E.7 unattended bucket-proof drill qualification

The [E.7 design](../progress/E.7/sprint_E.7_design.md#test-specification)
owns PBI-037 coverage. A1 selects `bash tests/smoke/test_transitions.sh` and
`bash tests/smoke/test_marker.sh`. A2 selects
`python3 -B tests/unit/test_marker_reports.py` and `bash tests/unit/test_recovery.sh`.
Mocked Terraform checks include opt-in publisher metadata and create-only proof policy.

A3 executes `bash infra/lab/unattended-drill.sh --execute` after the approved
protected runtime preparation in the [native walkthrough](../progress/E.7/sprint_E.7_increment_demo.md).
The sequencer extracts that same native journey and checkpoints private context.
It does not replace FSDR operations. After exact teardown, set E7_NATIVE_EVIDENCE
to this run's actual protected raw directory and run
`bash tests/integration/check-drill.sh`. The read-only qualifier requires
fresh exact local proofs from the original and new isolated private guest,
native Start/Stop Drill, fresh replication, unchanged roles, normal readiness,
separate proof/native log archives and exact empty baseline. Regression remains none.
The [E.7 test record](../progress/E.7/sprint_E.7_tests.md) owns observed results;
a synthetic or historical run does not qualify this sprint.

E.7 A1/A2/A3 passed with exact teardown and six actual-proof corruption rejections. Its test record retains the repaired source-reader and wrapper failures. No regression was run.

## E.7.1 minimal native experiment

[PLAN](../PLAN.md) explicitly selects YOLO/FAST, Test none and Regression none.
This documentation/Elaboration follow-up reuses the qualified E.7 setup,
publisher and native checks in a [six-stage walkthrough](../progress/E.7.1/sprint_E.7.1_increment_demo.md).
Run one fresh unattended Start Drill/Stop Drill experiment as its acceptance
evidence. Do not select E.7 automated suites or altered-report cases for this
sprint. Replica readiness, native operation and guest verification timings
remain separate. [E.7.1 results](../progress/E.7.1/sprint_E.7.1_tests.md) owns
the actual outcome and exact teardown; earlier E.7 results qualify reuse only.

## E.7.2 checkpoint qualification

[PLAN](../PLAN.md#sprint-e72---correct-the-drill-marker-freshness-checkpoint) selects Test unit and Regression none. The [accepted specification](../progress/E.7.2/sprint_E.7.2_design.md#test-specification) selects `python3 -B tests/unit/test_marker_reports.py Checkpoints`: five focused cases for immutable first proof, intermediate replica sync, fresh-process resume, fail-closed context and independent recovered report validation, plus corrected recorder extraction. The existing recovery component script entry includes this class; the sprint manifest narrows A2 to it. Native cloud operations, Terraform topology and cleanup remain unchanged and use the explicitly versioned E.7.1 evidence. No A1/A3 or Phase B is selected. [Results](../progress/E.7.2/sprint_E.7.2_tests.md) owns actual logs, demo and limits. The [current walkthrough](../progress/E.7.2/sprint_E.7.2_increment_demo.md) provides the corrected direct sequence for later native runs.
