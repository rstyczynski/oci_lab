# E.4.1 validation assessment

## Scope

The [accepted design](sprint_E.4.1_design.md) validates the corrected native
walkthrough with the Product Owner-authorized simulated independent operator.
The [test record](sprint_E.4.1_tests.md) owns gate outcomes and exact logs;
[native receipts](tests/native_journey.json) own observed timing and provenance.
This remains one private boot-volume experiment. Human usability is untested.

## Conclusions

The crash failback criterion passed in the fresh lab. The returned original-AD
guest recovered the distinct post-crash 44-byte marker; mutual original roles
were ACTIVE, current boot lineage matched the protected group, its opposite-AD
replica was fresh, and both normal Switchover and Failover prechecks succeeded.
[Case qualification](tests/crash_return_qualification.json) supports the result.
This reproduces the corrected native reverse-preparation sequence without a
lifecycle repair and supports the existing FSDR/Block Volume ownership boundary
in the [architecture](../../docs/architecture.md#e4-transition-validation).
It does not establish a production recovery target or isolated root cause for
the historical E.4 transport interruption.

Initial freshness held the crash while metadata predated the source write. The
qualifying native sync timestamp preceded the optional sidecar diagnostic, so
no causal improvement is attributed to that write. The recovered-agent plugin
query was read-only and no setting change was needed. Guest verification and
restored protection have distinct UTC boundaries in the native receipt; native
service duration alone understates the complete verified path.

The isolated drill criterion also passed. Both private guests returned the same
44 expected bytes during the active drill with unchanged primary/standby roles.
Native Stop Drill terminated the temporary guest and restored all 30 non-history
resource identities exactly, then the normal protection precheck succeeded.
[Drill qualification](tests/drill_qualification.json) supports this conclusion.
The corrected Start Drill-before-Stop Drill ordering worked without the earlier
E.4 plan-creation rejection. These point-in-time guest responses establish the
observed isolated exercise, not a continuous availability guarantee.

Both planned moves passed their data, placement and protection criteria.
The outward private guest returned the existing 44-byte value with exchanged
roles. A distinct 50-byte write crossed the fresh reverse replica and the final
original-AD guest returned those exact bytes. Original mutual ACTIVE roles and
both normal protection prechecks were restored with a fresh current replica.
[Planned qualification](tests/planned_qualification.json) supports the result.
The ACTIVE return plan correctly proceeded directly to precheck, exercising the
corrected conditional Refresh behavior without an unnecessary native mutation.

The archival inventory exposed an instruction defect: the published native
Search limit of 100 produced a continuation page after the transition history
accumulated. The completeness guard safely stopped before disassociation or
deletion. [BUG-1](sprint_E.4.1_bugs.md) records the correction to the native
1,000-record limit with the guard retained. The retry returned all 115 records
without continuation and archived all 115 log objects with exact byte checks.
Original responses and exit 1 were preserved. No workload transition was
repeated. This supports the corrected instructions under simulation; it is not
an unassisted reproduction of the originally published sequence. Inventories
above 1,000 still fail closed and need native pagination.

Exact final teardown passed. All archived log bytes matched before
disassociation; the reviewed owned native ledger and saved scoped destroy plan
removed the run resources. Initial and final inventories were both empty and
exactly equal, managed state was empty, the inherited zone was unchanged and
the exclusive lock was released. The final A3 evidence checker passed all four
cases and cleanup. The corrected sequence meets the amended PBI-032 criterion.
No assigned criterion remains outstanding; human usability and later experiment
acceptance remain separate.
