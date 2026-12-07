# E.7.1 operating reference

## Supported task

Follow the [six-stage walkthrough](sprint_E.7.1_increment_demo.md) in one Bash session to provision one approved private lab, run Start Drill once, verify exact local marker reports, run Stop Drill once, restore normal protection and verify exact teardown. The [matching slides](sprint_E.7.1_increment_demo.pptx) explain the journey. [Results](sprint_E.7.1_tests.md) and [handover](sprint_E.7.1_handover.md) distinguish observed capability from limits. [PLAN](../../PLAN.md) owns scope and status.

## Prerequisites and configuration

Use the approved empty child, cost-approved protected fixture and evidence directory, configured OCI API-key profile, regional All Services name, two distinct ADs and the pinned tools listed in the walkthrough. Set OCI_CLI_PROFILE, OCI_LAB_SERVICE_NAME and OCI_LAB_FIXTURE once. No account IDs, profile defaults, credentials or developer paths are embedded in maintained examples. The `code` command must be on PATH for viewing. Private guest publication uses OCI SDK instance principals and the service gateway. Run Command is not part of marker verification.

## Operations and failure recovery

The walkthrough contains all native commands, scope/deletion guards and expected outcomes. Its setup creates isolated state and an exclusive child lock. Native FSDR Start/Stop Drill owns the temporary recovery stack; Terraform owns initial topology and final destroy. The observer checks exact bytes, identity and freshness and only reads the bucket. A report failure leaves the criterion incomplete.

Retain raw receipts/state/lock on interruption. Reconcile the saved execution ID and native state before resuming the first unfinished operation. Never repeat an ambiguous request, discard a lock, or apply a fresh normal plan to reconcile recovery placement. Cleanup removes only the owned ledger and archived objects, then compares exact starting/final inventory and empty state. Escalate a specific access denial to the lab owner with sensitive response details kept private.

## Limits

This is an architectural experiment with a trusted guest publisher in one approved image/region/AD pair. Fresh reports demonstrate checkpoint availability and local recovered data. They do not prove continuous workload availability, independent human usability, production readiness, invoice cost or calibrated guest/service clocks. No separate automated suite or altered-report experiment is in scope. See the [assessment](sprint_E.7.1_validation_assessment.md) for the actual architectural conclusion.
