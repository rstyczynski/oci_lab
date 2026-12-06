# E.3 validation assessment

Status: two complete repaired-source unattended passes and the corrected direct
native handover passed; technical acceptance reviews pass. No initial-release or Lifecycle Architecture acceptance
is asserted. The [SRS](../../docs/srs.md) owns requirements, the
[architecture](../../docs/architecture.md) owns the baseline, the
[design](sprint_E.3_design.md) owns the experiment and the
[test record](sprint_E.3_tests.md) owns observed results. Use the
[native walkthrough](sprint_E.3_increment_demo.md) and [operating guide](user_manual.md)
for the user journey.

## PBI-012 — assumptions and use-case evidence

**Private sandbox and service permissions (UC-01).** E.1/E.2 established the
reviewed child/AD topology, private guest access and storage-recovery paths.
E.3's [first complete native receipt](tests/unattended_attempt_1_20261205.json)
adds actual same-region DR group association, generated built-in Failover plan,
FSDR precheck, service IAM operation and private recovered placement. The exact
saved-plan guard admits the declared 13-create topology and excludes changes to
shared policy. Synthetic identity/action negatives supplement this native proof;
operator read access or provider mocks alone would not establish service behavior.

**Replicated data (UC-02).** The source guest wrote and flushed a unique 37-byte
marker. Native replica identity/AD/source were checked and its sync timestamp was
strictly later than the host-observed completed write. FSDR performed the native
volume-group Failover and compute Launch groups. The destination group identified
a new running VM in the standby AD; its primary VNIC used the standby private
subnet with no public IPv4 or IPv6 addresses. Compute Run Command returned exit 0
and the exact original bytes independently of FSDR's successful execution status.

**Crash validity and repeatability (UC-02).** The workflow rereads the owned source,
issues native Compute STOP and independently confirms the exact VM STOPPED before
submitting Failover. It does not merely invoke a plan against a healthy source.
Precheck/API/identity/marker-negative tests fail closed. The first repaired-source
attempt's original exit is zero; the supervisor admits the second only after
verified cleanup and freezes the same source hashes across both. The [aggregate receipt](tests/unattended_qualification_20261206.json) verifies
both original zero exits, distinct fresh identities and markers, unchanged
source and exact cleanup between them; their two-run technical criterion passes.

**Resource accountability (UC-05).** Each complete native pass archived six FSDR
log objects with exact size checks before changing group state. Both groups were
owned peers with no active execution. The successful recovered destination's
known manual-restate condition was reset with native same-role PRIMARY update,
fresh ETag and successful owned work request; both peers reread ACTIVE before
native disassociation. Recovered compute/group/boot deletion required membership,
nonbaseline identity and original-replica lineage. A targeted Terraform update
disabled original replication without restoring moved DR members. Final state
contained zero resources and final OCI inventory exactly equaled the empty
baseline after replica termination/search propagation.

**Independent operation.** No cloud workflow intervention occurred during either
complete pass. Host idle-sleep prevention was active from admission; it is an
environment condition, not an isolated explanation for timing differences.
Both original zero exits satisfy the accepted unattended criterion. The separate
P9 handover requires direct native operations and final material review. No trial
by an engineer new to the project is claimed; that is proposed unscheduled
[PBI-029](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab).

<a id="pbi-013-review--scope-refinement-accepted"></a>

## PBI-013 — requirements refinement

