# E.3 operating guide

Status: Read-only readiness implemented. Native crash execution and teardown
remain under construction; this is not a complete crash-failover lab.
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
that exact saved plan. It never invokes apply. The guard checks the four FSDR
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
checks new script syntax/help and confirms --execute is rejected. The Python
suite feeds synthetic plans to the FSDR guard and changes one boundary at a time;
E.1/E.2 delegation is mocked in these tests and remains covered by the native
plan readiness check. The native Terraform wrapper uses a mocked OCI provider;
it creates no cloud resources. Run these in order, preserving original exits.
The project has no tests/run.sh, so use these exact native selectors.

```bash
bash tests/smoke/test_e3.sh
python3 -B tests/unit/test_e3_plan.py
bash tests/unit/test_recovery.sh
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
baseline requires investigation before another run. --execute and --runs fail
closed because native recovery-resource reconciliation, log preservation and
FSDR-aware destroy checks are not implemented. Existing E.2 activation cannot
stand in for FSDR. Two unattended crashes, guest marker recovery, equal teardown
inventories and the P9 presentation/walkthrough/live handover are still due.

## Explanation of execution-helper qualification

The submission helper is internal and disconnected from the executable action.
Its Bash test replaces cloud calls with synthetic native responses and verifies
success, identity mismatches, unsupported actions, API failures and bounded timeout.
It does not prove service permission or live recovery. To run this local check:

```bash
bash tests/unit/test_e3_execution.sh
```

The native crash runner and P9 presentation/walkthrough remain pending; this guide
is a readiness reference, not a completed handover.
