# RFC-013 review evidence and maintainer handoff

## Baseline and provenance

Prepared 28 November 2026 on `iteration-004-host`, starting commit
`572614e99eecba3e270ec415fa1f4e53d86a7a7e`; no pre-existing local edits.
Work plan: [RFC-013 preparation work plan](work-plan.md) (user-requested workflow,
not architecture authority). Discovery: [current working paper v17](../../discovery/giftui-host-architecture-working-paper-v17.md),
whose original baseline is `fca67ce0f8b39ff5f485755bd975dec33d1d773d`.
The local `/Users/eugene/Temp/GiftUI-Host-Composition-and-Lifecycle-Proposal.md`
is a proposed pre-RFC sketch. The [repository Proposal](../../proposals/proposal-007-external-application-integration.md)
and [explicit revision acceptance](../../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28)
at starting HEAD govern. Private library copies were not needed to override
that later verifiable accepted record; no claim of inspecting them is made.

All design recommendations remain candidates. The canonical decision register
is [RFC-013 Open Questions](../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions).

## Current handoff

**30 December 2026 · [Stage 1 target architecture inventory](inventory/README.md).**
Read the [maps](inventory/maps.md), [boundary index](inventory/boundaries.md)
and [open decisions](inventory/decisions.md) against the
[chronology and owner constraints](inventory/reconciliation.md).
This review uses `67a94de6` after the Q04 reporting amendment. Discuss the
inventory before developing the contracts. RFC-013 remains draft.

