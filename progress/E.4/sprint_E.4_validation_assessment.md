# E.4 validation assessment

Status: Complete — all four experiment outcomes verified, 2026-12-06.
[Design](sprint_E.4_design.md) owns criteria, [tests](sprint_E.4_tests.md) owns
observations and [architecture](../../docs/architecture.md#e4-transition-validation)
owns the maintained baseline. The [handover](sprint_E.4_handover.md) and
[PowerPoint](sprint_E.4_increment_demo.pptx) present these conclusions.

## Conclusions

PBI-018 passes: native crash recovery can be followed by return to the original
AD with original ACTIVE roles, exact post-crash guest data and successful normal
protection prechecks. Failover does not itself establish reverse protection.
Explicit native reconciliation, reverse replica configuration, movable-member
mapping and affected plan preparation are part of the demonstrated procedure.

PBI-019 passes: the native isolated drill serves the exact marker independently
while the primary continues to respond. Native Stop Drill removes its temporary
stack, restores ACTIVE readiness and leaves all non-history resource IDs equal
to the original drill baseline. Persistent native execution history is retained.

PBI-020 and PBI-021 pass: native Switchover exchanges roles and moves the guest
in each direction; return restores original placement/roles, exact destination
write and protection readiness. Execution success can precede settled group
reads and usable reverse replication. Wait on the exact native pair and actual
current replica before normal prechecks. Review plan state first: unnecessary
Refresh on ACTIVE is rejected. Refreshed plans requiring Verify must be verified.

The native technology remains appropriate for the tested boot-volume/private-VM
path. No custom recovery orchestrator or Terraform replacement was necessary.
The six repaired failures refine the operating procedure without weakening any
criterion. Original rejected requests and failed execution remain visible in
[issues](sprint_E.4_bugs.md) and the [native receipt](tests/native_journey_20261206.json).

### Timing conclusions

The [test timing tables](sprint_E.4_tests.md#timing-evidence-for-this-run) and
[retained timing receipt](tests/timing_evidence_20261206.json) distinguish OCI
`execution-duration-in-sec` from wall-clock observations. Native Failover was
164 s, crash return 465 s, Start Drill 247 s, Stop Drill 331 s, outward 427 s
and planned return 455 s. Separate prechecks and external verification are
outside these service values. The concise summary below uses the Product
Owner's explicitly requested timing-table format; detailed timings live in
the test record rather than a duplicate full table.

| Measured boundary, UTC on 2026-12-06 | Wall time | Architectural interpretation |
| --- | ---: | --- |
| Source STOP initiation 10:08:11 to exact recovered marker 10:15:57 | 466 s | Guest-agent marker recovery, including native transition and polling |
| Outward `time-created` 11:12:38.186 to verified destination 11:22:13 | 574.814 s ≈ 575 s | Destination guest/roles verification follows the 427 s native move |
| Planned return `time-created` 11:49:49.066 to combined verification 12:04:58 | 908.934 s ≈ 909 s | Includes both workload verification and restored DR protection |
| Runner stage 1 start 09:50:21 to stage 27 completion 12:20:53 | 9032 s / 2h 30m 32s | Full integration exercise with repair/waits and converged teardown |

Workload recovery and restored DR protection are separate acceptance events.
The final return ended natively at 11:57:24.150; the guest command's exact-marker
result completed at 11:58:42.706. The next normal readiness precheck found the
current reverse replica PROVISIONING. Native Retry rejected the standalone
failed precheck. After AVAILABLE readiness, fresh Switchover/Failover prechecks
passed in 49/40 native seconds, with combined host verification at 12:04:58.
Thus the extra 453.850 s after native return end includes guest observation,
failed-check diagnosis/repair and renewed protection checks. It is not a measured
application outage or an isolated replication latency.

The original design's four hours budgeted the whole integration exercise.
The actual runner interval includes setup recovery, strict freshness waits,
observer resumption, separate guest commands, prechecks, log archival and
teardown. Stage 27's first two inventories had not converged; the third matched
the exact empty baseline. Its 12:20:53 cleanup stamp follows the equality/state/
zone/lock checks, and stage 27 completes in that same second. No later baseline
confirmation time is inferred. A3 evidence qualification and reporting/slide QA
occurred after this runner interval.

## Measurements and allocation

The actual shape was VM.Standard.E5.Flex with 1 OCPU and 8 GB. Before final
cleanup there were four VMs (one running, three stopped), four volume groups and
four 47-GB boots. Native planned-move source termination groups were disabled;
retained copies are expected and were explicitly cleaned. The rounded USD 2
four-hour full-exercise planning allowance includes conservative replicated
storage and log capacity; it is not a measured invoice or guaranteed cap. Full final inventory
and managed state are empty, zone unchanged and 122 log objects are preserved.

## Remaining uncertainty and plan impact

This one repaired lab establishes point-in-time boot-volume and marker behavior,
not repeated unattended reliability, application-consistent recovery or a
production recovery target. No forced SWITCHOVER Refresh/Verify variation was
run because those plans were ACTIVE; manual post-failover Failover preparation
did exercise Refresh and Verify. Initial transport EOF cause remains unisolated.
No independent-engineer reproduction or Product Owner reaction is claimed.

Timing unknowns remain: a separately stamped host final-return guest assertion,
the instant the reverse replica first became AVAILABLE, isolated operator/error
recovery time and per-attempt inventory sample times are absent. A native last-sync
timestamp does not supply an availability transition time. `time-created` is a
submission proxy rather than a measured client send time. Host polling and
service clocks add observation limits. These one-run repaired lab observations
cannot predict application outage, production recovery objectives, recovery-point
distributions or repeated unattended performance. The test record labels these
boundaries rather than assigning unmeasured time to OCI execution.

E.4 has no outstanding acceptance criterion. Later E.5–E.8 experiments and the
Lifecycle Architecture decision remain as planned; this result neither advances
the project to Construction nor certifies those broader use cases. Evidence
supports retaining the native architecture and continuing the approved order.
