# E.4.1 bugs and repairs

## BUG-1: The native Search inventory reaches its 100-record limit

**Item:** PBI-032. **Severity:** medium. **Status:** fixed (fresh inventory, archival, exact cleanup and A3 verified).

The first stage 23 attempt stopped with exit 1 during its before-cleanup
inventory. OCI Search returned exactly 100 historical/current records and a
continuation page. The completeness assertion correctly failed before archival,
disassociation or deletion; all workload transitions and protection checks had
already passed. The original response and partial inventory remain protected,
and the original session exit is retained.

The current [walkthrough](sprint_E.4.1_increment_demo.md) now uses the installed
CLI-supported native limit of 1,000, preserving the no-continuation assertion.
Inventories above that limit still fail closed and need native pagination;
truncation cannot qualify teardown. The same run, original baseline, fixture,
state and lock were restored from its protected checkpoint; no workload
transition was repeated. This bounded documentation/inventory fix folds into
PBI-032 and does not change architecture or product scope.

[Repair receipt](tests/inventory_pagination_repair.json) records the observed
failure and decision. Resumed inventory contained all 115 records without
continuation; 115 log objects passed byte checks, exact cleanup passed and final
A3 exited 0. The
[implementation record](sprint_E.4.1_implementation.md) and
[test record](sprint_E.4.1_tests.md) own integration and final outcomes.
