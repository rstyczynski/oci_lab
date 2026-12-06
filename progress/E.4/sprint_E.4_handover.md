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

## Timing summary

The [timing tables](sprint_E.4_tests.md#timing-evidence-for-this-run) and
[P2.1 Conclusions](sprint_E.4_validation_assessment.md#timing-conclusions) now
separate service, workload-verification, protection and runner boundaries, using
the [timing receipt](tests/timing_evidence_20261206.json). OCI's
`execution-duration-in-sec` values are Failover 164 s, crash-return Switchover
465 s, Start Drill 247 s, Stop Drill 331 s, outward Switchover 427 s and
planned-return Switchover 455 s. Separate prechecks and guest-agent verification
are outside those native service values.

Measured UTC wall intervals are source STOP initiation 10:08:11 to exact marker
10:15:57, 466 s; outward execution creation 11:12:38.186 to verified private
destination/roles/marker 11:22:13, 574.814 s (about 575 s); planned-return execution
creation 11:49:49.066 to original guest/roles and restored protection verified
12:04:58, 908.934 s (about 909 s / 15m 9s). `time-created` is the retained
submission proxy. The final guest command result had completed at 11:58:42.706,
before the failed normal precheck found the reverse replica PROVISIONING.
Native Retry rejected the standalone failed precheck; once AVAILABLE, fresh
Switchover/Failover prechecks passed in 49/40 native seconds. The 453.850 s after
native return end includes guest observation and protection repair/checks.
There is no isolated host guest-assertion or replica-first-AVAILABLE timestamp.

Runner stages 1–27 span 09:50:21–12:20:53, 2h 30m 32s, including setup/observer
errors, repairs, prechecks, freshness waits, archive and teardown. Four hours
was the full integration exercise budget. The first two post-destroy inventories
had not converged; the third matched the empty baseline. Retained stage-27 code
writes the 12:20:53 cleanup confirmation only after equality, empty state,
unchanged zone and lock release; stage completion has the same timestamp.
No later cleanup time is invented. Later A3 qualification and reporting QA are
outside this runner duration. These are one repaired lab's observations, not
production application outage or recovery objectives.

## Presentation and document quality

All 59 final slide renders were visually inspected for readability, clipping,
overlap, diagrams, command text and ending; all 59 speaker notes, package,
geometry, fonts and first-party reimport passed. Thirty-two native command slides
passed Bash syntax checks. The original closure-version canonical file also
opened in Microsoft PowerPoint as 59 slides without a repair prompt; its cover and notes were
visually inspected and the file closed without saving. SHA256 is recorded in
the [original presentation receipt](tests/presentation_qualification_20261206.json).
The timing follow-up preserves that receipt and original deck hash; the
[current timing revision receipt](tests/timing_presentation_qualification_20261206.json)
records its separate hash, changed-slide review and reused native-layout proof.

The native shared-layout edit proof was performed on draft v2 on 2026-12-06:
a disposable saved copy's inherited layout title moved and native slides 2/4
were inspected. Final content preserves all 28 master/layout/theme parts after
normalizing generated relationship IDs to exact targets. This scopes the reused
edit proof honestly; the closure-version file had a fresh native open, without
another native layout mutation. Raw renders remain protected; CUA images were inspected during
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
required E.4 operator action. At original closure, no Product Owner questions,
reaction, satisfaction, live attendance or independent-engineer reproduction were provided or inferred.
This autonomous internal decision is not a claim of those external endorsements.
Later experiments and Lifecycle Architecture acceptance remain future work.
