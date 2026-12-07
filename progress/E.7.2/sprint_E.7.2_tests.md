# E.7.2 test record

## Result and selectors

A2 PASS, five focused tests, no failures or flaky deferrals. Exact selector: `python3 -B tests/unit/test_marker_reports.py Checkpoints`. The project has no tests/run.sh; the selector in [new_tests.manifest](new_tests.manifest) maps directly to this Python unittest class. The recovery component already selects test_marker_reports.py; its annotation registers the added class without duplicate whole-suite execution. [Design](sprint_E.7.2_design.md#test-specification) owns UT-1–5. Test unit and Regression none remain unchanged; A1/A3 and every Phase B gate are not selected.

## Acceptance coverage

UT-1 writes/fsyncs one actual local marker through the unchanged publisher. Multiple synthetic observations leave the original snapshot, exact bytes and marker mtime unchanged. The existing native-evidence replica_ready predicate accepts a 07:21 sync after the first 07:20 proof and rejects equal/older sync thresholds; a later 07:22 report cannot advance that proof. UT-2 restarts the actual helper in another Python process; run, guest, AD, bytes and boundary changes fail closed. UT-3 rejects missing original proof, conflicting derived checkpoint and altered retained identity. UT-4 rejects invalid initial source identity/bytes/freshness/prefix and independently exercises recovered-report validation. Source proof does not qualify recovered data. UT-5 extracts/syntax-checks all six corrected native blocks and confirms the recorder no longer resets the boundary. All five map to BUG-025/PBI-037.

Before implementation, the five runnable cases failed because the new adapter did not exist. The focused selector passed after implementation. No quality-gate repair retry was required. The actual CLI demonstration stages synthetic report inputs, invokes the helper twice across processes, inspects the full retained JSON and checkpoint, compares the intermediate sync and shows an expected nonzero rejection of boundary replacement. The enclosing demo returns 0. Its expected ValueError is the demonstrated rejection, not a gate failure.

## Reused native evidence and limits

E.7.1 completion commit 1186629 (with follow-up audit 348cf30), executed 7 December 2026 at method revision 34bcb07491218282e8c10ea0037832a0d086743d, supplies unchanged native topology, one successful Start/Stop Drill, exact source/drill marker bytes, restored protection and exact teardown. [Native receipt](../E.7.1/tests/native_run_receipt.json), [command provenance](../E.7.1/tests/command_provenance.json), [polls](../E.7.1/tests/replica_readiness.jsonl) and [original results](../E.7.1/sprint_E.7.1_tests.md) remain historical. Current provenance compares unchanged stage 3–6 blocks with those receipts. The changed source checkpoint is qualified by focused unit evidence. No new cloud resources, deployments or operations were performed, so no fresh cloud cleanup was necessary. No measured time saving, continuous availability, independent human usability or production readiness is established.

## Artifacts

[Red unit execution](tests/red-unit.log), [A2 timestamped execution](test_run_A2_unit_20261207_102439.log), [direct live CLI demo with synthetic inputs](tests/live_demo_20261207_102439.log), [source and native-stage provenance](tests/source_checkpoint.json), [documentation checks](tests/documentation_checks.json), [presentation package/layout/import validation](tests/presentation_validation.json), [rendered review](tests/presentation_qualification.json). Fixture, credentials and native resource identifiers are excluded from shared artifacts. Paths in retained local logs are sanitized.
