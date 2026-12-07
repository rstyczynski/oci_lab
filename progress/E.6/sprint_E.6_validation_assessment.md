# E.6 validation assessment

## Scope and evidence

[PBI-035](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return) and the [accepted design](sprint_E.6_design.md) define the criterion. [Tests](sprint_E.6_tests.md) and the [native receipt](tests/native_journey.json) own actual observations. [SRS](../../docs/srs.md) owns requirements and [architecture](../../docs/architecture.md) owns technology boundaries.

## Conclusions

The fresh E.6 lab completed both native planned Switchovers. The private standby guest returned all 37 source bytes; the private original-AD guest returned the distinct 52-byte value written after the outward move. Current boot lineage, original ACTIVE roles, strict replica freshness and both normal protection prechecks passed. All 50 native log objects (314872 bytes) were archived with verified sizes. Exact teardown restored the empty baseline, empty managed state, unchanged inherited zone and released lock.

Native FSDR therefore supports the requested orderly boot-workload round trip in this experiment. Service execution success alone remains insufficient: exact guest data, private placement, current boot membership and fresh normal protection must each be checked. The native freshness gates held on older syncs before allowing either transition. Terraform stayed within initial provisioning and the saved residual destroy plan; FSDR, Block Volume, Run Command and Object Storage retained their native responsibilities.

The initial source Run Command plugin fault required autonomous recovery in the same VM. A reboot and a later per-plugin disable request overlapped recovery; the original request succeeded without a duplicate write. STOPPED was never observed during that cycle, and the original full configuration was restored before transition. The evidence cannot isolate the cause or the effective repair. A read-only connection timeout during return preparation recovered without interrupting or repeating the original plan create. [Bugs](sprint_E.6_bugs.md) preserves these limits.

The **planned switchover to standby took 7 min 31 s (450.549 s)**. The **planned switchback to the original AD took 7 min 30 s (449.986 s)**. Both durations run from native OCI execution start to plan completion. From source VM stop completion, the plans finished in **5 min 57 s outward** and **6 min 03 s on return**.

From source VM stop completion, destination VM launch took 2 min 54 s outward and 3 min 09 s on return. Exact guest data was verified after 7 min 27 s and 7 min 50 s, respectively.

### Failover and failback timing

For a failover exercise that simulates failure by stopping the source VM, start the recovery clock when the source VM finishes stopping. For human-initiated failback, request a graceful OCI `SOFTSTOP` and start the clock when the operator initiates it so the measurement includes shutdown. Retain the request and stop-completion timestamps and report destination VM launch, exact guest verification and plan completion as distinct milestones. [OCI Compute power actions](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/compute/instance/action.html)

E.6 ran two planned Switchovers. As a shutdown-inclusive comparison for the return, from the start of OCI’s built-in Compute stop step, destination launch took **3 min 53 s**, exact guest verification took **8 min 34 s**, and plan completion took **6 min 47 s**. The built-in step start is the recorded boundary for this run. [E.6 timing evidence](tests/timing_breakdown.json)

The [test record](sprint_E.6_tests.md#observed-timing-and-limits) and [timestamp evidence](tests/timing_breakdown.json) contain the stage gaps and verification delays. The approved estimate was USD 2. Invoice cost was unmeasured.

## Remaining uncertainty and next work

One marker workload in one region and two ADs establishes this observed native path with the retained coordinator recovery. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone.

No PBI-035 criterion is deferred. No new root backlog item or sprint child was registered. E.7 owns the fresh isolated drill experiment; E.8–E.11 retain their dependency and architecture validation assignments in [PLAN](../../PLAN.md). The repeated initial agent fault remains a reliability question for the accumulated architecture assessment, without an invented follow-up assignment. Retain the prototype and evidence as Elaboration assets.