**30 December 2026 · [Q04 reporting, option C](q04/public-contract.md#результаты-для-инструментов).**
[FW-069](../../future-work/fw-069-capability-inspection.md) defers the public
projection and independent inspection from Q03 to the first consuming tool.
Keep setup outcomes and evidence for EI-006. Tool agreement remains unverified.
This updates the earlier façade proposals and inspection checks below.

**30 December 2026 · [Q04 root view and navigation](q04/public-contract.md#корневое-представление-и-навигация).**
EI-003 / REQ-12 / C04 / R6-08. Application navigation needs no screen
request to Host. [The stack selects graphics implementations](q04/public-contract.md#выбор-графической-реализации)
without a client runtime query or a model of product priorities.
The [accepted amendment](../../iterations/iteration-003-review/proposal-007-acceptance.md#effective-capabilities-amendment)
replaces earlier same-Host checks, including the historical B1 disposition
below. Compare [separate requirement sets](q04/README.md#проверка-наборов-требований)
on a fixed configuration. Fail setup for unmet needs, report permitted
substitutions and proceed. [Notice delivery](../../future-work/fw-069-capability-inspection.md#substitution-notices)
is deferred until a supported component needs it. Implementation evidence
remains open.

**29 December 2026 · [Q01 product response, option C](checkpoint-6/lifecycle.md#реакция-продукта-после-возврата).**
R6-03 / C09, C11–12 / F-03, F-06. The reusable Host requires no policy
table or callback. The product acts after safe return. Verify combined
faults without product input and [map the existing policy and graph](../../rfcs/rfc-013-external-application-and-backend-integration.md#product-response-after-return)
under I4-08 before adopting the new boundary.

**29 December 2026 · [Q01/Q03 client errors](q03/client-composition.md#ошибки-клиентского-кода).**
C06–07 / C12, I4-08 / I4-AC-009. F-04/F-05 ownership is settled for
the draft, including client code at integration boundaries. Review the
[existing rejection transport and migration](../../rfcs/rfc-013-external-application-and-backend-integration.md#client-errors-at-integration-boundaries)
before changing SPEC-013/015. Verify partial effects independently of the client cause.

**29 December 2026 · [Q03/Q04 application independence](../../rfcs/rfc-013-external-application-and-backend-integration.md#application-independence).**
R6-05 / R6-12–13. Check reusable Host, Backend and Input with a changed
client and with a changed UI workload separately. Analyzer keeps its
integration gates. The five-operation raster requirement stays in force.
[FW-068](../../future-work/fw-068-raster-operation-coverage.md) records
when adapter exclusion or measured resource cost would warrant review.

**29 December 2026 · [Q04 declaration ownership, option C](q04/public-contract.md#граница-декларации-требований-ui).**
Components define behavior and permitted alternatives. Frontend prepares
bounded data with additional supplier and application guarantees where
needed. [Composition](../../rfcs/rfc-013-external-application-and-backend-integration.md#ui-requirements-and-conditional-use)
binds the evidence per alternative before validation. Check opaque
components and unresolved geometry under Q06. [Joint validation](q04/public-contract.md#совместимость-и-поиск-комбинаций)
remains mandatory. [FW-007](../../future-work/fw-007-cost-aware-capability-planning.md#competing-uses-at-assembly)
defers automatic combination search until independent choices block a
supported workload with a proven feasible fixed assignment. R6-08 still needs independent client proof.

**29 December 2026 · [Q01/Q03 timing ownership](q03/platform-execution.md#часы-и-временные-требования).**
C02 / C06–08 / C10 / C12–13, REQ-17–19 / 22 / 24. [Clock dependencies](../../rfcs/rfc-013-external-application-and-backend-integration.md#clock-dependencies)
belong to consumers. Verify event-only service, substitution of a timed
adapter and existing failure dispositions. The [Analyzer dependency review](q03/client-composition.md#проверка-независимости-от-analyzer)
identifies current migration constraints for Q03 and Q04. I4-AC-012
continues to qualify the Analyzer integration.

**29 December 2026 · [Q03 participant access, option C](q03/conclusion.md#доступ-к-участникам-после-сборки).**
C02–03 / C07–08 / C10–11 / C13, REQ-08 / 17–19 / 23–26.
The [assembly](../../rfcs/rfc-013-external-application-and-backend-integration.md#participant-access-after-assembly)
supplies verified bindings to Host Core and manages any instances needed
only by the external integration. [RFC-002](../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#public-assembly-and-integration-boundary)
keeps those interfaces out of Core dependencies. R6-06 still requires
[exclusive access and lifetime evidence](q03/platform-execution.md#проверка-внешнего-доступа)
under I4-06.

**29 December 2026 · [Q03 public assembly, option A](q03/conclusion.md#единая-операция-сборки).**
C01–04 / C05, REQ-01 / 06–07 / 10–11 / 13 / 16, EI-003, I4-AC-003/007.
The [public operation](../../rfcs/rfc-013-external-application-and-backend-integration.md#public-assembly-operation)
keeps checked inputs with the factory through verification of both routes.
Check that a prior success cannot authorize a changed workload or
substituted binding. [FW-056](../../future-work/fw-056-reusable-composition-inputs.md#checked-inputs-across-calls)
records when to reconsider a separate handoff.

**29 December 2026 · [Q03 construction dependencies, option C](q03/conclusion.md#зависимости-конструирования).**
C01–04 / C11, REQ-06–10 / 13 / 16 / 24–25, EI-003/007, I4-AC-003/007.
The [target composition](../../rfcs/rfc-013-external-application-and-backend-integration.md#construction-dependencies)
expresses dependencies directly. RFC-002 preserves module constraints.
RFC-006 preserves capability checks. [Q04](q04/README.md#один-вызов-на-сборку)
separates the current graph-first test from the proposed storage failure
case. Review ADR-038 and SPEC-015 before changing any current gate.
Optional tooling is tracked in [FW-006](../../future-work/fw-006-generated-target-configuration.md#optional-dependency-analysis).

**29 December 2026 · [Q03 modeled presentation, option B](q03/conclusion.md#моделируемая-ревизия-в-test-host).**
R6-07, C08/C13, REQ-03/19/26/27, T12/T18, EI-002/006.
The [test target](../../rfcs/rfc-013-external-application-and-backend-integration.md#deterministic-replay-across-bindings)
controls modeled eligibility. Recording alone grants none. Q03 direction
is settled for the draft. Review [B10/B16](../../rfcs/rfc-002-giftui-mvp-layered-architecture.md#modeled-presentation-in-tests)
and verify the ordinary input path rejects stale phases and old bindings.
Contract migration, Static checks and independent consumer evidence remain open.

**29 December 2026 · [Q02 shutdown delivery, option A](checkpoint-6/lifecycle.md#доставка-управления-при-остановке).**
C06–07 / C11–12, REQ-17–18 / 22–24. The platform delivers service.
[Host retains shutdown](../../rfcs/rfc-013-external-application-and-backend-integration.md#shutdown-delivery)
without requiring a notification result or monitoring the external loop.
Verify safe retention during a delivery outage separately from actual
delivery during idle, saturation and product exit. Q02 direction is
settled for the draft. Owner review and integration evidence remain due.

**29 December 2026 · [Q02 public lifecycle entry](checkpoint-6/lifecycle.md#повторный-вход).**
C05 / C07 / C11–12, REQ-16–18 / 22–24. Reject invalid public calls
before owner entry with an explicit result and optional warning. Preserve
valid stop signals during active service and all internal containment
rules. Check the [entry cases](../../rfcs/rfc-013-external-application-and-backend-integration.md#public-lifecycle-entry)
with diagnostics disabled and saturated.

**29 December 2026 · [Q02 stop during startup, option A](checkpoint-6/lifecycle.md#остановка-во-время-запуска).**
C05 / C11–12, REQ-16 / 22–25. The product retains stop intent while
`start()` runs. On success it can request ordinary shutdown before the
first UI grant. On failure verify the original cause and cleanup before
return. [FW-067](../../future-work/fw-067-cooperative-startup-cancellation.md)
captures cooperative cancellation.

**29 December 2026 · [Q02 synchronous startup](checkpoint-6/lifecycle.md#запуск-под-контролем-продукта).**
C02 / C05–07 / C11, REQ-13–14 / 16–17 / 24. The product or runner calls
[`start()`](../../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service)
explicitly. Compare direct and runner calls with an early poll, an early
UI signal and a failing registration. Check one activation, zero frames
during startup and cleanup before failure returns.
[FW-066](../../future-work/fw-066-asynchronous-host-startup.md)
captures the conditions for revisiting asynchronous startup.

**28 December 2026 · [Q01–03 scheduler notification, option B](../../rfcs/rfc-013-external-application-and-backend-integration.md#scheduler-notification).**
C06–07 / C11, REQ-17–18 / 23–24. One notification carries `.ui` or
`.shutdown`. Both lead to `service()`. Shutdown interrupts a frame wait
even with a pending UI wake. Recheck session state on every call. Keep the
SPEC-009 wake binding unchanged. Verify [both delivery orders](q03/platform-execution.md#3-почему-одного-ondirty-недостаточно)
and retirement without a frame.

**28 December 2026 · [Q03 working direction for progress between frames](q03/platform-execution.md).**
C06–08 / C10–11 / C13, REQ-17–19 / 21 / 23–24. Backend and Input arrange
progress with the platform. Host Core coordinates effects on the session.
This revises the 23 December plan owner. A preset or runner can aggregate
deadlines. Keep wake delivery and urgent stop independent of UI scheduling.
Check [exclusive adapter access on Static](../../rfcs/rfc-013-external-application-and-backend-integration.md#inter-frame-progress-checks).
The exact Swift representation remains open.

**28 December 2026 · [Q01 scheduling authority revised](checkpoint-6/lifecycle.md#q01--первое-окно-обслуживания).**
C06–07 / REQ-17–18. This supersedes the earlier timing window for Host Core. The product
scheduler controls frame pacing and UI grants. The client owns source
rates and application buffering. Host preserves admitted work across
device service and coalesced wakes. Check Analyzer timing separately
under SPEC-001/015. The [binding review](q03/platform-execution.md)
records the subsequent notification decision.

**28 December 2026 · [Q01.4 revised](checkpoint-6/lifecycle.md#q014--совмещённые-ошибки).**
R6-03 / C09, C12 / REQ-16, REQ-21–22. Report the first detected failure
per offer and the final safe disposition after all mandatory effects.
Verify retention of the exact producer error by its owner with diagnostics
disabled. [FW-065](../../future-work/fw-065-secondary-frame-failures.md)
preserves the earlier proposal for reporting multiple causes.

**28 December 2026 · [Q01.3 transfer evidence](checkpoint-6/lifecycle.md#q013--необратимая-передача).**
R6-02 / C09 / REQ-20–22. The Backend reports irreversible transfer in the
[synchronous offer result](../../rfcs/rfc-013-external-application-and-backend-integration.md#direct-frame-offer).
Execution uses the same call for correlation, normalization and finalization.
Reconcile SPEC-009/013/014 and check false acceptance, zero damage, consecutive
offers and the two-byte result ceiling. [RFC-005](../../rfcs/rfc-005-failure-diagnostics-propagation.md#bounded-public-execution-and-failure-outcomes)
preserves the independent producer failure. The draft decisions confer no contract approval.

**27 December 2026 · [Q01.4 combined faults](checkpoint-6/lifecycle.md#q014--совмещённые-ошибки).**
The maintainer initially chose an ordered collection for debugging.
The 28 December revision supersedes that decision and removes the capacity setting.

**27 December 2026 · [Q01.3 irreversible handoff](checkpoint-6/lifecycle.md#q013--необратимая-передача).**
Keep transfer evidence, failure containment and payload lifetime distinct.
[FW-010](../../future-work/fw-010-backend-transport-submission-retry.md)
defers recovery for the affected stack. The 28 December entry above resolves the evidence channel.
Combined failure routing remains under review.

**27 December 2026 · [Q01.2 model before publication](checkpoint-6/lifecycle.md#q012--модель-до-первой-публикации).**
The client owns its application model and subscriptions across UI sessions.
Frontend commits UI observation at semantic publication. Verify initial
delivery across the first seal, candidate discard and early shutdown.

**27 December 2026 · [Q01.1 frame failures](checkpoint-6/lifecycle.md#q011--ошибки-кадра).**
All frames use the same rule after activation. Subsystems perform mandatory
containment. Host retires a session that can no longer operate safely.
[FW-013](../../future-work/fw-013-fine-grained-failure-containment-recovery.md#host-recovery-options)
records when to revisit more complex handling. Owner failure mappings still need review.

**27 December 2026 · Q07 client responsibilities.** The maintainer
[approved option C](../../iterations/iteration-003-review/proposal-007-acceptance.md#ei-003-amendment--2026-12-27)
for EI-003 and I4-AC-003, revision 16. Verify [preset setup and display
replacement](../../rfcs/rfc-013-external-application-and-backend-integration.md#client-setup-and-adapter-replacement)
on all three Static targets. Earlier comparison plans below are historical.
The criterion is settled and execution evidence remains outstanding.

**27 December 2026 · [Q06.4 evidence reuse](q06/README.md#q064--применимость-результатов-проверок).**
The maintainer closed Q06.4 under [Q05](q05/README.md#применимость-доказательств).
Every new assembly goes through validation. The configuration owner reviews
prior test results outside Host. Q06 design direction is settled for the
draft. Owner review and evidence for the actual integrations remain due.

**27 December 2026 · [Q06.3 startup rules](q06/README.md#q063--единые-условия-запуска).**
The maintainer chose one validation and startup path for all uses.
Missing prerequisites block dependent work. Other unknowns limit the
claims an integrator can make.

**27 December 2026 · [Q06.2 allocation boundary](q06/README.md#q062--граница-zero-heap).**
The maintainer scoped zero heap to GiftUI's own work. [FW-064](../../future-work/fw-064-external-allocation-guarantees.md)
captures stronger external contracts and checks. Safe access, last use
and actual target evidence remain in I4.

**27 December 2026 · [Static integration](q06/static-runtime.md).**
PROPOSAL-007, I4 revision 15 and I5 revision 3 introduced one Static configuration
per Host. The Pi port and actual target checks remain outstanding. Earlier
checkpoints and source references describe their original baselines.

**27 December 2026 · [Preset resources](q06/README.md#минимум-для-базовых-пресетов).**
The maintainer selected [mandatory reservations before activation](../../rfcs/rfc-013-external-application-and-backend-integration.md#mandatory-reservations-before-activation)
with preset defaults and concrete product loans.
FW-061 and FW-062 separate public storage overrides from allocation policy.
The [EXP-003 comparison](../../explorations/exp-003-runtime-profiles-and-allocation.md)
provides design evidence. Actual integration checks remain outstanding.

**27 December 2026 · [Q06.1 supplier trust](q06/README.md).** The maintainer
selected contract-based trust, type constraints, targeted validation and
verification of actual integrations. [FW-060](../../future-work/fw-060-reusable-component-verification.md)
defers shared tools. [I4-11](../../iterations/iteration-004-backend-and-application-integration.md#preparation-before-host-implementation)
is the required cleanup before Host implementation. I4-06 covers new
ownership, lifetime and Static guarantees. Earlier checkpoint observations
describe their original baseline only.

**27 December 2026 · [Q05 support scope](q05/README.md#generic-reference-integrations).**
The maintainer chose the framework plus three Generic Reference Integrations.
No release claim has
been issued. The [six minimum commitments](q05/README.md#минимум-обязательств)
answer the design question for a future claim. No people are assigned.
[FW-058](../../future-work/fw-058-integration-support-guide.md) defers the
public guide and [FW-059](../../future-work/fw-059-support-models-and-commitments.md)
records support options and their prerequisites.

**27 December 2026 · [Q05 minimal composition](q05/README.md#проверка-минимального-варианта).**
The maintainer selected [typed inputs and one HostConfiguration](../../rfcs/rfc-013-external-application-and-backend-integration.md#composition-inputs-and-effective-configuration).
Parameter owners implement A3. Keep the construction audit and reproducible
target profile. [FW-056](../../future-work/fw-056-reusable-composition-inputs.md)
defers a common descriptor, shared derivation and detailed provenance.
[FW-057](../../future-work/fw-057-automated-evidence-review.md) defers
automation of evidence review.

**26 December 2026 · [Q05 configuration identity](q05/README.md#без-configuration-id).**
The maintainer chose no configuration ID or label. Keep the actual target
profile with the results. [FW-055](../../future-work/fw-055-configuration-identity-and-correlation.md)
captures correlation across detached reports.

**26 December 2026 · [Q05 working model](q05/README.md#граница-opaque).**
The [initial proposal](q05/README.md#дескриптор-и-результат-композиции)
separated request, concrete configuration and provenance. The maintainer
selected hybrid ownership and Opaque settings. Shared guarantees remain
visible. [Inspectable](../../future-work/fw-053-inspectable-component-settings.md)
and [Configurable](../../future-work/fw-054-configurable-component-settings.md)
are deferred.

**26 December 2026 · [Q05 resource sizing](q05/README.md#проверка-одной-конфигурации).**
The maintainer selected option A. Validate one supplied or derived
configuration, evaluate its permitted alternatives and explain rejection.
[FW-052](../../future-work/fw-052-configuration-and-resource-advice.md) captures
option B for developer tools.

**26 December 2026 · [Q05 Configuration and Support Model](q05/README.md).**
The maintainer selected a distinct infrastructure-only HostConfiguration,
separate Application Requirements and mixed fixed and derived parameters.
The [RFC amendment](../../rfcs/rfc-013-external-application-and-backend-integration.md#configuration-and-support-model)
defines the GiftUI Target Integration Package and the boundary between
composition and validation. No release commitment or approval changed.

**26 December 2026 · Q04 timing.** Option A fixes each implementation at
Host assembly. [FW-051](../../future-work/fw-051-component-reselection.md)
records the trigger for reconsidering live reselection.

**26 December 2026 · [Q04 maintainer decisions](q04/README.md#четыре-решения-для-rfc).**
Retain the complete checked endpoint projection, take the first eligible
variant in client order, allow explicit safe exclusion of an unprobed optional
path and keep the ranked primary failure with a separate policy explanation.
The [public screen contract](q04/public-contract.md) remains a proposal.

**23 December 2026 · [Q04 review](q04/README.md).** The draft links the
selected endpoint to the complete validated projection and tests each
screen alternative against its own workload. Isolated checks reproduced
a bootstrap mismatch and the mixed policy/capacity outcome. SPEC-015
input changes, SPEC-004 precedence and variant preference were open at that review.

**23 December 2026 · [Q03 closing review](q03/conclusion.md).** The draft
settles subsystem responsibilities and the common composition path. Three
independent reviews checked the client, porting and maintainer perspectives.
Public access, construction edges, test eligibility and an independently
running consumer remain open. Q04 takes up resolution order and alternatives.

**23 December 2026 · Q03 client composition.** The [maintainer decision](q03/client-composition.md)
supersedes earlier suggestions that Host own application subscriptions or
admit a profile based on the presence of a domain source. Application
composition stays entirely in client code. GiftUI consumes declarative UI
state and actions. Owner amendments and adoption checks remain open.

**22 December 2026 · Q03 composition review.** Three independent passes
challenged the [initial model](q03/model.md) across the ten roles.
The [revised boundaries and open decisions](q03/README.md) distinguish
session service from runtime admission, subscription rights from model
ownership, and display authority from bus and memory access. The
[coverage map](q03/coverage.md) relates current construction roles and
requirements to these responsibilities. No new profile has been approved.

**22 December 2026 · Frontend decision.** The maintainer selected
[Frontend as an independent subsystem](checkpoint-6/frontend.md) alongside
Backend. The first permitted UI opportunity builds the UI graph. Host
coordinates work and retirement without tracking graph presence. Subscription
timing, the no-prior-root failure route and public contracts remain open.

**22 December 2026.** The [lifecycle follow-up](checkpoint-6/lifecycle.md)
records the maintainer's answers on the ordinary first frame and terminal
shutdown through service. It supersedes the earlier guidance on R6-01 and
R6-04. The [startup proposal](../../rfcs/rfc-013-external-application-and-backend-integration.md#startup-authority-and-service)
compares an explicit start with an authorized first service turn and a
separate start request. The 29 December decision above settles this choice. The
[RFC delta](checkpoint-6/cp6-to-lifecycle.patch) preserves the CP6 boundary.

### CP6 review

**CP6 · 21 December 2026.** [Independent review and disposition](checkpoint-6/README.md)
finds RFC-013 not ready for approval. The draft incorporates clarifications
and proposes resolutions for Q01–04. The [canonical register](../../rfcs/rfc-013-external-application-and-backend-integration.md#open-questions)
remains open. CP5 pins the input to this review. CP6 records the revised draft.
No implementation or evidence status has advanced.

### CP5 synthesis

**21 December 2026.** The [CP5 synthesis](checkpoint-5/README.md) connects
the role requirements, contracts and stress tests to the [revised RFC-013
draft](../../rfcs/rfc-013-external-application-and-backend-integration.md#session-contracts).
The [owner questions](../../rfcs/rfc-013-external-application-and-backend-integration.md#owner-decisions-needed-before-approval)
include post-transfer normalization, cleanup after failure, scoped bindings
and independent endpoint validation. The [December evidence](checkpoint-4/evidence.md)
is limited to local checks. The November passes below retain their original
scope and results. The feature remains at decision and RFC-013 remains draft.

### November handoff

The [maintainer answers and companion amendment record](answers-and-companion-amendments.md)
supersedes the prior unanswered-choice handoff. Q01–Q05 directions are supplied;
Q01 case mapping and Q03/Q04 owner amendments remain under review. Q02 driver
qualification and Q05 named support commitments remain evidence/release work.
The earlier recommendation table is retained below, including the user's
formatting edits, as preparation history; it is not the current question status.

| Maintainer choice                         | Recommendation and alternatives                                                                                                                | Consequence / required decision                                                                                                                                     |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Q01 public execution/failure boundary     | Preserve singular wake and exact owner containment/rejection; expose focused product outcomes instead of copied analyzer catalogues            | Review F-01–06 mapping, bounded outcomes and failed-start policy; do not lose partial-mutation/publication/handoff semantics                                        |
| Q02 teardown/driver admission             | Retain synchronous teardown; drain Host-owned access with independent progress or detach independently owned platform work with no Host access | Confirm adapter admission rules. Same-loop live Host backing is incompatible; choose a separate SPEC-015 two-phase amendment only if required                       |
| Q03 public composition/bindings           | Focused public typed assembly, presets and source bridge including input and exact resource binding, versus minimal wrapper                    | Approve boundary/ADR-038 graph treatment and SPEC-005 access route; exact names/signatures follow Spec, actual independent build remains required                   |
| Q04 capability outcomes and owner extension | Bounded setup outcome and required-scroll/explicit-redraw example. Tool inspection is deferred to FW-069                         | Confirm one resolver, no re-export, pre-workload choice and immutable result; check separate requirement sets on one configuration; reconcile probe order with pure validation |
| Q05 supported configurations and evidence | Named variants/overrides with exact configuration plus unit/session observation lineage, versus wider unsupported claims                       | Name support/release owners and accepted evidence envelope; any I4 delivery expansion needs separate scope disposition                                              |

Q06 is an explicit adoption/feasibility gate for actual foreign and strict
Static routes. Infeasibility reopens architecture. Q07 now follows the
[direct setup checks](../../rfcs/rfc-013-external-application-and-backend-integration.md#client-setup-and-adapter-replacement).
This review produced no runtime, target, device or setup evidence. FW-022/044/045 remain independently
deferrable simulator, resource-accountability and full migration work.

Next human gate: resolve/review the open design choices and approve RFC-013 when
coherent. Only then extract the four candidate ADR clusters in Decision Summary;
human ADR acceptance precedes detailed Spec changes. Implementation, publication,
formal ADR acceptance and connected hardware work are outside this assignment.

## Checkpoints

### Pass 0 — authority and scope

Diff: added baseline, accepted revision provenance, three Hosts/four
configurations and conditional resource return wording to RFC-013.
Closed: EI-006–008 and revised resource policy have explicit acceptance at HEAD.
Blockers: owner amendment for asynchronous retirement; public access and
capability vocabulary; exact support envelope. Next: integrate composition,
session and capability investigations against accepted owner contracts.

### Pass 1 — composition

Diff: common semantic coordination versus raster-specific seams, supplier and
replacement table, source bridge constraints and competing assembly designs.
Evidence: package-only construction still blocks a true external live consumer.
Closed: declaration compile is not live Host proof. Blockers: Q03 public/graph
boundary. Next: reconcile execution and retirement with owner contracts.

### Pass 2 — session and lifetime

Diff: transition/lifetime table, partial activation cleanup, completion context,
borrowed-stream versus derived-payload split, stalled-driver safety, fresh restart.
Closed: same-instance restart is not current behavior; fresh Host required.
Blockers: Q01 execution/failure representation and Q02 cooperative retirement
amendment. Next: immutable capabilities and resource/probe boundaries.

### Pass 3 — assembled facts

Diff: preactivation-only unresolved facts, one immutable resolver snapshot,
explicit closed-vocabulary amendment, reservation/provision/alias accounting.
Closed: existing capability owner already rejects incompatible lifetime/encoding;
new consumer-ceiling deferral does not waive inherited limits. Blockers: Q04
publication/probe ordering; Q06 strict Static/foreign-route evidence.
Next: four-configuration and ten-role challenge, owner reconciliation.

## Evidence ledger

All locators refer to the starting commit unless a row explicitly names the
edited draft. Method was read-only Git, Markdown and Swift inspection. No
current compiler, fixture execution, target build, network research or connected
device result is claimed. No external-framework analogy is used as proof.

| ID / claim | Source locator or reproducible inspection | Observed result | Limitation / implication / remaining question |
| --- | --- | --- | --- |
| E01 Authority | `git show 572614e --` [Proposal](../../proposals/proposal-007-external-application-integration.md) and [acceptance](../../iterations/iteration-003-review/proposal-007-acceptance.md#revision-acceptance--2026-11-28) | Explicit maintainer acceptance includes EI-006–008 and revised policy | Proposal authority only; Q08 closed, I4 delivery not automatically enlarged |
| E02 External access | [DisplayContracts.swift](../../../Sources/GiftUIDisplayCore/DisplayContracts.swift), `DisplayTarget`; [HostPresetBootstrap.swift](../../../Sources/GiftUIHostConfiguration/HostPresetBootstrap.swift), enum; [OneShotRasterBackendEndpoint.swift](../../../Sources/GiftUIBackendIntegration/OneShotRasterBackendEndpoint.swift), struct | All three are package access at baseline | Confirms named barriers, not a fresh complete product inventory or compiler result; Q03 |
| E03 Historical consumer | [SPIKE-014](../../spikes/spike-014-external-consumer-access-baseline.md), Results/Limitations | Historical native/Embedded declaration objects compiled; live Host/display access failed | No current full consumer, setup reduction, firmware or hardware proof; Q03/Q07 |
| E05 Analyzer trace | [Pi entry](../../../Sources/SignalAnalyzerRaspberryPiARMv6/main.swift), validation/process loop → [presentation pipeline, offer and Pi endpoint](../../../Sources/SignalAnalyzerTargetHost/), factory → [PiScreen target](../../../Sources/GiftUIPlatformRaspberryPi/PiScreenDisplayTarget.swift) | Reuses session/common endpoint; domain and platform wiring still present | Reuse observed structurally, not new runtime conformance; Q03/Q06 |
| E06 Native gap | [Static entry](../../../Sources/SignalAnalyzerMacOSStatic/main.swift) | Calls HardwareFreePresetRunner | Cannot claim proposed native application Host already demonstrated |
| E07 Lifetime | [SPEC-014](../../specs/spec-014-backend-integration.md), lines 590–629 and [SPEC-009](../../specs/spec-009-execution-cycle-and-frame-handoff.md), synchronous offer | No retained operation/resource borrow; queued/transfer payload only zero-or-one full-surface | Async tiled borrow needs amendment; Q02 |
| E08 Teardown | [SPEC-015](../../specs/spec-015-host-configuration.md), Operational state and teardown / State lifecycle, lines 1367–1403 | Synchronous idempotent ordered teardown; failed/quiescent terminal | Cooperative pending state is proposed amendment, not current guarantee; Q01/Q02 |
| E09 Capabilities | [SPEC-004](../../specs/spec-004-capability-contribution-and-resolution.md), Public Contract and State/Lifecycle; [resolver](../../../Sources/GiftUICapabilities/GiftUICapabilities.swift), evaluateCandidate | Closed raster family, immutable snapshot; code intersects encodings/lifetimes and rejects incompatibility | Hardware-scroll/application façade not implemented by these facts; Q04 |
| E10 Pure validation | [SPEC-015](../../specs/spec-015-host-configuration.md), Construction and validation, lines 1240–1278 | Nine ordered pure stages, no live owners until success | Operational probe/cleanup stage must be reconciled explicitly; Q04 |
| E11 Graph | [ADR-038](../../adrs/adr-038-construction-graph-and-operational-contracts.md), Decision | Exact 18-role direct construction graph includes borrowed inputs and derived origins; callbacks cannot hide edges | Generic coordination diagram is no graph amendment; Q03 |
| E13 Resource policy | [SPEC-004](../../specs/spec-004-capability-contribution-and-resolution.md), Performance Requirements; [SPEC-013](../../specs/spec-013-runtime-profiles.md), storage audit / Static; accepted Proposal Constraints | Inherited bounds remain; zero heap covers construction and later phases; aliases need lifetime evidence | Unknown driver cost cannot count as zero; new consumer ceilings deferred only; Q06 |
| E14 Arithmetic | `240 * 320 * 2 / 1024` | 150 KiB tightly packed RGB565 buffer | Exact calculation, excludes padding, copies, metadata, stack and other live reservations; not measured RAM |

## Owner disposition

No substantive companion RFC edit is made: RFC-002/008/009/011/014 are all
**approved**, not drafts. RFC-006 is also an existing approved capability owner.
Changing them silently would erase authority. RFC-013 records candidate owner
amendments; subsequent approved RFC amendment/new or superseding ADR and Spec
review are required before changing accepted contracts.

| Owner and locator                                                                                                                                                               | Consumed guarantee                                                                                      | Disposition                                                                                                                                                                                 |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [RFC-002](../../rfcs/rfc-002-giftui-mvp-layered-architecture.md), R7–R8; ADR-007/008                                                                                            | Preset composition, narrow consumer-owned contracts, acyclic imports, portable GiftUI-only presentation | Preserve; Q03 reviews public access/topology and exact ADR-038 graph                                                                                                                        |
| [RFC-008](../../rfcs/rfc-008-observable-reference-state-architecture.md), scope; ADR-024–026                                                                                    | Model registration, mutation/publication and retirement                                                 | Preserve; teardown may not bypass registration owner                                                                                                                                        |
| [RFC-009](../../rfcs/rfc-009-canvas-path-stroke-drawing-architecture.md), requirements 3/15 and Backend Impact                                                                  | Synchronous nonescaping Canvas and operation payloads                                                   | Preserve; async derived bytes do not extend these borrows                                                                                                                                   |
| [RFC-011](../../rfcs/rfc-011-bounded-application-actions.md), Requirements/Constraints                                                                                          | Exactly-once current-model synchronous action dispatch and immutable handler graph                      | Preserve; driver callback never dispatches application actions; replacements use fresh assembly                                                                                             |
| [RFC-014](../../rfcs/rfc-014-runtime-derived-records-and-scoped-model-access.md), Scope and graph amendment; ADR-038                                                        | Derived identity/scoped access and explicit direct construction dependencies                            | Preserve approved architecture separately from unqualified affected source paths; no circular draft dependency                                                                              |
| [ADR-010](../../adrs/adr-010-synchronous-one-shot-frame-handoff.md), Decision; SPEC-009/014                                                                                     | One-shot synchronous handoff, post-acceptance operational failure                                       | Preserve; no late refusal or replay                                                                                                                                                         |
| [RFC-006](../../rfcs/rfc-006-capability-system-architecture.md), ADR-017–020 / SPEC-004                                                                                         | Single typed bounded resolver, closed vocabulary, immutable active snapshot                             | Q04 proposes minimal owner amendment for publication/vocabulary, not a second resolver                                                                                                      |
| [SPEC-005](../../specs/spec-005-text-resources.md), Public/Module Contract; ADR-023                                                                                             | Exact asset package/realization and lifetime through last consumer; package-only resource SPI           | Q03 includes external validated binding; preserve identities and review access amendment                                                                                                    |
| [SPEC-009](../../specs/spec-009-execution-cycle-and-frame-handoff.md), Presentation-coupled pointer admission; [SPEC-011](../../specs/spec-011-interaction.md), Module Contract | Observation eligibility at target gate, admission/seal provenance checks; runtime-only action dispatch  | Preserve through external input replacement and delayed-event test                                                                                                                          |
| SPEC-015 operational teardown and public surface                                                                                                                                | Synchronous ordered retirement; current scoped binding has no capability accessor                       | Q01/Q04 require owner direction; current Q02 recommends preserving synchronous teardown, with two-phase as a separate amendment option; detailed Spec changes excluded from this assignment |

Companion documentation changes repair two stale inbound RFC anchors in the
manifest and I4 scope, and cross-link existing FW-022/044/045. Their status,
approval and delivery scope are unchanged. No newly invented approval records.

## Role challenges and coverage

All observations in this table are **predictions**, not empirical passes.
Each pair sees only its own authority; the same disturbance is walked from
both perspectives. Passing criterion is a design obligation to validate later.

| Case / roles and controls | Candidate guarantee, initial state and disturbance | Predicted observations from both sides / competing design | Consequence and pass criterion |
| --- | --- | --- | --- |
| T1 Hobbyist (external source only) / GiftUI maintainer (exports/Core) | First screen via public contracts; replace fixture entry with separately named consumer | Hobbyist cannot name package-only bootstrap; maintainer sees portable declarations compile but that proves less. Public façade versus privileged copied fixture | Q03; real live external consumer with no private access or copied lists, RFC Public API/Composition |
| T2 Product integrator (stop, arbitration) / porter (uncancellable driver) | Reclaim on shutdown; completion queued on stop caller's executor, stop holds coordination lock | Integrator waits; porter correctly waits for queued completion: deadlock. Timeout/free would race. Cooperative progress versus synchronous-only admission | Q02; no backing release or second-client display access until no future old-session writes; RFC lifecycle |
| T3 Indie (adapter override) / board vendor (defaults), component vendor (controller tested on different transport) | Working preset implies supported override; replace scrolling adapter with region-only binding | Indie sees same controller but missing end-to-end feature; vendors' local claims remain true while stack claim fails. Resolve assembled behavior versus union of component claims/preset-only lock-in | Q04/Q05; identify limiting adapter and withdraw affected verification, preserve unaffected evidence; RFC capabilities |
| T4 QA (script/time/fake completion) / commercial developer (driver and shipping choice) | Replay proves target readiness; opaque driver has hidden storage/late release | QA logical trace still matches; developer cannot prove Static fit. Mandatory runtime accountant still cannot see opaque costs | Q06; unknown stays unknown, target evidence required; RFC resource/testing |
| T5 Community successor (release authority) / application consumer (dependency pins) | Maintainer field proves handoff; successor lacks actual release authority or consumer keeps old revision | Successor cannot release or consumer tests wrong version despite good metadata. Local release rehearsal versus registry service | Q05; successor reproduces checks/releases and independent consumer selects exact new version; EI-008 |
| T6 QA (capture boundary) / component porter (transfer signal only) | Transfer-complete means visible frame; future lab endpoint remains physically busy | QA comparison point is too early, porter obeyed transfer contract. Distinct release/transfer/physical observations versus generic completion callback | Retain distinction; future lab is pressure only, FW-022; no new device support |

Coverage: maintainer and hobbyist T1; indie, board and component vendors T3;
commercial and QA T4; porter/product integrator T2; community maintainer T5.
T6 challenges future Lab assumptions. Dual-stack pressure in T2 requires only
an independent second peripheral client; full mixed-surface orchestration stays
FW-045. Repeat T2/T3 after any lifetime/publication decision changes.

### Pass 4 — targets and adversarial checks

Diff: three-Host/four-configuration validation matrix, EI-003 matched controls,
EI-008 release rehearsal, ten-role predictions and logical/physical boundaries.
Closed: native harness is not native app evidence; build/replay is not DMA or
physical proof. Blockers remain Q01–Q06; Q07 is unexecuted acceptance evidence.
Next: reconcile owners and obtain fresh independent architecture review.

### Pass 5 — owner reconciliation

Diff: canonical Q01–Q08 register, four candidate ADR clusters, owner table,
existing deferred links, manifest and I4 anchor repairs. No related draft RFC
exists among the named owners; accepted contracts remain unchanged.
Closed: Q08 scope authority; restart baseline and lifetime distinctions.
Next: independent review of integrated draft and all companion changes.

## Independent review and dispositions

Fresh reviewer: **GPT-6.2 Astra, high reasoning effort** (`gpt-6.2-astra`,
requested explicitly through the agent tool). It did not author any reviewed
section. It read the work plan, baseline, integrated RFC, companion diff,
evidence and canonical questions under the supplied adversarial brief.
Initial verdict: **not ready for human approval consideration**. This is
independent evidence, not human approval.

During review HEAD became `fa2c3cb92ad30bcb49b226c71bbe5814c1af27cc` through the
user's separate `Update Principles` commit. `git diff 572614e HEAD` showed only
`docs/PRINCIPLES.md`: application-useful capabilities with visible conditions,
configuration-scoped repeatable claims, containing-product lifecycle/resource
authority, and independent evolution through public contracts. These support
the draft's capability, evidence, lifetime and extension boundaries; they do
not approve the candidate architecture. The user commit is preserved, excluded
from this task's uncommitted diff, and does not change the pinned source claims.

| Finding / severity / violated premise | Evidence and concrete impact | Disposition |
| --- | --- | --- |
| B1 — blocker: independent screen moved to a different Host/workload | Accepted Proposal Configured Host obligations says same Host; RFC Capabilities originally imposed fresh workload selection | Edited: one immutable stack snapshot, separate bounded screen admission within prevalidated envelope; required screen diagnostic, optional redraw, independent screen on same Host. Q04 remains owner amendment blocker |
| B2 — blocker: pointer presentation provenance omitted | SPEC-009 Presentation-coupled pointer admission; SPEC-011 Module Contract. Queued touch from physical revision A relabelled at dequeue B could invoke B action | Added replaceable input boundary: normalize, stamp/drop/cancel at target gate using observation-time eligibility, Execution revalidate at admission and seal; explicit A/B race and source replacement check |
| B3 — blocker: product asset binding omitted | Accepted Proposal Application resources; SPEC-005 Public/Module Contract, SPEC-015 resource validation stage, ADR-023. Equal RAM counts cannot detect different metric/raster packages | Added concrete product binding, exact identity/realization validation, Host-retained package through last consumer; Q03 now includes public resource SPI owner review. No asset pipeline added |
| B4 — blocker: failed start loses cleanup authority | SPEC-015 activation failure policy and RFC cooperative candidate: second registration fails with first callback pending, no active Host returned | Added candidate primary failure plus bounded noncopyable/lifetime-dependent cleanup obligation, product holder and progress binding, retained backing, completion authority, no retry before release. Alternative synchronous rollback retained in Q01/Q02; Embedded feasibility remains Q03/Q06 |
| R5 — consequential: configuration identity insufficient for probe observations | Identical configured units may produce different probe results | Added distinct target/unit and session/probe identity, time and evidence revision; build metadata never substitutes for actual observed values |
| R6 — consequential: completion queue might duplicate wake authority | ADR-038 and SPEC-015 Opportunity and pacing require one reason set/outstanding bit | Explicitly retained one runtime wake authority and mandatory fact timing/pacing/deadline behavior |
| R7 — consequential: FW-041 side-link does not disposition required failure ownership | I4-AC-009 and FW-041 F-01–06 require applicability and boundary review | Added all six applicable classifications, preserved exact rejection/context and mandatory partial-mutation/publication/handoff containment; final public mapping stays Q01 approval blocker |

The independent reviewer traced public access barriers and partial startup
cleanup across the three Hosts. Public API feasibility, Static costs and
target retirement remain unproven.

**New independent role experiment T7 (prediction).** QA controls the Stop-button
interaction on physically presented revision A; a porter controls a touch ISR
and queues coordinates for an external scheduler. Before dequeue, revision B
commits and puts another action at the same coordinates. Both can obey an
underspecified “normalize later” contract yet activate B's action. Recording
observation-time eligibility and applying target gate plus admission/seal
revalidation rejects the stale event. Competing current-revision stamping fails.
This prompted B2's edit and a targeted proposed replacement-input test.

**Review experiments repeated after correction (predictions).** T2 now includes
failed startup rather than only active stop: the returned cleanup obligation
keeps the old registration and backing alive while the product drives progress;
a stalled callback still blocks release, explicitly. T3 now selects three screens
against the same snapshot: required-scroll is diagnosed, optional redraw uses
the admitted envelope, independent screen continues; no active re-resolution.
Neither prediction proves the implementation or resolves Q01–Q04.

### Pass 6 — independent findings integrated

Diff: corrected same-Host screen admission; added pointer and asset bindings,
failed-start cleanup ownership, observation lineage, singular wake authority
and F-01–06 applicability. Initial B1–B4 corrected in text or retained with an
explicit candidate/owner decision rather than silently declared solved.
Next: focused independent rereview, final documentation validation and handoff.

### Focused rereview 1

GPT-6.2 Astra High found B1–B4/R5–R7 addressed at document level with no new
blocker: **adequate for maintainer handoff, not ready for RFC approval**.
This verdict applied to the cooperative-retirement candidate before the
following maintainer steering. Q01–Q05 remained open; Q06 remained adoption
blocked and potentially RFC-blocking if feasibility fails.

### Maintainer steering and reopened pass 2 — 28 November 2026

The maintainer explicitly requested **recommendations pending review**, not
approval: preserve synchronous idempotent SPEC-015 teardown; admit uncancellable
operations when Host resources are safe through final access; permit later work
only under independent platform ownership with no remaining path into Host
state. Same-event-loop completion retaining Host storage is incompatible and
would need a separately considered two-phase SPEC-015 amendment. This replaces
the earlier cooperative-retirement recommendation, whose reasoning and review
history remain above as an alternative.

The maintainer also retained Q04's bounded typed façade and separate minimal
resolver amendment for hardware scrolling/explicit redraw, with requirements
and fallback settled before workload activation and immutable thereafter.
The RFC distinguishes Host stack activation from screen/workload activation so
an independent screen can continue on the same Host without re-resolving it.
No decision has been marked approved.

Diff: rewrote lifecycle, failed-start ownership and Q02 around synchronous
quiescence; two-phase failure/cleanup handle is now only the alternative that
would require amendment. Q04 clarifies pre-workload choice and portable façade
versus resolver ownership. Closed: recommendation direction only. Remaining:
Q01–Q05 maintainer/owner decisions, Q06 route feasibility and Q07 evidence.
Next: focused rereview of the changed synchronous recommendation.

**T8, maintainer-provided experiment (prediction).** Product integrator reuses
Host memory immediately after teardown returns; driver porter then completes
an old DMA operation/callback. For Host-owned storage, teardown must already
have waited for the final access, with independent progress established. For
platform-owned storage/context, both remain valid independently and callback
delivery/in-flight execution has no remaining Host reference. A generation
check can reject stale delivery but cannot make freed memory or callback context
valid. Same-executor waiting with live Host storage fails admission. Passing
this reasoning does not prove an actual adapter's implementation. Repeat the
same case after a second registration fails during startup and before fresh
construction. The product still controls presentation authority while old
platform work completes.


### Focused rereview 2 and final checkpoint

The same independent GPT-6.2 Astra High reviewer confirmed Q02/Q04/T8 follow
the maintainer steering, with no new architecture decision needed. It requested
two wording corrections: no returned pending Host cleanup under the synchronous
recommendation, and a registration may install a callback **before returning
failure**, so a success-only acquisition ledger is insufficient. Both are
integrated. Admission must guarantee no surviving failure effects or record
provisional ownership before the call and synchronously revoke/drain observable
partial effects. T8 includes the failing registration itself installing the
callback before the product reuses Host backing. No generation check substitutes
for valid context/buffer lifetime.

Current outcome: **reviewable maintainer handoff; not ready for approval while
Q01–Q05 remain unresolved**. Diff contains the revised RFC, this evidence/review
record, three reciprocal deferred links and two inbound anchor repairs. No
source, Specification, approved RFC, ADR or approval state changed. Next action
belongs to maintainer/owner review of the canonical question register.

## Final documentation validation

Executed from repository root after integration:

- `ruby scripts/validate-governance.rb`: PASS, 7 features, 79 lifecycle artifacts,
  9 skills; included task-evidence checks passed.
- `ruby scripts/governance/build-authority-graph.rb --check`: PASS, 221 nodes,
  2,132 edges.
- Local Markdown path/heading-anchor scan: PASS, 138 links across the six
  changed/new Markdown files. Compared every template level-two heading with
  RFC-013: complete.
- Front-matter comparison against HEAD for status, approval, approved revision,
  revision, closure and target milestone: PASS, unchanged. The first ad hoc
  scan searched entire documents and misread prose beginning `revision:` as
  metadata; rerunning it bounded to YAML front matter removed that false
  positive. No authority data was changed to satisfy the check.
- `git diff --check`: PASS. Reviewed companion diff for scope/status drift.
  Manifest adds review provenance and repairs one anchor; I4 only repairs its
  migration reference; FW-022/044/045 gain reciprocal source links.

No Swift source changed, so no formatting mutation or runtime repository test
gate was needed. No compiler builds, actual foreign-driver integration, target
runs, physical input/DMA tests, resource measurements or matched setup experiments
were executed. Those are explicitly proposed checks/Q06–Q07, not passed evidence.
No stopped P08 experiment was resumed, no global toolchain selection changed,
and no deployment, flashing, publication, commit or approval action was taken.

## Follow-up checkpoint

[Answers and companion amendments](answers-and-companion-amendments.md) record
the later user instructions, reopened owner RFCs and current gates. All earlier
review/validation outcomes above apply to their recorded revision.


## Editorial checkpoint — 29 November 2026

Generalized RFC-013's architectural obligations to client applications and
integration authors within supported contracts. Its Requirements table now
separates each obligation from the accepted Proposal's named validation evidence.
Clarified external client terminology. Reviewed the companion amendments: their client
contracts are already general; named resource/scrolling cases remain focused
validation. Historical source observations, accepted Proposal criteria and
application-specific failure behavior retain their concrete names.

This is an editorial clarification, not an extension of support or a change to
EI-001–008, lifecycle states, open decisions or required evidence. Existing user
formatting and the later maintainer-answer amendments are preserved. Next action
remains the current owner review described in the canonical Open Questions.

Editorial validation: all 89 local links in the three edited documents resolve;
`git diff --check` passes. `scripts/validate-governance.rb` still reports the
31 source-RFC status errors already recorded in
[the companion-amendment validation](answers-and-companion-amendments.md):
accepted ADRs reference the reopened draft owner RFCs. This wording change
introduces no lifecycle-status change and does not resolve that existing gate.


## Application-substitution checkpoint — 29 November 2026

Following the clarified user direction, the current RFC and work plan define
validation by substituting one client application for another within existing
feature support and resource limits. This supersedes the preceding editorial
pass's use of named applications as the test definition. Pin infrastructure;
change only application-owned code and documented assembly inputs; check each
application's expected behavior plus shared lifecycle/resource guarantees.
The check targets application coupling, public API completeness and reuse.
The subsequent Q07 amendment evaluates EI-003 independently. Historical named
source evidence and accepted owner contracts are preserved; no new feature,
hot-swap guarantee or approval is introduced. No substitution test was run.