The [Product Owner decision](sprint_E.3_openquestions.md#product-owner-decision--2026-12-05)
removed Security Zone enforcement proof from E.3 acceptance only. Private subnet,
VNIC, guest-marker and exact teardown criteria remain. The inherited recipe was
preserved, and no enforcement guarantee is claimed. The SRS sandbox assumption
now records established native operation and verified repeat qualification,
while preserving separate representative-engineer and release acceptance.
Reviewed UC-01, FR-01, NFR-01, first-release acceptance, PBI-017 and E.3's plan
together with the product vision: their current interpretation is consistent.
This review completed in commit 86a5bf8. Historical guard/denial-probe evidence
remains in the design, bug and decision records; its old blocking hook is
superseded, not a current deployment approval requirement.

## PBI-014 — architecture baseline and limits

The observed native path supports the accepted ownership boundaries: Terraform
provisions original infrastructure; Block Volume replicates storage; Compute
simulates primary loss; FSDR owns plan order, activation and recovered compute;
Run Command verifies guest data. Shell submits native operations and checks
scope/results. It does not replace the technologies' native orchestration.
The direct walkthrough exposes those operations independently of the test harness.

The native failures refine cleanup architecture. A successful Failover may leave
PRIMARY/NEEDS_ATTENTION and require explicit restate. A success-only waiter can
hide a failed work request; wait on terminal failure states too, then inspect
status, operation and resource. Native free-text lifecycle detail can truncate
at 255 characters: guard the intact exact execution/restate phrase together with
full structured identities, rather than a truncated trailing group ID. Fresh-ETag
same-role update, both-peer readiness and log-before-disassociation are retained
baseline constraints. Unknown attention state, active execution or ambiguous
lineage remains a stop-and-reconcile condition. The [bug record](sprint_E.3_bugs.md)
retains both failed original exits and their exact manual reconciliation; neither
is counted as a pass.

The E.3 candidate baseline now has both complete runs and awaits final review.
It addresses this one-VM initial-release crash path and identifies remaining risks
rather than implying the whole roadmap is proven. E.4 owns return/failback and
planned transitions; E.5–E.8 own the additional storage, database, endpoint and
cross-region experiments. PBI-015/016 and E.8 retain the Lifecycle Architecture
and Construction decisions. Those assignments remain Planned in
[PLAN](../../PLAN.md), and E.3 does not execute them or change release acceptance.

## Measurements, cost and interpretation

### Conclusions on Block Volume replication

The three original qualification and handover runs measured **16.9–82.8 s**
from host-observed marker write completion to OCI Block Volume's reported
`time-last-synced`. The [manual walkthrough](tests/native_handover_20261206.json)
measured **16.9 s**, [unattended run 1](tests/unattended_attempt_1_20261205.json)
measured **36.0 s**, and [unattended run 2](tests/unattended_attempt_2_20261206.json)
measured **82.8 s**. An [earlier run](tests/private_scope_live_receipt_20261205.json)
measured **109.3 s** and recovered the exact marker. Its cleanup remained unverified.

Subtract the host-observed completion timestamp from the replica's reported
sync timestamp. This measures the elapsed time between those two records.
E.3 verified the exact marker bytes after Failover. This supports the
architecture's use of asynchronous Block Volume replication for the tested
private cross-AD workload. The moment the marker became recoverable and a
workload-wide recovery point remain unmeasured.

### Recovery timing and cost

For the first complete pass, host-observed source STOP start to exact marker
verification was 487 seconds. Native precheck reported 42 seconds and native
Failover 191 seconds. The broader interval includes Compute STOP completion,
polling and guest-agent waits. Marker flush preceded STOP by about 246 seconds.
The marker was about 733 seconds old at verification. These measurements establish one
flushed synthetic value's survival, not a production recovery target or an
application-wide recovery point. Native event times can precede host observations;
no unisolated service or host cause is asserted.

The source and recovered VMs were VM.Standard.E5.Flex, one OCPU/8 GB each, and
the replica reported 47 GB. Six archived native objects totaled 50,979 bytes.
The [guide's cost basis](user_manual.md#cost-basis-and-actual-usage) uses the dated December 5
E.2 compute/storage pricing and the fresh FSDR price receipt. Its two-hour,
two-VM/two-protected-OCPU, 100-GB-volume allowance is deliberately conservative.
An additional one-hour native-handover slot takes that conservative allowance
to about USD 0.449; USD 1 remains the rounded planning estimate, not an invoice
or spending cap. Earlier failed attempts incurred additional resources and their
retained timings are separate from this qualification allowance. The pair took
59.4 minutes under its supervisor (stage spans 1,847 and 1,715 seconds); each run
used the same observed VM/replica sizes. Twelve archived objects totaled 101,958
bytes. The second recovery interval was 433 seconds, with native precheck 40 seconds
and Failover 189 seconds. The different intervals are not an isolated performance
comparison of the cleanup repair.

One region, two approved ADs, one image/shape and one synthetic file do not cover
application consistency, sustained data change, arbitrary workloads, regional
outage, failback, cross-region recovery or production capacity. Guest-agent
queuing was observed and remains a verification latency risk. Independent
engineer followability and human feedback are separate from automatic qualification
and cannot be inferred from its exit codes.

## Technical acceptance review — 2026-12-06

PBI-012 review passes: every significant E.3 assumption and UC-01/02/05 path has
native evidence or explicitly identified remaining work. Both original exits,
private placement, STOPPED source, native execution, independent guest/data proof
and exact cleanup are linked above; one-marker, agent-latency, human-followability
and later-sprint limits remain explicit. No synthetic check is presented as native
service or human evidence.

PBI-014 review passes for the E.3 architectural baseline: the architecture and
editable topology address the initial-release one-VM path, component ownership,
private service access, data freshness, verification and resource accountability.
Retain direct OCI provider resources for this validated prototype; adoption of
the published FSDR module is an unassessed optional consolidation, not a dependency
or an implied result. Remaining significant release risks and their owners are
recorded rather than hidden by the baseline decision. E.8 retains milestone and
Construction authority. The corrected [direct native handover](sprint_E.3_handover.md) also passed. P8
completion audit/commits and manager closure remain separate gates.
