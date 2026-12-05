# E.3 operating guide

Status: Integrated prototype implemented; fresh native crash qualification is
running after the Product Owner removed Security Zone enforcement from acceptance.
The earlier canceled run had exact teardown. See the
[scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05).
The [design](sprint_E.3_design.md) owns scope and tests; the
[test record](sprint_E.3_tests.md) owns actual outcomes and limits.
The [project test profile](../../docs/test-profile.md) owns toolchain prerequisites.
The [architecture](../../docs/architecture.md) assigns native service ownership.

## Prerequisites and protected inputs

Use Bash, Terraform 1.16.1, OCI provider 9.15.0, OCI CLI 3.63.0, Python 3.10+,
jq and the existing ocs1 API-key profile. Reuse the protected fixture for the
approved disposable direct child, Frankfurt AD-1/AD-2, private CIDRs, retained
Linux image and E5 Flex allocation of one OCPU and 8 GB. The
[E.1 fixture procedure](../E.1/user_manual.md#prepare-the-fixture) defines its
fields and handling. Keep fixtures, native plans, Terraform state and raw API
responses outside Git. Existing approved scope and this invocation authorize
in-scope tests; a fixture flag alone is not authorization.

## Explanation of readiness operations

run-e3.sh sources the existing E.1 scope discovery and child lock. It inventories
both ADs' instances, volumes, groups and replicas, and the regional FSDR groups,
network, bucket and policy resources. The child must match its empty/inherited
Security Zone baseline. --preflight stops after native read-only checks.
--plan-only also sets the recovery and replication opt-ins in a private copy,
initializes the pinned provider, saves a Terraform create plan, and validates
that exact saved plan. Neither readiness action invokes apply. The guard checks the four FSDR
additions and delegates the unchanged workload/storage boundary to E.1/E.2.
The shared stage/evidence prefix remains e1 for compatibility; the readiness
success stage is e3-plan-verified followed by preflight-verified.

Run the following in one Bash session from an OCI lab checkout. Supply the
already protected fixture when prompted; no secret is entered in the command.
A successful run prints its protected evidence location and success stages.
Actual observations are retained in the test record; readiness is not recovery.

```bash
cd "$(git rev-parse --show-toplevel)"
read -r -p "Approved protected fixture absolute path: " E3_FIXTURE
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --plan-only
```

## Explanation of local qualification

The smoke script initializes and validates the pinned Terraform configuration,
checks new script syntax/help and confirms --execute without a protected fixture
is rejected. The Python
suite feeds synthetic plans to the FSDR guard and changes one boundary at a time;
E.1/E.2 delegation is mocked in these tests and remains covered by the native
plan readiness check. The native Terraform wrapper uses a mocked OCI provider;
it creates no cloud resources. Run these in order, preserving original exits.
The project has no tests/run.sh, so use these exact native selectors.

```bash
bash tests/smoke/test_e3.sh
bash tests/smoke/test_e3_execution.sh
bash tests/unit/test_recovery.sh
python3 -B tests/unit/test_e3_plan.py
bash tests/unit/test_e3_execution.sh
python3 -B tests/unit/test_e3_cleanup.py
bash tests/unit/test_e3_flow.sh
bash tests/unit/test_e3_archive.sh
```

## Cost basis for the pending live exercise

Reuse the [same-day E.2 price receipt](../E.2/tests/price_basis_20261205.json)
for E5 compute, memory and storage; this is reused pricing evidence, not a
new cloud run. The [fresh FSDR receipt](tests/fsdr_price_basis_20261205.json),
retrieved from [Oracle's pricing API](https://apexapps.oracle.com/pls/apex/cetools/api/v1/products/?partNumber=B95485&currencyCode=USD),
lists USD 0.0128 per OCPU-hour (B95485). The
[Oracle billing definition](https://www.oracle.com/cloud/full-stack-disaster-recovery/pricing/)
charges protected compute whether running or stopped.

For planning, allow two attempts of one hour each; conservatively count two
one-OCPU/8-GB VMs and two protected OCPUs for each entire hour. Use two 100-GB
balanced boot volumes and one 100-GB lower-cost replica per attempt and a
730-hour monthly divisor. Compute/memory is USD 0.092 per attempt; storage is
about USD 0.0151; FSDR is USD 0.0256. Two attempts total about USD 0.2655.
Add USD 0.05 as an unpriced log-storage/request allowance, giving about
USD 0.316; retain USD 1 as the rounded planning estimate. This is not an invoice
or a spending cap. Confirm actual boot size, protected OCPU membership, runtime
and Object Storage footprint in live evidence; recalculate if assumptions change.
The FSDR rate and price-retrieval date are retained; no actual E.3 bill is claimed.

## Recovery and known limits

Readiness creates no infrastructure to tear down. Its child lock is released
on normal exit. On failure retain the protected directory and inspect the failing
stage and logs; do not remove another active run's lock. A lost lock or unexpected
baseline requires investigation before another run. --runs is rejected: each --execute invocation owns one attempt. Native crash
execution now requires a fixture confirming e3_estimate_confirmed: true. Existing E.2 activation cannot
stand in for FSDR. Two unattended crashes, guest marker recovery, equal teardown
inventories and the P9 presentation/walkthrough/live handover are still due.

## Explanation of execution-helper qualification

The submission helper is internal and now connected to the integrated --execute action.
Its Bash test replaces cloud calls with synthetic native responses and verifies
success, identity mismatches, unsupported actions, API failures and bounded timeout.
It does not prove service permission or live recovery. To run this local check:

```bash
bash tests/unit/test_e3_execution.sh
```

Native crash qualification and P9 presentation/walkthrough remain pending; this guide
is a readiness reference, not a completed handover.

## Explanation of integrated native execution and teardown

The --execute action uses the same protected scope discovery, child lock and
saved-plan create guard. It writes and syncs a unique marker through Run Command,
requires a strictly newer replica sync, runs the native FSDR precheck, verifies
the owned primary identity, issues Compute STOP and confirms STOPPED. It executes
the native Failover plan, identifies the recovered guest through protection-group
membership and verifies private AD/subnet, guest command and exact marker bytes.
This helper submits native FSDR operations; it does not implement recovery steps.

Cleanup retains both groups' membership and native execution results, refuses
active executions, downloads log objects and checks byte counts before native
FSDR disassociation. It removes only nonbaseline recovered members with verified
scope and replica lineage. It removes archived log objects, disables original
replication through a targeted guarded Terraform update, and lets the shared
Terraform destroy/final-inventory check remove declared resources. Ambiguous
resources or missing lineage stop cleanup and preserve evidence for reconciliation.
The current native results, including any failure, are in the test record.

Use the same Bash session and approved protected fixture. Its rounded estimate
must include compute, storage, FSDR and logs, with e3_estimate_confirmed: true.
The current invocation authorizes these scoped live tests and cleanup. Two
sequential invocations exercise independent rebuilds; the first command must
succeed and show cleanup-verified before the second starts. The automated
qualification driver enforces this rule and retains each original exit status.
These are the actual test commands; live results remain pending until observed.

```bash
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --execute
bash tests/integration/run-e3.sh --fixture "$E3_FIXTURE" --execute
```

An optional TF_PLUGIN_CACHE_DIR may point to a native provider cache already
populated with the pinned provider. Terraform still uses the read-only lock file
and validates packages natively. This avoids redundant downloads without sharing
Terraform state or removing per-attempt isolation. Leave it unset to use native
provider installation. The sequential test process retains state and raw outputs
outside Git; do not launch another run while it holds the child lock.

The [draft handover walkthrough](sprint_E.3_increment_demo.md) organizes the user
journey; its live results, matching deck and P9 review remain pending.

## Security Zone scope decision

The [Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes Security Zone enforcement from E.3 acceptance. The runner skips the
blocking effective-recipe guard and public-subnet denial probe. It still checks
private subnets, zero public guest endpoints, primary ownership, exact smoke
output, native recovery and full teardown. Shared tenancy policy is unchanged.
Read-only scope discovery retains the inherited zone's baseline identities.

The canceled run was cleaned up at 21:12:31 UTC with no residual OCI identities;
it does not count as a successful attempt. Resume with two fresh sequential
complete attempts using the previously approved protected fixture and estimate.
The current source normalizes native Object Storage list formats and retains
every log object with size verification before disassociation.
