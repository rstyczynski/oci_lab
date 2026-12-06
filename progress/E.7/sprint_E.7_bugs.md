# Sprint E.7 — Fold-in repairs

## BUG-1: Object list response can be an array

Item: PBI-037. Severity: high. Status: fixed and verified.

The first source proof observation stopped with jq `Cannot index array with string ("objects")` after successful provisioning. OCI CLI returned `.data` as an array; the draft proof loop expected `.data.objects`. The walkthrough and archive/delete list projections now accept both native response forms, matching the established native log handling. The original failed block/log and live state are retained privately. Resume at stage 6, which only reads reports and writes local evidence. No provisioning or native drill request is repeated. The repaired source read, native journey and final A3 qualification passed.

## BUG-2: Read-only qualifier wrapper quoting

Item: PBI-037. Severity: high. Status: fixed and verified.

The first post-teardown A3 wrapper invocation failed Bash parsing because an
apostrophe in its required-environment error word was unbalanced inside parameter
expansion. The native run had already completed with resumed exit 0 and exact
teardown. Removed the apostrophe. The smoke check now syntax-checks each Bash
file separately; passing multiple files to `bash -n` had checked only the first
file. Smoke and read-only qualification passed against the original completed
receipts. No cloud operation is repeated and the failing A3 log is retained.
