# E.7 operating reference

Use the [complete native walkthrough](sprint_E.7_increment_demo.md) for setup,
Start Drill, exact local bucket proofs, Stop Drill, normal readiness and exact
teardown. [Design](sprint_E.7_design.md) owns the accepted technical and test
specification; [tests](sprint_E.7_tests.md) owns observed qualification.
[PLAN](../../PLAN.md) owns sprint status and [BACKLOG](../../BACKLOG.md) owns PBI-037.

## Supported task and prerequisites

Run one isolated recovery drill in a fresh approved private disposable child,
with one original guest and one temporary guest in another AD in the same
region. Keep the primary running during the drill. Use the existing approved
profile, regional All Services name, protected fixture and cost scope. The
fixture and evidence directory must remain owner-only and outside the checkout.
The walkthrough checks the inherited ACTIVE Security Zone and preserves it.
Do not overlap this scenario with another lab or remove an unexplained child lock.

Use the pinned Terraform/provider and native OCI CLI toolchain from the
[test profile](../../docs/test-profile.md). The approved image is Oracle Linux 9.
The optional publisher uses its native OCI Python SDK, IMDS v2 and systemd.
The source creates and fsyncs a per-run marker only in the original AD. The
replicated guest must read the inherited local file. The scoped lab policy
adds create-only proof permission and grants no object read/list/overwrite/delete.
Reports travel through the existing service gateway to the private bucket.
No Run Command is used to set up or verify markers.

## Inspect results and measurements

The walkthrough prints the protected evidence path. Inspect the accepted proof
bodies and native bucket creation metadata, private Compute placement, exact
FSDR plan/execution identities, group states, normal readiness and teardown.
Keep native logs and proof objects in separate byte-checked archives. Quiesce
the source publisher before final object inventory/removal. Never publish raw
state, fixture values, credentials or sensitive OCI responses.

The [timing protocol](sprint_E.7_increment_demo.md#timing-for-the-product-owner)
defines native start/end, launch-group completion, guest observation, bucket
creation and local comparison boundaries. Native service duration, timestamp
elapsed duration, OCI group gaps and publication/polling delays are different
measurements. Initial provisioning and replication are separate prerequisites.

## Failure and resume

Keep the same run, lock, baseline, state and protected evidence. Inspect native
accepted execution/work-request IDs before retrying any mutation. A local
process error does not establish that OCI rejected a request. Recoverable
read/format failures can resume after the last verified checkpoint. The first
E.7 proof read exposed a CLI array/object response mismatch; [repair record](sprint_E.7_bugs.md)
retains the failure and same-lab recovery. A stale report, different bytes,
unexpected identity or absent marker remains a failed verification.

## Limits

Live E.7 qualification passed, including exact empty teardown and six actual-proof corruption rejections. This architectural experiment does not
establish continuous application availability, independent human usability,
production monitoring readiness or performance superiority over other recovery
scenarios. The publisher declares its current IMDS identity under trusted guest
code; the verifier independently discovers Compute placement. Human feedback
and demo reactions are recorded only when observed.
