# E.6 bugs and recoveries

[PBI-035](../../BACKLOG.md#pbi-035-validate-unattended-planned-switchover-and-return) owns acceptance; [tests](sprint_E.6_tests.md) owns qualification and [walkthrough](sprint_E.6_increment_demo.md) owns native recovery commands.

## BUG-1: Source Run Command plugin socket connection refusal

Item: PBI-035. Severity: high. Status: fixed.

The original source marker request remained ACCEPTED after provisioning. The first read-only plugin query reported that the plugin had not registered; a later native response reported INVALID with a refused local Oracle Cloud Agent plugin socket. This repeats the observed E.5 symptom, but the underlying cause remains unproven. No Switchover had begun.

The published stage 7 recovery branch verifies the exact owned original-AD RUNNING VM, original ACCEPTED request and absence of marker completion/outward submission, then performs one native SOFTRESET of that same VM. This is a fold-in recovery using existing scoped authorization, without changing scope, fixture, state, marker request or baseline. Original native responses and recovery boundaries remain protected. At that checkpoint, exact source bytes and later data/protection checks were still pending.

The source reboot completed RUNNING at 20:08:46 UTC, but a post-reboot heartbeat
still reported INVALID with a different refused local plugin socket. Monitoring
plugins reported RUNNING. After allowing the documented plugin settling window,
the coordinator selected native per-plugin disable/enable through UpdateInstance,
preserving and restoring the complete original agent configuration with ETag
checks. The original guest command remains the only source write request.
The initial recovery decision required native STOPPED and subsequent source-byte verification; recovery was then pending. The later exact-command-success branch below superseded that wait. Oracle’s native plugin-management
documentation supports this operation; it does not establish this fault’s cause.

The original marker succeeded at 20:20:10.792134 UTC, with all 37 source bytes
exact. The next plugin heartbeat reported RUNNING. Native STOPPED was never
observed during the disable wait, so the coordinator stopped that local polling
process and immediately restored the full original agent configuration through
an ETag-guarded update. Exact configuration comparison passed before any
Switchover. Source reboot and disable request overlap this recovery; the evidence
does not isolate which action, if either, caused it. No duplicate marker or
workload transition was submitted. The published conditional branch now also
ends its wait on exact success of the original command, then restores settings.
The queued stage 9 verifies exact restored configuration and RUNNING plugin
before any transition. All subsequent data/protection checks and exact cleanup passed in the completed run. Fixed describes the recovered test obstruction; the plugin fault’s cause and reliable repair remain unproven.

## BUG-2: Read-only return-plan diagnostic connection timeout

Item: PBI-035. Severity: medium. Status: fixed.

A read-only matching-plan query returned ConnectTimeout at 20:43:02 UTC while
the original Create DR Plan CLI wait was still active. The same read-only query
retried outside the sandbox found one ACTIVE matching Switchover plan. A native
resource-filtered work-request query then succeeded and proved CREATE_DR_PLAN
finished SUCCEEDED at 20:39:07.322 UTC. During reconciliation the original CLI
wait completed and the untouched worker advanced to its original distinct-write
request. No process stop, repeat creation or duplicate transition occurred.
The evidence does not establish whether the first connection timeout came from
transient connectivity or the sandbox boundary. Original stderr and native
responses remain protected; subsequent native reads recovered. This diagnostic
failure does not waive later guest/data/protection or exact-cleanup criteria.
