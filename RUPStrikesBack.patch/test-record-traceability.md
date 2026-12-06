# Make test results and regression groups traceable

Proposed clarification to the RUP Strikes Back 2.6.1
[Test Executor procedure](../RUPStrikesBack/rules/generic/test_procedures.md#part-2-test-executor-procedure)
and [Documentor test documentation review](../RUPStrikesBack/.claude/commands/agents/agent-documentor.md#test-documentation).
Based on method revision `54556d07243e0d6a71c5bd598e47136d7b8e14a0`.

## Proposed instruction

Open the sprint test record with the qualification outcome for the
delivered baseline. Name the backlog item and the tested revision
where known. State what was demonstrated, the conditions under which
it was demonstrated, and which accepted checks failed, were pending,
or did not apply. Identify the kind of evidence behind each major
claim, such as a mock, a plan inspection or a live execution.

For each accepted test case, record its ID or name, the property it
checks, the observed result and a direct evidence link. Explain any
conditional assertion and how the recorded run resolved that
condition. Link to the accepted specification for the test contract
and to the test profile or operator guide for reproducible steps and
conditional evidence locations.

## Implementation and regression groups

Document Phase A (implementation) and Phase B (regression) separately.
For each configured gate or regression group, identify the checks it
selects, the behavior it qualifies, the effective command or selector,
and the result and timestamped log. Use the actual suite, component,
manifest, test file or case selection used for the run. Identify the
tested revision and relevant fixture or environment when they affect
what can be concluded. For an accepted partition, reference the
approved group boundaries and record the coverage of each group. When
a regression group repeats Phase A checks, say which checks were
repeated. State any evidence or selection detail that the record
cannot establish.

Keep failed attempts and superseded scope identifiable by date,
revision or phase. Describe the failure and its disposition where it
affected qualification. Preserve original evidence and associate
each log with the configuration and scope it actually tested.

## Documentor review

Check that a reader can trace each acceptance claim from the test
specification to a result and its evidence. Check that the Phase B
groups can be identified and reproduced from their documented
selectors and that their claims match the executed scope. Check the
operator guide's verification steps against the artifacts produced
in each applicable branch.

The [E.1 test record](../progress/E.1/sprint_E.1_tests.md) is the local
worked example.
