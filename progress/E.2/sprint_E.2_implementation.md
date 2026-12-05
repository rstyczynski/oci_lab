# Sprint E.2 implementation

## PBI-031

Status: Done. E.2 is closed with recorded mode YOLO; full Test and Regression are
smoke, unit and integration. A1/A2, original whole-command A3, full B1/B2 and
E.1 B3 passed on frozen source. Final E.2 B3 passed original exit 0 with exact
cleanup at 09:04:59 UTC. Final handover material checks passed; closure is recorded in the documentation
summary and lifecycle records. The
[current test record](sprint_E.2_tests.md#current-gate-outcome) owns outcomes.

The [accepted design](sprint_E.2_design.md) owns scope and test specification;
[setup and analysis](sprint_E.2_setup.md) own the execution contract. The
[native architecture](../../docs/architecture.md#native-technology-responsibilities)
assigns lifecycle ownership. The [operating guide](user_manual.md),
[walkthrough](sprint_E.2_increment_demo.md) and [handover](sprint_E.2_handover.md)
connect the implementation to actual operator use and live inspection.
[PBI-031](../../BACKLOG.md#pbi-031-validate-cross-ad-volume-group-replication-and-activation)
owns acceptance; no FSDR or continuous-availability claim is added.

## Delivered local prototype

[variables.tf](../../infra/lab/variables.tf) adds opt-in
enable_volume_replication, default false. [recovery.tf](../../infra/lab/recovery.tf)
creates the source boot-volume group and standby replica when this flag or
existing enable_recovery is true. FSDR, its log bucket and VNIC discovery retain
the existing enable_recovery condition. [outputs.tf](../../infra/lab/outputs.tf)
exposes group/replica identities for storage-only use. Default plans preserve E.1.
Native Terraform owns source provisioning and teardown.

The [E.2 runner](../../tests/integration/run-e2.sh) sources
[E.1 lifecycle](../../tests/integration/e1_lifecycle.sh) and the
[E.1 entry point](../../tests/integration/run-e1.sh). Four optional hooks add E.2
preparation, group/replica inventory, recovery verification and clone cleanup.
Direct E.1 invocation retains its own saved-plan allowlist and lifecycle. The
[evidence/saved-plan guard](../../tests/integration/e2_guard.py) extends E.1's
checks by one approved source volume group; it does not provision cloud objects.

Run Command writes the unique marker as its native command user to
/var/tmp/oci-lab-e2-marker, retaining umask 077 and sync, then records completion.
The replica guard preserves timezone/subsecond precision and requires the exact
replica/source/standby AD, AVAILABLE state and sync strictly newer than completion.
Block Volume activates through volumeGroupReplicaId. The activation guard requires
that exact lineage and sole AVAILABLE boot member in the approved group/child/AD.
Compute launches from that boot volume using native --subnet-id and
--assign-public-ip false. Native attachment/VNIC evidence requires the exact
activated boot volume and private standby subnet, with no public IPv4/IPv6.
Run Command reads the exact marker bytes. Source RUNNING observations surround
activation and read; they do not prove continuous availability between samples.

## Native teardown and guards

Clone cleanup resolves ambiguous create responses through unique run name/tag,
rejects ambiguity and baseline identities, verifies native lineage, terminates
the temporary guest preserving its boot, deletes its activated group and then
the retained exact cloned boot member. Terraform retains source lifecycle ownership.

The cleanup-only disable_volume_group_replication flag saves a native in-place
group update before destroy. The guard permits only that exact source group's
replica-deletion/preserve settings, requires original member/scope/identity fields
unchanged and every other resource no-op, then delegates unchanged validation
to E.1. The native provider update disables replication with preserve false;
a separately guarded Terraform destroy removes source resources. Final inventories
include both ADs' groups/replicas plus the shared E.1 inventory and must equal
baseline. Retain private state for interrupted-run reconciliation; the prototype
does not supply a custom old-run lifecycle engine or automatic recovery command.

## Verification

The [test specification](sprint_E.2_design.md#testing-strategy) maps PBI-031 to
SM-1, UT-1 through UT-5 and IT-1/IT-2. Latest A2 passed two native Terraform E.2
cases, two evidence-guard cases, four saved-plan cases and the synthetic Bash
lifecycle. Full B2 passed seven Terraform cases across both files, four E.1
guard cases, two E.2 evidence cases, four E.2 saved-plan cases and both Bash
lifecycle suites. The synthetic lifecycle covers positive recovery/cleanup,
actual installed CLI parsing, exact-marker mismatch, stale sync and refusal
of implicit mutation; it cannot establish cloud recovery.

Expected-red records cover the initial storage/plan/evidence guards and material
sudo, native-disable and CLI-option repairs. No preimplementation red observation
is invented for UT-5. The [bug record](sprint_E.2_bugs.md) and
[retained gate logs](sprint_E.2_tests.md#artifacts) preserve failed/interrupted
outcomes and actual repairs without converting them into passes.

Attempt 4 returned the exact marker without reset but lost its original exit
during launcher interruption. Guarded resumed cleanup restored exact empty
inventories and zero Terraform objects. Fresh attempt 5 passed original exit 0,
newer sync, native private boot, exact recovered bytes, three source RUNNING
samples and exact cleanup at 08:29:21 UTC. B1/B2 then passed; E.1 B3 passed original
exit 0 with exact guest output and cleanup at 08:44:27 UTC. The final E.2 B3/live
review began at 08:45:34 UTC after fresh preflight; its current native observations
and remaining criteria are in the test/handover records.

### Inspect the supported interface

This nonmutating help invocation prints the actual action choices. The smoke
gates executed it successfully. The operator guide owns protected fixture
staging, cost scope, full deployment sequence, expected stages and interrupted-run
cleanup. An explicit action is required; --execute is the mutation path.

```bash
cd "$(git rev-parse --show-toplevel)"
bash tests/integration/run-e2.sh --help
```

Expected output:

```text
Usage: bash tests/integration/run-e2.sh --fixture /absolute/settings.json --preflight|--plan-only|--execute
```

## Authorization and method provenance

The current explicit invocation authorizes scoped test deployments, retries,
regression and cleanup in the approved private disposable child. Earlier saved
requests create no extra activation, phase or deployment approval. No remote
publication or alternate guest access is authorized. Raw fixture, identities,
API responses, state and console output stay outside shared artifacts.

Implementation began under method 2.5.2. External project commit 12eba28 adopted
2.6.1 at 54556d07243e0d6a71c5bd598e47136d7b8e14a0; current rules were reapplied
without changing the frozen product/test source. No method work was performed
as part of this product increment.

## YOLO decisions

Reuse E.1 lifecycle with narrow hooks rather than duplicate native provisioning.
Require an explicit action and confirmed E.2-inclusive estimate before execute.
Keep acceptance unchanged: passing synthetic checks, API states or an interrupted
run cannot replace exact live recovery, original exit and verified cleanup.

## Remaining qualification

All live recovery/cleanup gates and actual developer-led live steps passed.
Phase 5 content/traceability are prepared; the final export native check and P8/Phase 5 acceptance passed. Closure is
recorded in the documentation summary and lifecycle records. BUG-04 retains the intermittent native agent
symptom with unproved root cause; later success without mutation is not a proven
agent repair or production reliability result. The absent conditional public
subnet-denial policy is truthfully skipped; FSDR crash failover remains E.3.

## Historical narrative anchors

The [archived implementation narrative](tests/implementation_history_20261205_085449.txt) preserves earlier
observations and their original path context. Current verification above owns
the gate interpretation; stale permission/running snapshots are historical.

<a id="current-live-qualification"></a>
<a id="current-authorized-execution--2026-12-05"></a>
<a id="live-marker-repair--2026-12-05"></a>
<a id="native-terraform-replication-disable--2026-12-05"></a>
<a id="installed-cli-correction-and-automatic-cleanup-proof--2026-12-05"></a>
