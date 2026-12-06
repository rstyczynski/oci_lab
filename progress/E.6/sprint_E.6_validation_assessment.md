# E.6 validation assessment

## Scope and evidence

[PBI-035](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return) and the [accepted design](sprint_E.6_design.md) define the criterion. [Tests](sprint_E.6_tests.md) and the [native receipt](tests/native_journey.json) own actual observations. [SRS](../../docs/srs.md) owns requirements and [architecture](../../docs/architecture.md) owns technology boundaries.

## Conclusions

The fresh E.6 lab completed both native planned Switchovers. The private standby guest returned all 37 source bytes; the private original-AD guest returned the distinct 52-byte value written after the outward move. Current boot lineage, original ACTIVE roles, strict replica freshness and both normal protection prechecks passed. All 50 native log objects (314872 bytes) were archived with verified sizes. Exact teardown restored the empty baseline, empty managed state, unchanged inherited zone and released lock.

Native FSDR therefore supports the requested orderly boot-workload round trip in this experiment. Service execution success alone remains insufficient: exact guest data, private placement, current boot membership and fresh normal protection must each be checked. The native freshness gates held on older syncs before allowing either transition. Terraform stayed within initial provisioning and the saved residual destroy plan; FSDR, Block Volume, Run Command and Object Storage retained their native responsibilities.

The initial source Run Command plugin fault required autonomous recovery in the same VM. A reboot and a later per-plugin disable request overlapped recovery; the original request succeeded without a duplicate write. STOPPED was never observed during that cycle, and the original full configuration was restored before transition. The evidence cannot isolate the cause or the effective repair. A read-only connection timeout during return preparation recovered without interrupting or repeating the original plan create. [Bugs](sprint_E.6_bugs.md) preserves these limits.

**Outward submission to verified guest:** 9 min 16 s.

**Return submission to verified guest:** 9 min 25 s.

**Return submission to restored protection:** 11 min 48 s.

**Archive through exact teardown:** 11 min 12 s.

**Whole native journey including recovery and cleanup:** 1 h 15 min 37 s.

Native Switchover start-to-end was 450.549 seconds outward and 449.986 seconds on return, excluding the later guest command service delay. OCI’s separate execution-duration-in-sec fields reported 463 and 455 seconds; their accounting differs from the timestamp subtraction and is retained without treating it as the same measure. Run Command creation-to-SUCCEEDED-update wait was 41.034 seconds outward and 62.639 seconds on return. Submission-to-exact-guest verification remains 556 and 565 seconds respectively and includes polling, metadata and byte comparison. These intervals are separate measurements; subtracting command wait from end-to-end time does not isolate native recovery. See [timing boundaries](tests/timing_breakdown.json). Whole-journey time includes initial agent recovery and freshness waits. These are observations, not recovery targets. The existing approved estimate was USD 2; no invoice measurement is claimed.

## Remaining uncertainty and next work

One marker workload in one region and two ADs establishes this observed native path with the retained coordinator recovery. It does not establish application consistency, continuous availability, independent human usability, production recovery objectives, invoice cost or the Lifecycle Architecture milestone.

No PBI-035 criterion is deferred. No new root backlog item or sprint child was registered. E.7 owns the fresh isolated drill experiment; E.8–E.11 retain their dependency and architecture validation assignments in [PLAN](../../PLAN.md). The repeated initial agent fault remains a reliability question for the accumulated architecture assessment, without an invented follow-up assignment. Retain the prototype and evidence as Elaboration assets.
