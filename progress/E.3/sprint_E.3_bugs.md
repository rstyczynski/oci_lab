# E.3 bugs

## BUG-1: Moving-instance destination AD unspecified

Item: PBI-011.1. Severity: high. Status: fixed. Verified by final A1 and A2 logs in the test record.
The [red mock apply](tests/red_topology_apply.log) failed the explicit standby AD
assertion while default-off passed. recovery.tf mapped a subnet but omitted
`destination_availability_domain`. Set it to the approved standby AD. This fixes
a configuration gap; no live FSDR failure or recovery is claimed.
The first [plan-only attempt](tests/red_topology.log) could not resolve computed
member values; revised only the recovery test to mocked apply, which creates no
OCI resources, to compare the actual constructed topology.
