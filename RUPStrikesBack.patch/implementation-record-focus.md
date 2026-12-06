# Keep implementation records focused on the delivered increment

Proposed clarification to the RUP Strikes Back 2.6.1
[implementation documentation requirements](../RUPStrikesBack/rules/generic/GENERAL_RULES.md#implementation-documentation-requirements)
and [Constructor Steps 6 and 7](../RUPStrikesBack/.claude/commands/agents/agent-constructor.md#step-6-create-implementation-documentation).
Based on method revision `54556d07243e0d6a71c5bd598e47136d7b8e14a0`.

## Proposed instruction

For each code-bearing backlog item, open the implementation summary
with the capability delivered and the accepted design it realizes.
Describe the resulting implementation from the reader's point of
view. For a first increment, cover the full implemented baseline.
For a later increment, explain what it adds or changes and how that
fits with the existing implementation. Link to the earlier record
for background the reader needs.

Use the accepted design and the delivered source or configuration
to identify the important elements. Include each element needed to
understand what runs, where it runs, how it connects, what governs
its behavior, and who owns its lifecycle, where applicable. Explain
each element's role and how it relates to the others in the terms
of the problem domain. Include existing services and resources
when the increment relies on them. Give readers enough context to
form a coherent picture before following the source links. Cite
the design decision when an implementation choice affects the outcome.

After describing the implementation as a whole, trace a
representative execution or operating condition through its
components. Choose the starting point that reveals the behavior
the backlog item calls for. Explain consequential operating
conditions, failure behavior and decisions that affect the outcome.
Include concrete names, types, defaults, outputs and version
constraints where they help a maintainer understand a consequential
contract or reproduce the implementation.

Describe provisioning, orchestration, diagnostics and test tooling
in proportion to their role in the backlog item. When automation
itself delivers the capability, explain its interfaces and behavior
in the implementation summary. When it supports another capability,
describe it where it explains a delivered property, a material
decision or the strength of the evidence. Link to the operator guide
for invocation and fixture details and to the test record for
procedures, results and evidence. State what the evidence establishes
and identify any significant condition that remains unverified.

## Constructor review

Review the summary against the backlog item, accepted design, source
and test evidence. Check coverage of the important components and
how they fit together, including elements outside the representative
path. For a first increment, check that a reader can explain the
implemented baseline, its boundaries and dependencies from the record
itself. Check that a representative path illustrates how the design
works and that supporting tooling is described at the depth its role
warrants.

This clarification uses the existing implementation summary,
code-artifact entries and evidence links. The [E.1 implementation
record](../progress/E.1/sprint_E.1_implementation.md) is the local
worked example.
