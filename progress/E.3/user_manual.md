# E.3 operating guide

Status: Native qualification remains in progress. Earlier attempts recovered the
private guest marker but needed cleanup reconciliation; they are not unattended
passes. The current two-attempt sequence uses the corrected post-failover guard.
The [test record](sprint_E.3_tests.md) owns actual outcomes and limits. The
[direct native walkthrough](sprint_E.3_increment_demo.md) owns the complete user
commands; the [design](sprint_E.3_design.md) owns experiment acceptance, the
[SRS](../../docs/srs.md) owns requirements and the
[architecture](../../docs/architecture.md) assigns native service responsibilities.

## Supported exercise and starting state

An OCI/Linux engineer provisions one private Linux VM, writes and flushes a
synthetic marker, waits for a newer native replica, runs FSDR prechecks, forces
the owned primary to STOPPED, executes native Failover and reads the exact marker
from the recovered private guest. The final native operations archive execution
logs and reconcile all run-owned resources to the original inventory. This is a
focused architectural prototype in one region across two ADs.

Use the approved disposable direct child, inherited active Security Zone,
AD pair from the protected fixture, and approved OCI API-key profile. The
[Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removes Security Zone enforcement from E.3 acceptance. Preserve the inherited
policy. Direct subnet/VNIC checks, exact guest marker and full cleanup remain
mandatory. Do not start another exercise while a prior run or cleanup holds the
child lock or has unverified residual resources.

## Prerequisites and protected inputs

Use Bash, Terraform 1.16.1, the locked OCI provider 9.15.0, OCI CLI 3.63.0,
Python 3.10+ and jq. The VS Code code command must be on PATH for the file-viewing
step below. The [project test profile](../../docs/test-profile.md) owns supported
toolchain and qualification settings. The
[E.1 fixture procedure](../E.1/user_manual.md#prepare-the-fixture) defines the
approved child, parent/tenancy, region/ADs, image, VM shape and one-OCPU/8-GB
allocation, private CIDRs, guest timeout and protected evidence directory.
Add e3_estimate_confirmed: true only for the already authorized E.3-inclusive
compute/storage/FSDR/log estimate. A fixture flag does not create authorization.
The current sprint invocation authorizes its scoped test deployments and cleanup.
Set the OCI profile and regional All Services name in the
[walkthrough's configuration section](sprint_E.3_increment_demo.md#configuration).

Keep the fixture, API keys, native Terraform plans/state, original OCI responses
and execution logs outside Git with restricted permissions. Use the actual
fixture and evidence paths when prompted. The walkthrough acquires the exclusive
child lock and leaves it for reconciliation when a native step fails. It obtains
resource identities from native Terraform outputs and FSDR membership; no example
OCID is a working input.

## Open and follow the direct native sequence

The walkthrough displays every material Terraform/OCI command and the bounded
polling, identity checks and inspection points around it. Its inline functions
contain the complete native operations. Terraform provisions and destroys declared
resources; OCI Block Volume replicates storage; FSDR owns Failover; Compute Run
Command writes and reads the marker. It does not require an integration test
harness to perform or inspect an operation.

The following commands position this Bash session at the checkout root and open
the maintained sequence in VS Code. Read each operation's explanation and its
actual input preparation before invoking it. Dependent walkthrough commands share
the `E3-native` Bash session, with native state and evidence retained under its demo
path. They create billable resources only after the saved native plan is reviewed.

```bash
cd "$(git rev-parse --show-toplevel)"
code progress/E.3/sprint_E.3_increment_demo.md
```

Walkthrough stages 1–2 establish actual access, inherited policy identity and
baseline inventory, then inspect and apply the isolated native plan. Stage 3
writes the guest marker and requires a strictly newer correctly identified
replica. Stages 4–5 inspect native precheck/Failover, verified primary STOP and the
private recovered guest's exact marker. Stage 6 archives logs, settles the exact
post-failover manual-restate condition, disassociates the owned pair and removes
recovery-created resources before guarded source destruction and final equality.
Stage 7 explains observed outcomes, measurements and remaining work. Its matching
deck and [handover record](sprint_E.3_handover.md) record the completed corrected
native journey and its verification limits.

## Failure, reconciliation and repeat

A precheck failure prevents primary STOP. A failed or ambiguous native submission
must be reconciled by its retained execution/work-request ID before another
submission. Native plan success alone does not establish a successful guest or
recovered data. A missing, different or unreadable marker fails independently.
Use the actual native group/step results and original guest command result.

After successful Failover, the recovered DR group can require manual restate.
Archive every execution, member and log byte first. The walkthrough allows native
same-role PRIMARY restate only for the exact owned destination, successful
Failover and intact exact execution/restate phrase, using a fresh ETag. The
observed native detail can end mid-identifier; full ownership and peer identity
come from structured fields. Unknown attention conditions require investigation.
No reverse protection or failback is configured by this cleanup preparation.

Cleanup work-request waits include failure/cancellation/attention terminal states.
Require SUCCEEDED, exact operation type and owned resource independently of the
CLI exit. Verify recovered storage lineage before deletion. Keep a failed run's
original exit; successful manual reconciliation does not turn it into an unattended
pass. Wait for native inventory convergence and exact original equality, then
release only that run's child lock. A new exercise starts with fresh state,
resources and marker. Preserve all earlier failure evidence.
Changing fixture inputs invalidates the saved create plan and its interpretation.
Reconcile existing resources using their original state and inputs first, then
start a new plan/run/marker for changed settings. An interrupted or corrected
session does not become an unattended pass.

## Cost basis and actual usage

Reuse the [2026-12-05 E.2 price receipt](../E.2/tests/price_basis_20261205.json)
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
USD 0.316. Allow one further one-hour slot for the required direct native
handover: about USD 0.133 more, bringing that three-exercise planning allowance
to about USD 0.449. Retain USD 1 as the rounded estimate. This is not an invoice
or a spending cap. Earlier failed attempts/reconciliation also consumed resources;
their retained durations are separate and no total billed spend is claimed. Confirm actual boot size, protected OCPU membership, runtime
and Object Storage footprint in live evidence; recalculate if assumptions change.
The FSDR rate and price-retrieval date are retained; no actual E.3 bill is claimed.

## Measurement and remaining limits

Measure from immediately before Compute STOP through exact recovered marker
verification. This interval includes STOP completion, native FSDR, polling and
guest-agent waits. Native command timestamps may precede host-observed completion;
no isolated cause is claimed. One flushed synthetic value does not establish an
application-wide recovery point, continuous availability or a production recovery
target. The [assessment](sprint_E.3_validation_assessment.md) distinguishes those
limits and later planned validation from the prototype's outcomes.

Automated smoke/unit and the two unattended integration attempts are supporting
qualification, documented with exact selectors in the
[test procedures and results](sprint_E.3_tests.md). Their test runner is separate
from the native user walkthrough. No later sprint, new engineer's independent
walkthrough or Lifecycle Architecture decision is completed by this guide.
