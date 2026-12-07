# E.7.2 validation assessment

## Decision and stopping condition

The question is whether an observer can retain a conservative first post-write proof across repeated unchanged reports/resumes, while preserving independent recovered-data checks. The experiment ends when focused tests demonstrate stable retention, intermediate-sync acceptance and fail-closed invalid/missing context, and the actual adapter demonstrates the same boundary behavior. [Design](sprint_E.7.2_design.md) owns those criteria; [tests](sprint_E.7.2_tests.md) owns observed evidence.

## Conclusions

The criterion passed: a single actual local durable marker write followed by synthetic 07:20 and 07:22 reports retains 07:20. The existing replica predicate accepts an illustrative 07:21 completed sync. A separate-process resume preserves the record, and changed/missing evidence is rejected. This corrects BUG-025's deterministic selection failure without changing the native technology owners. Fresh recovered guest run/instance/AD/bytes/timestamps remain a separate required check; passing source readiness alone cannot establish recovery.

Reuse of [E.7.1 native evidence](../E.7.1/sprint_E.7.1_tests.md) remains valid for unchanged topology, guest publication, native Start/Stop Drill and teardown. This correction does not invalidate its actual recovered bytes or cleanup; its 468-second historical wait remains as observed. The earlier recovery point's marker content and any saved time remain unproven. No additional deployment is needed to settle this bounded logic question under P2.2.

## Remaining uncertainty

A future authorized native exercise can measure the corrected wait with fresh service evidence. It is not a remaining E.7.2 criterion. Trusted guest publication, clock calibration, checkpoint-only availability and wider Lifecycle Architecture evaluation remain the previously recorded limits. This sprint does not advance the project lifecycle phase. [Handover](sprint_E.7.2_handover.md) summarizes these conclusions and [architecture](../../docs/architecture.md#native-technology-responsibilities) records the durable boundary.
