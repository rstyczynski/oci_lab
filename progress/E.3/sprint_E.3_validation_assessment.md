# E.3 validation assessment

Status: Security Zone prerequisite removed by Product Owner decision; fresh live
qualification pending, with no initial-release acceptance asserted.
The [SRS](../../docs/srs.md) owns requirements, the [architecture](../../docs/architecture.md)
owns technology responsibilities, the [design](sprint_E.3_design.md) owns the
experiment, and the [test record](sprint_E.3_tests.md) owns observed results.

## PBI-012 — assumptions and use-case evidence

Private sandbox and guest access: E.1's accepted 2026-12-04 result and E.2's
2026-12-05 closure establish the reviewed child/AD topology, inherited Security
Zone, private guest access and baseline-equivalent teardown for their scopes.
E.3 repeats these checks on fresh resources; prior evidence does not establish
FSDR service behavior. Current E.3 preflight and native 13-create plan passed.

Storage recovery: E.2 established newer-than-marker replication and native
activation/private marker recovery. E.3 retains a fresh marker flush timestamp
and requires strictly newer correctly identified replica metadata before crash.
Remaining evidence: the exact marker after FSDR-owned activation in both attempts.

Same-region FSDR pairing and member mapping: Oracle documentation supports the
topology; pinned-provider mock configuration and native saved-plan guards passed.
Remaining evidence: successful live group association, built-in plan creation and
precheck under actual service IAM, plus the recovered guest's native membership,
AD and private subnet. Operator read access alone is insufficient proof.

Crash validity and observable recovery (UC-02): the new code verifies the owned
primary, issues native STOP, confirms exact STOPPED identity, then invokes native
Failover and checks the private guest and exact marker independently of plan
success. Synthetic flow, API-error, identity and marker-negative tests passed.
Remaining evidence: both live attempts, including execution and guest receipts.

Resource accountability (UC-05): cleanup verifies group identities, refuses active
executions, archives object bytes before disassociation, verifies recovered member
lineage, guards source replication disable and Terraform destruction, then
compares final inventory exactly. Synthetic plan/flow/archive checks passed.
Remaining evidence: successful automatic cleanup after each real attempt and a
clean rebuild between them. Partial native recovery can expose additional cleanup
states; preserve and reconcile any ambiguous resource before a new attempt.

Independent operation (UC-01/UC-02/UC-05): the sequential qualification process
requires no intervention after its approved fixture is staged. It launches the
second attempt only after the first original exit is zero, including exact cleanup.
Remaining evidence: both original exits, observed interventions and P9 review.
No claim about a new engineer's independent walkthrough (PBI-029) is made.

## PBI-013 — evidence-linked requirements interpretation

The Product Owner removed Security Zone enforcement from E.3 acceptance;
private placement and recovery requirements remain. The SRS sandbox assumption is updated
from wholly unverified to the scope established by E.1/E.2, while FSDR remains
explicitly unverified pending E.3. Logs and receipts must distinguish native plan
success, guest command success, exact data recovery and cleanup. Readiness is
not a recovery result. Known guest-agent delays remain a distinct verification
risk rather than a reason to waive the guest check.

Record crash-started-at immediately before issuing STOP and recovery-verified-at
after the exact marker comparison. Their difference includes STOP API completion
and native/guest waits; it is a measured end-to-end interval with that basis,
not a claim of exact outage detection time. Marker-completed-at identifies the
flushed synthetic data; newer replica metadata plus exact guest bytes prove that
marker survived. They do not establish an application-wide recovery point or a
production recovery target. Report actual resource footprint/runtime and distinguish
planning estimates from invoices.

## PBI-014 — architecture readiness

Terraform remains the provisioning owner. Native Compute simulates loss, native
FSDR owns the recovery plan and runtime disassociation, Block Volume provides
replication, and Compute Run Command proves the guest result. Shell only submits
native operations and checks evidence/identity. Targeted replication disable may
update only the original owned group and its no-op dependencies; a general apply
must not restore stale protection-group membership after FSDR moves resources.

The candidate baseline cannot yet be declared stabilized: live permissions,
precheck, failover, recovered marker and automatic teardown are open. E.8 owns
Lifecycle Architecture and any Construction decision; E.3 does not advance that
milestone. Update this assessment from the actual native outcomes before marking
any assigned root PBI complete.

## Historical acceptance gap

The live effective recipe contains only a weak-SSL load-balancer control. E.1's
conditional public-subnet probe did not qualify the unconditional E.3 requirement.
The [decision record](sprint_E.3_openquestions.md) defines the administrator/PO
policy action. E.3 needs a pre-apply effective-recipe guard and fresh native denial
proof before it can qualify crash recovery. The inherited recipe was preserved.

## Current interpretation after Product Owner decision

The [2026-12-05 scope decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
supersedes the preceding acceptance-gap prerequisite. No enforcement proof is
claimed. E.3 continues with direct private-network checks and unchanged recovery,
guest-marker and cleanup criteria. Shared policy is preserved.

## PBI-013 review — scope refinement accepted

The recorded Product Owner decision removes enforcement proof only for E.3,
retaining private subnet/VNIC checks, exact guest marker recovery and cleanup.
Reviewed UC-01, FR-01, NFR-01, first-release acceptance, PBI-017 and E.3's plan
entry together: their current wording is consistent and traces to the observed
inherited-policy mismatch and explicit scope decision. The public-only denial
probe and blocking hook are absent from E.3; E.1/E.2 behavior remains unchanged.
The product vision still promises a private disposable recovery lab rather than
production assurance. This completes the PBI-013 requirements refinement review;
remaining native recovery risks belong to PBI-011/012/014/017 and are not waived.
