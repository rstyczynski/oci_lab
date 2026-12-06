# E.5 operating reference

Start with the [complete manual walkthrough](sprint_E.5_increment_demo.md#goal-and-starting-point).
It contains checkout/Terminal preparation, prompts for approved configuration,
all 22 native stages, expected results, conditional recovery and exact cleanup.
Use it for your own execution and the Product Owner demo; no separate operator
runbook or wrapper is needed. The walkthrough owns all native commands;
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
The walkthrough’s preparation section prompts for these values and checks local
privacy before stage 1 acquires the exclusive child lock. The optional unattended
driver validates the same approved inputs before acquiring that lock. Never run
the manual journey and an unattended/operator worker against the same child
simultaneously. Reconcile any earlier process and lab before starting.

## Optional unattended operation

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
Independent followability is assessed by an engineer actually using this E.5
walkthrough and recording any assistance or unclear steps in its handover. The
earlier automated result does not claim that human validation already happened.

## Verified result

The [completion record](sprint_E.5_documentation.md), [handover](sprint_E.5_handover.md) and [assessment](sprint_E.5_validation_assessment.md) explain the actual outcome, repairs, timings and limits. Open the [presentation](sprint_E.5_increment_demo.pptx) alongside the complete native walkthrough.
