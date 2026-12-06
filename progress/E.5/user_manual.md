# E.5 operating reference

The [walkthrough](sprint_E.5_increment_demo.md) owns all native commands;
[design](sprint_E.5_design.md) owns scope and [test record](sprint_E.5_tests.md)
owns observed qualification. Use Git, Bash, Python 3, jq, Terraform with the
pinned OCI provider and the configured OCI CLI API-key profile. `code` must be
on PATH for local file viewing. Obtain the approved fixture through the
[E.1 preparation procedure](../E.1/user_manual.md#prepare-the-fixture); preserve
the existing confirmed E.4-inclusive estimate fields and approved private scope.

## Runtime configuration

Set OCI_CLI_PROFILE to the approved profile, OCI_LAB_SERVICE_NAME to the exact
regional All Services name, and OCI_LAB_FIXTURE to the protected absolute fixture
path outside Git. The evidence directory must also be protected outside Git.
The driver validates these before acquiring the exclusive child lock.

## Unattended operation

The driver explained in the walkthrough extracts and checks the 22 native
stages, then executes them in one Bash process. It saves logs and checkpoints
privately, retains the original inventory/state and advances without human
input. Check mode validates syntax without deployment; execute mode performs
the scoped cloud experiment and teardown. From the Git-discovered checkout root:

```bash
cd "$(git rev-parse --show-toplevel)"
bash infra/lab/unattended-crash.sh --check
```

After setting the three approved runtime variables, run the same driver for
the live journey:

```bash
bash infra/lab/unattended-crash.sh --execute
```

## Recovery and limits

The [checkpoint restoration branch](sprint_E.5_increment_demo.md#restore-a-verified-checkpoint) gives the tested local recovery sequence. The driver prints its protected runner directory and records it in
`oci-e5-native.path` under the runtime temporary directory (`TMPDIR`, or `/tmp`). Inspect active-stage, progress.log, stage logs
and context-after files there. Native evidence is identified by demo.path.
A nonzero stage halts subsequent work. Read exact native requests, reconcile
inventory and restore the latest successful checkpoint in Bash at the repository
root. Resume only missing native work, preserving state, run tag, baseline and
lock. Ambiguous submissions must never be resubmitted without inspection.
If cleanup is incomplete, retain the lock and report exact remaining resources.

This supports one private boot-volume marker workload and two ADs in one
region. It does not establish application consistency, independent human
usability, production recovery targets, DNS/load-balancer continuity or an invoice.
The operator counterpart belongs to E.5.1 and is not activated here.

## Verified result

The [completion record](sprint_E.5_documentation.md), [handover](sprint_E.5_handover.md) and [assessment](sprint_E.5_validation_assessment.md) explain the actual outcome, repairs, timings and limits. Open the [presentation](sprint_E.5_increment_demo.pptx) alongside the complete native walkthrough.
