# E.3 implementation

Status: Partial. See [design](sprint_E.3_design.md) and [tests](sprint_E.3_tests.md).

## PBI-011.1

Added explicit movable-instance destination AD in recovery.tf and native
Terraform mock tests for the peer pair, source VNIC/destination subnet,
replication destination, native Failover type, private log bucket and default-off
isolation. Added isolated unit wrapper and component registration. This is a
retained opt-in architectural prototype, not a production-ready recovery system.

## YOLO decisions

Use mock apply to resolve computed IDs without cloud provisioning; plan-only
assertions initially could not resolve member values. Preserve that diagnostic.
Keep E.1/E.2 runners unchanged: their guard allowlists intentionally exclude FSDR.
The E.3 integration runner must have independent expanded ownership checks before
any apply. Root backlog definitions and future sprint entries are unchanged.

## Outstanding execution

PBI-011.2 is not implemented. Add tested native execution submission/result guards,
FSDR-inclusive inventory and safe teardown after moved resources/role changes.
Then recheck protected fixture/access and estimate including FSDR member-hours
and logs. Run two complete attempts; capture original command exits, exact guest
markers, prechecks, STOPPED primary, execution details/logs, timestamps and equal
baseline inventories. Only then assess PBI-012 risks, refine SRS for PBI-013,
and stabilize the E.3 architecture for PBI-014. PBI-017 requires both attempts.
P9 manual, walkthrough/deck, rehearsal and live handover remain due. No automatic
completion or Product Owner reaction is inferred. No cloud resource was created
by this invocation's mock and smoke checks; no cleanup of existing cloud resources
was attempted. All work remains local; no remote push.
