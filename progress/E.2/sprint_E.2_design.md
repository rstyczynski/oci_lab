# Sprint E.2 design

## PBI-031

Status: Accepted

Self-approved under the recorded YOLO mode; this is not Product Owner approval
of deployment or handover. [Setup](sprint_E.2_setup.md) owns the execution contract.
The [architecture](../../docs/architecture.md) owns native technology boundaries.

### Technical design

Add enable_volume_replication, default false. The source boot volume group and
replica exist when that flag OR the existing enable_recovery is true. FSDR,
its log bucket and VNIC discovery continue to require enable_recovery. Expose
volume_group_id and replica_id in storage-only mode. Defaults preserve E.1.
Keep the existing run identity convention to preserve ownership checks.

After an authorized landing-zone build, write and sync a unique synthetic marker
using Run Command; record completion time after the write returns. Poll the group
replica until AVAILABLE, matching source group and standby AD, with time-last-synced
strictly newer than that completion time. Activate using OCI CreateVolumeGroup
source_details type volumeGroupReplicaId; launch a private Compute VM from the
activated boot volume. Check AD, subnet, source boot volume, no public IP, exact
marker bytes and source RUNNING before and after the standby read.

Native API reference: [Oracle group activation](https://docs.oracle.com/en-us/iaas/Content/Block/Tasks/create-activate-replica-bv-volume-group.htm).
The pinned provider schema supports source_details.volume_group_replica_id.
Terraform provisioning is not itself proof of a usable replicated guest.

Teardown must terminate the temporary VM, delete activated group and cloned boot
volumes, then destroy source infrastructure. Compare group, replica, boot volume,
instance, network and policy inventories with baseline and preserve inherited zone.
On failure, retain private state and reconcile identities before another attempt.
Never stop the source as part of this exercise. No custom recovery engine or FSDR.

### Testing Strategy

Test: smoke, unit, integration. Regression: smoke, unit, integration, full suite.
SM-1: native format/validate and existing shell syntax checks.
UT-1: Terraform mock plan with storage only must contain one group targeting the
standby AD and zero DR groups, DR plans or log buckets; outputs expose replica.
UT-2: unchanged default plans must retain E.1's zero recovery resources and private
networking, including existing-zone protection and invalid-input rejection.
IT-1: authorized live E.2 journey above, including exact marker and full teardown.
IT-2: full live E.1 regression from clean baseline, using its existing runner.
Local checks cannot replace either integration scenario.

## Test Specification

PBI-031 maps to SM-1, UT-1, UT-2, IT-1 and IT-2. SM-1 selects the native format/validate and Bash syntax/help commands in the
A1 log (using the already installed locked provider); UT-1 selects native Terraform test
`tests/replication.tftest.hcl`; UT-2 selects `tests/unit.tftest.hcl`,
`python3 -B tests/unit/test_e1_guard.py`, and `bash tests/unit/test_e1_lifecycle.sh`.
The [test record](sprint_E.2_tests.md) records results and exact commands.
IT-1 uses the guarded entry point specified in the runner completion refinement;
IT-2 is `bash tests/integration/run-e1.sh --fixture "$E2_FIXTURE" --runs 1`.
E2_FIXTURE must name a protected, operator-approved fixture outside Git.

## YOLO decisions

These specification-time decisions retain their chronology. Current authorization,
all passing live/regression results and final closure are recorded in the
[test record](sprint_E.2_tests.md) and [summary](sprint_E.2_documentation.md).
Earlier pending authorization/result statements below are historical.

### Runner completion specification — current resume

This design was specified under method 2.5.2 at
dbe0ae9040a07659406334971287ef073b282e59. The checkout now pins 2.6.1 at
54556d07243e0d6a71c5bd598e47136d7b8e14a0 through external commit 12eba28;
current rules were reapplied without changing the product/test source.
The resumed prototype retains the previously accepted scope. Reuse E.1's
preflight, private networking, Run Command, Terraform lifecycle and child lock
through four optional E.2 hooks. E.1's direct invocation retains its existing
saved-plan allowlist. E.2 validates the additional source volume group against
the source VM boot reference, run tag, compartment and cross-AD replica, then
delegates all unchanged plan checks to E.1. No FSDR addresses are allowed.

IT-1 selects `bash tests/integration/run-e2.sh --fixture "$E2_FIXTURE" --execute`.
Without --execute the entry point refuses mutation; --preflight reads OCI and
--plan-only additionally saves and validates a Terraform plan outside Git.
The fixture must confirm that its numeric estimate covers E.2 storage and
overlapping VM runtime. Native OCI creates the activated group and temporary
guest. Cleanup discovers ambiguous-response creations by unique run name/tag,
verifies native identities and lineage, and deletes only verified run objects.
Retain member identities before deleting the activated group; delete those
boot volumes explicitly. Inventory both ADs' groups and replicas as well as
the existing E.1 inventory. No source stop operation is permitted.

UT-4 selects `python3 -B tests/unit/test_e2_plan.py`: permit the single reviewed
storage addition, reject foreign tags/scope/actions, FSDR, wrong source boot
references, wrong destination AD and unrelated destroy identities. UT-5 selects
`bash tests/unit/test_e2_lifecycle.sh`: synthetic full native recovery/cleanup,
exact-marker mismatch failure, stale replica rejection and default execution
refusal. SM-1 additionally checks E.2 shell syntax/help. These refinements are
self-approved under this invocation's explicit YOLO authorization before code.
CLI schema research may use documentation; the earlier rejected invocation is
not retried. Live outcomes are recorded in the final test record; existing scoped deployment authorization applied.

### Resume refinement — evidence validation

UT-3 selects `python3 -B tests/unit/test_e2_guard.py`. It checks strict
subsecond replica freshness, matching replica/source/AD identities, and
activated group lineage with exactly one boot member. Reject missing,
ambiguous or foreign members. The narrow helper in
`tests/integration/e2_guard.py` validates native API evidence; it does not
provision resources or replace OCI lifecycle operations. This refinement is
self-approved in this invocation's explicitly authorized YOLO mode.
SM-1 also compiles this helper without writing bytecode. IT-1 must use these
checks before activation and before booting the temporary VM. Offline tests
remain insufficient for live acceptance.

Native field references are Oracle's
[VolumeGroup model](https://raw.githubusercontent.com/oracle/oci-python-sdk/master/src/oci/core/models/volume_group.py)
and [BootVolume model](https://docs.oracle.com/en-us/iaas/tools/python/latest/api/core/models/oci.core.models.BootVolume.html).
These establish API shape, not qualification against the installed CLI or
the target tenancy. A local CLI schema-generation request was rejected by
the execution tool; no result from it is claimed and it was not retried.

### Marker privilege correction — 2026-12-05

The first live marker command failed because the Run Command user lacks
passwordless sudo. Keep the marker in /var/tmp, owned by that same native
Run Command user, with umask 077. Write, sync and read without sudo. No
requirement needs administrator access or a sudoers change. Self-approved
under YOLO before implementation. Extend UT-5's existing marker assertions
to reject sudo and require the expected path and sync. Live retry remains
mandatory after verified cleanup. Oracle's [Run Command privileges](https://docs.oracle.com/en-us/iaas/Content/Compute/Tasks/runningcommands.htm)
document that the plugin runs as ocarun and administrator access needs
separate configuration. This preserves native services and acceptance scope.

Preserve enable_recovery semantics and add a separate storage flag to avoid
changing the deferred E.3 design. Reuse E.1 naming/ownership rather than widen
its guards. Preserve all acceptance criteria under the existing scoped integration authorization.
The [manual](user_manual.md) describes the bounded deployment scope.

### Native Terraform teardown prerequisite — 2026-12-05

Self-approved under YOLO before implementation. Add
`disable_volume_group_replication`, default false, for cleanup only. Keep the
source group present; suppress its replica block when true and set the pinned
provider's `volume_group_replicas_deletion` flag, with
`preserve_volume_replica = false`. Terraform's UpdateVolumeGroup operation owns
this prerequisite. Its [9.15.0 implementation](https://github.com/oracle/terraform-provider-oci/blob/v9.15.0/internal/service/core/core_volume_group_resource.go)
explicitly clears replica destinations when that flag changes to true.
The ordinary create plan must reject a disabled replica flag.

After native activated-object cleanup, inspect the existing Terraform state.
If the owned source group still has replicas, save a new Terraform update plan
with the cleanup flag true. Permit only that exact group's in-place update;
require unchanged member IDs, AD, compartment, run tags and state identity,
false preserve flag and true replica-deletion flag. Other managed addresses
must be no-op, with unchanged E.1 provider/input checks. Reject creates,
deletes, replacements, scope changes and unapproved field changes. Apply
only the validated saved update plan, then use existing guarded destroy.
A partial state without a source group needs no replication update. No native
CLI mutation belongs in the normal source lifecycle.

Extend UT-1 with a native Terraform cleanup plan retaining the group while
setting its deletion flag. Extend UT-4 with accepted exact-state disable
updates and rejected foreign identity/member/tag/scope changes or other
resource mutations. Existing UT-5 still covers native clone cleanup and
must tolerate an absent source state. Run fresh A1/A2, then require a clean
live A3 retry and full regression. This fixes BUG-02 within PBI-031 and keeps
its exact acceptance criteria and native ownership unchanged.

### Installed Compute CLI launch contract — 2026-12-05

Attempt 2 proved a newer sync and native activation/boot-member lineage, but
OCI CLI 3.63.0 rejected --create-vnic-details before sending a launch request.
Self-approved YOLO repair: use native launch --subnet-id and --assign-public-ip
false options for the same private subnet. Preserve shape, boot source, agent
configuration and tags. Extend existing UT-5's launch mock to parse the actual
argument list through the installed CLI with --help. Help performs no cloud
request and catches unsupported option names; existing JSON and live tests
still qualify payload shape and actual guest behavior respectively. No alternate
technology, public networking or acceptance change is authorized by this fix.

The official [Compute CLI launch reference](https://docs.oracle.com/en-us/iaas/tools/oci-cli/latest/oci_cli_docs/cmdref/compute/instance/launch.html)
documents --subnet-id and --assign-public-ip for the primary VNIC. The installed
3.63.0 help-only parser test supplies version-specific compatibility evidence;
the current online reference alone does not establish that compatibility.

### Bounded native guest-agent diagnosis — 2026-12-05

Attempt 3 timed out on recovered-marker Run Command with a native INVALID
plugin/socket error; automatic teardown passed. The current environment's
explicit escalation mechanism now permits read-only instance-update help,
so the old default-execution rejection is not treated as an indefinite cloud
access prohibition. Self-approved YOLO diagnostic retry: keep the delivered
runner, tested source hashes and IT-1 selector unchanged. A private bounded
observer may capture the full available native console snapshot (explicit
offset/length), delete its exact-created history, and, only for the same
active attempt's verified RUNNING standby in the approved child/AD with exact
run name/tag, disable then reenable its sole configured Run Command plugin.
Use the native Compute update API through OCI CLI under explicit environment
execution permission. Preserve original configuration in a finally restoration,
keep the source RUNNING, and stop if identities/state drift. No source, storage,
network, guest marker or alternate access technology is changed by diagnosis.
Record intervention, actual agent/marker results and cleanup; an assisted run
does not substitute for clean full regression. If a repeatable product repair
is indicated, refine its design/tests before changing implementation.
