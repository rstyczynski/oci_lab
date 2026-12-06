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

## Measurements and allocation

Native durations were Failover 164 seconds, crash return 465, Start Drill 247,
Stop Drill 331, planned outward 427 and planned return 455. The separate
466-second source-STOP-to-recovered-marker interval includes polling and guest
agent availability and has a different boundary. Complete lab elapsed time was
2h 30m 32s including waits and repairs. These are observations, not recovery
objectives or throughput estimates.

The actual shape was VM.Standard.E5.Flex with 1 OCPU and 8 GB. Before final
cleanup there were four VMs (one running, three stopped), four volume groups and
four 47-GB boots. Native planned-move source termination groups were disabled;
retained copies are expected and were explicitly cleaned. The rounded USD 2
four-hour planning allowance includes conservative replicated-storage and log
capacity; it is not a measured invoice or guaranteed cap. Full final inventory
and managed state are empty, zone unchanged and 122 log objects are preserved.

## Remaining uncertainty and plan impact

This one repaired lab establishes point-in-time boot-volume and marker behavior,
not repeated unattended reliability, application-consistent recovery or a
production recovery target. No forced SWITCHOVER Refresh/Verify variation was
run because those plans were ACTIVE; manual post-failover Failover preparation
did exercise Refresh and Verify. Initial transport EOF cause remains unisolated.
No independent-engineer reproduction or Product Owner reaction is claimed.

E.4 has no outstanding acceptance criterion. Later E.5–E.8 experiments and the
Lifecycle Architecture decision remain as planned; this result neither advances
the project to Construction nor certifies those broader use cases. Evidence
supports retaining the native architecture and continuing the approved order.
