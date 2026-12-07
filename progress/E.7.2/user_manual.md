# E.7.2 operating reference

Start with the complete [walkthrough](sprint_E.7.2_increment_demo.md), its matching [slides](sprint_E.7.2_increment_demo.pptx), [test evidence](sprint_E.7.2_tests.md) and [handover](sprint_E.7.2_handover.md). [Architecture](../../docs/architecture.md#native-technology-responsibilities) owns service boundaries and [BUG-025](../../BUGS.md#bug-025) owns defect status.

## Supported tasks

The local correction demo uses Git, Bash and Python 3.10+ without credentials or cloud resources. Follow its staging, first retention, later report/resume and expected failure steps in one shell. Inspect first-source-proof.json and marker-completed-at directly. It runs the actual observer adapter with synthetic service reports; it does not demonstrate recovered cloud data.

For the next authorized private OCI drill, use the same walkthrough's six native stages, approved protected fixture, runtime environment variables and native tool versions. These stages retain exact scope, guest identity/data, private placement, readiness, archival and teardown checks from E.7.1. The updated runner's check mode syntax-checks those six blocks; execute mode performs the native journey using the configured fixture. The runner extracts only numbered native stages, not the local synthetic demonstration. Its checkpoint files and locator retain the existing oci-e7-native naming for compatibility.

## Recovery and limits

Never replace the original pre-provisioning live-started-at boundary during resume. Retain the protected first-source-proof.json plus scope/backend/lock and native execution receipts. A missing original proof with derived files, conflicting marker-completed-at or changed context stops the helper. Restore the original protected record, or cleanly finish/reconcile the existing lab before beginning a genuinely new authorized run. Do not select a later observation to bypass failure or repeat an ambiguous native transition. Do not write another marker to make readiness pass. The original guest writes/fsyncs once; recovery must read its own exact local bytes.

The six native stages are syntax-checked successors of previously executed commands and were not freshly run in E.7.2. A future cloud measurement is needed for any time-saving claim. Earlier sprint walkthroughs are historical and retain the superseded source-checkpoint behavior. No new teardown is required for the local demo's disposable files; it creates no cloud resources.
