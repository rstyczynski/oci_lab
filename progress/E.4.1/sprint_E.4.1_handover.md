# E.4.1 handover

## Live journey and decision

The developer operated the actual fresh OCI lab in this chat in the approved
YOLO mode. The [complete native walkthrough](sprint_E.4.1_increment_demo.md),
[matching presentation](sprint_E.4.1_increment_demo.pptx) and
[operating reference](user_manual.md) are the current handover set. Scope and
[design](sprint_E.4.1_design.md) retain PBI-032's explicit simulated-operator
amendment; [tests](sprint_E.4.1_tests.md) own exact outcomes and evidence.

The live journey started from an empty approved private child, provisioned only
thirteen reviewed owned creates, verified the source marker and newer replica,
forced the source STOP, and recovered the exact marker through the new guest.
It returned after crash with a distinct marker and restored both normal
protection plans. It then ran the isolated drill, verified both guests, stopped
the drill with exact native cleanup, performed both planned moves with exact
guest data and protection, archived service logs and restored the original
empty inventory. No workload lifecycle repair was required. Archival resumed after the documented
fail-closed Search-limit correction, preserving the original failed response
and exit. No recovery transition was repeated.

The live limitation shown was the freshness gate: an AVAILABLE replica whose
sync predated the guest write held STOP until a strictly newer sync appeared.
[Readiness receipt](tests/readiness_hold.json) preserves the actual stale case.
The operator also exposed guest-command pending states and the difference
between service success, guest verification and restored protection.

The Product Owner's actual recorded feedback was the instruction to simulate
an independent operator and finish autonomously without another confirmation.
No additional questions, attendance, satisfaction or human reproduction are
inferred. The developer/documentor self-accepts the verified handover and
materials under YOLO and the explicit scoped policy. This is not human-usability
acceptance or acceptance of the earlier PBI-029 proposal.

## Conclusions and measurements

All four amended PBI-032 native outcomes passed with exact teardown. The
[assessment](sprint_E.4.1_validation_assessment.md) explains what that supports
in the existing architecture and its remaining limits.

**Crash STOP to recovered marker:** 7 min 47 s.

**Crash return submission to exact guest verification:** 9 min 9 s.

**Crash return submission to verified protection:** 12 min 42 s.

**Start Drill submission to both guest checks:** 8 min 4 s.

**Stop Drill submission to restored readiness:** 7 min 5 s.

**Outward planned move submission to exact guest verification:** 9 min 59 s.

**Outward submission to verified reverse readiness:** 21 min 31 s.

**Planned return submission to exact guest verification:** 10 min 12 s.

**Planned return submission to verified protection:** 12 min 35 s.

**Whole native journey including exact cleanup:** 2 h 3 min 35 s.

The native receipt defines boundaries and preserves unrounded values. This
single simulated-operator run does not establish production recovery targets,
continuous availability, application consistency or invoice cost.

## Material review

All eighteen final slides were rendered and inspected. Unchanged rendered
slides match their previously inspected hashes; changed result slides and the
closing were inspected after finalization. Package/layout/font/import checks,
slide map, local links and notes were checked. Native PowerPoint opened the
draft and verified a shared title-layout edit on two slides in a disposable
copy only. [Presentation qualification](tests/presentation_qualification.json)
and [native layout proof](tests/native_layout_proof.json) retain the evidence.
Raw renders and the disposable proof remain protected outside the delivery set.

## Delivered and remaining work

[PBI-032](../../BACKLOG.md#pbi-032-independently-validate-the-corrected-e4-walkthrough)
meets its amended criterion. No assigned criterion is deferred.
[PBI-029](../../BACKLOG.md#pbi-029-guide-an-engineer-through-the-private-cross-ad-failover-lab)
remains an earlier unassigned Proposed item; independent human usability is
unproven. Later experiments remain planned under [PLAN](../../PLAN.md), covering
storage, database, network, cross-region and architecture assessment work.
No later sprint was activated by E.4.1. Concurrent future-sprint planning and
E.4.2 drafts are preserved outside this increment. The [documentation audit](sprint_E.4.1_documentation_audit.md)
owns final reconciliation and closure readiness.
