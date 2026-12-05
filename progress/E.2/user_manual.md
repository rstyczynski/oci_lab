# E.2 operating guide

Status: Sprint E.2 and PBI-031 Done. Native A3 recovery, full regression, live
handover and final export native checks passed; closure is recorded. The current Product Owner invocation authorizes
the scoped live tests. See the current execution record in the linked test results.
The [design](sprint_E.2_design.md) owns the experiment and test specification;
the [test record](sprint_E.2_tests.md) owns results and verification limits.
The [test profile](../../docs/test-profile.md) owns toolchain prerequisites.
The [E.1 guide](../E.1/user_manual.md#prepare-the-fixture) defines the base fixture.
PBI-031 acceptance checks passed; retained receipts distinguish observed results from limits.

<a id="deployment-boundary-for-product-owner-authorization"></a>

## Authorized live test scope

Use the existing disposable direct child of rstyczynski, ocs1 and Frankfurt
AD-1/AD-2, with the retained E.1 image and E5 Flex allocation: one OCPU and
8 GB per VM. No compartment creation is needed. The read-only E.2 preflight
found an empty child, inherited active Security Zone and matching image/shape.
The validated saved plan contains nine creates: private VCN, service gateway,
route table, security list, two subnets, agent IAM policy, primary VM and its
boot volume group with standby replication. Native activation subsequently
creates one cloned group/boot volume and a temporary private standby VM.
The inherited zone and recipe are preserved. No FSDR or public IP is requested.

The current invocation authorizes these in-scope test/regression procedures,
including run-owned cleanup and recoverable retries under the canonical retry
limits. The estimate below uses three E.2 runs and one E.1 regression as its
planning basis; it is not a Product Owner-imposed attempt cap. Every attempt
starts from a verified empty baseline within the same private sandbox/shape scope.
A material resource, runtime or spending change needs reassessment.

## Cost estimate and limits

Public USD PAY_AS_YOU_GO rates retrieved on the local date 2026-12-05 from
Oracle's pricing API, updated 2026-12-03, are $0.03 per E5 OCPU-hour
([B97384](https://apexapps.oracle.com/pls/apex/cetools/api/v1/products/?partNumber=B97384&currencyCode=USD)),
$0.002 per memory GB-hour
([B97385](https://apexapps.oracle.com/pls/apex/cetools/api/v1/products/?partNumber=B97385&currencyCode=USD)),
$0.0255 per GB-month for block storage
([B91961](https://apexapps.oracle.com/pls/apex/cetools/api/v1/products/?partNumber=B91961&currencyCode=USD))
and $0.0017 per performance unit per GB-month
([B91962](https://apexapps.oracle.com/pls/apex/cetools/api/v1/products/?partNumber=B91962&currencyCode=USD)).
The [retained price receipt](tests/price_basis_20261205.json) records these inputs.
[Oracle replication pricing](https://docs.oracle.com/en-us/iaas/Content/Block/Concepts/volumereplication.htm)
charges replica storage at the lower-cost tier.

Allow one hour per attempt and at most 100 GB per boot volume for planning.
Count both E.2 VMs for that entire hour, source and activated storage at
balanced performance (10 performance units), and replica storage at lower
cost. At a 730-hour monthly divisor this is about $0.107 per E.2 attempt and
$0.052 for E.1. Three E.2 attempts plus E.1 total about $0.37 before tax and
contract differences. Use $1 as the rounded planning estimate. This estimate
does not establish a spending limit. Resource runtime or size above these
assumptions requires recalculation;
review image/volume size before apply. Residual resources continue to incur
charges. Native waits use the fixture timeout, but Terraform and delayed
cleanup can extend wall time. No chargeable resource was created by preflight.

## Stage a protected fixture

Use Bash on the documented toolchain. Locate protected settings from the last
E.1 run with cleanup-verified, or an administrator-approved fixture for the
same sandbox. The current resume verified such saved settings exist outside
Git; their private path is not copied here. Do not edit historical settings.
Within the existing authorized scope, create a new protected fixture carrying the approved
scope, accepted estimated_run_cost/cost_currency, and e2_estimate_confirmed: true.
That field confirms the estimate includes replica/clone storage and overlapping
VMs; it is not deployment permission by itself. Keep fixture and evidence
outside the checkout. The runner rechecks tenancy/profile, direct-child scope,
ADs, shape, private CIDRs and empty inventory on every attempt.

### Explanation of runner operations

The E.2 script sources the E.1 runner for read-only preflight, child locking,
native Terraform provisioning, guest Run Command and declared-resource teardown.
Four optional E.2 hooks add storage configuration, group/replica inventory,
recovery checks and native clone cleanup. Direct E.1 invocation retains its
original resource allowlist. Each action uses a fresh run directory and state.
Plan-only output is for review; execute builds and guards a fresh plan.

The protected fixture path is requested below, so no developer home path or
undefined variable is assumed. The first command only reads OCI and saves a
validated plan. It does not provision infrastructure. Expected final stages
are e2-plan-verified and preflight-verified; these were observed in the resume.

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p "Approved protected fixture absolute path: " E2_FIXTURE
bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --plan-only
```

### Execute after explicit authorization

This invocation creates resources. It writes and syncs a unique marker on the
primary using Run Command, waits for strictly newer replica metadata, activates
the group through Block Volume and launches Compute from the activated boot
volume. It checks private placement and the actual boot-volume attachment,
compares exact standby marker output, and samples the source as RUNNING before
activation and before/after the standby read. Those observations cannot prove
continuous guest availability between samples.

Use the same Bash session and staged fixture from above. Expected success
stages include e2-marker-verified and cleanup-verified. Attempt 5 passed original whole-command qualification with exact cleanup.
B1/B2 regression passed; full integration regression passed; final native presentation QA passed.

```bash
bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --execute
```

Omitting the action flag is a tested error asking for --preflight, --plan-only
or an authorized --execute. For read-only access checks without Terraform
planning, choose --preflight. No action flag grants Product Owner permission.

## Cleanup and interrupted runs

Normal and failure cleanup discover the exact run-tagged/named standby guest
and activated group in the approved child and AD. Ambiguity blocks deletion.
Group lineage identifies the sole cloned boot volume; its identity is retained
before group deletion. Cleanup terminates the temporary guest preserving that
boot volume, deletes the activated group, deletes its identified boot member,
then disables source replication through a guarded Terraform UpdateVolumeGroup
plan before Terraform destroys declared source resources using the guarded saved
destroy plan. The intermediate plan may update only the same owned group, preserving
membership and placement; every other managed resource must be no-op. Baseline resource identities are protected. The final inventory
must match the initial inventory across both ADs, including groups and replicas.

If activation is still provisioning, identity/lineage is unavailable, or an API
request has an ambiguous delayed outcome, cleanup may deliberately stop.
Preserve private state, settings, API responses and failure-cleanup.log.
Reconcile that run before another attempt. Use native OCI tools to inspect
resources; do not broaden deletion to the compartment or reuse another run's
state. A leftover lock requires investigation before removal. This version
has no automatic resume/deletion command for an old failed run.

## Local checks and handover

The Python suites verify native evidence and saved-plan boundaries. The Bash
suite checks installed CLI option parsing with help only and injects synthetic responses to test marker mismatch, stale sync, source
observations and clone cleanup. It does not contact OCI or prove recovery.
From the checkout root, this block should pass two evidence tests, four
saved-plan tests and the synthetic lifecycle assertions.

```bash
python3 -B tests/unit/test_e2_guard.py
python3 -B tests/unit/test_e2_plan.py
bash tests/unit/test_e2_lifecycle.sh
```

The [test record](sprint_E.2_tests.md) tracks required A3 and full regression.
The local P9 walkthrough/PowerPoint pair and actual developer-led live handover
passed. The [handover record](sprint_E.2_handover.md) identifies observed live steps,
final native presentation checks and the feedback opportunity. No PO reaction is invented.
The [end-to-end walkthrough](sprint_E.2_increment_demo.md) and
[19-slide presentation](sprint_E.2_increment_demo.pptx) retain the reviewed journey.
The [validation receipt](tests/handover_presentation_validation_20261205.json)
records package/import checks, visual inspection and final native acceptance.

## Current qualification and cleanup repair

The first native marker command failed on sudo and the first destroy failed
on replication-enabled deletion. Both corrections and the verified old-run
cleanup are explained in the [current test record](sprint_E.2_tests.md#native-teardown-correction-and-clean-retry--2026-12-05).
Attempt 3 timed out on the recovered-marker command and completed automatic cleanup. Expect an e2-disable-replication stage
before source destroy; no separate operator replication update belongs in the
normal path. Automatic teardown is verified; exact recovered marker and whole-command qualification passed on attempt 5. B1/B2 passed; full integration regression passed; final native presentation QA passed.
The reviewed pair has 19 slides covering the recovery failures and launcher interruption, including the guest-agent timeout. Native application inspection is verified for the final export. Full integration and actual live steps passed; current final export native check passed.

The standby launch uses the installed CLI's --subnet-id and --assign-public-ip
false options. The [third live attempt](sprint_E.2_tests.md#third-live-attempt-after-verified-cleanup--2026-12-05)
proved the corrected private launch. All three failed attempts now have verified cleanup; attempt 4 then verified exact guest-marker recovery without reset.

With six E.2 attempts including regression and one E.1 regression, the same
retained rate/runtime/storage assumptions estimate about USD 0.695, still within
the rounded USD 1 planning estimate. The [updated calculation](tests/cost_scope_update_20261205.json)
records inputs and the observed 47-GB activated boot member. This is planning
math, not an invoice or a hard Product Owner-imposed attempt cap.
