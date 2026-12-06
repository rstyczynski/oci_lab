# Sprint E.7 — Validation assessment

## PBI-037 outcome

The fresh private native drill recovered the exact 37 local marker bytes. Both
guests published fresh reports during the drill; a further primary report was
created after the drill guest's exact-data comparison. The native inventory
confirmed both guests RUNNING in their approved private placements. Stop Drill
removed the temporary resources, restored original protected membership and
ACTIVE roles, and passed normal protection readiness. The complete lab returned
to its exact empty baseline. [Native receipt](tests/native_run_receipt.json),
[tests](sprint_E.7_tests.md) and [timing evidence](tests/timing_breakdown.json)
retain qualification and measurement boundaries.

## Conclusions

**Local boot publication works in this observed topology.** The source created
and fsynced the marker only in the original AD; a strictly newer replica sync
protected it. The isolated guest inherited the enabled publisher and exact file.
Native OCI SDK publication over the service gateway provided verification
without Run Command. This supports the accepted [UC-03 architecture](../../docs/architecture.md#native-technology-responsibilities)
for the approved Oracle Linux image and this region/AD pair. Default lab behavior
remains unchanged unless the optional publisher is enabled.

**Primary availability has checkpoint evidence.** Fresh exact source reports,
including one after the drill guest comparison, and both RUNNING placements
support availability at the observed checkpoints. They do not prove continuous
application availability, transaction consistency or an application recovery
objective. The publisher is trusted guest code whose IMDS identity is correlated
with independent Compute discovery; it is not an independent attestation system.
The added IAM grant is create-only. Visible inherited policy and private bucket
configuration were reviewed; no live guest read-denial probe was performed.

**Stop Drill restored usable protection.** Native plan success was checked
separately from terminated temporary compute, exact non-history resource
baseline, original moving-instance/volume-group membership, fresh available
replica and normal Switchover precheck. Exact final teardown, empty Terraform
state, unchanged inherited zone and lock release passed at 22:25:30 UTC.
All 43 native logs (245455 bytes) and 113 proof objects (37177 bytes) were
archived and byte-checked before scoped deletion.

**Verification glue needs its own failure evidence.** The first source proof
read failed on a CLI array/object response mismatch. The same lab resumed at the
read-only stage; no deployment or transition was repeated. After teardown, a
wrapper quoting error exposed an incomplete Bash syntax-check invocation.
Both fold-in repairs passed their relevant checks. [Bugs](sprint_E.7_bugs.md)
retains both failures. The initial runner exited 5; its resumed native sequence
exited 0. This was autonomous execution with repairs, not an uninterrupted first
attempt or independent human reproduction.

## Timing and interpretation

Start Drill timestamp elapsed was **229.164 seconds**; OCI's separate duration
field was **242 seconds**. Stop Drill timestamp elapsed was **289.895 seconds**;
its duration field was **291 seconds**. These different native fields are
retained and labeled; their discrepancy is not explained by the receipts.
Start Drill's launch group completed at 207.548 seconds. Native group/edge gaps
were 31.466 seconds through launch, 53.082 seconds across Start Drill and
136.403 seconds across Stop Drill. Their internal causes remain unproven.

The first accepted primary proof object was created 1.094 seconds after native
Start Drill start; the drill proof at 189.443 seconds. Both initial exact
comparisons passed after **255.274353 seconds** from native start and
**271.135353 seconds** from local submission. The latter boundary has one-second
local submission precision. The drill object preceded local acceptance by
65.831353 seconds because observation follows native completion and placement
checks; this is not publisher upload duration. Guest observation and object
creation timestamps are retained separately. Guest/service/host clocks were not
independently calibrated, so cross-clock differences are observations rather
than a network latency benchmark.

From native Stop Drill start, temporary-resource removal was confirmed at
325.409 seconds and normal protection readiness at 377.409 seconds. Archival
and final teardown after readiness took 629 seconds. The whole observed journey,
including provisioning, replication, verification repair, archival and teardown,
took 2157 seconds. This is one experiment, not a production recovery objective.
Historical E.5/E.6 Run Command waits involve different scenarios and do not form
a controlled performance comparison with E.7.

## Lifecycle Architecture follow-up

No PBI-037 acceptance criterion is deferred. E.8–E.11 retain their existing
assignments; [PLAN](../../PLAN.md) owns their status. The Lifecycle Architecture
assessment remains PBI-015 in E.11. Independent human followability remains the
existing unassigned PBI-029 proposal. Other images, forced SDK installation,
continuous workloads, invoice cost and failure-rate estimates were not validated.
Those limits do not silently become new registered or scheduled work.
