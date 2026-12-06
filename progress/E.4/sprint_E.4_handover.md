# E.4 handover record

## Delivered demonstration

Complete, 2026-12-06. The developer-led actual native journey satisfies P9 for
[PBI-018–021](../../BACKLOG.md#pbi-018-fail-back-after-crash-failover).
The canonical pair is the [direct native walkthrough](sprint_E.4_increment_demo.md)
and [59-slide PowerPoint](sprint_E.4_increment_demo.pptx). The
[manual](user_manual.md) owns prerequisites/recovery, [design](sprint_E.4_design.md)
owns criteria and [tests](sprint_E.4_tests.md) owns original gate outcomes.

## Live steps and results

Preflight at 09:47:56 UTC verified the approved scope. The native lab ran from
09:50:21 through exact cleanup at 12:20:53 UTC. It provisioned the private
workload, wrote/flushed a marker, waited for newer replication, prechecked,
stopped the source and recovered it through native Failover. The recovered guest
returned exact bytes. Manual reverse preparation and native return restored the
original roles/AD with a distinct 44-byte post-crash write and normal readiness.

Native drill served that marker independently alongside the responding primary;
Stop Drill removed temporary resources and restored normal readiness. Planned
outward Switchover exchanged roles and served the marker; a distinct 50-byte
destination write and newer reverse replica preceded planned return. The original
AD guest, original ACTIVE roles and both normal protection prechecks passed.
Current guest, boot lineage and private networking were verified at each move.

The journey exposed six recoverable failures, retained in
[issues](sprint_E.4_bugs.md): interrupted create, delayed group settlement,
required Verify, Stop Drill creation order, unnecessary ACTIVE Refresh and
reverse readiness/precheck order. Original failures were not relabeled. The
revised direct procedure records actual outcomes and supported state variations.
It does not claim another clean unattended run. State-independent local checkpoint
and reconciliation examples were checked against the exact saved native data.

Before teardown, all 122 native log objects (759002 bytes), group snapshots and
execution lists were archived. Reviewed lineage identified all four retained
VM/group/boot sets. Native cleanup and the reviewed ten-delete Terraform plan
left exact full initial/final inventories empty, empty managed state, unchanged
inherited zone and released lock. No cloud cleanup remains.

## Presentation and document quality

All 59 final slide renders were visually inspected for readability, clipping,
overlap, diagrams, command text and ending; all 59 speaker notes, package,
geometry, fonts and first-party reimport passed. Thirty-two native command slides
passed Bash syntax checks. The final canonical file also opened in Microsoft
PowerPoint as 59 slides without a repair prompt; its cover and notes were
visually inspected and the file closed without saving. SHA256 is recorded in
the [presentation receipt](tests/presentation_qualification_20261206.json).

The native shared-layout edit proof was performed on draft v2 on 2026-12-06:
a disposable saved copy's inherited layout title moved and native slides 2/4
were inspected. Final content preserves all 28 master/layout/theme parts after
normalizing generated relationship IDs to exact targets. This scopes the reused
edit proof honestly; the final file had a fresh native open, not another native
layout mutation. Raw renders remain protected; CUA images were inspected during
the session, with sanitized hashes/receipts retained. No session-history archive
was required by applicable policy.

The [documentation audit](sprint_E.4_documentation_audit.md) checks native
commands/results, current links/anchors, synchronized slide map, runtime
configuration, private evidence boundaries and traceability. The
[assessment](sprint_E.4_validation_assessment.md) provides conclusions, measurements
and remaining architecture uncertainty. No working example depends on a test
harness to perform or reveal a material operation.

## Decision and feedback

Codex performed developer, Documentor and manager responsibilities serially.
Under the explicitly selected YOLO/NORMAL profile, the Documentor accepts the
handover materials and documentation, and the manager accepts the four verified
outcomes for closure. There is no material unresolved quality exception or
required E.4 operator action. No Product Owner questions, reaction, satisfaction,
live attendance or independent-engineer reproduction were provided or inferred.
This autonomous internal decision is not a claim of those external endorsements.
Later experiments and Lifecycle Architecture acceptance remain future work.
