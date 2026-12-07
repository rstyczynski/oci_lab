# RUP Patch — Method Adoption and Iteration Semantics

This file records the project policies that refine or override the canonical RUP Strikes Back method in the `RUPStrikesBack` submodule.

## P0. Include RUP Strikes Back as a controlled project method

The project adopts RUP Strikes Back through the `RUPStrikesBack` Git submodule, tracked on the selected method branch and pinned by this repository’s Git submodule revision. The submodule is the source for the generic manager, phase-agent procedures, sprint/backlog formats, and generic rules.

The project root contains the local adoption layer:

1. `.gitmodules` registers the RUP Strikes Back submodule and selected branch.
2. `AGENTS.md` tells Codex where the method is and when to use it.
3. The root `RUP_patch.md` records project-specific method refinements and overrides. [USER_PREFERENCES.md](USER_PREFERENCES.md) records durable Product Owner preferences.
4. `.agents/skills/rup-strikes-back/` is the Codex cycle entry point, while `rup-backlog`, `rup-sprint`, and `rup-progress` are mandatory artifact adapters. Their references map to the canonical manager, command, and phase procedures in the submodule.
5. `BACKLOG.md` holds Product Owner priorities and backlog-item acceptance signals.
6. `PLAN.md` holds RUP Strikes Back sprint definitions, statuses, modes, and quality expectations.
7. Root [BUGS.md](BUGS.md) is the authoritative project-wide defect register under the [global bug policy](#project-wide-bug-register).

Do not copy the submodule’s `AGENTS.md`, `HUMANS.md`, `RUP_patch.md`, or Claude command files into the project root. The local `AGENTS.md`, this patch, and the Codex skill provide the project-specific integration layer. The submodule remains the canonical generic agentic method; Codex adapters provide host-specific invocation and apply local refinements.

Update the submodule only through an explicit Product Owner request. Before adopting an update, review the changed method rules, confirm that this policy and the Codex adapters still apply, and commit the resulting submodule revision together with any required local changes. Do not update the method during an active sprint unless the Product Owner explicitly treats it as a process change.

## P0.phase. Use stable phase-based sprint IDs

By Product Owner direction on 7 October 2026, project sprint scheduling uses
`I.n` for Inception and `E.n` for Elaboration. The Product Owner
also designated `ES.1` for the deferred Elaboration baseline. The ordinal advances within its phase prefix; inserting work in
another phase does not renumber a sprint. The current mapping is recorded in
`PLAN.md`. In this project, these phase IDs override the generic numeric,
gap-free sprint-number rule and are the labels in `PLAN.md` and
`PROGRESS_BOARD.md`.

By Product Owner direction on 9 October 2026, historical evidence directories
also use phase IDs, with maintained links and scripts updated to those paths.
Sprint evidence uses the phase ID in its path, for example `progress/E.5/`.
`PLAN.md` records the former numeric labels. Historical filenames, raw outputs,
logs and decisions retain their original content; paths recorded inside raw
evidence describe the location at execution time. `ES` is still Elaboration.
Reserve `C.n` for work actually classified as Construction.

## P0.0. Establish the Git baseline during bootstrap

An explicit Product Owner instruction to keep the project local overrides the
remote-creation and push steps below. In that case, create the local baseline
commit, do not create a remote repository or add an origin, and do not push.
Preserve any existing origin URL without using it. Installing the public method
submodule is a read operation and does not publish project content.

Bootstrap validates that the project is a Git repository and has an `origin` remote. If Git is absent, bootstrap initializes the repository and uses `main` as its default branch. If `origin` is absent, bootstrap creates a private repository on GitHub.com using the authenticated GitHub account, names it after the project directory, and configures it as `origin`. An existing origin is preserved; bootstrap does not rewrite it or force-push.

After installing only the method and generic-bootstrap artifacts, bootstrap creates one semantic baseline commit and pushes the current branch to `origin`. This authorization applies to the bootstrap flow itself. Subsequent remote repositories, remote changes, and pushes still require an explicit Product Owner request.

## P0.1. Initialize process artifacts when needed

`BACKLOG.md` and `PLAN.md` are created before the first sprint. Progress artifacts, including `PROGRESS_BOARD.md` and sprint-specific records under `progress/`, are created and maintained by the RUP Strikes Back cycle when a sprint starts; do not create placeholder progress files in advance unless the Product Owner explicitly requests a pre-sprint artifact. Such a file does not start the sprint.

Before the first code-bearing sprint, define the project’s test profile in this patch or a referenced project rule. The project uses `docs/test-profile.md` for this purpose. It must map the generic test and regression fields to the actual project’s build, smoke-test, unit-test, integration-test, and applicable operational-validation commands. Do not claim that the submodule’s sample shell-test commands apply to the project. A test-profile template does not satisfy this gate: PBI-009 must replace its pending command fields with the candidate architecture's actual commands before E.1 starts.

## P0.2. Generic artifacts bootstrap Sprint 0

For a fresh project, the pinned method supplies the [operator prompt](RUPStrikesBack/bootstrap/BOOTSTRAP_PROMPT.md) and the [generic overlay](RUPStrikesBack/bootstrap/project/). The overlay supplies reusable roadmap, backlog, sprint plan and test profile templates, adoption guidance and Codex adapters. Keep the operator prompt outside the overlay and include hidden files when installing the overlay. Follow the [shared Codex rules](RUPStrikesBack/rules/generic/codex_adoption.md) alongside applicable project policy. Preserve the recorded pin in an existing checkout and resolve file conflicts before applying an overlay. Use the upgrade procedure for an authorized pin change.

The generic portfolio is an input to Sprint 0. Bootstrap preselects Sprint 0 with `Status: Progress`. The Product Owner explicitly requests execution and supplies the initial product intent. PBI-001 creates and accepts the project `README.md` as the vision product. Sprint 0 derives the initial roadmap and proposes the next sprint. The later-sprint template entries are initial hypotheses. The root project artifacts are the sources of truth for scope and delivery work after Sprint 0.

See the [project quickstart](quickstart.md#2-bootstrap-rupstrikesback) for project setup and the publication choices in P0.0.

The generic bootstrap is deliberately tailored over its first three iterations. Sprint 0 proposes an initial lifecycle and iteration plan from the vision. Sprint 1 tests and refines that plan against business context, requirements, scope, risks, and an initial architecture. Sprint 2 refines it again from technical-validation evidence and the Lifecycle Architecture assessment. In each of these iterations, the agent must propose additions, removals, mergers, splits, reordered work, or a simpler path when the project’s size, uncertainty, existing assets, constraints, or risk profile justify it. In managed mode, the Product Owner accepts each material plan change. The plan must record the decision and rationale; generic tasks are defaults, never mandatory ceremony.

## P0.3. Place project artifacts by lifecycle role

The root `README.md` holds the accepted product vision and project orientation. `docs/` holds durable shared project deliverables created and accepted during sprints, such as requirements, architecture, decisions, and operating documentation.

`progress/<phase-ID>/` directories hold evidence and review artifacts for one sprint, including migrated historical evidence. `tmp/` holds provisional material retained only for reference; it is not a source of truth and must be recreated in `docs/` or another approved location when a sprint formally delivers it. The legacy policy referenced by the Sprint I.1 setup is available in [the Sprint I.1 baseline](https://github.com/rstyczynski/oci_lab/blob/34ba86746d68e9ee721edac928d7af4763ed469a/RUPStrikesBack.patch/RUP_patch.md).

## P0.4. Anchor progress-board items to an assigned sprint

`PROGRESS_BOARD.md` follows the canonical four-column form and tracks both a
sprint's real-time status and the real-time statuses of backlog items assigned
to that sprint. Every backlog-item row must name the Sprint that contains the
item in `PLAN.md`; an unscheduled item never receives a standalone progress
board row.

A Product Owner may promote an accepted review or feedback proposal into the
root backlog with `Status: Proposed`. It remains there, without a progress
board row, until the Product Owner prioritizes and assigns it to a named Sprint
in `PLAN.md`. The sprint procedure then creates its board row. This refines the
canonical `/backlog add` instruction only for unscheduled proposals.

## P1. Apply the RUP Strikes Back cycle proportionately

The Codex RUP Strikes Back manager's complete contracting, analysis/design, construction, quality-validation, and wrap-up pipeline is primarily a code-bearing Construction-iteration workflow. It should run fully when a sprint creates or materially changes production code.

Sprint 0 and Inception iterations use the same collaboration discipline, but produce vision, requirements, plans, risk evidence, and reviews rather than forcing implementation. An Elaboration iteration may construct a prototype and run technical tests when that is needed to retire risk, but it need not produce a production feature. In non-code-bearing iterations, construction and automated-test gates may be not applicable; the plan and sprint evidence must state the reason and define the appropriate review or experiment instead.

For every Elaboration sprint, including `E.n` and `ES.n`, RUP Strikes Back
must write `Regression: none` when creating the sprint in `PLAN.md`. This
overrides the canonical sprint creation prompt and regression default in both
managed and YOLO modes. If the field is missing from an existing Elaboration
sprint, the manager must resolve it to `none`.

The Product Owner may opt in for a specific sprint by setting its
`Regression:` field to the desired levels or explicitly directing the agent to
record those levels. With `Regression: none`, skip all Phase B regression
gates. Run the sprint's applicable new-work tests under `Test:` and collect its
required architecture validation evidence.

This is not a waterfall handoff. Every iteration consciously considers the relevant RUP disciplines, at a depth proportional to its purpose, risk, and lifecycle phase. The RUP Strikes Back workflow inside an iteration does not itself advance the product from one project-level RUP phase to the next.

## P1.1. Use progressive plan refinement as a first-class outcome

Sprint 0 creates the initial project plan. Inception refines that plan
against the agreed requirements, backlog and risks. Elaboration uses
validation evidence to refine the remaining plan and assess Lifecycle
Architecture. Later iterations continue to refine scope, risks, ordering,
quality expectations and release plans from evidence.

After establishing and prioritizing the Product Backlog, use the sprint
procedure to update the root [PLAN.md](PLAN.md). Assign every
outstanding backlog item in the Product Owner-approved scope to a named
sprint. Group related items around a coherent outcome and record the
sprint's lifecycle phase, objective, order and assigned PBI IDs. Check
coverage of the approved backlog against the plan as part of the Lifecycle
Objectives review. Record any Product Owner-approved deferral and its
rationale. Future sprints have `Status: Planned` and are activated through
the sprint procedure.

For `oci_lab`, assign the approved lab use-case backlog to Elaboration
sprints whose objectives are architecture validation. Preserve the
backlog acceptance criteria when planning those experiments. Construction
assignments are determined from the validation evidence and the Product
Owner's Lifecycle Architecture decision.

## P1.2. Materialize durable Inception requirements and architecture artifacts

When an Inception iteration establishes the initial requirements, PBI-005
materializes `docs/srs.md` as the Software Requirements Specification (SRS).
It records the accepted system boundary, stakeholders, use cases and success
criteria, functional and non-functional requirements, initial release scope,
constraints, assumptions, and risks needed to guide the next iteration.

PBI-009 materializes `docs/architecture.md` as the accepted candidate
architecture. It explains how the proposed architecture supports the SRS,
identifies the assumptions requiring Elaboration validation, and defines the
project's concrete test-profile commands before a code-bearing iteration
starts. An accepted candidate architecture is an accepted direction for
validation, not evidence that its technical risks have been retired.

These artifacts are created from the accepted project vision during Inception;
they are not blank bootstrap templates. Later iterations refine them when
validation evidence or product decisions change their content. The Inception
review evaluates them together with the Product Backlog and test profile.

### Keep materialized documents connected

By Product Owner direction on 2026-10-18, every new or materially revised project document must identify its related authoritative documents with descriptive, actionable links. Add a reciprocal reference in the related maintained document so humans and agents can navigate from either side. State the relationship and which document owns requirements, design, operating steps or evidence; avoid duplicating specifications that can drift. Use section links where useful.

When a source decision, interface, path or status changes, review the connected documents and update affected descriptions, links and backlinks in the same increment. Preserve historical sprint evidence rather than rewriting it; link to its successor/current interpretation from maintained guidance. Validate link targets and relevant anchors during P8, and explicitly label drafts, planned behavior and remaining gaps. For backlog definitions, retain the canonical concise item format: link from the elaboration/delivery guide to the item and place reciprocal navigation in the maintained project orientation, rather than embedding implementation paths in the backlog. This is the local materialization rule; it does not authorize changing the canonical method submodule or unrelated sprints.

## P1.3. Adopt RUP analysis and use-case modeling explicitly

By explicit Product Owner instruction on 2026-10-16, RUP Strikes Back is the project's agentic adaptation of the Rational Unified Process (RUP). Apply RUP's use-case-driven, architecture-centric, iterative and risk-driven approach throughout delivery. The implementor is responsible for performing the analysis and explaining technical recommendations; the Product Owner supplies product intent, priorities and acceptance decisions.

Identify the system boundary and external interactions before designing the solution. The SRS must contain a separate **Actors** chapter that explicitly enumerates human roles and relevant external-system actors, gives each a stable identifier, and describes its responsibilities and goals. Distinguish actors from stakeholders, internal system components and individual people occupying the same role. Do not substitute scattered references to participants for an actor model.

Define actor-goal use cases covering the representative end-to-end journeys. Each use case must identify its primary actor, supporting actors where applicable, observable outcome and success criterion. Describe triggers/preconditions, the main flow, material alternative/failure flows and postconditions for architecturally significant or high-risk cases. Identify the remaining cases at a proportionate level during Inception and refine them from evidence during Elaboration. Include onboarding, environment preparation, ordinary work, integration, operation and recovery when they are part of the accepted system boundary; technical pipeline steps alone do not describe a complete actor journey.

Keep requirements focused on externally observable behavior. Put implementation mechanisms and technical recommendations in the architecture/design and trace them to actor goals, requirements, risks and validation evidence. Review actor coverage and complete journeys before presenting the Inception baseline for acceptance; missing actors or unexplained gaps must be corrected. Scale detail to the project's size and phase under P1; use diagrams when they improve understanding and avoid duplicating the same specification across artifacts.

General RUP supplies the analysis discipline; the canonical RUP Strikes Back procedures and this local patch govern artifact routing, approvals and sprint transitions. References: [IBM Rational RUP best practices](https://public.dhe.ibm.com/software/rational/web/whitepapers/2003/rup_bestpractices.pdf), [actors in modeling](https://www.ibm.com/docs/en/dma?topic=diagrams-actors), and [use-case specification outline](https://www.ibm.com/docs/en/engineering-lifecycle-management-suite/doors-next/7.2.0?topic=cases-use-case-specification-outline).

## P1.4. Use core technologies in their native areas

Every sprint must use selected core technologies for their native
responsibilities.
Do not replace their existing capabilities with custom orchestration,
frameworks or competing control planes. External logic and scripts may supply
small checks, adapters and glue; they support the core technology and never
replace it. Do not overengineer or reinvent the wheel.

Design and review must identify which native technology owns each operation,
justify any helper by the narrow gap it fills, and remove duplicate lifecycle
logic. The P8 audit verifies that implementation follows those boundaries.
If the selected core technology cannot satisfy an accepted requirement, stop
implementation and report the mismatch, exact evidence and alternatives to
the Product Owner. A Product Owner decision is required before substituting
technology or building a custom replacement, including in YOLO mode. Do not
silently weaken the requirement or conceal a technology mismatch in a script.

The [SRS](docs/srs.md#non-functional-requirements) records the project's
native-technology requirement. The
[candidate architecture](docs/architecture.md#native-technology-responsibilities)
describes the proposed ownership boundaries for review.

## P1.5. Configure environment-specific values at runtime

Supply environment-specific values through environment variables across all
technologies. This applies to implementation code, infrastructure, scripts,
and user-facing commands. Keep profile names, account and resource identifiers,
regions, endpoints, and machine-specific paths out of committed executable
defaults. For scripts and walkthroughs, put the variable names, their purpose,
and how to set them in a configuration section before the first operation.
Use approved external configuration for related inputs and pass values to
each tool through its native interface. Check required inputs before making
changes. Use the same configuration for setup, execution, and cleanup.

Set shared execution defaults once at the entry point, including credentials
selection, environment isolation, timeouts, retry policy, and working paths
where applicable. Prefer native configuration. When a tool needs a small
adapter to apply those defaults, keep it in the configuration section and
forward the operation and its arguments directly.

Keep the native operation and its effective target visible at each step in
user-facing instructions. Use clearly named variables for configured or
discovered targets, and show where they come from. Keep operation-specific
flags, resource selectors, and checks beside the operations they govern.

## P2. Project lifecycle phases set emphasis; they do not prohibit refinement

The project lifecycle remains Inception, Elaboration, Construction, and Transition. These phases establish the dominant emphasis of the work:

- Inception emphasizes business context, vision, requirements, scope, and major risks.
- Elaboration emphasizes architecture, risk retirement, design, and validation.
- Construction emphasizes implementation and testing.
- Transition emphasizes deployment, stabilization, and user feedback.

All disciplines remain open to refinement in later iterations. In particular, business modeling and requirements are mostly established early, but evidence from design, implementation, testing, or use may require them to be revisited.

## P2.1. Require conclusions from every Elaboration iteration

IBM RUP uses architectural prototypes to evaluate the architecture and treats
the Iteration Assessment as the record of results, objectives met, lessons,
and recommended changes. The evidence from Elaboration iterations informs
the Lifecycle Architecture Milestone.
[IBM RUP Elaboration and Iteration Assessment](https://www.redbooks.ibm.com/redbooks/pdfs/sg247362.pdf#page=69)
· [IBM RUP work product definition](https://www.redbooks.ibm.com/redbooks/pdfs/sg247362.pdf#page=250).

Every Elaboration iteration, including `E.n` and `ES.n`, must record and
present evidence-backed conclusions before closure. Use a **Conclusions**
section in the existing validation assessment or wrap-up. For each
architecturally significant assumption or risk addressed, state the result
against its evaluation criterion, link the evidence, and explain what the
result supports or changes in the architecture. Record the observed scope,
what remains uncertain, and any follow-up needed for the Lifecycle
Architecture Milestone. Record failed, inconclusive, and untested outcomes
as such.

Summarize the conclusions in the Product Owner handover document and slide
deck under [P9](#p9-demonstrate-each-sprint-increment-at-handover). A demo,
test result, or measured value alone is insufficient. The wrap-up must
explain what the evidence means for the architecture, even when the
iteration delivers only an experiment, review, or design decision.

## P2.2. Run the smallest decisive Elaboration experiment

Start with the architecture decision the iteration needs to make. State the
assumption or risk, the observable result that would settle it, and the
condition that ends the experiment. Reuse qualified setup, native operations
and checks. Repeat work only when fresh evidence is required by the accepted
criteria or a change makes earlier evidence insufficient. Keep the prototype
small enough to change direction quickly when the result warrants it.

Give each added check, helper and recovery branch a specific job. It must
establish an acceptance fact, distinguish a plausible failure that affects
the decision, or protect an authorized operation. Establish stable scope and
identity once where possible. During read-only polling, inspect the values
that decide whether to proceed. Avoid rechecking unchanged facts on every
poll, printing assertion output that explains nothing, and building custom
orchestration around a native operation.

Set the measurement boundaries before running. Report time spent in the
operation separately from setup, waiting to observe readiness, verification
and cleanup. For a wait that can materially affect the result, record the
observed time and the state or value that kept the gate open, at the smallest
useful level of detail. A short existing log that captures those observations
is sufficient. When a wait runs longer than expected, inspect the deciding
condition and the polling behavior before extending it or adding another
workaround. Use the existing operation deadline. If the evidence cannot
explain a delay, report the observed interval and leave the cause open.

Stop adding work once the evidence settles the architecture question and
the accepted checks and cleanup are complete. If the result is inconclusive,
record the missing evidence and the smallest follow-up that could resolve
it. Keep auxiliary verifier tests and detailed diagnostics in the test
record. Lead the Product Owner handover with what happened in the experiment,
the measured outcome, any material failure and what the result supports or
changes in the architecture.

## P3. Sprint wrap-up is not necessarily project Transition

The RUP Strikes Back wrap-up phase completes and documents a sprint. It does not by itself mean that the product has entered the project-level Transition phase or is ready for release. Project-level Transition occurs when the project plan declares release, deployment, and adoption activities to be the dominant focus.

## P4. A sprint may deliver multiple coherent outcomes

A sprint may contain multiple independently coherent backlog items when they share a common iteration objective, have manageable dependencies, and can be reviewed together. This is particularly appropriate for Inception and Elaboration, where one iteration can establish several connected artifacts such as requirements, risks, scope, and an architecture baseline.

Each backlog item must retain its own value statement and acceptance signal. The sprint design and wrap-up must identify the evidence for each item, so grouping does not hide incomplete work or weaken traceability. Split items into separate sprints when their dependencies, risk, approval needs, or validation methods would make a single review unclear.

## P5. Process entry point and local method adoption

The project root `BACKLOG.md` is the source of Product Owner priorities. The project root `PLAN.md` is the source of sprint selection and status. The root `RUP_patch.md` defines local policy that supplements or overrides the generic method in the `RUPStrikesBack` submodule.

Sprint 0 is marked `Progress` by the bootstrap plan. To execute it, the Product Owner explicitly invokes the Codex `rup-strikes-back` skill in the declared mode. For a later planned sprint, the Product Owner first changes that sprint’s status in the root `PLAN.md` from `Planned` to `Progress`, then explicitly invokes the skill. The agent reads its manager and selected phase procedures from `.agents/skills/rup-strikes-back/references/`, then applies this local policy before executing the sprint.

`rup-strikes-back` is the Codex method entry point. The submodule's `/rup-manager` is a Claude compatibility command, not a native Codex command. Managed mode remains the default: the agent pauses for Product Owner approval at the defined decision points.

## P6. Refine prototype work into hierarchical sub-PBIs

When an accepted Inception architecture identifies a prototype PBI that spans
several independently reviewable pieces of work, the following Elaboration
iteration must refine that parent PBI before prototype construction. This is a
required planning checkpoint, not permission to invent the work during
Inception.

Use hierarchical identifiers in the form `PBI-XX.YY`, where `PBI-XX` is the
accepted parent PBI and `YY` is a sequential child number. For example,
`PBI-011.1`, `PBI-011.2`, and `PBI-011.3` are child work items of `PBI-011`.

Create the child items during the Elaboration sprint's setup/design phase, in
the active sprint's design record. Each child item must state its parent, its
bounded outcome, its acceptance evidence, and its dependency on other child
items. Record the same identifiers on the progress board for status tracking.

Child sub-PBIs are sprint-scoped refinements of their parent, not new
Product-Owner backlog items. Keep the parent PBI in the root `BACKLOG.md` and
`PLAN.md`; promote a child to a new root backlog item only when it gains
independent product value, priority, or deferral authority. In managed mode,
the Product Owner approves the proposed decomposition before prototype
construction starts.

## P7. Read the separate Product Owner preferences file

[USER_PREFERENCES.md](USER_PREFERENCES.md) is this project's plain Markdown
customization file for durable preferences explicitly stated by the Product
Owner. Read it alongside this patch before drafting new or revised
project-authored narrative artifacts or a sprint review. The Product Owner
may amend it through an explicit request; do not infer durable preferences
from incidental conversation. A preference does not change a mandatory
method-defined artifact structure unless the Product Owner explicitly asks
for that process change.

## P8. Reconcile documentation and verify before each commit

Write user-facing documentation in plain language. Keep each procedure as
short as the task allows. Tell readers what to do, what result to expect, and
how to check it. Show the native CLI command and its flags directly so readers
can see what they are about to run. Apply
[P1.5](#p15-configure-environment-specific-values-at-runtime) to shared settings
and targets. Avoid command arrays, aliases, and wrappers that only save typing.

Work may use multiple edits while completing one increment. An increment is
an assigned PBI or a sprint-tracked child PBI with its own completion
evidence. Do not commit after each file change or merely because a phase has
advanced. After each increment is complete, reconcile its code, tests, and
documentation as one unit. Before committing it, create or update the active
sprint's documentation audit under `progress/sprint_N/`. The audit must check
the root SRS, architecture, test profile, sprint setup, accepted design and
test specification, implementation record, functional test record, README,
and progress board against the latest Product Owner decisions and actual
executable behavior. Record each checked artifact, the evidence inspected,
corrections made, and any unresolved approval or implementation dependency.
Check copy-paste commands and expected output against real execution before
calling them working examples. Label proposed commands and unrun tests as
pending. Keep the required progress-board table, but follow
`USER_PREFERENCES.md` for narrative documents.

Run the applicable build, tests, experiments, syntax or link checks, and
`git diff --check` before the commit. Record the exact checks and their
results in the sprint evidence. A failed check or unresolved material design
approval blocks that PBI's completion commit. Stage and commit the completed
increment's implementation, tests, documentation, and audit evidence
together. Its Git commit is the durable completion marker; identify that
commit in the next audit or sprint wrap-up. Work shared by multiple PBIs
must be attributed in the audit and included with the first completed
increment that depends on it, without claiming later PBIs are complete.
This local commit rule does not authorize a remote push.

The audit is a pre-commit and pre-advance control, not the canonical Phase 5
documentation wrap-up. A failed or incomplete audit blocks the affected next
step; it does not change a sprint or backlog-item status by itself. In
managed mode, a material design change still requires Product Owner approval
before its code or test skeletons are implemented. Record the approval and
re-run the audit after that change. Do not mark the documentation audit
complete merely because files exist or their headings match.

## P9. Demonstrate each sprint increment at handover

### Purpose

Every sprint ends with a developer-led, live increment demonstration to the
Product Owner before the Product Owner is asked to accept the sprint
documentation or close the sprint. The developer operates the actual product
or opens the actual delivered artifact in front of the Product Owner. A slide
deck, recording, screenshot, test log, or claim that a command ran earlier
does not substitute for this demonstration. This adds a review step to the
existing RUP wrap-up; it does not change the canonical sprint states, PBI
acceptance criteria, or Product Owner decision rights. A demonstration is
required even for a non-code-bearing iteration:
show the actual delivered document, experiment, or decision outcome rather
than pretending that an executable feature exists.

This local practice follows the [Scrum Guide's Sprint Review purpose](https://scrumguides.org/docs/scrumguide/v2020/2020-Scrum-Guide-US.pdf):
inspect the sprint outcome together and determine future adaptations in a
working session.

Demo day should leave the Product Owner confident and satisfied that the
time and money invested produced an understandable, useful result. The
Product Owner should be able to answer: what was promised, what was
delivered, how does it work, what can a user accomplish now, what remains
uncertain, and what should happen next? Earn that confidence through direct
inspection and honest discussion. Record the Product Owner's actual reaction;
the developer cannot declare the Product Owner satisfied on their behalf.

### Prepare the demonstration

The developer owns and presents the handover. Prepare one coherent user
journey tied to the sprint goal and assigned PBIs. Identify local
prerequisites, exact actions, expected visible results, and one relevant
failure or limitation to show. Run a preflight and rehearsal on the intended
environment before inviting the Product Owner. State benefits only when the
demonstration or evidence supports them; do not invent a return on investment.

### Run demo day

1. Set the context in product language: the user problem, sprint goal, and
   specific outcome promised for this sprint.
2. Start with a known product or artifact state and real input. Perform the
   user actions in order. Show intermediate results and the final output so
   the Product Owner can follow the complete path from input to useful
   outcome. For model-backed behavior, use actual model inference when
   claiming model capability; label synthetic or injected data as a contract
   check.
3. Let the Product Owner inspect the result, try a step where practical,
   ask questions, and request a repeat or alternative input. Explain what
   can now be done with the increment and what still requires work.
4. After the journey, show the relevant failure or limitation and the
   supporting test or benchmark evidence. Explain which parts were delivered
   this sprint, what the investment established, and which questions remain
   for later decisions.
5. Discuss feedback and what to change next. In managed mode, ask for the
   Product Owner's explicit handover decision through the existing process.

If the live journey cannot run, record the blocker and arrange a corrected
demonstration. Do not treat slides or earlier test evidence as a completed
live demo.

### Prepare the handover material

#### One presentation pair and its supporting records

Maintain one current presentation pair in `progress/sprint_N/`:
`sprint_N_increment_demo.pptx` and `sprint_N_increment_demo.md`. Their basenames
must match. The Markdown file is the Product Owner's complete end-to-end
walkthrough, including runnable steps and expected results, as well as the
presenter's slide references. It must lead a reader through the increment
without requiring them to assemble instructions from implementation records,
raw logs, screenshots or slide notes. Link this entry point prominently from
the project README, sprint manual and handover record.

Keep the operating reference in `progress/sprint_N/user_manual.md`. State
supported tasks, prerequisites, recovery and known limits, and link to the
presentation walkthrough. A release-ready copy may be promoted to `docs/`
after review, with its scope and links reconciled. Do not create a second
manual in the repository root. Record the demonstration and Product Owner
decision in `progress/sprint_N/sprint_N_handover.md`; place rehearsal logs,
captures, saved outputs and validation receipts in `progress/sprint_N/tests/`.

Use the canonical PPTX path for revisions. Remove superseded working decks
from the user-facing delivery set when authorized; preserve necessary history
in Git and retained evidence. Do not remove a user's open-file lock or session
data. Keep private slide-build intermediates outside the delivery set.

#### The Markdown end-to-end walkthrough

Start with the sprint goal, what the user will accomplish, and the real
starting state. List the supported variations the sprint promised to exercise,
such as languages, backends, input types, optional stages or configuration
profiles. Include their actual paths through the demonstration. For each
numbered stage, provide the action or copyable command, its required inputs,
the expected visible result, how the reader checks it, its relevant requirement
and PBI, and the matching slide or section. Show intermediate outputs as well
as the final result. Include inspection commands or product screens that make
saved output understandable to a person; a UUID or file path alone is
insufficient.

For each material operation, the walkthrough must use the technology that
implements it under [P1.4](#p14-use-core-technologies-in-their-native-areas).
Show the native command, API request, or product control and the result it
produces. Explain the inputs and how to inspect the outcome through the
technology's own interface. Keep integration test scripts, test harnesses, and
automated assertions in test procedures or supporting evidence. The reader
must be able to complete the demonstration without running a test harness.

For a CLI product, provide a complete manual sequence in execution order.
Establish the working directory, settings, dependencies, data and result store
before first use. Use staged, verified inputs; do not publish nonexistent
example paths as working commands. When an input needs staging, include the
actual acquisition/preparation steps or a verified linked procedure. State
language, duration and participant characteristics of demo recordings and
retain source URLs and reference provenance in the fixture/evidence record.
Speech clips cannot establish a multi-participant meeting capability. Keep
test-only reference injection in the test documentation; demonstrate product
behavior with the actual inputs and models.

Keep dependent commands in one named shell session, or print complete commands
for another Terminal with actual IDs and paths. Explain prompts, required
operator input and the visible saved change. Do not rely on undefined shell
variables, an unverified personal identity or invented corrections. For a GUI
stage, describe the controls to use, what to listen to or inspect, how to save,
undo or restore, and when an external CLI change requires a refresh or restart.
Show relevant playback, selection and correction controls where delivered.
Label optional steps, the effects of skipping them, and retained neutral or
unknown values. Explain failure/recovery branches and any invalidation of
derived results after a correction or configuration change.

An optional guided demo runner may automate the documented native sequence
for rehearsal or presentation. Keep the direct steps runnable on their own.
Expose one documented runner entry point with preflight, live and
unattended-rehearsal modes. The live mode must pause for
inspection and genuine operator input; rehearsal must identify skipped human
checks. Match its stages and outputs to the manual sequence and current slide
map. Preflight checks actual data, settings, model/tool dependencies and
required retained evidence. A runner's successful exit records completion of
the walkthrough; report each capability's outcome separately. Failed model
validation may be a demonstrated experiment result, and must remain visible.
Use the project's working language for instructions and status messages;
retain the source language of recordings and transcripts.

For a non-executable iteration, use the same walkthrough structure to open,
inspect and assess the delivered documents, decisions or experiment results.
State which operating steps do not apply and why.

#### PPTX structure and readability

Use a readable, consistent presentation layout with clear titles, adequate
type size and contrast, sufficient spacing, and short text blocks. Add an
agenda near the beginning and titled divider slides between major sections.
Keep the following content in this order, grouping sections proportionately
to the sprint:

1. Sprint goal, user problem, promised outcomes and accepted scope.
2. High-level architecture and processing pipeline, before the walkthrough.
3. The complete user journey, with inputs, actual commands or controls,
   intermediate results and final output.
4. Experiments, material failures, attempted improvements and comparative
   measurements, with their implications and limits.
5. Delivered and unfinished backlog items, conclusions, priorities and the
   Product Owner decision sought. End with conclusions and next decisions.

The deck must allocate enough slides for the user journey to be understood
without narration. An agenda, a single list of steps or a technical parameter
dump does not satisfy that requirement. Show the actual command on a CLI
slide, including how its inputs are obtained; directions such as "enter the
name at stage 4" alone are insufficient. Use real product screens or readable
output to explain the action and result. A slide showing an error must explain
what the user attempted, the effect on saved data, recovery and remaining work.

Architecture slides must identify each component's responsibility, technology
and model, its inputs and outputs, and whether it is optional. Distinguish
model inference, library processing, application logic and operator decisions.
For model-based processing, show prompts or representative interactions,
response validation, bounded repair and final rejection/retention behavior.
Link the complete prompt/interaction ledger in the implementation record.
Show the actual adapter inputs: audio and recognition settings for ASR, and
transcript/task prompts for a text model, including any prompt option genuinely
used by an adapter. Do not invent interactions or imply that syntax validation
proves semantic correctness. Explain grouping/correction rules and
show which parameters users can configure, their defaults, and any remaining
constants or unsupported checks.

Explain before/after examples with actual words, speakers, times and visible
results. Keep internal IDs and hashes in evidence or notes unless they help
the user perform the demonstrated task. Expand technical metric names and
explain what their values mean, their evaluation data and limitations. Follow
`USER_PREFERENCES.md`, including full metric names and narrative Markdown
formatting. Preserve editable charts and their underlying data when revising
slides; verify that presentation edits have not changed the measurements.

#### Explain experimental failure and backlog follow-up

Reserve a complete slide, or several where needed, for each material failed
approach. Explain the intended outcome, observed failure, supporting evidence,
user impact, attempted repair and its measured result. Preserve the earlier
design and failure record so the reader can follow the evolution. Distinguish
observed causes from hypotheses; do not attribute improvement to a model,
prompt or algorithm change when the experiment did not isolate that factor.

Provide decision-ready comparisons in the reports and slides. Include quality,
correctness, coverage, runtime, resource use and other measures relevant to
the sprint's risks. Give the input/model versions, evaluation basis, denominators,
before/after results and limits. Distinguish structural validity, source
coverage, semantic support, speaker accuracy and usable product quality.
Raw logs and saved outputs support these explanations; the Product Owner
must not have to derive the comparison from them. Clearly label historical
controlled results separately from the current live execution.

Enumerate completed assigned PBIs and sprint children, then registered work
still to be done. Give each ID a plain-language outcome, its exact current
status and a link to its definition, including sprint-design definitions for
children. Identify items registered during the sprint, earlier proposals and
already planned later work. Distinguish an unregistered validation direction
from an actual backlog item. Register new work only through the applicable
backlog procedure and Product Owner authority; proposals have no implied
sprint assignment.

Assess completion against each item's accepted criterion. A reproducible
architectural experiment can deliver evidence of a technology's failure;
explain that outcome and the remaining product requirement separately. Do not
silently add production quality to a prototype criterion, weaken a product
criterion, or change board statuses while preparing slides. Any correction
requires the applicable managed-artifact procedure and a recorded explanation
of the previous interpretation, evidence and resulting status. Keep prototype
completion, product readiness, documentation review and handover acceptance
explicit throughout the presentation pair.

### Check quality and record the decision

The developer owns the runnable demonstration and its evidence. The RUP
Documentor owns validation of the handover materials' completeness, usability,
factual accuracy and consistency. Codex may perform both responsibilities;
parallel agents are not required. The Product Owner must be able to reproduce
the journey and understand its outcomes from the delivered documents. Checking
file existence or headings alone does not satisfy this quality gate.

Before handover acceptance, validate that the walkthrough gives a direct
native step and an inspectable result for each material operation. Treat any
step that depends on a test harness to perform the operation or reveal its
outcome as a handover blocker until the walkthrough is corrected.

Before the meeting, check every factual claim against the current build,
accepted scope, and sprint evidence. Execute each command
presented as copyable on the stated environment; show actual prerequisites
and expected output, and label paths or commands that require local staging.
Distinguish synthetic or reference-injected contract tests from real-model or
real-user behavior. Perform the manual GUI/listening checks needed for any
claimed user-visible behavior, or expose them as pending. Render every final
slide and inspect readability, clipping, overlap, diagrams and command text;
recheck changed slides and the ending after revisions. Verify the presentation
package and editable chart/data preservation using the applicable presentation
tooling. Record what was actually inspected; structural checks alone do not
prove a live application or audible alignment works.

Recheck local links and new section anchors, slide numbers, current filenames,
and the consistency of the walkthrough, manual, slides, runner, README,
requirements, architecture, accepted design, implementation, tests, benchmark,
backlog, plan and progress board. Label previous snapshots as historical so
their obsolete slide numbers/statuses cannot be mistaken for current guidance.
Apply P8 before each completed handover-material increment is committed:
reconcile documents, run applicable checks, record the audit and commit the
scoped changes together. Reused evidence must name its version, date and
applicability; do not invent a fresh run or repeat inference solely to support
an unchanged factual claim. A changed product behavior still requires its
applicable tests. A local commit does not authorize a remote push.

Record preflight and rehearsal results, live steps performed, observed results,
Product Owner questions, and remaining demonstration limits in
`progress/sprint_N/sprint_N_handover.md`. A broken example, unsupported claim,
missing material limitation, unreadable slide, or live-demo blocker prevents
handover acceptance until corrected. A known product failure may be shown if
its effect and follow-up are made explicit.

In managed mode, inspect the outcome together with the Product Owner and
discuss what should change next. Capture questions, reactions to the user
journey, and feedback in the handover record, then request an explicit
review decision. The Product Owner may accept the handover, request
corrections, or direct new scope through the existing backlog and sprint
procedures. Do not infer acceptance from silence or from passing automated
tests. Continue the canonical Phase 5 documentation approval and sprint
status procedure only after the demonstration decision is recorded; this
patch does not itself mark a sprint complete or authorize a remote push.

## E.4.1 operator simulation and autonomous execution

For Sprint E.4.1, the Product Owner explicitly replaced the unavailable
independent-engineer prerequisite with a simulated independent operator in the
same Codex chat. Execute the corrected native OCI walkthrough in a fresh private
lab under the existing scoped test authorization. Record assistance, repairs,
measurement limits and the distinction from independent human usability.
Resolve selection, activation, design, internal transitions and YOLO handover/
documentation decisions autonomously; do not request these confirmations again.
This scoped instruction preserves the pinned method, native-technology rules,
test coverage, evidence requirements and exact cleanup; it does not authorize
unrelated cloud actions or remote pushes.

## E.5–E.7 transition sprint execution

E.5 validates crash failover/failback, E.6 planned Switchover/return and E.7
Start Drill/Stop Drill. Each uses a fresh approved private lab and verifies its
own native evidence and exact teardown. Keep YOLO/NORMAL, no sprint time limit,
smoke/unit/integration coverage and Regression none as declared in PLAN.

Each main sprint delivers one complete native walkthrough and its matching
Product Owner demo/handover under P9. Put actual copy/paste commands, approved
inputs, expected results, inspection, failure handling and exact cleanup in that
walkthrough. Independent followability is checked through the normal delivery;
do not create separate operator sprints, wrapper runbooks or a step-token
coordination framework for the same journey.

Autonomous execution may rehearse the same native sequence, observe exact
operation state and reconcile recoverable failures without routine approval
pauses. Keep scope, state, baseline, run ownership and retained native evidence
consistent through recovery. Never resubmit an ambiguous operation without
inspection. Human demo questions, assistance and outcomes belong in the main
sprint’s handover; do not infer acceptance or successful reproduction.

## Project-wide bug register

By Product Owner direction on 2026-12-07, root [BUGS.md](BUGS.md) is the single
authoritative defect register for this project. This overrides the pinned
method’s sprint-local bug-storage instructions, including `/bug`, manager
registration and wrap-up references. Read BUGS.md before reporting, triaging,
assigning or closing a defect; update the same record throughout its lifecycle.
The shareable proposal is [project-wide bug register](RUPStrikesBack.patch/project-wide-bug-register/README.md).

Allocate stable global IDs as BUG-001, BUG-002 and so on. Read the next ID and
existing maximum immediately before allocation; never reuse deleted IDs or
renumber existing bugs. A sprint is metadata, never part of a bug’s identity.
Search for an existing defect before allocating another ID. Do not merge similar
symptoms unless the shared cause is established; retain distinct observations
and evidence when a relationship remains uncertain.

Each record identifies status, severity, affected PBI when applicable, discovery
sprint, assigned sprint or Unassigned, symptom, root-cause confidence, proposed
or implemented fix and verification evidence. Unknown values stay explicit.
Use open, fixed, closed or promoted: fixed requires recorded verification;
closed requires a stated disposition such as duplicate/superseded/rejected;
promoted requires an actual justified PBI and link. Assignment alone leaves a
bug open. An accepted run or workaround does not prove a recurring cause fixed.

PLAN may assign an existing global bug directly under `Bug Fixes:` without
creating a new PBI. A bug-only sprint states that no new product item is added
and retains the original affected PBI as traceability. The four-column progress
board uses the linked global BUG ID in its item column for that direct
assignment. This refines P0.4’s PBI-only constraint for explicitly assigned bugs.
All assigned bug IDs must exist in BUGS.md. Keep its assigned sprint and the
plan/board consistent; do not assign one bug to concurrent active fix sprints.

A defect discovered after closure stays in BUGS.md with its original discovery
metadata. Assign corrective work to a new authorized sprint; keep the original
sprint Done and preserve its actual evidence. No automatic Done-to-Progress
transition is introduced. Fold in a bounded fix under its existing affected PBI;
create a separate PBI only when the canonical promotion criteria are actually
met and the Product Owner authorizes promotion, not merely to assign a bug.
At sprint closure, every assigned bug must be verified fixed, explicitly closed,
justifiably promoted or explicitly deferred/reassigned with the remaining risk
and Product Owner decision recorded; never silently mark an open bug fixed.

Sprint documents link to BUGS.md and retain only their execution/evidence context.
Existing sprint-local bug files are reference-only compatibility redirects;
they preserve legacy anchors but carry no independently maintained status or
assignment. The full investigations and evidence links are migrated into
BUGS.md. Preserve raw receipts, Git history and native evidence. Existing
legacy identifiers remain aliases only; use global IDs in all new work.
